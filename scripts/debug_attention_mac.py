#!/usr/bin/env python3
"""诊断 attention Q*K^T MAC 输入数据

Hook PLLU[0] 的 MAC_START 回调，dump pos=1 layer 0 中每次 MAC 调用的
L1 输入数据（weight 和 activation 前几个值），定位 Q*K^T score ≈ 0 的根因。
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
from sim.mac import MacMode

model_dir = Path("/tmp/qwen_compiled/")
if not (model_dir / "model.pllu").exists():
    print("请先运行: bash scripts/test_qwen_inference.sh (至少等编译完成)")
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

words = model["instructions"]

print(f"[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# === pos=0: 正常执行（写 KV cache）===
print(f"\n[run] pos=0...", flush=True)
token_id_0 = 108386  # "你"
embedding_0 = model["embed"][token_id_0].astype(np.float16)
hidden_0, cycles_0, elapsed_0 = run_single_token(tile, model, embedding_0, 0)
print(f"[run] pos=0 done: {cycles_0} cycles, {elapsed_0:.0f}s", flush=True)

# === pos=1: 用 MAC hook 诊断 ===
print(f"\n[diag] === pos=1 layer=0 MAC 诊断 ===", flush=True)
position = 1
token_id_1 = 3837  # "好"
embedding_1 = model["embed"][token_id_1].astype(np.float16)

# 准备 L1
prepare_pllu_l1(tile, model, embedding_1, position)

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

# 设置 layer 0 的 KV base
from pllu_compiler.core.l2_layout import L2Layout
l2 = L2Layout()
kv = l2.kv_cache_layout(
    num_kv_heads=meta["num_kv_heads"],
    head_dim=meta["head_dim"],
    max_seq_len=meta.get("kv_max_seq_len", meta["max_seq_len"]),
    num_layers=meta["num_layers"])
kv_base = l2.kv_cache_base + 0 * kv["layer_stride"]
_set_attention_layer_bases(tile, 0, kv_base)

# === Hook PLLU[0] MAC_START ===
p0 = tile.pllus[0]
mac_log = []
original_mac_start = p0._on_mac_start

def hooked_mac_start(weight_addr, input_addr, k_count):
    """记录 MAC_START 调用的 L1 输入数据"""
    pc = p0.sequencer.pc - 1  # pc 已经 +1 了
    mode = p0.mac.mode
    accum = p0.mac.accum_mode
    dequant = p0.mac.output_dequant

    # 读取 L1 数据
    if mode == MacMode.FP16:
        w_size = k_count * 128
        a_size = k_count * 16
        w_bytes = p0.l1.read_block(weight_addr, w_size)
        a_bytes = p0.l1.read_block(input_addr, a_size)
        w_vals = np.frombuffer(w_bytes, dtype=np.float16)
        a_vals = np.frombuffer(a_bytes, dtype=np.float16)
    else:
        w_vals = np.array([])
        a_vals = np.array([])

    entry = {
        "pc": pc,
        "weight_addr": weight_addr,
        "input_addr": input_addr,
        "k_count": k_count,
        "mode": mode,
        "accum": accum,
        "dequant": dequant,
        "w_first8": w_vals[:8].astype(np.float32).tolist() if len(w_vals) > 0 else [],
        "a_first8": a_vals[:8].astype(np.float32).tolist() if len(a_vals) > 0 else [],
        "w_norm": float(np.linalg.norm(w_vals.astype(np.float32))) if len(w_vals) > 0 else 0,
        "a_norm": float(np.linalg.norm(a_vals.astype(np.float32))) if len(a_vals) > 0 else 0,
        "w_all": w_vals.copy() if len(w_vals) > 0 else np.array([]),
        "a_all": a_vals.copy() if len(a_vals) > 0 else np.array([]),
        "regs": [p0.sequencer.regs[r] for r in range(16)],
    }
    mac_log.append(entry)

    # 调用原始实现
    original_mac_start(weight_addr, input_addr, k_count)

    # 记录输出
    if mode == MacMode.FP16:
        out_bytes = p0.l1.read_block(input_addr, 16)
        out_vals = np.frombuffer(out_bytes, dtype=np.float16)
        entry["output"] = out_vals.astype(np.float32).tolist()
    else:
        out_bytes = p0.l1.read_block(input_addr, 16)
        entry["output"] = np.frombuffer(out_bytes, dtype=np.float16).astype(np.float32).tolist()

# 替换回调
p0.sequencer.callbacks["mac_start"] = lambda w, i, k: hooked_mac_start(w, i, k)

# === 执行 layer 0 ===
print(f"[diag] 执行 pos=1 layer=0...", flush=True)
t0 = time.time()
cycles = tile.run(max_cycles=1_000_000)
elapsed = time.time() - t0
print(f"[diag] layer=0 完成: {cycles} cycles, {elapsed:.1f}s", flush=True)

# === 分析 MAC 日志 ===
print(f"\n[diag] MAC_START 调用总数: {len(mac_log)}", flush=True)
print(f"{'#':>3}  {'PC':>4}  {'waddr':>6}  {'iaddr':>6}  {'k':>3}  {'mode':>4}  {'acc':>3}  {'deq':>3}  {'w_norm':>10}  {'a_norm':>10}  {'out[0:4]'}", flush=True)
print("-" * 120, flush=True)

for idx, e in enumerate(mac_log):
    mode_str = {0: "W4A4", 1: "W4A8", 2: "FP16"}.get(e["mode"], "???")
    out_str = ", ".join(f"{v:.4f}" for v in e["output"][:4]) if "output" in e else "N/A"
    print(f"{idx:3d}  {e['pc']:4d}  {e['weight_addr']:6d}  {e['input_addr']:6d}  "
          f"{e['k_count']:3d}  {mode_str:>4}  {e['accum']:3d}  {e['dequant']:3d}  "
          f"{e['w_norm']:10.4f}  {e['a_norm']:10.4f}  [{out_str}]", flush=True)

# === 找到可疑的 Q*K^T MAC 调用 ===
print(f"\n[diag] === 可疑 MAC 调用（输出接近零但 norm 不为零）===", flush=True)
for idx, e in enumerate(mac_log):
    if "output" in e:
        out_arr = np.array(e["output"])
        out_norm = np.linalg.norm(out_arr)
        if out_norm < 1.0 and e["a_norm"] > 1.0 and e["w_norm"] > 1.0:
            print(f"\n  MAC #{idx} @ PC={e['pc']}:", flush=True)
            print(f"    weight_addr={e['weight_addr']}, input_addr={e['input_addr']}, k={e['k_count']}", flush=True)
            print(f"    mode={e['mode']}, accum={e['accum']}, dequant={e['dequant']}", flush=True)
            print(f"    w_norm={e['w_norm']:.6f}, a_norm={e['a_norm']:.6f}", flush=True)
            print(f"    weight[0:16] = {e['w_first8']}", flush=True)
            print(f"    activ[0:16]  = {e['a_first8']}", flush=True)
            print(f"    output       = {e['output']}", flush=True)
            print(f"    regs = {e['regs']}", flush=True)

            # 手动计算验证
            w = e["w_all"].astype(np.float32)
            a = e["a_all"].astype(np.float32)
            if len(w) > 0 and len(a) > 0:
                k = e["k_count"]
                try:
                    w_mat = w.reshape(k, 8, 8)
                    a_vec = a.reshape(k, 8)
                    manual_result = np.zeros(8, dtype=np.float32)
                    for ki in range(k):
                        manual_result += w_mat[ki] @ a_vec[ki]
                    print(f"    手动计算结果  = {manual_result.tolist()}", flush=True)
                    print(f"    手动结果 norm = {np.linalg.norm(manual_result):.6f}", flush=True)
                except Exception as ex:
                    print(f"    手动计算失败: {ex}", flush=True)

# === 额外: dump Q*K^T 相关的 K 迭代循环附近的 MAC ===
# K 迭代循环在 PC 110-120 附近
print(f"\n[diag] === PC 100-130 范围的 MAC 调用详情 ===", flush=True)
for idx, e in enumerate(mac_log):
    if 100 <= e['pc'] <= 130:
        print(f"\n  MAC #{idx} @ PC={e['pc']}:", flush=True)
        print(f"    weight_addr={e['weight_addr']}, input_addr={e['input_addr']}, k={e['k_count']}", flush=True)
        print(f"    mode={e['mode']}, accum={e['accum']}, dequant={e['dequant']}", flush=True)
        w = e["w_all"].astype(np.float32)
        a = e["a_all"].astype(np.float32)
        print(f"    weight 全量 (前32值): {w[:32].tolist()}", flush=True)
        print(f"    activ 全量 (前32值):  {a[:32].tolist()}", flush=True)
        print(f"    weight norm={e['w_norm']:.6f}, activ norm={e['a_norm']:.6f}", flush=True)
        print(f"    output = {e['output']}", flush=True)
        print(f"    regs: R2={e['regs'][2]}, R5={e['regs'][5]}, R7={e['regs'][7]}, "
              f"R8={e['regs'][8]}, R9={e['regs'][9]}, R15={e['regs'][15]}", flush=True)

print(f"\n[diag] 完成", flush=True)
