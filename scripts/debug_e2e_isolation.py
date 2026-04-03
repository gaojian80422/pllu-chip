#!/usr/bin/env python3
"""E2E 精度隔离实验 — 找到失败的最小条件。

实验矩阵:
  A. Qwen base,  短 prompt "1+1=" (4 tok)      — 已知 PASS
  B. Qwen base,  长 prompt (>10 tok, 无 chat)  — 隔离 prompt 长度
  C. SmolLM2-135M, 短 prompt (4 tok, 无 chat)  — 隔离架构
  D. SmolLM2-135M, 单 token prompt             — 最小化

每个实验只生成 1 个 token，对比 CPU 参考。
"""
import sys, time, tempfile
from pathlib import Path

_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(_ROOT))

import numpy as np

def compile_and_infer_1token(model_id, prompt, chat=False):
    """编译 + 推理 1 token, 返回 (pllu_id, cpu_id, instr_count)"""
    import torch
    from scripts.compile_model import compile_hf
    from scripts.run_inference import generate
    from transformers import AutoModelForCausalLM, AutoTokenizer

    # 1. 编译
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "compiled"
        out.mkdir()
        compile_hf(model_id, out, verify_target="sim")

        import json
        meta = json.loads((out / "metadata.json").read_text())
        instr = meta.get("num_instructions_per_layer", 0)

        # 2. PLLU 推理 (1 token)
        pllu_ids = generate(str(out), prompt, max_tokens=1,
                            tokenizer_name=model_id, verbose=False, chat=chat)

    # 3. CPU 推理 (1 token)
    tokenizer = AutoTokenizer.from_pretrained(model_id)
    model = AutoModelForCausalLM.from_pretrained(
        model_id, torch_dtype=torch.float16,
        attn_implementation="eager").cpu().eval()

    if chat and hasattr(tokenizer, "apply_chat_template"):
        messages = [{"role": "user", "content": prompt}]
        toks = tokenizer.apply_chat_template(messages, add_generation_prompt=True,
                                              tokenize=True, return_dict=False)
        input_ids = torch.tensor([toks], dtype=torch.long)
    else:
        input_ids = torch.tensor([tokenizer.encode(prompt)], dtype=torch.long)

    n_prompt = input_ids.shape[1]
    with torch.no_grad():
        out = model.generate(input_ids, max_new_tokens=1, do_sample=False,
                             pad_token_id=tokenizer.eos_token_id)
    cpu_ids = out[0][n_prompt:].tolist()

    cpu_id = cpu_ids[0] if cpu_ids else -1
    pllu_id = pllu_ids[0] if pllu_ids else -1
    return pllu_id, cpu_id, instr, n_prompt


if __name__ == "__main__":
    experiments = [
        ("A", "Qwen/Qwen2.5-0.5B",               "1+1=",                                  False),
        ("B", "Qwen/Qwen2.5-0.5B",               "The quick brown fox jumps over the lazy", False),
        ("C", "HuggingFaceTB/SmolLM2-135M-Instruct", "1+1=",                               False),
        ("D", "HuggingFaceTB/SmolLM2-135M-Instruct", "Hi",                                 False),
    ]

    results = []
    for label, model, prompt, chat in experiments:
        print(f"\n{'='*60}")
        print(f"  实验 {label}: {model}  prompt='{prompt}'  chat={chat}")
        print(f"{'='*60}")
        t0 = time.time()
        try:
            pllu, cpu, instr, n_prompt = compile_and_infer_1token(model, prompt, chat)
            match = "✅" if pllu == cpu else "❌"
            elapsed = time.time() - t0
            results.append((label, model, prompt, n_prompt, instr, pllu, cpu, match, elapsed))
            print(f"\n  [{label}] PLLU={pllu} CPU={cpu} {match}  ({n_prompt} prompt toks, {instr} instr, {elapsed:.0f}s)")
        except Exception as e:
            results.append((label, model, prompt, "?", "?", "ERR", "ERR", "💥", 0))
            print(f"\n  [{label}] ERROR: {e}")

    print(f"\n\n{'='*60}")
    print(f"  隔离实验汇总")
    print(f"{'='*60}")
    print(f"{'实验':<4} {'模型':<40} {'prompt toks':<12} {'instr':<6} {'PLLU':<8} {'CPU':<8} {'匹配'}")
    print("-" * 100)
    for label, model, prompt, n_prompt, instr, pllu, cpu, match, elapsed in results:
        short_model = model.split("/")[-1][:35]
        print(f"{label:<4} {short_model:<40} {str(n_prompt):<12} {str(instr):<6} {str(pllu):<8} {str(cpu):<8} {match}")
