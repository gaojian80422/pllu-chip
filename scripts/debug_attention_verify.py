#!/usr/bin/env python3
"""验证 Q*K^T 根因: 手动读取正确的 L1 数据计算 Q·K，对比 CPU 参考值。

1. 从 DMA 半区读取 K 数据（DMA 加载的实际目标）
2. 从 DMA 半区读取 Q 数据（InputLoadOp 的实际目标）
3. 手动计算 Q·K 点积
4. 对比 CPU (numpy) 参考值
"""
import sys, time
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import (
    load_pllu_program, setup_tile, prepare_pllu_l1,
    _set_attention_layer_bases, run_single_token,
)
from sim.isa import decode, Opcode

model_dir = Path("/tmp/qwen_compiled/")
if not (model_dir / "model.pllu").exists():
    print("请先运行: bash scripts/test_qwen_inference.sh")
    sys.exit(1)

# === 加载模型 ===
pllu_data = load_pllu_program(model_dir / "model.pllu")
import json
with open(model_dir / "metadata.json") as f:
    meta = json.load(f)

model = {
    "instructions": pllu_data["instructions"],
    "meta": meta,
    "embed": np.load(model_dir / "embed.npy"),
    "lm_head": np.load(model_dir / "lm_head.npy"),
    "weights": (model_dir / "weights.bin").read_bytes(),
    "layer_params": (model_dir / "layer_params.bin").read_bytes(),
    "cos_table": pllu_data["cos_table"],
    "sin_table": pllu_data["sin_table"],
}
if (model_dir / "final_norm.npy").exists():
    model["final_norm"] = np.load(model_dir / "final_norm.npy")

print(f"[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# === pos=0: 正常执行 ===
print(f"\n[run] pos=0...", flush=True)
embedding_0 = model["embed"][108386].astype(np.float16)
hidden_0, cycles_0, _ = run_single_token(tile, model, embedding_0, 0)
print(f"[run] pos=0 done: {cycles_0} cycles", flush=True)

# === pos=1 准备 ===
print(f"\n[diag] === pos=1 layer=0 验证 ===", flush=True)
embedding_1 = model["embed"][3837].astype(np.float16)
prepare_pllu_l1(tile, model, embedding_1, 1)

for pllu in tile.pllus:
    pllu.sequencer.pc = 0
    pllu.sequencer.halted = False
    pllu.sequencer.stalled = False
    pllu.sequencer.stall_reason = None
    pllu.sequencer._loop_stack.clear()
    pllu.sequencer.ras.clear()
    pllu.sequencer.sp = 0x3E80
    pllu.sequencer.cycle_count = 0
    pllu.reset_lut_cycle()
tile.barrier.reset()

from pllu_compiler.core.l2_layout import L2Layout
l2 = L2Layout()
kv = l2.kv_cache_layout(
    num_kv_heads=meta["num_kv_heads"],
    head_dim=meta["head_dim"],
    max_seq_len=meta.get("kv_max_seq_len", meta["max_seq_len"]),
    num_layers=meta["num_layers"])
kv_base = l2.kv_cache_base + 0 * kv["layer_stride"]
_set_attention_layer_bases(tile, 0, kv_base)

# === 执行 pos=1 layer=0 ===
p0 = tile.pllus[0]
cycles = tile.run(max_cycles=1_000_000)
print(f"[diag] layer=0 完成: {cycles} cycles", flush=True)

# === 从 L1 两个半区读取 MAC #4 的数据 ===
head_dim = meta["head_dim"]  # 64
weight_addr_logical = 512 * 16  # 8192 = 0x2000
act_addr_logical = 0 * 16       # 0

print(f"\n[diag] === L1 双缓冲对比 ===")
print(f"active_buf = {p0.l1.active_buf}")

# 计算侧读取 (MAC 实际读到的)
w_compute = np.frombuffer(p0.l1.read_block(weight_addr_logical, head_dim * 2, is_dma=False), dtype=np.float16)
a_compute = np.frombuffer(p0.l1.read_block(act_addr_logical, head_dim * 2, is_dma=False), dtype=np.float16)

# DMA 侧读取 (DMA 实际写入的)
w_dma = np.frombuffer(p0.l1.read_block(weight_addr_logical, head_dim * 2, is_dma=True), dtype=np.float16)
a_dma = np.frombuffer(p0.l1.read_block(act_addr_logical, head_dim * 2, is_dma=True), dtype=np.float16)

print(f"\n  Weight (K) @ L1[{weight_addr_logical}]:")
print(f"    计算侧 (MAC 读): norm={np.linalg.norm(w_compute.astype(np.float32)):.6f}, first8={w_compute[:8].astype(np.float32).tolist()}")
print(f"    DMA 侧 (DMA 写): norm={np.linalg.norm(w_dma.astype(np.float32)):.6f}, first8={w_dma[:8].astype(np.float32).tolist()}")

print(f"\n  Activation (Q) @ L1[{act_addr_logical}]:")
print(f"    计算侧 (MAC 读): norm={np.linalg.norm(a_compute.astype(np.float32)):.6f}, first8={a_compute[:8].astype(np.float32).tolist()}")
print(f"    DMA 侧 (DMA 写): norm={np.linalg.norm(a_dma.astype(np.float32)):.6f}, first8={a_dma[:8].astype(np.float32).tolist()}")

# === 从 L2 KV cache 直接读取 K 数据验证 ===
from pllu_compiler.core.l1_layout import ParamTableLayout
import struct

param_table_addr = 0x7E00
param_bytes = p0.l1.read_block(param_table_addr, ParamTableLayout.TOTAL_SIZE)
kv_k_head_offset = struct.unpack_from("<H", param_bytes, ParamTableLayout.KV_K_HEAD_OFFSET)[0]
kv_write_size = struct.unpack_from("<H", param_bytes, ParamTableLayout.KV_WRITE_SIZE)[0]
print(f"\n  参数表: KV_K_HEAD_OFFSET={kv_k_head_offset} (×16B), KV_WRITE_SIZE={kv_write_size} (×16B)")
print(f"  KV base (PLLU[0]): {p0.dma.base_regs[1]} (hex: {hex(p0.dma.base_regs[1])})")

# 从 L2 直接读 K[0] 数据
l2_k0_addr = p0.dma.base_regs[1] + kv_k_head_offset * 16
k0_bytes = tile.l2.read_block(l2_k0_addr, head_dim * 2)
k0 = np.frombuffer(k0_bytes, dtype=np.float16).copy()

# K[1] (当前 token)
l2_k1_addr = l2_k0_addr + kv_write_size * 16
k1_bytes = tile.l2.read_block(l2_k1_addr, head_dim * 2)
k1 = np.frombuffer(k1_bytes, dtype=np.float16).copy()

print(f"\n  L2 KV cache K[0] @ {hex(l2_k0_addr)}:")
print(f"    norm={np.linalg.norm(k0.astype(np.float32)):.6f}, first8={k0[:8].astype(np.float32).tolist()}")
print(f"  L2 KV cache K[1] @ {hex(l2_k1_addr)}:")
print(f"    norm={np.linalg.norm(k1.astype(np.float32)):.6f}, first8={k1[:8].astype(np.float32).tolist()}")

# === 手动计算正确的 Q·K 点积 ===
# Q 应该是 DMA 侧加载的（InputLoadOp 结果）
# 但 Q 在 MAC 执行后已被覆盖，需要从 DMA 侧读取（可能还保留原始值）
q_from_dma = a_dma  # DMA 侧的 Q 数据

if np.linalg.norm(q_from_dma.astype(np.float32)) > 0.1:
    q = q_from_dma.astype(np.float32)
    score_k0 = float(np.dot(q, k0.astype(np.float32)))
    score_k1 = float(np.dot(q, k1.astype(np.float32)))
    print(f"\n  手动计算 Q·K^T (使用 DMA 侧 Q):")
    print(f"    Q·K[0] = {score_k0:.6f}")
    print(f"    Q·K[1] = {score_k1:.6f}")
    print(f"    Q norm = {np.linalg.norm(q):.6f}")
else:
    print(f"\n  [warn] DMA 侧 Q 数据 norm 太小，可能不是正确的 Q")

# 也试试计算侧的数据
q_compute = a_compute.astype(np.float32)
if np.linalg.norm(q_compute) > 0.1:
    score_compute_k0 = float(np.dot(q_compute, k0.astype(np.float32)))
    score_compute_k1 = float(np.dot(q_compute, k1.astype(np.float32)))
    print(f"\n  手动计算 Q·K^T (使用计算侧数据):")
    print(f"    data·K[0] = {score_compute_k0:.6f}")
    print(f"    data·K[1] = {score_compute_k1:.6f}")

# === 对比 DMA 侧 K 和 L2 K 是否一致 ===
print(f"\n  DMA 侧 K 数据 vs L2 K[0]:")
print(f"    DMA K norm = {np.linalg.norm(w_dma.astype(np.float32)):.6f}")
print(f"    L2 K[0] norm = {np.linalg.norm(k0.astype(np.float32)):.6f}")
if np.linalg.norm(w_dma.astype(np.float32)) > 0.01:
    match = np.allclose(w_dma[:head_dim].astype(np.float32), k0.astype(np.float32), atol=1e-3)
    print(f"    DMA K[:64] == L2 K[0]: {match}")
else:
    print(f"    DMA K 数据接近零，可能指向空区域")

print(f"\n[diag] 完成")
