#!/usr/bin/env python3
"""快速验证 Q*K^T 修复: pos=0 和 pos=1 的输出对比"""
import sys, time
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import (
    load_pllu_program, setup_tile, run_single_token,
)

model_dir = Path("/tmp/qwen_compiled_fix/")
if not (model_dir / "model.pllu").exists():
    print("请先重新编译模型")
    sys.exit(1)

# 加载模型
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

print(f"[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# 跑 2 个 token
tokens = [108386, 3837]  # "你", "好"
for pos in range(2):
    token_id = tokens[pos]
    embedding = model["embed"][token_id].astype(np.float16)
    print(f"\n[run] pos={pos} token={token_id}...", flush=True)
    t0 = time.time()
    hidden, cycles, elapsed = run_single_token(tile, model, embedding, pos)
    h = hidden.astype(np.float32)
    if model.get("final_norm") is not None:
        gamma = model["final_norm"].astype(np.float32)
        rms = np.sqrt(np.mean(h ** 2) + 1e-6)
        h = (h / rms) * gamma
    logits = h @ model["lm_head"].astype(np.float32).T
    next_token = int(np.argmax(logits))
    top5_idx = np.argsort(logits)[-5:][::-1]
    top5_vals = logits[top5_idx]
    print(f"[run] pos={pos} done: {cycles} cycles, {time.time()-t0:.0f}s", flush=True)
    print(f"  next_token = {next_token}", flush=True)
    print(f"  top5 tokens = {top5_idx.tolist()}", flush=True)
    print(f"  top5 logits = {[f'{v:.2f}' for v in top5_vals]}", flush=True)
    print(f"  hidden norm = {np.linalg.norm(hidden.astype(np.float32)):.4f}", flush=True)

print("\n[done]", flush=True)
