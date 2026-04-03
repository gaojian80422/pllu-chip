#!/usr/bin/env python3
"""对比 SmolLM2 PLLU vs CPU 的 LM Head 前隐状态。"""
import sys, tempfile, json
from pathlib import Path
import numpy as np

_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(_ROOT))

MODEL = "HuggingFaceTB/SmolLM2-135M-Instruct"
PROMPT = "Hi"

def get_cpu_hidden(model_id, prompt):
    """CPU 参考: 获取第一个 token 预测的最终 hidden state。"""
    import torch
    from transformers import AutoModelForCausalLM, AutoTokenizer
    tokenizer = AutoTokenizer.from_pretrained(model_id)
    model = AutoModelForCausalLM.from_pretrained(
        model_id, torch_dtype=torch.float16, attn_implementation="eager").cpu().eval()
    input_ids = torch.tensor([tokenizer.encode(prompt)], dtype=torch.long)
    with torch.no_grad():
        outputs = model(input_ids, output_hidden_states=True)
    # 最后一层的 hidden state
    last_hidden = outputs.hidden_states[-1][0, -1].float().numpy()  # (hidden_dim,)
    logits = outputs.logits[0, -1].float().numpy()  # (vocab,)
    return last_hidden, logits, input_ids.shape[1]

def get_pllu_hidden_and_logits(model_dir, model_id, prompt):
    """PLLU: 运行推理, 返回 (hidden_state, logits)"""
    from scripts.run_inference import (
        load_compiled_model, setup_tile, run_single_token, dry_run,
    )
    from transformers import AutoTokenizer

    model = load_compiled_model(Path(model_dir))
    meta = model["meta"]
    tile = setup_tile(model)

    # dry run
    dry_run(tile, model)
    # 重新初始化
    tile2 = setup_tile(model)

    tokenizer = AutoTokenizer.from_pretrained(model_id)
    token_ids = tokenizer.encode(prompt)
    embed = np.load(Path(model_dir) / "embed.npy")

    # 运行 prefill
    for pos, tok in enumerate(token_ids):
        embedding = embed[tok].astype(np.float16)
        hidden, cycles, elapsed = run_single_token(tile2, model, embedding, pos)

    # hidden 是最后一个 prefill 步骤的输出
    # 用 run_inference 的 LM Head 逻辑
    lm_head = np.load(Path(model_dir) / "lm_head.npy")
    final_norm = np.load(Path(model_dir) / "final_norm.npy")
    final_norm_bias_path = Path(model_dir) / "final_norm_bias.npy"
    final_norm_bias = np.load(final_norm_bias_path) if final_norm_bias_path.exists() else None

    # RMSNorm + LM Head (同 run_inference 逻辑)
    h32 = hidden.astype(np.float32)
    rms = np.sqrt(np.mean(h32**2) + 1e-6)
    normed = (h32 / rms) * final_norm.astype(np.float32)
    if final_norm_bias is not None:
        normed += final_norm_bias.astype(np.float32)
    logits = normed @ lm_head.astype(np.float32).T

    return hidden, logits


if __name__ == "__main__":
    import torch

    print(f"[debug] 获取 CPU 参考 hidden state...")
    cpu_hidden, cpu_logits, n_prompt = get_cpu_hidden(MODEL, PROMPT)
    cpu_topk = np.argsort(cpu_logits)[-5:][::-1]
    print(f"  CPU hidden: shape={cpu_hidden.shape}, "
          f"mean={cpu_hidden.mean():.4f}, std={cpu_hidden.std():.4f}, "
          f"min={cpu_hidden.min():.4f}, max={cpu_hidden.max():.4f}")
    print(f"  CPU top-5 logits: {[(int(i), round(float(cpu_logits[i]),2)) for i in cpu_topk]}")

    print(f"\n[debug] 编译 + PLLU 推理...")
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "compiled"
        out.mkdir()
        from scripts.compile_model import compile_hf
        compile_hf(MODEL, out, verify_target="sim")

        pllu_hidden, pllu_logits = get_pllu_hidden_and_logits(str(out), MODEL, PROMPT)

    pllu_topk = np.argsort(pllu_logits)[-5:][::-1]

    print(f"\n  PLLU hidden: shape={pllu_hidden.shape}, "
          f"mean={float(pllu_hidden.mean()):.4f}, std={float(pllu_hidden.std()):.4f}, "
          f"min={float(pllu_hidden.min()):.4f}, max={float(pllu_hidden.max()):.4f}")
    print(f"  PLLU top-5 logits: {[(int(i), round(float(pllu_logits[i]),2)) for i in pllu_topk]}")

    # 对比
    cos_sim = float(np.dot(cpu_hidden, pllu_hidden.astype(np.float32)) / (
        np.linalg.norm(cpu_hidden) * np.linalg.norm(pllu_hidden) + 1e-8))
    print(f"\n  余弦相似度 (hidden): {cos_sim:.6f}")
    print(f"  CPU argmax: {int(cpu_topk[0])} ({float(cpu_logits[cpu_topk[0]]):.2f})")
    print(f"  PLLU argmax: {int(pllu_topk[0])} ({float(pllu_logits[pllu_topk[0]]):.2f})")
    print(f"  匹配: {'✅' if cpu_topk[0] == pllu_topk[0] else '❌'}")
