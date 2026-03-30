#!/usr/bin/env python3
"""诊断 NaN 在推理中首次出现的位置"""
import sys, time
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import load_compiled_model, setup_tile, run_single_token

model_dir = Path("/tmp/qwen_compiled/")
model = load_compiled_model(model_dir)

print("[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# Monkey-patch: 必须 patch sim.pllu 模块级别的 vec_execute 引用
import sim.pllu as pllu_mod
from sim.vec import VecOp
_orig_vec_execute = pllu_mod.vec_execute
_nan_count = 0
_nan_limit = 5  # 只报告前 5 次

def _traced_vec_execute(op, a, b, lane_mask=0xFF, input_fp32=False, output_fp32=False):
    global _nan_count
    # 检查输入
    a_arr = np.asarray(a)
    b_arr = np.asarray(b)
    has_nan_input = np.any(np.isnan(a_arr)) or np.any(np.isnan(b_arr))
    has_inf_input = np.any(np.isinf(a_arr)) or np.any(np.isinf(b_arr))

    import warnings
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", RuntimeWarning)
        result = _orig_vec_execute(op, a, b, lane_mask=lane_mask,
                                   input_fp32=input_fp32, output_fp32=output_fp32)

    has_nan_output = np.any(np.isnan(result))
    has_inf_output = np.any(np.isinf(result))

    if _nan_count < _nan_limit and (has_nan_output or has_inf_output):
        _nan_count += 1
        op_name = VecOp(op).name if op in VecOp.__members__.values() else f"op{op}"
        new_nan = "NEW" if not (has_nan_input or has_inf_input) else "PROPAGATED"
        print(f"\n!!! [{_nan_count}] {new_nan} NaN/Inf in VEC {op_name} !!!")
        print(f"  input_fp32={input_fp32}, output_fp32={output_fp32}, mask={lane_mask:#04x}")
        print(f"  A: {a_arr}")
        print(f"  B: {b_arr}")
        print(f"  result: {result}")
        if new_nan == "NEW":
            import traceback
            traceback.print_stack(limit=15)

    return result

pllu_mod.vec_execute = _traced_vec_execute

# 同样 patch LUT lookup
from sim.lut import LutUnit
_orig_lookup = LutUnit.lookup
_lut_nan_count = 0

def _traced_lookup(self, inputs, output_fp32=False):
    global _lut_nan_count
    result = _orig_lookup(self, inputs, output_fp32=output_fp32)
    if _lut_nan_count < 3 and np.any(np.isnan(result)):
        _lut_nan_count += 1
        print(f"\n!!! LUT NaN [{_lut_nan_count}] !!!")
        print(f"  input: {inputs}")
        print(f"  range: [{self.range_min}, {self.range_max}]")
        print(f"  output: {result}")
        import traceback
        traceback.print_stack(limit=10)
    return result

LutUnit.lookup = _traced_lookup

# 只跑 pos=0
embedding = model["embed"][99830].astype(np.float16)  # "床"
print(f"\n[run] pos=0 token=99830 '床'...", flush=True)
t0 = time.time()
hidden, cycles, elapsed = run_single_token(tile, model, embedding, 0)

print(f"\n[result] pos=0: {cycles} cycles, {time.time()-t0:.0f}s", flush=True)

# 检查最终 hidden state
nan_count = np.sum(np.isnan(hidden))
inf_count = np.sum(np.isinf(hidden))
if nan_count > 0:
    print(f"!!! hidden state: {nan_count}/{len(hidden)} NaN !!!")
elif inf_count > 0:
    print(f"!!! hidden state: {inf_count}/{len(hidden)} Inf !!!")
else:
    print(f"hidden state OK: min={np.min(hidden):.4f}, max={np.max(hidden):.4f}")

# logits
h = hidden.astype(np.float32)
if model.get("final_norm") is not None:
    gamma = model["final_norm"].astype(np.float32)
    rms = np.sqrt(np.mean(h ** 2) + 1e-6)
    h = (h / rms) * gamma
logits = h @ model["lm_head"].astype(np.float32).T
next_token = int(np.argmax(logits))
print(f"pos=0 next_token={next_token} (CPU ref: 15946)")

top5_idx = np.argsort(logits)[-5:][::-1]
top5_vals = logits[top5_idx]
print(f"top5: {[(int(i), f'{v:.2f}') for i, v in zip(top5_idx, top5_vals)]}")

print(f"\nVEC NaN/Inf 事件总数: {_nan_count}")
print(f"LUT NaN 事件总数: {_lut_nan_count}")
