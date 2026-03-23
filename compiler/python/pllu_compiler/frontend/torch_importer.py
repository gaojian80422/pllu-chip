"""PyTorch → ONNX → PlluHigh IR

将 PyTorch 模型（nn.Module 实例或 .pt 文件路径）通过 torch.onnx.export
转换为临时 ONNX 文件，再复用 OnnxImporter 完成后续处理。

依赖:
    - torch（可选，导入时延迟检查）
    - pllu_compiler.frontend.onnx_importer.OnnxImporter

用法:
    from pllu_compiler.frontend.torch_importer import TorchImporter
    ir, model = TorchImporter.import_model(my_pt_model)
"""

import tempfile
from pathlib import Path

from pllu_compiler.frontend.onnx_importer import OnnxImporter


class TorchImporter:
    """PyTorch 模型导入器（通过 ONNX 中转）"""

    @staticmethod
    def import_model(model_or_path, dummy_input=None) -> tuple:
        """PyTorch 模型 → ONNX → PlluHigh IR

        参数:
            model_or_path: nn.Module 实例 或 .pt 文件路径（str / Path）
            dummy_input:   用于 ONNX 导出的虚拟输入 tensor；
                           为 None 时自动生成 shape=(1, 16) 的随机整数 tensor

        返回:
            (ir: str, model: CompilerModel)
            与 OnnxImporter.import_model() 返回格式完全一致

        抛出:
            ImportError: 未安装 torch
            RuntimeError: ONNX 导出失败
        """
        # 延迟导入 torch，避免在无 torch 环境下导入本模块时崩溃
        try:
            import torch
        except ImportError as e:
            raise ImportError(
                "TorchImporter 需要 torch，请先执行: pip install torch"
            ) from e

        # ---- 1. 加载模型 ----
        if isinstance(model_or_path, (str, Path)):
            pt_path = Path(model_or_path)
            if not pt_path.exists():
                raise FileNotFoundError(f".pt 文件不存在: {pt_path}")
            # 加载保存的模型（权重字典或完整模型）
            loaded = torch.load(str(pt_path), map_location="cpu")
            if isinstance(loaded, torch.nn.Module):
                model = loaded
            else:
                raise ValueError(
                    f"加载的对象类型为 {type(loaded)}，期望 torch.nn.Module。"
                    "请确认 .pt 文件是通过 torch.save(model, path) 保存的完整模型。"
                )
        else:
            model = model_or_path

        if not isinstance(model, torch.nn.Module):
            raise TypeError(
                f"model_or_path 必须是 torch.nn.Module 或 .pt 文件路径，"
                f"实际类型: {type(model)}"
            )

        # ---- 2. 准备虚拟输入 ----
        if dummy_input is None:
            # 默认：batch_size=1, seq_len=16 的 token id 序列
            dummy_input = torch.randint(0, 100, (1, 16))

        # ---- 3. 导出为临时 ONNX ----
        with tempfile.NamedTemporaryFile(suffix=".onnx", delete=False) as f:
            onnx_path = Path(f.name)

        try:
            model.eval()
            with torch.no_grad():
                torch.onnx.export(
                    model,
                    dummy_input,
                    str(onnx_path),
                    opset_version=23,
                    input_names=["input_ids"],
                    output_names=["logits"],
                    dynamic_axes={
                        "input_ids": {0: "batch", 1: "seq_len"},
                        "logits":    {0: "batch", 1: "seq_len"},
                    },
                )

            # ---- 4. 复用 OnnxImporter ----
            importer = OnnxImporter(onnx_path)
            return importer.import_model()

        except Exception as e:
            raise RuntimeError(f"PyTorch → ONNX 导出失败: {e}") from e
        finally:
            # 无论成功或失败都清理临时文件
            onnx_path.unlink(missing_ok=True)
