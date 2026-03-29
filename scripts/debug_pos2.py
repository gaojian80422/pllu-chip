#!/usr/bin/env python3
"""诊断 pos=2 卡死问题 — 跳过 pos=0/1 的实际推理，直接重放状态"""
import sys, time, struct
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import (
    load_pllu_program, setup_tile, prepare_pllu_l1,
    _set_attention_layer_bases, _check_halt_status, _is_new_lowering,
    run_single_token,
)
from sim.isa import decode, Opcode, sign_extend_14

model_dir = Path("/tmp/qwen_fixed/")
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

print("[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# 跑 pos=0 和 pos=1
for pos in range(2):
    token_id = 108386 if pos == 0 else 3837
    embedding = model["embed"][token_id].astype(np.float16)
    print(f"[run] pos={pos} token={token_id}...", flush=True)
    hidden, cycles, elapsed = run_single_token(tile, model, embedding, pos)
    h = hidden.astype(np.float32)
    if model.get("final_norm") is not None:
        gamma = model["final_norm"].astype(np.float32)
        rms = np.sqrt(np.mean(h ** 2) + 1e-6)
        h = (h / rms) * gamma
    logits = h @ model["lm_head"].astype(np.float32).T
    next_token = int(np.argmax(logits))
    print(f"[run] pos={pos} done: {cycles} cycles, {elapsed:.1f}s, next={next_token}", flush=True)

# 现在 pos=2: 详细诊断
print("\n[diag] === pos=2 诊断 ===", flush=True)
position = 2
token_id = 3837
embedding = model["embed"][token_id].astype(np.float16)

prepare_pllu_l1(tile, model, embedding, position)

# 重置 sequencer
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

# 设置 layer 0 的 attention 基地址
from pllu_compiler.core.l2_layout import L2Layout
l2 = L2Layout()
kv = l2.kv_cache_layout(
    num_kv_heads=meta["num_kv_heads"],
    head_dim=meta["head_dim"],
    max_seq_len=meta.get("kv_max_seq_len", meta["max_seq_len"]),
    num_layers=meta["num_layers"])
kv_base = l2.kv_cache_base + 0 * kv["layer_stride"]
_set_attention_layer_bases(tile, 0, kv_base)

print(f"[diag] R2={tile.pllus[0].sequencer.regs[2]} (position)", flush=True)
print(f"[diag] R1={tile.pllus[0].sequencer.regs[1]} (pllu_id)", flush=True)
print(f"[diag] R3={tile.pllus[0].sequencer.regs[3]} (param_base)", flush=True)

# 手动逐步执行 100 cycle，每 cycle 检查状态
print(f"\n[diag] 逐步执行 200 cycles...", flush=True)
for cyc in range(200):
    all_halted = True
    for pllu in tile.pllus:
        if pllu.sequencer.step():
            all_halted = False
        pllu.step_debug()
    tile.mesh.tick()
    tile.barrier.tick()
    for pllu in tile.pllus:
        pllu.check_wakeup()
    for pllu in tile.pllus:
        pllu.sync_error_status()
    if tile.barrier.is_released():
        tile.barrier.reset()

    # 每 50 cycle 打印 PLLU[0] 状态
    if cyc % 50 == 0 or cyc < 5:
        p0 = tile.pllus[0]
        pc = p0.sequencer.pc
        inst = decode(model["instructions"][pc]) if pc < len(model["instructions"]) else None
        op_name = inst.opcode.name if inst else "???"
        stall = p0.sequencer.stall_reason
        halted = p0.sequencer.halted
        print(f"  cycle={cyc}: PC={pc} op={op_name} stall={stall} halted={halted}",
              flush=True)

    if all_halted:
        print(f"[diag] 全部 HALT at cycle {cyc}", flush=True)
        break
else:
    # 200 cycle 后未 HALT
    print(f"\n[diag] 200 cycles 后未 HALT. PLLU 状态:", flush=True)
    for i in range(64):
        p = tile.pllus[i]
        pc = p.sequencer.pc
        stall = p.sequencer.stall_reason
        halted = p.sequencer.halted
        if not halted:
            inst = decode(model["instructions"][pc]) if pc < len(model["instructions"]) else None
            op_name = inst.opcode.name if inst else "???"
            print(f"  PLLU[{i}]: PC={pc} op={op_name} stall={stall} halted={halted}",
                  flush=True)
