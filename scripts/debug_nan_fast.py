#!/usr/bin/env python3
"""快速定位 NaN: 只跑 3 层, 每层后检查 hidden state"""
import sys, time
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import (
    load_compiled_model, setup_tile, prepare_pllu_l1,
    _set_attention_layer_bases, _read_hidden_state,
)
from pllu_compiler.core.l2_layout import L2Layout

model_dir = Path("/tmp/qwen_compiled/")
model = load_compiled_model(model_dir)
meta = model["meta"]

print("[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# Monkey-patch VEC execute 以检测 NaN
import sim.pllu as pllu_mod
from sim.vec import VecOp
_orig_vec = pllu_mod.vec_execute
_nan_events = []

def _traced_vec(op, a, b, lane_mask=0xFF, input_fp32=False, output_fp32=False):
    import warnings
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", RuntimeWarning)
        result = _orig_vec(op, a, b, lane_mask=lane_mask,
                           input_fp32=input_fp32, output_fp32=output_fp32)
    a_arr = np.asarray(a)
    b_arr = np.asarray(b)
    if np.any(np.isnan(result)) or np.any(np.isinf(result)):
        is_new = not (np.any(np.isnan(a_arr)) or np.any(np.isnan(b_arr))
                      or np.any(np.isinf(a_arr)) or np.any(np.isinf(b_arr)))
        if len(_nan_events) < 20:
            op_name = VecOp(op).name if op in VecOp.__members__.values() else f"op{op}"
            _nan_events.append({
                'op': op_name, 'new': is_new,
                'a': a_arr.copy(), 'b': b_arr.copy(), 'result': result.copy(),
                'fp32_in': input_fp32, 'fp32_out': output_fp32,
            })
    return result

pllu_mod.vec_execute = _traced_vec

# 也 patch MAC compute 以检测 Inf
from sim.mac import MacArray
_orig_mac_compute = MacArray.compute

def _traced_mac_compute(self, weights, activations, k_count):
    import warnings
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", RuntimeWarning)
        result = _orig_mac_compute(self, weights, activations, k_count)
    if np.any(np.isinf(result)):
        print(f"  !!! MAC 输出 Inf: max_abs={np.max(np.abs(result[np.isfinite(result)])):.2f}, "
              f"inf_count={np.sum(np.isinf(result))}/{len(result)}")
    if np.any(np.isnan(result)):
        print(f"  !!! MAC 输出 NaN")
    return result

MacArray.compute = _traced_mac_compute

# pos=0, 只跑前 3 层
embedding = model["embed"][99830].astype(np.float16)
position = 0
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

l2 = L2Layout()
kv = l2.kv_cache_layout(
    num_kv_heads=meta["num_kv_heads"],
    head_dim=meta["head_dim"],
    max_seq_len=meta.get("kv_max_seq_len", meta["max_seq_len"]),
    num_layers=meta["num_layers"])

MAX_LAYERS = 3
for layer in range(MAX_LAYERS):
    _nan_events.clear()
    kv_base = l2.kv_cache_base + layer * kv["layer_stride"]
    _set_attention_layer_bases(tile, layer, kv_base)

    t0 = time.time()
    cycles = tile.run(max_cycles=100_000)
    elapsed = time.time() - t0
    print(f"\n=== Layer {layer}: {cycles} cycles, {elapsed:.1f}s ===", flush=True)

    # 检查每个 PLLU 的 L1[0x0000] (hidden state output)
    for i, pllu in enumerate(tile.pllus):
        data = np.frombuffer(pllu.l1.read_block(0x0000, 128), dtype=np.float16)
        nan_count = np.sum(np.isnan(data))
        inf_count = np.sum(np.isinf(data))
        if nan_count > 0 or inf_count > 0:
            print(f"  PLLU[{i}] L1[0x0]: {nan_count} NaN, {inf_count} Inf, "
                  f"data[:8]={data[:8]}")
        elif layer < 2 or i < 2:
            print(f"  PLLU[{i}] L1[0x0]: OK, range=[{np.min(data):.3f}, {np.max(data):.3f}]")

    # 报告 VEC NaN 事件
    if _nan_events:
        new_events = [e for e in _nan_events if e['new']]
        prop_events = [e for e in _nan_events if not e['new']]
        print(f"  VEC NaN/Inf: {len(new_events)} NEW + {len(prop_events)} propagated")
        for e in new_events[:3]:
            print(f"    NEW {e['op']}: A={e['a']}, B={e['b']} → {e['result']}")
    else:
        print(f"  VEC NaN/Inf: 0 events")

    # 重置为下一层
    if layer < MAX_LAYERS - 1:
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

print(f"\n[done]", flush=True)
