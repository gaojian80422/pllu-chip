#!/usr/bin/env python3
"""逐层对比 PLLU vs CPU 输出，定位误差积累源"""
import sys, time
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

# ===== 1. CPU 参考: 逐层执行 =====
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

print("[CPU] 加载 Qwen2.5-0.5B...", flush=True)
model_name = "Qwen/Qwen2.5-0.5B"
tokenizer = AutoTokenizer.from_pretrained(model_name, trust_remote_code=True)
cpu_model = AutoModelForCausalLM.from_pretrained(model_name, dtype=torch.float32, trust_remote_code=True)
cpu_model.eval()

# 获取 embedding
token_id = 99830  # "床"
with torch.no_grad():
    embed_weight = cpu_model.model.embed_tokens.weight
    cpu_embedding = embed_weight[token_id].numpy()

print(f"[CPU] embedding range: [{cpu_embedding.min():.4f}, {cpu_embedding.max():.4f}]", flush=True)

# 逐层 CPU 推理（手动执行各层）
cpu_hidden_per_layer = []
with torch.no_grad():
    hidden = embed_weight[token_id].unsqueeze(0).unsqueeze(0)  # (1, 1, 896)
    position_ids = torch.tensor([[0]])

    # 预计算 RoPE position embeddings
    cos_sin = cpu_model.model.rotary_emb(hidden, position_ids)

    for layer_idx in range(min(24, len(cpu_model.model.layers))):
        layer = cpu_model.model.layers[layer_idx]
        residual = hidden
        hidden_norm = layer.input_layernorm(hidden)

        attn_result = layer.self_attn(
            hidden_norm,
            position_embeddings=cos_sin,
            attention_mask=None,
        )
        attn_output = attn_result[0]
        hidden = residual + attn_output

        residual = hidden
        hidden_norm = layer.post_attention_layernorm(hidden)
        ffn_output = layer.mlp(hidden_norm)
        hidden = residual + ffn_output

        h_np = hidden[0, 0].numpy()
        cpu_hidden_per_layer.append(h_np.copy())
        if layer_idx < 5:
            print(f"[CPU] Layer {layer_idx}: range=[{h_np.min():.4f}, {h_np.max():.4f}], "
                  f"norm={np.linalg.norm(h_np):.4f}", flush=True)

# ===== 2. PLLU 逐层 =====
import warnings
warnings.filterwarnings("ignore", category=RuntimeWarning)

from scripts.run_inference import (
    load_compiled_model, setup_tile, prepare_pllu_l1,
    _set_attention_layer_bases,
)
from pllu_compiler.core.l2_layout import L2Layout

model_dir = Path("/tmp/qwen_compiled/")
pllu_model = load_compiled_model(model_dir)
meta = pllu_model["meta"]

print("\n[PLLU] 初始化 tile...", flush=True)
tile = setup_tile(pllu_model)

embedding = pllu_model["embed"][token_id].astype(np.float16)
position = 0
prepare_pllu_l1(tile, pllu_model, embedding, position)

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

# 读取 hidden state: 使用与 run_inference 完全相同的方法
def read_pllu_hidden(tile, model):
    """从各 PLLU L1[0x0000] 拼接 hidden state (每 PLLU 14 个元素)"""
    meta = model["meta"]
    hidden_dim = meta["hidden_dim"]  # 896
    num_pllus = len(tile.pllus)  # 64
    local_dim = hidden_dim // num_pllus  # 14
    parts = []
    for pllu in tile.pllus:
        raw = pllu.l1.read_block(0x0000, local_dim * 2)
        parts.append(np.frombuffer(raw, dtype=np.float16).copy())
    return np.concatenate(parts)

MAX_LAYERS = 3
pllu_hidden_per_layer = []

print(f"\n[PLLU] 逐层执行 {MAX_LAYERS} 层...", flush=True)
for layer in range(MAX_LAYERS):
    kv_base = l2.kv_cache_base + layer * kv["layer_stride"]
    _set_attention_layer_bases(tile, layer, kv_base)

    t0 = time.time()
    cycles = tile.run(max_cycles=100_000)
    elapsed = time.time() - t0

    # 读取 hidden state
    pllu_hidden = read_pllu_hidden(tile, pllu_model).astype(np.float32)
    pllu_hidden_per_layer.append(pllu_hidden.copy())

    print(f"[PLLU] Layer {layer}: range=[{pllu_hidden.min():.4f}, {pllu_hidden.max():.4f}], "
          f"norm={np.linalg.norm(pllu_hidden):.4f}, {cycles} cyc, {elapsed:.1f}s", flush=True)

    # 与 CPU 对比
    cpu_h = cpu_hidden_per_layer[layer]
    cos_sim = np.dot(pllu_hidden, cpu_h) / (np.linalg.norm(pllu_hidden) * np.linalg.norm(cpu_h) + 1e-10)
    abs_err = np.abs(pllu_hidden - cpu_h)
    rel_err = abs_err / (np.abs(cpu_h) + 1e-6)
    print(f"  vs CPU: cos_sim={cos_sim:.6f}, max_abs_err={abs_err.max():.4f}, "
          f"mean_rel_err={rel_err.mean():.4f}, max_rel_err={rel_err.max():.4f}", flush=True)

    # 找最大偏差的维度
    worst_dim = np.argmax(abs_err)
    print(f"  worst dim={worst_dim}: PLLU={pllu_hidden[worst_dim]:.4f}, "
          f"CPU={cpu_h[worst_dim]:.4f}, diff={abs_err[worst_dim]:.4f}", flush=True)

    # 重置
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

print(f"\n[summary]", flush=True)
for layer in range(MAX_LAYERS):
    cpu_h = cpu_hidden_per_layer[layer]
    pllu_h = pllu_hidden_per_layer[layer]
    cos_sim = np.dot(pllu_h, cpu_h) / (np.linalg.norm(pllu_h) * np.linalg.norm(cpu_h) + 1e-10)
    print(f"  Layer {layer}: cos_sim={cos_sim:.6f}, "
          f"PLLU_norm={np.linalg.norm(pllu_h):.2f}, CPU_norm={np.linalg.norm(cpu_h):.2f}")
