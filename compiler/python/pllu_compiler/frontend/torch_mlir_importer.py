"""torch-mlir 前端: PyTorch nn.Module → PlluHigh MLIR Module + CompilerModel.

将 PyTorch 模型通过 torch-mlir 转换为 linalg-on-tensors IR，
再桥接到项目 MLIR context 并调用 linalg_to_pllu_high 生成 PlluHigh Module。
同时从模型 state_dict 提取权重，封装为 CompilerModel。

流程: PyTorch → torch-mlir → linalg IR → bridge MLIR context
      → linalg_to_pllu_high → PlluHigh Module

依赖:
    - torch（延迟导入）
    - torch_mlir（延迟导入）
    - pllu_compiler.passes.linalg_to_pllu_high

用法:
    from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter
    importer = TorchMlirImporter(model, sample_input)
    pllu_module, compiler_model = importer.import_model()
"""

import re

import numpy as np
from mlir import ir
from pllu import register_pllu_dialects
from pllu_compiler.common.model import (
    CompilerHeader,
    CompilerLayerWeights,
    CompilerModel,
    CompilerWeightBlock,
)
from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high


def _bridge_mlir_contexts(torch_mlir_module) -> ir.Module:
    """将 torch-mlir 产出的 Module 序列化为文本，在项目 MLIR context 中重新解析。

    torch-mlir 使用自己的 MLIR context（内置 linalg/arith/math 等 dialect），
    而项目的 linalg_to_pllu_high 需要注册了 PlluHigh dialect 的 context。
    通过文本序列化-反序列化桥接两个 context。

    参数:
        torch_mlir_module: torch-mlir 产出的 MLIR Module 对象

    返回:
        在项目 MLIR context 中解析的 ir.Module
    """
    ir_text = str(torch_mlir_module)
    # 去除 dialect_resources 段（含内嵌权重二进制数据），
    # 权重由 _extract_weights 从 state_dict 单独提取
    resource_idx = ir_text.find("{-#")
    if resource_idx > 0:
        ir_text = ir_text[:resource_idx].rstrip() + "\n"
    with ir.Context() as ctx:
        ctx.allow_unregistered_dialects = True
        register_pllu_dialects(ctx)
        module = ir.Module.parse(ir_text, ctx)
    return module


def _get_transformer_decompositions() -> dict:
    """获取 SDPA 分解表，用于 torch-mlir export。

    torch.nn.functional.scaled_dot_product_attention 在 torch-mlir 中
    需要显式分解为基本的 matmul + softmax 操作。

    返回:
        分解表字典（可能为空，取决于 torch 版本）
    """
    import torch
    from torch._decomp import get_decompositions
    return get_decompositions([
        torch.ops.aten.scaled_dot_product_attention,
        torch.ops.aten._scaled_dot_product_flash_attention,
        torch.ops.aten._scaled_dot_product_efficient_attention,
    ])


# 层序号提取：匹配 "layers.N." 或 "model.layers.N."
_LAYER_PATTERN = re.compile(r"(?:model\.)?layers\.(\d+)\.")


class TorchMlirImporter:
    """torch-mlir 前端导入器

    将 PyTorch nn.Module 通过 torch-mlir 转换为 PlluHigh MLIR Module，
    同时提取模型配置和权重。

    与 TorchImporter（通过 ONNX 中转）不同，本类直接使用 torch-mlir
    的 FX graph export，产出更高质量的 linalg IR。
    """

    def __init__(self, model, sample_input, model_config: dict | None = None):
        """初始化导入器。

        参数:
            model:        PyTorch nn.Module 实例（需 eval 模式）
            sample_input: 模型前向推理的示例输入 tensor
            model_config: 可选的模型配置字典，覆盖自动检测。
                          包含 num_heads, num_kv_heads, head_dim,
                          max_seq_len, hidden_dim, num_pllus 等。
        """
        self.model = model
        self.sample_input = sample_input
        self._model_config_override = model_config

    def import_model(self) -> tuple[ir.Module, CompilerModel]:
        """主入口: PyTorch → linalg → PlluHigh Module + CompilerModel。

        流程:
            1. 通过 torch-mlir export_and_import 得到 linalg-on-tensors IR
            2. 桥接 MLIR context（torch-mlir context → 项目 context）
            3. linalg_to_pllu_high 转换为 PlluHigh Module
            4. 提取模型配置和权重

        返回:
            (pllu_high_module, compiler_model) 元组
            - pllu_high_module: 可传入 compile_high_module_to_pllu 的 MLIR Module
            - compiler_model: 包含 header 和权重的 CompilerModel

        抛出:
            ImportError: 未安装 torch 或 torch_mlir
        """
        import torch
        from torch_mlir.fx import export_and_import

        self.model.eval()
        decomp = _get_transformer_decompositions()
        with torch.no_grad():
            linalg_module = export_and_import(
                self.model,
                self.sample_input,
                output_type="linalg-on-tensors",
                decomposition_table=decomp,
            )

        project_module = _bridge_mlir_contexts(linalg_module)
        model_config = self._model_config_override or self._build_model_config()
        pllu_high_module = linalg_to_pllu_high(
            project_module, model_config=model_config)

        header = self._extract_config()
        weights = self._extract_weights()

        return pllu_high_module, CompilerModel(
            header=header,
            layers=weights,
            programs=[],
        )

    def _build_model_config(self) -> dict | None:
        """从模型 config 构建 attention pattern 匹配所需参数。

        读取 HuggingFace 风格的 config 对象，提取 attention 相关维度。
        若模型无 config 或无 num_attention_heads，返回 None。

        返回:
            包含 num_heads/num_kv_heads/head_dim/max_seq_len/hidden_dim 的 dict，
            或 None（无配置时）
        """
        config = getattr(self.model, "config", None)
        if config is None:
            return None
        num_heads = getattr(config, "num_attention_heads", 0)
        if num_heads == 0:
            return None
        hidden_size = getattr(config, "hidden_size", 0)
        num_pllus = 8 if hidden_size <= 128 else 64
        return {
            "model_name": getattr(config, "model_type", ""),
            "parallel_residual": bool(getattr(config, "use_parallel_residual", False)),
            "num_heads": num_heads,
            "num_kv_heads": getattr(config, "num_key_value_heads", num_heads),
            "head_dim": hidden_size // max(num_heads, 1),
            "max_seq_len": getattr(config, "max_position_embeddings", 2048),
            "hidden_dim": hidden_size,
            "ffn_dim": getattr(config, "intermediate_size", 0),
            "num_pllus": num_pllus,
        }

    def _extract_config(self) -> CompilerHeader:
        """从 nn.Module 的 config 属性提取模型配置。

        支持 HuggingFace 风格的 config 对象（如 LlamaConfig），
        自动检测 hidden_size, num_heads, ffn_dim 等参数。
        若模型没有 config 属性，返回空 CompilerHeader。

        返回:
            填充好的 CompilerHeader
        """
        config = getattr(self.model, "config", None)
        if config is not None:
            num_heads = getattr(config, "num_attention_heads", 0)
            hidden_size = getattr(config, "hidden_size", 0)
            safe_heads = max(num_heads, 1)
            head_dim = hidden_size // safe_heads
            return CompilerHeader(
                model_name=getattr(config, "model_type", "unknown"),
                num_layers=getattr(config, "num_hidden_layers", 0),
                hidden_dim=hidden_size,
                num_heads=num_heads,
                num_kv_heads=getattr(
                    config, "num_key_value_heads", num_heads,
                ),
                head_dim=head_dim,
                ffn_dim=getattr(config, "intermediate_size", 0),
                vocab_size=getattr(config, "vocab_size", 0),
                rope_dim=head_dim,
                max_seq_len=getattr(config, "max_position_embeddings", 2048),
            )
        return CompilerHeader()

    def _extract_weights(self) -> list[CompilerLayerWeights]:
        """从 state_dict() 提取权重，按层分组。

        权重转为 FP16 并按 Transformer 层号分组。
        非层级权重（如 embedding、lm_head）归入 layer_type=2 的特殊组。

        返回:
            CompilerLayerWeights 列表，按层序号排序
        """
        import torch

        state_dict = {
            k: v.detach().cpu()
            for k, v in self.model.state_dict().items()
        }

        layer_blocks: dict[int, list[CompilerWeightBlock]] = {}
        ungrouped: list[CompilerWeightBlock] = []

        for name, tensor in state_dict.items():
            match = _LAYER_PATTERN.search(name)
            data_fp16 = tensor.to(torch.float16).numpy()
            block = CompilerWeightBlock(
                name=name,
                shape=data_fp16.shape,
                scale_type=0,  # per-tensor
                scales=np.array([1.0], dtype=np.float16),
                data=data_fp16.view(np.uint8).flatten(),
            )
            if match:
                layer_idx = int(match.group(1))
                layer_blocks.setdefault(layer_idx, []).append(block)
            else:
                ungrouped.append(block)

        layers: list[CompilerLayerWeights] = []
        for idx in sorted(layer_blocks.keys()):
            layers.append(
                CompilerLayerWeights(layer_type=0, blocks=layer_blocks[idx])
            )
        if ungrouped:
            layers.append(
                CompilerLayerWeights(layer_type=2, blocks=ungrouped)
            )
        return layers
