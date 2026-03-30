#!/usr/bin/env python3
"""CPU 参考推理 vs PLLU 仿真推理对比

先用 HuggingFace transformers 跑 CPU greedy decode 得到参考结果，
再用 PLLU 仿真器跑同样的 prompt，最后对比两者输出。
"""
import argparse
import sys
import time
from pathlib import Path

import numpy as np
import torch


def format_chat_prompt(tokenizer, prompt: str) -> str:
    """用 chat template 格式化 prompt（Instruct 模型用）。"""
    messages = [{"role": "user", "content": prompt}]
    return tokenizer.apply_chat_template(
        messages, tokenize=False, add_generation_prompt=True)


def cpu_reference_inference(model_name: str, prompt: str, max_tokens: int,
                            chat: bool = False):
    """用 HuggingFace transformers 做 CPU greedy decode"""
    from transformers import AutoModelForCausalLM, AutoTokenizer

    print("[CPU] 加载模型...", flush=True)
    tokenizer = AutoTokenizer.from_pretrained(model_name)
    model = AutoModelForCausalLM.from_pretrained(
        model_name, torch_dtype=torch.float16)
    model.eval()

    if chat:
        formatted = format_chat_prompt(tokenizer, prompt)
        print(f"[CPU] Chat 格式: {formatted!r}", flush=True)
        input_ids = tokenizer.encode(formatted, return_tensors="pt")
    else:
        input_ids = tokenizer.encode(prompt, return_tensors="pt")
    prompt_tokens = input_ids[0].tolist()
    print(f"[CPU] 提示: '{prompt}' -> {len(prompt_tokens)} tokens", flush=True)

    print(f"[CPU] 开始 greedy decode (max_new_tokens={max_tokens})...", flush=True)
    t0 = time.time()
    with torch.no_grad():
        output = model.generate(
            input_ids,
            max_new_tokens=max_tokens,
            do_sample=False,       # greedy
            temperature=1.0,
            top_p=1.0,
        )
    elapsed = time.time() - t0

    all_tokens = output[0].tolist()
    generated_tokens = all_tokens[len(prompt_tokens):]
    generated_text = tokenizer.decode(generated_tokens)

    print(f"[CPU] 完成: {elapsed:.1f}s", flush=True)
    print(f"[CPU] 生成 token IDs: {generated_tokens}", flush=True)
    print(f"[CPU] 生成文本: {generated_text}", flush=True)

    return prompt_tokens, generated_tokens, generated_text


def pllu_inference(model_dir: str, prompt: str, max_tokens: int,
                   tokenizer_name: str, chat: bool = False):
    """用 PLLU 仿真器推理"""
    # 导入推理模块
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from scripts.run_inference import generate

    if chat:
        from transformers import AutoTokenizer
        tokenizer = AutoTokenizer.from_pretrained(tokenizer_name)
        formatted = format_chat_prompt(tokenizer, prompt)
        print(f"\n[PLLU] Chat 格式: {formatted!r}", flush=True)
    else:
        formatted = prompt

    print(f"[PLLU] 开始仿真推理 (max_tokens={max_tokens})...", flush=True)
    t0 = time.time()
    generated_tokens = generate(
        model_dir=model_dir,
        prompt=formatted,
        max_tokens=max_tokens,
        tokenizer_name=tokenizer_name,
    )
    elapsed = time.time() - t0

    from transformers import AutoTokenizer
    tokenizer = AutoTokenizer.from_pretrained(tokenizer_name)
    generated_text = tokenizer.decode(generated_tokens)

    print(f"\n[PLLU] 完成: {elapsed:.1f}s", flush=True)
    print(f"[PLLU] 生成 token IDs: {generated_tokens}", flush=True)
    print(f"[PLLU] 生成文本: {generated_text}", flush=True)

    return generated_tokens, generated_text


def main():
    parser = argparse.ArgumentParser(description="CPU vs PLLU 推理对比")
    parser.add_argument("--model-name", required=True)
    parser.add_argument("--model-dir", required=True, type=Path)
    parser.add_argument("--prompt", default="床前明")
    parser.add_argument("--max-tokens", type=int, default=2)
    parser.add_argument("--chat", action="store_true",
                        help="使用 chat template 格式化 prompt (Instruct 模型)")
    args = parser.parse_args()

    # 1. CPU 参考
    print("=" * 60)
    print("  CPU 参考推理 (HuggingFace transformers)")
    print("=" * 60)
    cpu_prompt_tokens, cpu_tokens, cpu_text = cpu_reference_inference(
        args.model_name, args.prompt, args.max_tokens, chat=args.chat)

    # 2. PLLU 仿真
    print("\n" + "=" * 60)
    print("  PLLU 仿真推理")
    print("=" * 60)
    pllu_tokens, pllu_text = pllu_inference(
        str(args.model_dir), args.prompt, args.max_tokens, args.model_name,
        chat=args.chat)

    # 3. 对比结果
    print("\n" + "=" * 60)
    print("  对比结果")
    print("=" * 60)
    match = cpu_tokens == pllu_tokens
    print(f"  提示词: '{args.prompt}'")
    print(f"  max_tokens: {args.max_tokens}")
    print()
    print(f"  正确的输出 (CPU):  token_ids={cpu_tokens}  文本='{cpu_text}'")
    print(f"  PLLU的输出 (仿真): token_ids={pllu_tokens}  文本='{pllu_text}'")
    print()
    if match:
        print("  ✓ 结果一致!")
    else:
        print("  ✗ 结果不一致!")
        for i in range(max(len(cpu_tokens), len(pllu_tokens))):
            ct = cpu_tokens[i] if i < len(cpu_tokens) else "N/A"
            pt = pllu_tokens[i] if i < len(pllu_tokens) else "N/A"
            flag = " ✓" if ct == pt else " ✗"
            print(f"    token[{i}]: CPU={ct} PLLU={pt}{flag}")
    print("=" * 60)


if __name__ == "__main__":
    main()
