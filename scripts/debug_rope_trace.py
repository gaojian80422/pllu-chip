#!/usr/bin/env python3
"""追踪 RoPE L2_LOAD_V: 到底加载了什么 cos/sin 值"""
import sys, time, warnings
import numpy as np
from pathlib import Path

warnings.filterwarnings("ignore", category=RuntimeWarning)
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import (
    load_compiled_model, setup_tile, prepare_pllu_l1,
    _set_attention_layer_bases,
)
from pllu_compiler.core.l2_layout import L2Layout

model_dir = Path("/tmp/qwen_compiled/")
model = load_compiled_model(model_dir)
meta = model["meta"]

print("[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# Hook L2_LOAD_V on PLLU[0]
p0 = tile.pllus[0]
_orig_l2_load = p0._on_l2_load_v
_l2_load_log = []

def _traced_l2_load(l1_addr, l2_addr):
    _orig_l2_load(l1_addr, l2_addr)
    if len(_l2_load_log) < 30:
        data = np.frombuffer(p0.l1.read_block(l1_addr, 16), dtype=np.float16)
        _l2_load_log.append({
            'l1': l1_addr, 'l2': l2_addr,
            'pc': p0.sequencer.pc,
            'data': data.copy(),
        })

p0.sequencer.callbacks["l2_load_v"] = _traced_l2_load

# 也读取 L2 RoPE 表的前几个位置
print("\n[L2 RoPE 表前 4 个位置的 cos 值:]", flush=True)
rope_base = 0x700000
rope_dim = meta.get("rope_dim", meta["head_dim"] // 2)  # 32
for pos in range(4):
    cos_data = np.frombuffer(tile.l2.read_block(rope_base + pos * rope_dim * 2, 16), dtype=np.float16)
    print(f"  pos={pos} cos[0:8]: {cos_data}")

print("\n[L2 RoPE 表前 4 个位置的 sin 值:]", flush=True)
sin_base = rope_base + meta.get("kv_max_seq_len", 2048) * rope_dim * 2
# 如果是 max_seq_len=2048, rope_dim=32, cos_table size = 2048*32*2 = 131072
cos_table_size = meta.get("kv_max_seq_len", 2048) * rope_dim * 2
sin_base_calc = rope_base + cos_table_size
print(f"  cos_table_size={cos_table_size}, sin_base=0x{sin_base_calc:06X}")
for pos in range(4):
    sin_data = np.frombuffer(tile.l2.read_block(sin_base_calc + pos * rope_dim * 2, 16), dtype=np.float16)
    print(f"  pos={pos} sin[0:8]: {sin_data}")

# 检查 L2[0] 有什么
print("\n[L2 input area (L2[0x000000]):]")
input_data = np.frombuffer(tile.l2.read_block(0, 16), dtype=np.float16)
print(f"  L2[0:16]: {input_data}")

# 跑 pos=0 layer 0 only
embedding = model["embed"][99830].astype(np.float16)
prepare_pllu_l1(tile, model, embedding, 0)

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
kv_base = l2.kv_cache_base + 0 * kv["layer_stride"]
_set_attention_layer_bases(tile, 0, kv_base)

print(f"\n[run] pos=0 layer 0...", flush=True)
t0 = time.time()
cycles = tile.run(max_cycles=100_000)
print(f"  {cycles} cycles, {time.time()-t0:.0f}s", flush=True)

print(f"\nL2_LOAD_V 记录 ({len(_l2_load_log)} 次):")
for i, entry in enumerate(_l2_load_log):
    print(f"  [{i}] PC={entry['pc']} L1[0x{entry['l1']:04X}] ← L2[0x{entry['l2']:06X}] "
          f"data={entry['data']}")

# 对比: 加载的值是否等于 RoPE 表中 pos=0 的值?
if _l2_load_log:
    first_load_data = _l2_load_log[0]['data']
    cos0 = np.frombuffer(tile.l2.read_block(rope_base, 16), dtype=np.float16)
    print(f"\n第一次 L2_LOAD_V 数据 vs cos[pos=0]:")
    print(f"  loaded: {first_load_data}")
    print(f"  cos[0]: {cos0}")
    print(f"  match: {np.allclose(first_load_data, cos0)}")
