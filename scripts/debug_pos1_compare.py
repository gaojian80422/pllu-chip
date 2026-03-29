#!/usr/bin/env python3
"""pos=1 逐层对比: PLLU(FP32 score*V) vs CPU，仅跑 2 层"""
import sys, time, warnings
import numpy as np
from pathlib import Path
import torch

warnings.filterwarnings("ignore", category=RuntimeWarning)
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

# ===== CPU 参考 =====
from transformers import AutoModelForCausalLM, AutoTokenizer
print("[CPU] 加载模型...", flush=True)
model_name = "Qwen/Qwen2.5-0.5B"
tokenizer = AutoTokenizer.from_pretrained(model_name, trust_remote_code=True)
cpu_model = AutoModelForCausalLM.from_pretrained(model_name, dtype=torch.float32, trust_remote_code=True)
cpu_model.eval()

# 两个 token: 床(99830), 前(24562)
tokens = [99830, 24562]
with torch.no_grad():
    inputs = torch.tensor([tokens])
    outputs = cpu_model(inputs)
    # 逐层手动推理以获取中间 hidden states
    embed = cpu_model.model.embed_tokens(inputs)  # (1, 2, 896)

    # pos=1 的 CPU 参考 (取全部 token 经过所有层)
    hidden = embed
    position_ids = torch.arange(len(tokens)).unsqueeze(0)
    cos_sin = cpu_model.model.rotary_emb(hidden, position_ids)

    cpu_per_layer = []
    for layer_idx in range(len(cpu_model.model.layers)):
        layer = cpu_model.model.layers[layer_idx]
        residual = hidden
        hidden_norm = layer.input_layernorm(hidden)
        attn_result = layer.self_attn(hidden_norm, position_embeddings=cos_sin, attention_mask=None)
        hidden = residual + attn_result[0]
        residual = hidden
        hidden_norm = layer.post_attention_layernorm(hidden)
        hidden = residual + layer.mlp(hidden_norm)
        # 取 pos=1 的 hidden state
        h_np = hidden[0, -1].numpy()
        cpu_per_layer.append(h_np.copy())
        if layer_idx < 3:
            print(f"[CPU] Layer {layer_idx} pos=1: range=[{h_np.min():.4f}, {h_np.max():.4f}], "
                  f"norm={np.linalg.norm(h_np):.4f}", flush=True)

# ===== PLLU =====
from scripts.run_inference import (
    load_compiled_model, setup_tile, run_single_token, prepare_pllu_l1,
    _set_attention_layer_bases,
)
from pllu_compiler.core.l2_layout import L2Layout

model_dir = Path("/tmp/qwen_compiled/")
pllu_model = load_compiled_model(model_dir)
meta = pllu_model["meta"]

print("\n[PLLU] 初始化 tile...", flush=True)
tile = setup_tile(pllu_model)

# pos=0 先跑完 (填充 KV cache)
emb0 = pllu_model["embed"][99830].astype(np.float16)
print("[PLLU] pos=0 全 24 层...", flush=True)
h0, cyc0, t0 = run_single_token(tile, pllu_model, emb0, 0)
print(f"[PLLU] pos=0 done: {cyc0} cycles, {t0:.0f}s", flush=True)

# pos=1 逐层
emb1 = pllu_model["embed"][24562].astype(np.float16)
prepare_pllu_l1(tile, pllu_model, emb1, 1)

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

hidden_dim = meta["hidden_dim"]
num_pllus = len(tile.pllus)
local_dim = hidden_dim // num_pllus

MAX_LAYERS = 2
print(f"\n[PLLU] pos=1 逐层执行 {MAX_LAYERS} 层...", flush=True)
for layer in range(MAX_LAYERS):
    kv_base = l2.kv_cache_base + layer * kv["layer_stride"]
    _set_attention_layer_bases(tile, layer, kv_base)

    t0 = time.time()
    cycles = tile.run(max_cycles=100_000)
    elapsed = time.time() - t0

    # 读取 hidden state
    parts = []
    for pllu in tile.pllus:
        raw = pllu.l1.read_block(0x0000, local_dim * 2)
        parts.append(np.frombuffer(raw, dtype=np.float16).copy())
    pllu_h = np.concatenate(parts).astype(np.float32)

    cpu_h = cpu_per_layer[layer]
    cos_sim = np.dot(pllu_h, cpu_h) / (np.linalg.norm(pllu_h) * np.linalg.norm(cpu_h) + 1e-10)
    abs_err = np.abs(pllu_h - cpu_h)
    print(f"[PLLU] Layer {layer} pos=1: cos_sim={cos_sim:.6f}, max_abs_err={abs_err.max():.4f}, "
          f"PLLU_norm={np.linalg.norm(pllu_h):.2f}, CPU_norm={np.linalg.norm(cpu_h):.2f}, "
          f"{cycles} cyc, {elapsed:.1f}s", flush=True)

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

print("[done]", flush=True)
