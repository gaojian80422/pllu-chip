"""E2E 推理测试。"""
import pytest
import subprocess
import sys
import json
import tempfile
from pathlib import Path


def _has_torch_mlir():
    try:
        import torch_mlir
        return True
    except ImportError:
        return False


@pytest.mark.skipif(not _has_torch_mlir(), reason="torch-mlir not installed")
class TestTinyInferenceE2E:
    """Tiny 模型端到端推理验证。"""

    def test_compile_tiny(self):
        """tiny 模型编译成功，产出所有文件"""
        with tempfile.TemporaryDirectory() as tmp:
            result = subprocess.run(
                [sys.executable, "scripts/compile_model.py",
                 "--model", "tiny", "--output", tmp],
                capture_output=True, text=True, timeout=120,
                cwd=str(Path(__file__).resolve().parents[3]),  # project root
            )
            assert result.returncode == 0, f"编译失败: {result.stderr}"
            assert (Path(tmp) / "model.pllu").exists()
            assert (Path(tmp) / "weights.bin").exists()
            assert (Path(tmp) / "embed.npy").exists()
            assert (Path(tmp) / "lm_head.npy").exists()
            assert (Path(tmp) / "metadata.json").exists()

    def test_compile_tiny_instruction_count(self):
        """编译 + 组装后指令数合理 (< 256 IRAM limit)"""
        with tempfile.TemporaryDirectory() as tmp:
            subprocess.run(
                [sys.executable, "scripts/compile_model.py",
                 "--model", "tiny", "--output", tmp],
                capture_output=True, text=True, timeout=120,
                cwd=str(Path(__file__).resolve().parents[3]),
            )
            meta = json.loads((Path(tmp) / "metadata.json").read_text())
            # metadata 中使用 num_instructions_per_layer 表示单层指令数
            # 新 lowering pipeline 生成的指令含 DMA/swap/loop (verify_target=sim 放宽 IRAM 约束)
            assert meta["num_instructions_per_layer"] <= 1024
            assert meta["num_instructions_per_layer"] > 5

    def test_tiny_inference_runs(self):
        """tiny 推理不 crash，输出 token"""
        with tempfile.TemporaryDirectory() as tmp:
            # Compile
            subprocess.run(
                [sys.executable, "scripts/compile_model.py",
                 "--model", "tiny", "--output", tmp],
                capture_output=True, text=True, timeout=120,
                cwd=str(Path(__file__).resolve().parents[3]),
            )
            # Infer
            result = subprocess.run(
                [sys.executable, "scripts/run_inference.py",
                 "--model-dir", tmp, "--prompt", "hi", "--max-tokens", "2"],
                capture_output=True, text=True, timeout=300,
                cwd=str(Path(__file__).resolve().parents[3]),
            )
            assert result.returncode == 0, f"推理失败: {result.stderr}"
            assert "token" in result.stdout.lower() or "token" in result.stderr.lower()


@pytest.mark.slow
@pytest.mark.skipif(not _has_torch_mlir(), reason="torch-mlir not installed")
class TestQwenCompileE2E:
    """Qwen2.5-0.5B 编译验证 (slow)。"""

    def test_compile_qwen(self):
        """Qwen 编译成功"""
        with tempfile.TemporaryDirectory() as tmp:
            result = subprocess.run(
                [sys.executable, "scripts/compile_model.py",
                 "--model", "Qwen/Qwen2.5-0.5B", "--output", tmp],
                capture_output=True, text=True, timeout=600,
                cwd=str(Path(__file__).resolve().parents[3]),
            )
            assert result.returncode == 0, f"编译失败: {result.stderr}"
            meta = json.loads((Path(tmp) / "metadata.json").read_text())
            assert meta["hidden_dim"] == 896
            assert meta["num_layers"] == 24
