#!/usr/bin/env python3
"""FP32 score*V 修复后的快速验证: 逐层 cos_sim + pos=0 输出"""
import sys, time, warnings
import numpy as np
from pathlib import Path

warnings.filterwarnings("ignore", category=RuntimeWarning)
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from scripts.run_inference import load_compiled_model, setup_tile, run_single_token

model_dir = Path("/tmp/qwen_compiled/")
model = load_compiled_model(model_dir)

print("[setup] 初始化 tile...", flush=True)
tile = setup_tile(model)

# 提示词: 床前明
prompt_tokens = [99830, 24562, 30858]  # 床 前 明
cpu_next = {0: 15946, 1: 118446, 2: 9754, 3: 99225}

all_tokens = prompt_tokens.copy()
for pos in range(len(prompt_tokens) + 2):
    if pos < len(prompt_tokens):
        token_id = prompt_tokens[pos]
        phase = "prefill"
    else:
        token_id = next_token
        phase = "decode"
        all_tokens.append(token_id)

    embedding = model["embed"][token_id].astype(np.float16)
    print(f"\n[{phase}] pos={pos} token={token_id}...", flush=True)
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

    cpu_ref = cpu_next.get(pos, "?")
    match = "✓" if next_token == cpu_ref else "✗"

    print(f"  {cycles} cycles, {time.time()-t0:.0f}s", flush=True)
    print(f"  PLLU next={next_token} | CPU next={cpu_ref} {match}", flush=True)
    print(f"  top5: {[(int(i), f'{v:.2f}') for i, v in zip(top5_idx, top5_vals)]}", flush=True)

print(f"\n[done] 生成序列: {all_tokens}", flush=True)
