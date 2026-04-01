#!/usr/bin/env python3
"""Llama-3.2-1B 编译+推理演示：同时输出 CPU 参考结果和 PLLU 仿真结果。

用法:
    unset PYTHONPATH && source compiler/.venv311/bin/activate

    # 基本用法（首次会自动编译，后续复用缓存）
    python scripts/run_llama_demo.py --prompt "The capital of France is"

    # 指定最大输出 token 数
    python scripts/run_llama_demo.py --prompt "1+1=" --max-tokens 10

    # 强制重新编译
    python scripts/run_llama_demo.py --prompt "Hello" --recompile

    # 使用 chat 模板（Instruct 模型）
    python scripts/run_llama_demo.py --model meta-llama/Llama-3.2-1B-Instruct \\
        --prompt "What is 1+1?" --chat

    # 自定义输出目录
    python scripts/run_llama_demo.py --prompt "Hi" --output-dir /tmp/my_llama/

依赖:
    pip install transformers torch  (HuggingFace 模型加载)
    需要在 compiler/.venv311 环境中运行
"""

import argparse
import json
import sys
import time
from pathlib import Path

# 确保项目根目录在 sys.path
_PROJECT_ROOT = Path(__file__).resolve().parent.parent
if str(_PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(_PROJECT_ROOT))

import numpy as np


# ============================================================
# CPU 参考推理
# ============================================================

def cpu_reference_generate(model_id: str, prompt: str, max_tokens: int,
                           chat: bool = False) -> dict:
    """使用 HuggingFace transformers 在 CPU 上运行推理（作为参考）。

    Returns:
        dict with keys: tokens, text, token_ids, elapsed_s
    """
    import torch
    from transformers import AutoModelForCausalLM, AutoTokenizer

    print(f"\n{'='*60}")
    print(f"  CPU 参考推理 (HuggingFace transformers)")
    print(f"{'='*60}")

    print(f"[CPU] 加载模型: {model_id}")
    t0 = time.time()
    tokenizer = AutoTokenizer.from_pretrained(model_id)
    model = AutoModelForCausalLM.from_pretrained(
        model_id, torch_dtype=torch.float16,
        attn_implementation="eager",
    ).cpu()
    model.eval()
    load_time = time.time() - t0
    print(f"[CPU] 模型加载完成 ({load_time:.1f}s)")

    # Tokenize
    if chat and hasattr(tokenizer, "apply_chat_template"):
        messages = [
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": prompt},
        ]
        token_list = tokenizer.apply_chat_template(
            messages, add_generation_prompt=True,
            tokenize=True, return_dict=False,
        )
        input_ids = torch.tensor([token_list], dtype=torch.long)
    else:
        token_list = tokenizer.encode(prompt)
        input_ids = torch.tensor([token_list], dtype=torch.long)

    num_prompt = input_ids.shape[1]
    print(f"[CPU] 提示: '{prompt}' -> {num_prompt} tokens")

    # Generate
    print(f"[CPU] 生成中 (max_tokens={max_tokens})...")
    t0 = time.time()
    with torch.no_grad():
        outputs = model.generate(
            input_ids,
            max_new_tokens=max_tokens,
            do_sample=False,           # greedy
            temperature=1.0,
            pad_token_id=tokenizer.eos_token_id,
        )
    gen_time = time.time() - t0

    generated_ids = outputs[0][num_prompt:].tolist()
    generated_text = tokenizer.decode(generated_ids, skip_special_tokens=True)

    print(f"[CPU] 生成完成 ({gen_time:.1f}s, {len(generated_ids)} tokens)")
    print(f"[CPU] Token IDs: {generated_ids}")
    print(f"[CPU] 输出文本: {generated_text}")

    return {
        "token_ids": generated_ids,
        "text": generated_text,
        "elapsed_s": gen_time,
        "num_prompt": num_prompt,
    }


# ============================================================
# PLLU 编译 + 推理
# ============================================================

def ensure_compiled(model_id: str, output_dir: Path, recompile: bool = False) -> Path:
    """确保模型已编译。如果已有缓存且不强制重编译，直接返回。"""
    metadata_path = output_dir / "metadata.json"

    if metadata_path.exists() and not recompile:
        meta = json.loads(metadata_path.read_text())
        print(f"[compile] 使用缓存: {output_dir} (模型: {meta.get('model_name', '?')})")
        return output_dir

    print(f"\n{'='*60}")
    print(f"  编译模型: {model_id}")
    print(f"{'='*60}")

    output_dir.mkdir(parents=True, exist_ok=True)

    # 调用 compile_model.py 的 compile_hf
    from scripts.compile_model import compile_hf
    t0 = time.time()
    compile_hf(model_id, output_dir, verify_target="sim")
    compile_time = time.time() - t0
    print(f"[compile] 编译耗时: {compile_time:.1f}s")

    return output_dir


def pllu_generate(model_dir: Path, prompt: str, max_tokens: int,
                  tokenizer_name: str, chat: bool = False) -> dict:
    """使用 PLLU 仿真器运行推理。

    Returns:
        dict with keys: token_ids, text, elapsed_s
    """
    from scripts.run_inference import generate

    print(f"\n{'='*60}")
    print(f"  PLLU 仿真器推理")
    print(f"{'='*60}")

    t0 = time.time()
    generated_ids = generate(
        model_dir=str(model_dir),
        prompt=prompt,
        max_tokens=max_tokens,
        tokenizer_name=tokenizer_name,
        verbose=False,
        chat=chat,
    )
    gen_time = time.time() - t0

    # Decode
    try:
        from transformers import AutoTokenizer
        tokenizer = AutoTokenizer.from_pretrained(tokenizer_name)
        generated_text = tokenizer.decode(generated_ids, skip_special_tokens=True)
    except Exception:
        generated_text = "".join(
            chr(t) if 32 <= t < 128 else f"[{t}]" for t in generated_ids
        )

    return {
        "token_ids": generated_ids,
        "text": generated_text,
        "elapsed_s": gen_time,
    }


# ============================================================
# 结果对比
# ============================================================

def compare_results(cpu_result: dict, pllu_result: dict):
    """对比 CPU 和 PLLU 的输出。"""
    print(f"\n{'='*60}")
    print(f"  结果对比")
    print(f"{'='*60}")

    cpu_ids = cpu_result["token_ids"]
    pllu_ids = pllu_result["token_ids"]

    # 对比长度
    min_len = min(len(cpu_ids), len(pllu_ids))

    # 逐 token 对比
    match_count = 0
    print(f"\n{'Token #':<10}{'CPU':>10}{'PLLU':>10}{'Match':>8}")
    print("-" * 38)
    for i in range(max(len(cpu_ids), len(pllu_ids))):
        cpu_t = cpu_ids[i] if i < len(cpu_ids) else "—"
        pllu_t = pllu_ids[i] if i < len(pllu_ids) else "—"
        match = "Y" if (i < len(cpu_ids) and i < len(pllu_ids) and cpu_ids[i] == pllu_ids[i]) else "N"
        if match == "Y":
            match_count += 1
        print(f"{i+1:<10}{str(cpu_t):>10}{str(pllu_t):>10}{match:>8}")

    # 汇总
    total = max(len(cpu_ids), len(pllu_ids))
    pct = match_count / total * 100 if total > 0 else 0

    print(f"\n{'='*60}")
    print(f"  CPU  输出: {cpu_result['text']}")
    print(f"  PLLU 输出: {pllu_result['text']}")
    print(f"  匹配率:    {match_count}/{total} ({pct:.0f}%)")
    print(f"  CPU  耗时: {cpu_result['elapsed_s']:.1f}s")
    print(f"  PLLU 耗时: {pllu_result['elapsed_s']:.1f}s")

    if match_count == total and total > 0:
        print(f"  结论:      完全一致!")
    elif pct >= 80:
        print(f"  结论:      高度一致 (部分 token 因精度差异可能不同)")
    else:
        print(f"  结论:      存在差异，需要调查")
    print(f"{'='*60}")


# ============================================================
# 主入口
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Llama 编译+推理演示：CPU 参考 vs PLLU 仿真器",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument(
        "--model", default="meta-llama/Llama-3.2-1B",
        help="HuggingFace 模型 ID (默认: meta-llama/Llama-3.2-1B)",
    )
    parser.add_argument(
        "--prompt", required=True,
        help="输入提示文本",
    )
    parser.add_argument(
        "--max-tokens", type=int, default=5,
        help="最大生成 token 数 (默认: 5)",
    )
    parser.add_argument(
        "--output-dir", type=Path, default=None,
        help="编译产物目录 (默认: /tmp/pllu_<model_name>/)",
    )
    parser.add_argument(
        "--recompile", action="store_true",
        help="强制重新编译 (忽略缓存)",
    )
    parser.add_argument(
        "--chat", action="store_true",
        help="使用 chat 模板 (适用于 Instruct 模型)",
    )
    parser.add_argument(
        "--cpu-only", action="store_true",
        help="仅运行 CPU 参考 (跳过 PLLU 仿真)",
    )
    parser.add_argument(
        "--pllu-only", action="store_true",
        help="仅运行 PLLU 仿真 (跳过 CPU 参考)",
    )
    args = parser.parse_args()

    model_id = args.model
    # 默认输出目录
    if args.output_dir is None:
        safe_name = model_id.replace("/", "_").replace(".", "_")
        args.output_dir = Path(f"/tmp/pllu_{safe_name}")

    print(f"模型: {model_id}")
    print(f"提示: {args.prompt}")
    print(f"最大输出: {args.max_tokens} tokens")
    print(f"编译目录: {args.output_dir}")

    # --- CPU 参考 ---
    cpu_result = None
    if not args.pllu_only:
        try:
            cpu_result = cpu_reference_generate(
                model_id, args.prompt, args.max_tokens, chat=args.chat)
        except Exception as e:
            print(f"[CPU] 错误: {e}", file=sys.stderr)
            print("[CPU] 跳过 CPU 参考推理", file=sys.stderr)

    # --- PLLU 编译 + 推理 ---
    pllu_result = None
    if not args.cpu_only:
        try:
            model_dir = ensure_compiled(model_id, args.output_dir, args.recompile)
            pllu_result = pllu_generate(
                model_dir, args.prompt, args.max_tokens,
                tokenizer_name=model_id, chat=args.chat)
        except Exception as e:
            print(f"[PLLU] 错误: {e}", file=sys.stderr)
            import traceback
            traceback.print_exc()

    # --- 对比 ---
    if cpu_result and pllu_result:
        compare_results(cpu_result, pllu_result)
    elif cpu_result:
        print(f"\n[结果] 仅 CPU: {cpu_result['text']}")
    elif pllu_result:
        print(f"\n[结果] 仅 PLLU: {pllu_result['text']}")
    else:
        print("\n[结果] CPU 和 PLLU 均未成功运行", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
