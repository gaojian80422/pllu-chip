#!/usr/bin/env python3
"""SmolLM2 Layer 0 逐 barrier 精度诊断

在仿真器执行 Layer 0 时，每个 barrier 释放时捕获中间向量，
与 CPU FP32/FP16 参考值逐步对比，定位误差起源。

用法: python scripts/debug_smollm2_barriers.py
"""
import sys
import time
import numpy as np
import torch
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import warnings
warnings.filterwarnings("ignore", category=RuntimeWarning)

from pllu_compiler.core.attention_layout import (
    ATTN_Q_HEAD_REMAP_MARKER,
    ATTN_K_HEAD_REMAP_MARKER,
    ATTN_V_HEAD_REMAP_MARKER,
    ATTN_OUTPUT_CONCAT_MARKER,
)


def cosine_sim(a, b):
    a = np.asarray(a, dtype=np.float64).ravel()
    b = np.asarray(b, dtype=np.float64).ravel()
    dot = np.dot(a, b)
    norm = np.linalg.norm(a) * np.linalg.norm(b)
    return dot / (norm + 1e-30)


def compare_vectors(name, pllu_vec, cpu_vec):
    """对比两个向量并打印详细统计"""
    pllu_f = np.asarray(pllu_vec, dtype=np.float64).ravel()
    cpu_f = np.asarray(cpu_vec, dtype=np.float64).ravel()

    if len(pllu_f) != len(cpu_f):
        print(f"  [{name}] 维度不匹配! PLLU={len(pllu_f)} vs CPU={len(cpu_f)}")
        return

    cos = cosine_sim(pllu_f, cpu_f)
    abs_err = np.abs(pllu_f - cpu_f)
    max_abs = abs_err.max()
    mean_abs = abs_err.mean()
    worst = np.argmax(abs_err)

    print(f"  [{name}] cos={cos:.6f}  max_abs={max_abs:.6f}  mean_abs={mean_abs:.6f}  "
          f"dim={len(pllu_f)}  worst_idx={worst} "
          f"(PLLU={pllu_f[worst]:.6f} CPU={cpu_f[worst]:.6f})")


# ============================================================
# 1. CPU 参考: 逐子步骤执行 Layer 0
# ============================================================

MODEL_NAME = "HuggingFaceTB/SmolLM2-135M-Instruct"
MODEL_DIR = Path("/tmp/smollm2_compiled_fix/")

print(f"[CPU] 加载 {MODEL_NAME}...", flush=True)
from transformers import AutoModelForCausalLM, AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME, trust_remote_code=True)
cpu_model = AutoModelForCausalLM.from_pretrained(
    MODEL_NAME, torch_dtype=torch.float32, trust_remote_code=True)
cpu_model.eval()

# 使用简单 token
token_ids = tokenizer.encode("Hello", add_special_tokens=True)
token_id = token_ids[0]
print(f"[CPU] token_id={token_id} ('{tokenizer.decode([token_id])}')", flush=True)

with torch.no_grad():
    embed_weight = cpu_model.model.embed_tokens.weight
    cpu_embedding = embed_weight[token_id].numpy().copy()  # FP32

layer0 = cpu_model.model.layers[0]

# 逐子步骤手动执行 Layer 0 (FP32 精度)
print("[CPU] 手动执行 Layer 0 各子步骤...", flush=True)
with torch.no_grad():
    input_tensor = torch.from_numpy(cpu_embedding).unsqueeze(0).unsqueeze(0)  # (1,1,576)

    # Step 1: RMSNorm1
    normed1 = layer0.input_layernorm(input_tensor)

    # Step 2: Q/K/V projections
    cpu_Q = (normed1 @ layer0.self_attn.q_proj.weight.T)  # (1,1,576)
    cpu_K = (normed1 @ layer0.self_attn.k_proj.weight.T)  # (1,1,192)
    cpu_V = (normed1 @ layer0.self_attn.v_proj.weight.T)  # (1,1,192)

    # Step 3: Full attention (使用 HuggingFace 的实现)
    position_ids = torch.tensor([[0]])
    cos_sin = cpu_model.model.rotary_emb(input_tensor, position_ids)
    attn_result = layer0.self_attn(
        normed1,
        position_embeddings=cos_sin,
        attention_mask=None,
    )
    attn_output = attn_result[0]  # (1,1,576)

    # Step 4: O projection (已含在 attn_output 中)
    # HuggingFace 的 self_attn 已经包含了 O projection
    # 所以 attn_output 是 O projection 后的结果

    # Step 5: Residual add
    hidden_after_attn = input_tensor + attn_output  # (1,1,576)

    # Step 6: RMSNorm2
    normed2 = layer0.post_attention_layernorm(hidden_after_attn)

    # Step 7: FFN gate/up projections
    cpu_gate = (normed2 @ layer0.mlp.gate_proj.weight.T)  # (1,1,1536)
    cpu_up = (normed2 @ layer0.mlp.up_proj.weight.T)      # (1,1,1536)

    # Step 8: SiLU(gate) * up
    cpu_ffn_mid = torch.nn.functional.silu(cpu_gate) * cpu_up  # (1,1,1536)

    # Step 9: Down projection
    cpu_down = (cpu_ffn_mid @ layer0.mlp.down_proj.weight.T)  # (1,1,576)

    # Step 10: Final residual
    cpu_output = hidden_after_attn + cpu_down  # (1,1,576)

    # 也用 HuggingFace 的完整 MLP 验证
    ffn_output = layer0.mlp(normed2)
    cpu_output_hf = hidden_after_attn + ffn_output

# 转为 numpy 用于对比
cpu_refs = {
    "Q_proj": cpu_Q[0, 0].numpy(),           # (576,)
    "K_proj": cpu_K[0, 0].numpy(),           # (192,)
    "V_proj": cpu_V[0, 0].numpy(),           # (192,)
    "attn_output": attn_output[0, 0].numpy(), # (576,) — O proj 后
    "hidden_after_attn": hidden_after_attn[0, 0].numpy(),  # (576,)
    "normed2": normed2[0, 0].numpy(),         # (576,)
    "gate_proj": cpu_gate[0, 0].numpy(),      # (1536,)
    "up_proj": cpu_up[0, 0].numpy(),          # (1536,)
    "ffn_mid": cpu_ffn_mid[0, 0].numpy(),     # (1536,)
    "down_proj": cpu_down[0, 0].numpy(),      # (576,)
    "layer_output": cpu_output[0, 0].numpy(), # (576,)
    "layer_output_hf": cpu_output_hf[0, 0].numpy(),
}

print(f"[CPU] Layer 0 output norm={np.linalg.norm(cpu_refs['layer_output']):.4f}", flush=True)

# ============================================================
# 2. PLLU 仿真: 带 barrier 捕获的 Layer 0
# ============================================================

print("\n[PLLU] 加载编译模型...", flush=True)
from scripts.run_inference import (
    load_compiled_model, setup_tile, prepare_pllu_l1,
    _set_attention_layer_bases,
)
from pllu_compiler.core.l2_layout import L2Layout

pllu_model = load_compiled_model(MODEL_DIR)
meta = pllu_model["meta"]
print(f"[PLLU] model: hidden={meta['hidden_dim']}, heads={meta['num_heads']}, "
      f"kv_heads={meta['num_kv_heads']}, head_dim={meta['head_dim']}, "
      f"ffn_dim={meta['ffn_dim']}", flush=True)

tile = setup_tile(pllu_model)

# 准备 embedding
embedding = pllu_model["embed"][token_id].astype(np.float16)
position = 0
prepare_pllu_l1(tile, pllu_model, embedding, position)

# 重置状态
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

# ============================================================
# 3. 注入 barrier 捕获钩子
# ============================================================

barrier_captures = []  # [(label, imm, vector)]
barrier_counter = {576: 0, 1536: 0}

# 保存原始方法
_orig_remap = tile._remap_attention_projection
_orig_concat = tile._concat_attention_outputs
_orig_refresh = tile._refresh_input_broadcast


def _capturing_remap(kind):
    """捕获 Q/K/V remap 前的聚合向量"""
    cfg = tile._attention_phase_cfg
    hd = cfg["head_dim"]
    if kind == "q":
        full_dim = cfg["num_heads"] * hd
    else:
        full_dim = cfg["num_kv_heads"] * hd
    vec = tile._gather_l1_vector(full_dim, cfg["src_addr"])
    if vec is not None:
        marker = {"q": ATTN_Q_HEAD_REMAP_MARKER,
                  "k": ATTN_K_HEAD_REMAP_MARKER,
                  "v": ATTN_V_HEAD_REMAP_MARKER}[kind]
        barrier_captures.append((f"attn_{kind}_proj", marker, vec.copy()))
    _orig_remap(kind)


def _capturing_concat():
    """捕获 attention output concat 后的向量"""
    _orig_concat()
    cfg = tile._attention_phase_cfg
    full_dim = cfg["num_heads"] * cfg["head_dim"]
    data = tile.l2.read_block(cfg["input_l2_base"], full_dim * 2)
    vec = np.frombuffer(data, dtype=np.float16).copy()
    barrier_captures.append(("attn_output_concat", ATTN_OUTPUT_CONCAT_MARKER, vec))


def _capturing_refresh(full_dim):
    """捕获 input refresh 前的聚合向量"""
    # 在 refresh 前捕获各 PLLU L1[0x0000] 的 shard
    vec = tile._gather_l1_vector(full_dim, tile._input_refresh_src_addr)
    if vec is not None:
        cnt = barrier_counter.get(full_dim, 0)
        barrier_counter[full_dim] = cnt + 1
        barrier_captures.append((f"refresh_dim{full_dim}_#{cnt}", full_dim, vec.copy()))
    _orig_refresh(full_dim)


tile._remap_attention_projection = _capturing_remap
tile._concat_attention_outputs = _capturing_concat
tile._refresh_input_broadcast = _capturing_refresh

# ============================================================
# 4. 执行 Layer 0
# ============================================================

l2 = L2Layout()
kv = l2.kv_cache_layout(
    num_kv_heads=meta["num_kv_heads"],
    head_dim=meta["head_dim"],
    max_seq_len=meta.get("kv_max_seq_len", meta["max_seq_len"]),
    num_layers=meta["num_layers"])

kv_base = l2.kv_cache_base
_set_attention_layer_bases(tile, 0, kv_base)

print(f"\n[PLLU] 执行 Layer 0...", flush=True)
t0 = time.time()
cycles = tile.run(max_cycles=500_000)
elapsed = time.time() - t0
print(f"[PLLU] Layer 0 完成: {cycles} cycles, {elapsed:.1f}s", flush=True)

# 读取最终 hidden state
hidden_dim = meta["hidden_dim"]
num_pllus = len(tile.pllus)
local_dim = hidden_dim // num_pllus
parts = []
for pllu in tile.pllus:
    raw = pllu.l1.read_block(0x0000, local_dim * 2)
    parts.append(np.frombuffer(raw, dtype=np.float16).copy())
pllu_output = np.concatenate(parts)

# ============================================================
# 5. 对比分析
# ============================================================

print(f"\n{'='*70}")
print(f"Barrier 序列与精度对比 (共 {len(barrier_captures)} 个 barrier)")
print(f"{'='*70}")

# Barrier -> CPU 参考的映射
# 需要根据实际 barrier 序列推断每个 barrier 对应的 CPU 计算步骤
attn_remap_names = {"q": "Q_proj", "k": "K_proj", "v": "V_proj"}

for i, (label, imm, vec) in enumerate(barrier_captures):
    print(f"\n--- Barrier #{i}: {label} (imm=0x{imm:04X}, dim={len(vec)}) ---")
    vec_f32 = vec.astype(np.float32)
    print(f"  range=[{vec_f32.min():.6f}, {vec_f32.max():.6f}]  "
          f"norm={np.linalg.norm(vec_f32):.4f}")

    # 尝试匹配 CPU 参考
    if label == "attn_q_proj" and "Q_proj" in cpu_refs:
        compare_vectors("vs CPU Q_proj (FP32)", vec, cpu_refs["Q_proj"])
        compare_vectors("vs CPU Q_proj (FP16)", vec,
                       cpu_refs["Q_proj"].astype(np.float16))
    elif label == "attn_k_proj" and "K_proj" in cpu_refs:
        compare_vectors("vs CPU K_proj (FP32)", vec, cpu_refs["K_proj"])
        compare_vectors("vs CPU K_proj (FP16)", vec,
                       cpu_refs["K_proj"].astype(np.float16))
    elif label == "attn_v_proj" and "V_proj" in cpu_refs:
        compare_vectors("vs CPU V_proj (FP32)", vec, cpu_refs["V_proj"])
        compare_vectors("vs CPU V_proj (FP16)", vec,
                       cpu_refs["V_proj"].astype(np.float16))
    elif label == "attn_output_concat":
        compare_vectors("vs CPU attn_output (FP32)", vec, cpu_refs["attn_output"])
        compare_vectors("vs CPU attn_output (FP16)", vec,
                       cpu_refs["attn_output"].astype(np.float16))

# 为 refresh barrier 推断对应的 CPU 步骤
# refresh_dim576 按顺序可能是: O_proj后 → residual后 → ... → down_proj后
# refresh_dim1536 可能是: gate_proj后 → up_proj后 → ffn_mid后
refresh_576_refs = [
    ("after O_proj+residual", "hidden_after_attn"),
    ("after down_proj+residual (layer out)", "layer_output"),
]
refresh_1536_refs = [
    ("gate_proj", "gate_proj"),
    ("up_proj", "up_proj"),
    ("silu(gate)*up", "ffn_mid"),
]

# 按 dim 分组打印 refresh barrier 的对比
dim576_barriers = [(i, l, imm, v) for i, (l, imm, v) in enumerate(barrier_captures)
                   if imm == 576]
dim1536_barriers = [(i, l, imm, v) for i, (l, imm, v) in enumerate(barrier_captures)
                    if imm == 1536]

print(f"\n\n{'='*70}")
print(f"Refresh barrier dim=576 的推断对比 ({len(dim576_barriers)} 个)")
print(f"{'='*70}")
for j, (idx, label, imm, vec) in enumerate(dim576_barriers):
    print(f"\n--- #{j} (barrier #{idx}): {label} ---")
    # 逐个候选对比
    for ref_name, ref_key in refresh_576_refs:
        if ref_key in cpu_refs:
            compare_vectors(f"vs {ref_name} (FP32)", vec, cpu_refs[ref_key])
    # 也和 normed2 对比
    if "normed2" in cpu_refs and len(vec) == len(cpu_refs["normed2"]):
        compare_vectors("vs normed2 (FP32)", vec, cpu_refs["normed2"])

print(f"\n\n{'='*70}")
print(f"Refresh barrier dim=1536 的推断对比 ({len(dim1536_barriers)} 个)")
print(f"{'='*70}")
for j, (idx, label, imm, vec) in enumerate(dim1536_barriers):
    print(f"\n--- #{j} (barrier #{idx}): {label} ---")
    for ref_name, ref_key in refresh_1536_refs:
        if ref_key in cpu_refs:
            compare_vectors(f"vs {ref_name} (FP32)", vec, cpu_refs[ref_key])

# 最终 layer output 对比
print(f"\n\n{'='*70}")
print(f"最终 Layer 0 输出对比")
print(f"{'='*70}")
compare_vectors("PLLU vs CPU (FP32)", pllu_output, cpu_refs["layer_output"])
compare_vectors("PLLU vs CPU HF (FP32)", pllu_output, cpu_refs["layer_output_hf"])
compare_vectors("PLLU vs CPU (FP16)", pllu_output,
               cpu_refs["layer_output"].astype(np.float16))

# Per-PLLU 分析
print(f"\n\n{'='*70}")
print(f"Per-PLLU 输出 cosine (前 16 个 PLLU)")
print(f"{'='*70}")
cpu_out_f = cpu_refs["layer_output"]
for i in range(min(16, num_pllus)):
    start = i * local_dim
    end = start + local_dim
    pllu_shard = pllu_output[start:end].astype(np.float64)
    cpu_shard = cpu_out_f[start:end].astype(np.float64)
    cos = cosine_sim(pllu_shard, cpu_shard)
    max_err = np.max(np.abs(pllu_shard - cpu_shard))
    print(f"  PLLU[{i:2d}]: cos={cos:.6f}  max_err={max_err:.6f}  "
          f"range=[{pllu_shard.min():.4f}, {pllu_shard.max():.4f}]")
