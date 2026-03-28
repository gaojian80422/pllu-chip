#!/usr/bin/env python3
"""快速诊断 pos=2 卡死 — 只跑 layer 0 的前 5000 cycles，打印详细 PC trace"""
import sys, time
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import (
    load_pllu_program, setup_tile, prepare_pllu_l1,
    _set_attention_layer_bases, run_single_token,
)
from sim.isa import decode, Opcode, sign_extend_14

model_dir = Path("/tmp/qwen_compiled/")
if not (model_dir / "model.pllu").exists():
    print("请先运行: bash scripts/test_qwen_inference.sh (至少等编译完成)")
    sys.exit(1)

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

words = model["instructions"]

print("[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# 先跑 pos=0 和 pos=1
for pos in range(2):
    token_id = 108386 if pos == 0 else 3837
    embedding = model["embed"][token_id].astype(np.float16)
    print(f"[run] pos={pos}...", flush=True)
    t0 = time.time()
    hidden, cycles, elapsed = run_single_token(tile, model, embedding, pos)
    h = hidden.astype(np.float32)
    if model.get("final_norm") is not None:
        gamma = model["final_norm"].astype(np.float32)
        rms = np.sqrt(np.mean(h ** 2) + 1e-6)
        h = (h / rms) * gamma
    logits = h @ model["lm_head"].astype(np.float32).T
    next_token = int(np.argmax(logits))
    print(f"[run] pos={pos} done: {cycles} cycles, {time.time()-t0:.0f}s, next={next_token}", flush=True)

# pos=2: 设置状态但不跑 tile.run，改为手动 step
print("\n[diag] === pos=2 layer=0 精细诊断 ===", flush=True)
position = 2
embedding = model["embed"][3837].astype(np.float16)
prepare_pllu_l1(tile, model, embedding, position)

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

# 跟踪 PLLU[0] 的 PC 变化
p0 = tile.pllus[0]
last_pc = -1
pc_repeat_count = 0
MAX_CYCLES = 5000

print(f"[diag] PLLU[0] 初始寄存器:", flush=True)
for r in range(16):
    print(f"  R{r}={p0.sequencer.regs[r]}", end="", flush=True)
print(f"\n  SP={p0.sequencer.sp}", flush=True)

print(f"\n[diag] 执行 {MAX_CYCLES} cycles, 跟踪 PLLU[0] PC...", flush=True)
t0 = time.time()
for cyc in range(MAX_CYCLES):
    # 记录 PLLU[0] 当前 PC (执行前)
    cur_pc = p0.sequencer.pc
    cur_inst = decode(words[cur_pc]) if cur_pc < len(words) else None
    cur_stall = p0.sequencer.stalled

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

    # 检测 PC 停滞
    new_pc = p0.sequencer.pc
    if new_pc == last_pc:
        pc_repeat_count += 1
    else:
        if pc_repeat_count > 5:
            print(f"  cycle={cyc-pc_repeat_count}-{cyc-1}: PC={last_pc} 停留 {pc_repeat_count} cycles (stall)", flush=True)
        pc_repeat_count = 0
    last_pc = new_pc

    # 打印关键事件
    if cyc < 10 or (cyc < 200 and cyc % 20 == 0) or cyc % 500 == 0:
        op_name = cur_inst.opcode.name if cur_inst else "???"
        stall_str = f" STALL({p0.sequencer.stall_reason})" if p0.sequencer.stalled else ""
        print(f"  cycle={cyc}: PC={cur_pc} {op_name}{stall_str}", flush=True)

    if all_halted:
        print(f"\n[diag] 全部 HALT at cycle {cyc}! ({time.time()-t0:.1f}s)", flush=True)
        break

else:
    elapsed = time.time() - t0
    print(f"\n[diag] {MAX_CYCLES} cycles 未 HALT ({elapsed:.1f}s)", flush=True)
    print(f"[diag] PLLU[0]: PC={p0.sequencer.pc}, halted={p0.sequencer.halted}, "
          f"stall={p0.sequencer.stall_reason}", flush=True)

    # 打印所有未 HALT 的 PLLU 及其 PC
    not_halted = {}
    for i, pllu in enumerate(tile.pllus):
        if not pllu.sequencer.halted:
            pc = pllu.sequencer.pc
            not_halted.setdefault(pc, []).append(i)
    print(f"[diag] 未 HALT 的 PLLU (按 PC 分组):", flush=True)
    for pc, pllu_ids in sorted(not_halted.items()):
        inst = decode(words[pc]) if pc < len(words) else None
        op_name = inst.opcode.name if inst else "???"
        stall = tile.pllus[pllu_ids[0]].sequencer.stall_reason
        print(f"  PC={pc} ({op_name}) stall={stall}: PLLU {pllu_ids}", flush=True)

    # 打印 PLLU[0] 的关键寄存器
    print(f"\n[diag] PLLU[0] 寄存器:", flush=True)
    for r in range(16):
        print(f"  R{r}={p0.sequencer.regs[r]}", end="", flush=True)
    print(f"\n  SP={p0.sequencer.sp}", flush=True)
    print(f"  loop_stack={p0.sequencer._loop_stack}", flush=True)

    # 反汇编 PC 附近
    pc = p0.sequencer.pc
    print(f"\n[diag] PC={pc} 附近指令:", flush=True)
    for p in range(max(0, pc-5), min(len(words), pc+10)):
        inst = decode(words[p])
        mark = " <<<" if p == pc else ""
        fields = f"R{inst.dst}, R{inst.src1}, R{inst.src2}, imm={inst.imm}"
        if inst.opcode == Opcode.BRANCH_IF:
            fields += f" -> PC={p + sign_extend_14(inst.imm)}"
        print(f"    PC={p}: {inst.opcode.name:16s} {fields}{mark}", flush=True)
