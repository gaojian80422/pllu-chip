"""PyTorch 模型导入器 — 使用 torch-mlir 直接路径。

将 PyTorch 模型（nn.Module 实例或 .pt 文件路径）通过 torch-mlir
转换为 PlluHigh MLIR Module，再复用 TorchMlirImporter 完成后续处理。

依赖:
    - torch（可选，导入时延迟检查）
    - pllu_compiler.frontend.torch_mlir_importer.TorchMlirImporter

用法:
    from pllu_compiler.frontend.torch_importer import TorchImporter
    module, model = TorchImporter.import_model(my_pt_model)
"""

from pathlib import Path


class TorchImporter:
    """PyTorch 模型导入器（通过 torch-mlir 直接路径）"""

    @staticmethod
    def import_model(model_or_path) -> tuple:
        """导入 PyTorch 模型 via torch-mlir。

        参数:
            model_or_path: nn.Module 实例 或 .pt 文件路径（str / Path）

        返回:
            (pllu_high_module: ir.Module, model: CompilerModel)
            与 TorchMlirImporter.import_model() 返回格式完全一致

        抛出:
            ImportError: 未安装 torch 或 torch_mlir
            FileNotFoundError: .pt 文件不存在
        """
        try:
            import torch
        except ImportError as e:
            raise ImportError(
                "TorchImporter 需要 torch，请先执行: pip install torch"
            ) from e

        from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter

        # ---- 1. 加载模型 ----
        if isinstance(model_or_path, (str, Path)):
            pt_path = Path(model_or_path)
            if not pt_path.exists():
                raise FileNotFoundError(f".pt 文件不存在: {pt_path}")
            model = torch.load(str(pt_path), weights_only=False, map_location="cpu")
        else:
            model = model_or_path

        if not isinstance(model, torch.nn.Module):
            raise TypeError(
                f"model_or_path 必须是 torch.nn.Module 或 .pt 文件路径，"
                f"实际类型: {type(model)}"
            )

        # ---- 2. 推断隐藏层维度，构造示例输入 ----
        hidden_size = _infer_hidden_size(model)
        sample = torch.randn(1, hidden_size)

        # ---- 3. 通过 TorchMlirImporter 转换 ----
        return TorchMlirImporter(model, sample).import_model()


def _infer_hidden_size(model) -> int:
    """从模型结构推断隐藏层维度。

    依次尝试：
      1. model.config.hidden_size（HuggingFace 风格）
      2. 第一个 nn.Linear 的 in_features
      3. 回退默认值 64
    """
    config = getattr(model, "config", None)
    if config is not None and hasattr(config, "hidden_size"):
        return config.hidden_size
    import torch.nn as nn
    for m in model.modules():
        if isinstance(m, nn.Linear):
            return m.in_features
    return 64
