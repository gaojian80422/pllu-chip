"""E2E 模型回归测试: 编译 + 推理 + CPU 参考对比。

每个测试用例: 完整 compile_hf → generate → CPU 参考 → token 对比。
所有编译使用 tmp_path，不使用任何缓存。

运行:
    unset PYTHONPATH && source compiler/.venv311/bin/activate
    python -m pytest compiler/tests/pytest/test_e2e_model_regression.py -v -m e2e --timeout=1200

模型矩阵:
    Qwen2.5-0.5B           (qwen2,    hidden=896,  heads=14, kv=2)
    Qwen2.5-0.5B-Instruct  (qwen2,    hidden=896,  heads=14, kv=2)
    SmolLM2-135M-Instruct   (llama,    hidden=576,  heads=9,  kv=3)
    SmolLM2-360M-Instruct   (llama,    hidden=960,  heads=15, kv=5)
    Pythia-70m               (gpt_neox, hidden=512,  heads=8,  kv=8)
    TinyLlama-1.1B-Chat     (llama,    hidden=2048, heads=32, kv=4)
"""
import sys
from pathlib import Path

import pytest

_PROJECT_ROOT = Path(__file__).resolve().parent.parent.parent.parent
if str(_PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(_PROJECT_ROOT))


def _has_deps():
    """检查 torch + torch-mlir + transformers 是否可用。"""
    try:
        import torch          # noqa: F401
        import torch_mlir     # noqa: F401
        import transformers   # noqa: F401
        return True
    except ImportError:
        return False


def _compile_model(model_id: str, output_dir: Path):
    """编译 HuggingFace 模型到 output_dir (无缓存)。"""
    from scripts.compile_model import compile_hf
    compile_hf(model_id, output_dir, verify_target="sim")


def _pllu_generate(model_dir: Path, prompt: str, max_tokens: int,
                   tokenizer_name: str, chat: bool = False) -> list[int]:
    """运行 PLLU 仿真器推理。"""
    from scripts.run_inference import generate
    return generate(
        model_dir=str(model_dir),
        prompt=prompt,
        max_tokens=max_tokens,
        tokenizer_name=tokenizer_name,
        verbose=False,
        chat=chat,
    )


def _cpu_generate(model_id: str, prompt: str, max_tokens: int,
                  chat: bool = False,
                  mode: str = "generate",
                  dtype: str = "float16") -> list[int]:
    """运行 CPU 参考推理。

    mode:
      - "generate": HuggingFace generate()，保留历史 E2E 基线
      - "raw_greedy": 逐步 forward + argmax，严格对齐 PLLU 采样语义
    dtype:
      - "float16" / "float32"
    """
    import torch
    from transformers import AutoModelForCausalLM, AutoTokenizer

    dtype_map = {
        "float16": torch.float16,
        "float32": torch.float32,
    }
    if mode not in {"generate", "raw_greedy"}:
        raise ValueError(f"unsupported cpu reference mode: {mode}")
    if dtype not in dtype_map:
        raise ValueError(f"unsupported cpu reference dtype: {dtype}")

    tokenizer = AutoTokenizer.from_pretrained(model_id)
    model = AutoModelForCausalLM.from_pretrained(
        model_id, dtype=dtype_map[dtype],
        attn_implementation="eager",
    ).cpu().eval()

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
        input_ids = torch.tensor(
            [tokenizer.encode(prompt)], dtype=torch.long)

    if mode == "generate":
        attention_mask = torch.ones_like(input_ids)
        num_prompt = input_ids.shape[1]
        with torch.no_grad():
            # repetition_penalty=1.0 禁用重复惩罚：PLLU 只实现 raw greedy，
            # 不实现 generation_config 中的应用层行为。
            outputs = model.generate(
                input_ids,
                attention_mask=attention_mask,
                max_new_tokens=max_tokens,
                do_sample=False,
                temperature=1.0,
                repetition_penalty=1.0,
                pad_token_id=tokenizer.eos_token_id,
            )
        return outputs[0][num_prompt:].tolist()

    # raw_greedy: 对齐 PLLU 的逐步 logits→argmax 采样语义。
    generated: list[int] = []
    with torch.no_grad():
        for _ in range(max_tokens):
            attention_mask = torch.ones_like(input_ids)
            outputs = model(input_ids=input_ids, attention_mask=attention_mask)
            next_token = int(outputs.logits[0, -1].argmax())
            generated.append(next_token)
            next_ids = torch.tensor([[next_token]], dtype=torch.long)
            input_ids = torch.cat([input_ids, next_ids], dim=1)
    return generated


def _run_e2e(model_id: str, prompt: str, max_tokens: int,
             tmp_path: Path, chat: bool = False,
             min_match_ratio: float = 1.0,
             cpu_mode: str = "generate",
             cpu_dtype: str = "float16"):
    """完整 E2E 流程: 编译 → PLLU 推理 → CPU 参考 → 对比。

    Args:
        model_id: HuggingFace 模型 ID
        prompt: 提示词
        max_tokens: 生成的最大 token 数
        tmp_path: 编译输出目录 (每次全新)
        chat: 是否使用 chat 模板
        min_match_ratio: 最低匹配率 (1.0 = 100%)
        cpu_mode: CPU 参考模式，generate/raw_greedy
        cpu_dtype: CPU 参考权重 dtype，float16/float32

    Returns:
        (cpu_ids, pllu_ids, match_count, total) 元组
    """
    output_dir = tmp_path / "compiled"
    output_dir.mkdir(parents=True, exist_ok=True)

    # 1. 编译 (从头编译，无缓存)
    print(f"\n[E2E] 编译模型: {model_id}")
    _compile_model(model_id, output_dir)

    # 2. PLLU 推理
    print(f"[E2E] PLLU 推理: prompt='{prompt}', max_tokens={max_tokens}")
    pllu_ids = _pllu_generate(
        output_dir, prompt, max_tokens,
        tokenizer_name=model_id, chat=chat)

    # 3. CPU 参考推理
    print(f"[E2E] CPU 参考推理")
    cpu_ids = _cpu_generate(
        model_id, prompt, max_tokens, chat=chat,
        mode=cpu_mode, dtype=cpu_dtype)

    # 4. 对比
    total = max(len(cpu_ids), len(pllu_ids))
    match_count = sum(
        1 for i in range(min(len(cpu_ids), len(pllu_ids)))
        if cpu_ids[i] == pllu_ids[i]
    )
    match_ratio = match_count / total if total > 0 else 0

    print(f"[E2E] 结果: CPU={cpu_ids}, PLLU={pllu_ids}")
    print(f"[E2E] 匹配: {match_count}/{total} ({match_ratio:.0%})")

    assert match_ratio >= min_match_ratio, (
        f"{model_id} E2E 匹配率 {match_ratio:.0%} < {min_match_ratio:.0%}. "
        f"CPU={cpu_ids}, PLLU={pllu_ids}"
    )
    return cpu_ids, pllu_ids, match_count, total


# ============================================================
# 测试用例
# ============================================================

_skip_no_deps = pytest.mark.skipif(
    not _has_deps(), reason="需要 torch + torch-mlir + transformers")


@pytest.mark.e2e
@_skip_no_deps
class TestQwen25_05B:
    """Qwen2.5-0.5B (qwen2 架构, hidden=896, heads=14/2)"""

    MODEL_ID = "Qwen/Qwen2.5-0.5B"
    PROMPT = "1+1="
    MAX_TOKENS = 3

    def test_e2e_inference(self, tmp_path):
        cpu_ids, pllu_ids, match, total = _run_e2e(
            self.MODEL_ID, self.PROMPT, self.MAX_TOKENS, tmp_path,
            cpu_mode="raw_greedy", cpu_dtype="float32")
        assert match == total


@pytest.mark.e2e
@_skip_no_deps
class TestQwen25_05B_Instruct:
    """Qwen2.5-0.5B-Instruct (qwen2 架构, 短 prompt 稳定回归)"""

    MODEL_ID = "Qwen/Qwen2.5-0.5B-Instruct"
    PROMPT = "1+1="
    MAX_TOKENS = 3

    def test_e2e_inference(self, tmp_path):
        cpu_ids, pllu_ids, match, total = _run_e2e(
            self.MODEL_ID, self.PROMPT, self.MAX_TOKENS, tmp_path,
            cpu_mode="raw_greedy", cpu_dtype="float32")
        assert match == total


@pytest.mark.e2e
@pytest.mark.slow
@_skip_no_deps
class TestQwen25_05B_Instruct_LongChat:
    """Qwen2.5-0.5B-Instruct 长 chat prompt 严格回归。"""

    MODEL_ID = "Qwen/Qwen2.5-0.5B-Instruct"
    PROMPT = "What is 1+1?"
    MAX_TOKENS = 3

    def test_e2e_inference(self, tmp_path):
        cpu_ids, pllu_ids, match, total = _run_e2e(
            self.MODEL_ID, self.PROMPT, self.MAX_TOKENS, tmp_path,
            chat=True, cpu_mode="raw_greedy", cpu_dtype="float32")
        assert match == total


@pytest.mark.e2e
@_skip_no_deps
class TestSmolLM2_135M:
    """SmolLM2-135M-Instruct (llama 架构, hidden=576, heads=9/3)"""

    MODEL_ID = "HuggingFaceTB/SmolLM2-135M-Instruct"
    PROMPT = "The capital of France is"
    MAX_TOKENS = 3

    def test_e2e_inference(self, tmp_path):
        cpu_ids, pllu_ids, match, total = _run_e2e(
            self.MODEL_ID, self.PROMPT, self.MAX_TOKENS, tmp_path,
            cpu_mode="raw_greedy", cpu_dtype="float32")
        assert match == total


@pytest.mark.e2e
@_skip_no_deps
class TestSmolLM2_360M:
    """SmolLM2-360M-Instruct (llama 架构, hidden=960, heads=15/5)"""

    MODEL_ID = "HuggingFaceTB/SmolLM2-360M-Instruct"
    PROMPT = "Hello, my name is"
    MAX_TOKENS = 3

    def test_e2e_inference(self, tmp_path):
        cpu_ids, pllu_ids, match, total = _run_e2e(
            self.MODEL_ID, self.PROMPT, self.MAX_TOKENS, tmp_path,
            cpu_mode="raw_greedy", cpu_dtype="float32")
        assert match == total


@pytest.mark.e2e
@_skip_no_deps
class TestPythia70m:
    """Pythia-70m (gpt_neox 架构, hidden=512, heads=8/8, 默认 parallel residual)"""

    MODEL_ID = "EleutherAI/pythia-70m"
    PROMPT = "The capital of France is"
    MAX_TOKENS = 3

    def test_e2e_inference(self, tmp_path):
        cpu_ids, pllu_ids, match, total = _run_e2e(
            self.MODEL_ID, self.PROMPT, self.MAX_TOKENS, tmp_path,
            cpu_mode="raw_greedy", cpu_dtype="float32")
        assert match == total


@pytest.mark.e2e
@_skip_no_deps
class TestTinyLlama:
    """TinyLlama-1.1B-Chat (llama 架构, hidden=2048, heads=32/4)"""

    MODEL_ID = "TinyLlama/TinyLlama-1.1B-Chat-v1.0"
    PROMPT = "What is the meaning of life?"
    MAX_TOKENS = 3

    def test_e2e_inference(self, tmp_path):
        _run_e2e(
            self.MODEL_ID, self.PROMPT, self.MAX_TOKENS, tmp_path,
            chat=True, min_match_ratio=0.5)
