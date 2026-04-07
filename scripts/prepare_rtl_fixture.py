"""为 PlluFullSimTop RTL 仿真生成初始化数据和 Python sim 参考结果。

被 cocotb 测试通过子进程调用（需要 compiler venv 环境）。

用法:
    python scripts/prepare_rtl_fixture.py \\
        --model-id Qwen/Qwen2.5-0.5B \\
        --prompt "1+1=" --max-tokens 3 \\
        --output-dir /tmp/rtl_fixture

输出文件:
    compiled/           - compile_hf 编译产物
    dram.bin            - DRAM 初始映像（权重）
    l2.bin              - L2 初始映像
    l1_{0..N}.bin       - 各 PLLU L1 初始映像
    iram.bin            - 微程序（所有 PLLU 共享）
    regs_{0..N}.npy     - 各 PLLU 寄存器初始值
    dma_bases_{0..N}.npy - 各 PLLU DMA 基址
    meta.json           - 模型元数据 + Python sim 参考 tokens
    ref_hidden_{pos}.npy - 每个 position 的参考 hidden state
"""
from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "compiler" / "python"))


def _compile_model(model_id: str, compiled_dir: Path):
    """编译模型。支持 'tiny' 和 HuggingFace 模型 ID。"""
    compiled_dir.mkdir(parents=True, exist_ok=True)
    if model_id == "tiny":
        from scripts.compile_model import compile_tiny
        compile_tiny(compiled_dir, verify_target="sim")
    else:
        from scripts.compile_model import compile_hf
        compile_hf(model_id, compiled_dir, verify_target="sim")


def _tokenize(model_id: str, prompt: str, chat: bool) -> list[int]:
    """Tokenize prompt。tiny 模型使用简单编码。"""
    if model_id == "tiny":
        return [ord(c) % 256 for c in prompt[:4]]  # tiny vocab=256
    from transformers import AutoTokenizer
    tokenizer = AutoTokenizer.from_pretrained(model_id)
    if chat and hasattr(tokenizer, "apply_chat_template"):
        messages = [
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": prompt},
        ]
        return tokenizer.apply_chat_template(
            messages, add_generation_prompt=True, tokenize=True)
    return tokenizer.encode(prompt)


def prepare_fixture(model_id: str, output_dir: Path, prompt: str,
                    max_tokens: int, chat: bool = False) -> dict:
    """编译模型 → 初始化 Tile → 运行 Python sim 参考 → 导出文件。"""
    from scripts.run_inference import (
        load_compiled_model, setup_tile, prepare_pllu_l1,
        run_single_token, _read_hidden_state,
    )

    output_dir.mkdir(parents=True, exist_ok=True)
    compiled_dir = output_dir / "compiled"

    # 1. 编译
    print(f"[fixture] 编译模型: {model_id}", file=sys.stderr, flush=True)
    _compile_model(model_id, compiled_dir)
    model = load_compiled_model(compiled_dir)
    meta = model["meta"]
    num_pllus = meta.get("num_pllus", 64)

    # 2. Tokenize
    token_ids = _tokenize(model_id, prompt, chat)
    print(f"[fixture] tokens: {token_ids[:10]}... (len={len(token_ids)})",
          file=sys.stderr, flush=True)

    # 3. 运行 Python sim 获取参考结果
    print(f"[fixture] 运行 Python sim 参考...", file=sys.stderr, flush=True)
    ref_tile = setup_tile(model)
    ref_tokens = []
    ref_hidden_states = []

    total_positions = len(token_ids) + max_tokens - 1
    for pos_idx in range(total_positions):
        if pos_idx < len(token_ids):
            tok = token_ids[pos_idx]
        else:
            tok = ref_tokens[-1] if ref_tokens else token_ids[-1]

        embedding = model["embed"][tok].astype(np.float16)
        t0 = time.time()
        hidden, cycles, _ = run_single_token(
            ref_tile, model, embedding, pos_idx)
        elapsed = time.time() - t0
        ref_hidden_states.append(hidden.astype(np.float16))

        # LM Head → argmax
        logits = hidden.astype(np.float32) @ model["lm_head"].T.astype(np.float32)
        next_token = int(np.argmax(logits))

        if pos_idx >= len(token_ids) - 1:
            ref_tokens.append(next_token)
            print(f"  pos={pos_idx}: token={next_token} "
                  f"({cycles} cycles, {elapsed:.1f}s)",
                  file=sys.stderr, flush=True)

    # 4. 导出初始状态（第一个 decode token 的状态）
    print(f"[fixture] 导出 RTL 初始化文件...", file=sys.stderr, flush=True)
    init_tile = setup_tile(model)
    first_tok = token_ids[0]
    first_embed = model["embed"][first_tok].astype(np.float16)
    prepare_pllu_l1(init_tile, model, first_embed, 0)

    # DRAM
    dram_bytes = bytes(init_tile.dram)
    (output_dir / "dram.bin").write_bytes(dram_bytes)

    # L2
    (output_dir / "l2.bin").write_bytes(init_tile.l2.data.tobytes())

    # IRAM (共享)
    iram = np.array(init_tile.pllus[0].sequencer.iram[:1024], dtype=np.uint32)
    (output_dir / "iram.bin").write_bytes(iram.tobytes())

    # Per-PLLU 数据
    for i, pllu in enumerate(init_tile.pllus):
        (output_dir / f"l1_{i}.bin").write_bytes(pllu.l1.data.tobytes())
        regs = np.array(
            [int(v) & 0xFFFF for v in pllu.sequencer.regs], dtype=np.uint16)
        np.save(output_dir / f"regs_{i}.npy", regs)
        np.save(output_dir / f"dma_bases_{i}.npy",
                np.array(pllu.dma.base_regs, dtype=np.uint32))

    # 参考 hidden states
    for pos, h in enumerate(ref_hidden_states):
        np.save(output_dir / f"ref_hidden_{pos}.npy", h)

    # Meta
    fixture_meta = {
        "model_id": model_id,
        "num_pllus": num_pllus,
        "hidden_dim": int(meta["hidden_dim"]),
        "num_layers": int(meta["num_layers"]),
        "num_heads": int(meta.get("num_heads", 0)),
        "num_kv_heads": int(meta.get("num_kv_heads", 0)),
        "head_dim": int(meta.get("head_dim", 0)),
        "prompt": prompt,
        "token_ids": [int(t) for t in token_ids],
        "max_tokens": max_tokens,
        "ref_tokens": ref_tokens,
        "chat": chat,
        "has_attention": bool(meta.get("num_kv_heads", 0) > 0),
        "dram_size": len(dram_bytes),
        "l2_size": len(init_tile.l2.data.tobytes()),
    }
    (output_dir / "meta.json").write_text(
        json.dumps(fixture_meta, indent=2, ensure_ascii=False))

    print(f"[fixture] 完成: ref_tokens={ref_tokens}", file=sys.stderr, flush=True)
    return fixture_meta


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="生成 PlluFullSimTop RTL 仿真的初始化数据和 Python sim 参考")
    parser.add_argument("--model-id", required=True,
                        help="HuggingFace 模型 ID 或 'tiny'")
    parser.add_argument("--prompt", required=True)
    parser.add_argument("--max-tokens", type=int, default=3)
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--chat", action="store_true")
    args = parser.parse_args()
    prepare_fixture(args.model_id, args.output_dir, args.prompt,
                    args.max_tokens, args.chat)
