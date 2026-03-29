#!/usr/bin/env python3
"""dump pos=1 layer 0 的 Q*K^T scores 和 softmax 输出，验证 attention 正确性"""
import sys, time
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import (
    load_pllu_program, setup_tile, prepare_pllu_l1,
    _set_attention_layer_bases, run_single_token, load_compiled_model,
)
from sim.isa import decode, Opcode
from sim.reduce import ReduceOp

model_dir = Path("/tmp/qwen_compiled/")
model = load_compiled_model(model_dir)
meta = model["meta"]

print(f"[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# pos=0: 正常执行
embedding_0 = model["embed"][99830].astype(np.float16)  # "床"
print(f"\n[run] pos=0...", flush=True)
hidden_0, _, _ = run_single_token(tile, model, embedding_0, 0)
print(f"[run] pos=0 done", flush=True)

# pos=1: hook REDUCE 来捕获 Q*K^T scores
print(f"\n[diag] === pos=1 layer=0 Q*K^T score dump ===", flush=True)
embedding_1 = model["embed"][24562].astype(np.float16)  # "前"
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

# Hook PLLU[0] REDUCE 来捕获 Q*K^T scores
p0 = tile.pllus[0]
reduce_log = []
orig_reduce = p0._on_reduce_op

def hooked_reduce(dst_reg, src_addr, op, length, fp32_accum=False):
    pc = p0.sequencer.pc - 1
    result = orig_reduce(dst_reg, src_addr, op, length, fp32_accum=fp32_accum)
    if op == ReduceOp.SUM:
        reduce_log.append({
            'pc': pc,
            'dst': dst_reg,
            'src_addr': src_addr,
            'length': length,
            'fp32_accum': fp32_accum,
            'result': result,
        })
    return result

p0.sequencer.callbacks["reduce_op"] = lambda d, s, o, l, fp32_accum=False: hooked_reduce(d, s, o, l, fp32_accum)

# 执行 layer 0
cycles = tile.run(max_cycles=1_000_000)
print(f"[diag] layer=0 完成: {cycles} cycles", flush=True)

# 输出 reduce log (Q*K^T scores)
print(f"\n[diag] REDUCE SUM 调用 ({len(reduce_log)} 次):", flush=True)
for i, entry in enumerate(reduce_log):
    r = entry['result']
    val = r[0] if isinstance(r, tuple) else r
    print(f"  [{i}] PC={entry['pc']} dst=R{entry['dst']} src={entry['src_addr']} "
          f"len={entry['length']} fp32={entry['fp32_accum']} → {float(val):.6f}", flush=True)

# 从 L1 读取 softmax 后的 attention scores
scores_raw = np.frombuffer(p0.l1.read_block(0, 16), dtype=np.float16)
print(f"\n[diag] L1[0] (softmax 后的 scores): {scores_raw.astype(np.float32).tolist()}", flush=True)

# 也读取 KV cache 的 K 和 Q 数据来手动验证
import struct
param_bytes = p0.l1.read_block(0x7E00, 256)
kv_k_offset = struct.unpack_from("<H", param_bytes, 0xC4)[0]
kv_write_size = struct.unpack_from("<H", param_bytes, 0xC8)[0]

l2_k0_addr = p0.dma.base_regs[1] + kv_k_offset * 16
k0 = np.frombuffer(tile.l2.read_block(l2_k0_addr, meta["head_dim"]*2), dtype=np.float16).copy()
k1 = np.frombuffer(tile.l2.read_block(l2_k0_addr + kv_write_size*16, meta["head_dim"]*2), dtype=np.float16).copy()

# Q 在 DMA 半区 L1[0]
from pllu_compiler.core.l1_layout import L1Layout
_lay = L1Layout()
q_dma = np.frombuffer(p0.l1.read_block(0, meta["head_dim"]*2, is_dma=True), dtype=np.float16).copy()

print(f"\n[diag] L2 K[0] norm={np.linalg.norm(k0.astype(np.float32)):.4f}", flush=True)
print(f"[diag] L2 K[1] norm={np.linalg.norm(k1.astype(np.float32)):.4f}", flush=True)
print(f"[diag] DMA Q norm={np.linalg.norm(q_dma.astype(np.float32)):.4f}", flush=True)

if np.linalg.norm(q_dma.astype(np.float32)) > 0.1:
    s0 = float(np.dot(q_dma.astype(np.float32), k0.astype(np.float32)))
    s1 = float(np.dot(q_dma.astype(np.float32), k1.astype(np.float32)))
    print(f"[diag] 手动 Q·K[0] = {s0:.4f}", flush=True)
    print(f"[diag] 手动 Q·K[1] = {s1:.4f}", flush=True)
    # softmax
    m = max(s0, s1)
    e0, e1 = np.exp(s0-m), np.exp(s1-m)
    sm = e0 + e1
    print(f"[diag] softmax: [{e0/sm:.4f}, {e1/sm:.4f}]", flush=True)

print(f"\n[done]", flush=True)
