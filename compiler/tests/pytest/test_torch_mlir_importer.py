"""torch-mlir 前端集成测试。

测试 TorchMlirImporter 的三个核心功能:
1. PyTorch 模型 → PlluHigh Module 转换
2. state_dict 权重提取
3. 端到端管线（torch-mlir → PlluHigh → compile → .pllu）
"""

import pytest


def _has_torch_mlir():
    try:
        import torch_mlir  # noqa: F401
        return True
    except ImportError:
        return False


@pytest.mark.skipif(not _has_torch_mlir(), reason="torch-mlir not installed")
class TestTorchMlirImporter:
    """TorchMlirImporter 集成测试"""

    def test_linear_model_import(self):
        """最小模型: Linear → PlluHigh Module + CompilerModel"""
        import torch
        from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter

        model = torch.nn.Linear(64, 64, bias=False).eval()
        x = torch.randn(1, 64)
        importer = TorchMlirImporter(model, x)
        high_module, compiler_model = importer.import_model()

        # PlluHigh Module 应包含 gemm op
        assert high_module is not None
        module_ir = str(high_module)
        assert "pllu_high.gemm" in module_ir

        # CompilerModel header 应存在（简单 Linear 无 config，故为空 header）
        assert compiler_model.header is not None

    def test_weight_extraction(self):
        """state_dict 权重正确提取为 CompilerLayerWeights"""
        import torch
        from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter

        model = torch.nn.Linear(64, 32, bias=False).eval()
        x = torch.randn(1, 64)
        importer = TorchMlirImporter(model, x)
        _, compiler_model = importer.import_model()

        # 至少提取出 1 个权重块（Linear.weight）
        total_blocks = sum(len(layer.blocks) for layer in compiler_model.layers)
        assert total_blocks >= 1, "应至少提取 1 个权重块"

        # 权重块数据有效
        block = compiler_model.layers[0].blocks[0]
        assert block.name == "weight"
        assert block.shape == (32, 64)
        assert len(block.data) > 0
        assert block.scales.dtype.name == "float16"

    def test_full_pipeline_to_pllu(self):
        """端到端: torch-mlir → PlluHigh → compile → .pllu 文件"""
        import torch
        import tempfile
        from pathlib import Path
        from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_module_to_pllu

        model = torch.nn.Linear(64, 64, bias=False).eval()
        x = torch.randn(1, 64)
        importer = TorchMlirImporter(model, x)
        high_module, _ = importer.import_model()

        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "test.pllu"
            result = compile_high_module_to_pllu(high_module, out)

            # 应产出至少 1 个程序，包含指令
            assert len(result.programs) > 0
            assert len(result.programs[0].instructions) > 0
            # .pllu 文件应已写出
            assert out.exists()


def test_model_config_passed_to_linalg_to_pllu_high():
    """import_model 将 model_config 传递给 linalg_to_pllu_high"""
    from unittest.mock import patch
    from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter
    import torch

    class TinyModel(torch.nn.Module):
        def __init__(self):
            super().__init__()
            self.linear = torch.nn.Linear(64, 64, bias=False)
        def forward(self, x):
            return self.linear(x)

    model = TinyModel()
    model.config = type("Cfg", (), {
        "num_attention_heads": 4,
        "num_key_value_heads": 2,
        "hidden_size": 64,
        "max_position_embeddings": 128,
    })()
    x = torch.randn(1, 64)
    importer = TorchMlirImporter(model, x)

    with patch("pllu_compiler.frontend.torch_mlir_importer.linalg_to_pllu_high") as mock_l2p:
        mock_l2p.return_value = None
        try:
            importer.import_model()
        except Exception:
            pass
        assert mock_l2p.called
        _, kwargs = mock_l2p.call_args
        assert "model_config" in kwargs
        assert kwargs["model_config"]["num_pllus"] == 8
