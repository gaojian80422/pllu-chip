"""ONNX 前端测试 — 使用合成的小型 Transformer ONNX 模型

测试范围:
  - detect_model_config(): 从权重名称推断层数/维度
  - generate_pllu_high_ir(): 生成包含正确 ops 的 IR 文本
  - import_model(): 完整导入流程
  - 与 compile_pipeline 的端到端集成
"""

import tempfile
from pathlib import Path

import numpy as np
import onnx
import pytest
from onnx import TensorProto, helper, numpy_helper


# ============================================================
# 辅助函数：生成合成的 Transformer ONNX 模型
# ============================================================

def _make_tiny_transformer_onnx(
    path: Path,
    num_layers: int = 2,
    hidden_dim: int = 32,
    num_heads: int = 4,
    ffn_dim: int = 64,
):
    """生成包含正确命名权重的最小 Transformer ONNX 模型

    图结构仅是一个恒等节点（Identity），权重通过 initializer 携带。
    这足够验证 OnnxImporter 的模式匹配逻辑，而不需要构造完整的计算图。

    参数:
        path:       保存路径
        num_layers: Transformer 层数
        hidden_dim: 隐层维度
        num_heads:  注意力头数
        ffn_dim:    FFN 中间维度
    """
    initializers = []

    # head_dim = hidden_dim / num_heads
    head_dim = hidden_dim // num_heads if num_heads > 0 else hidden_dim

    for i in range(num_layers):
        prefix = f"model.layers.{i}"

        # ------ Attention 权重 ------
        # q_proj: shape = [num_heads * head_dim, hidden_dim] = [hidden_dim, hidden_dim]
        q_w = numpy_helper.from_array(
            np.random.randn(hidden_dim, hidden_dim).astype(np.float32),
            name=f"{prefix}.self_attn.q_proj.weight",
        )
        # k_proj / v_proj：GQA 时 kv_heads < num_heads；这里用全量（MHA）
        k_w = numpy_helper.from_array(
            np.random.randn(hidden_dim, hidden_dim).astype(np.float32),
            name=f"{prefix}.self_attn.k_proj.weight",
        )
        v_w = numpy_helper.from_array(
            np.random.randn(hidden_dim, hidden_dim).astype(np.float32),
            name=f"{prefix}.self_attn.v_proj.weight",
        )
        o_w = numpy_helper.from_array(
            np.random.randn(hidden_dim, hidden_dim).astype(np.float32),
            name=f"{prefix}.self_attn.o_proj.weight",
        )
        initializers.extend([q_w, k_w, v_w, o_w])

        # ------ FFN 权重（SwiGLU: gate + up + down）------
        gate_w = numpy_helper.from_array(
            np.random.randn(ffn_dim, hidden_dim).astype(np.float32),
            name=f"{prefix}.mlp.gate_proj.weight",
        )
        up_w = numpy_helper.from_array(
            np.random.randn(ffn_dim, hidden_dim).astype(np.float32),
            name=f"{prefix}.mlp.up_proj.weight",
        )
        down_w = numpy_helper.from_array(
            np.random.randn(hidden_dim, ffn_dim).astype(np.float32),
            name=f"{prefix}.mlp.down_proj.weight",
        )
        initializers.extend([gate_w, up_w, down_w])

    # 简单的恒等图：input → Identity → output
    X = helper.make_tensor_value_info("input", TensorProto.FLOAT, [1, hidden_dim])
    Y = helper.make_tensor_value_info("output", TensorProto.FLOAT, [1, hidden_dim])
    identity_node = helper.make_node("Identity", ["input"], ["output"])
    graph = helper.make_graph(
        [identity_node], "test_transformer", [X], [Y], initializer=initializers
    )
    model = helper.make_model(
        graph, opset_imports=[helper.make_opsetid("", 23)]
    )
    onnx.save(model, str(path))


def _make_empty_onnx(path: Path):
    """生成无 initializer 的最小 ONNX 模型（用于边界测试）"""
    X = helper.make_tensor_value_info("input", TensorProto.FLOAT, [1, 8])
    Y = helper.make_tensor_value_info("output", TensorProto.FLOAT, [1, 8])
    node = helper.make_node("Identity", ["input"], ["output"])
    graph = helper.make_graph([node], "empty_model", [X], [Y])
    model = helper.make_model(
        graph, opset_imports=[helper.make_opsetid("", 23)]
    )
    onnx.save(model, str(path))


# ============================================================
# 测试类
# ============================================================

class TestOnnxImporterInit:
    """OnnxImporter.__init__: 初始化和基本属性"""

    def test_load_valid_model(self, tmp_path):
        """能正常加载合法的 ONNX 模型"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=1, hidden_dim=32)
        importer = OnnxImporter(path)
        assert importer.opset_version >= 23

    def test_file_not_found(self, tmp_path):
        """文件不存在时抛出 FileNotFoundError"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        with pytest.raises(FileNotFoundError, match="不存在"):
            OnnxImporter(tmp_path / "nonexistent.onnx")

    def test_opset_version(self, tmp_path):
        """opset_version 返回正确版本号"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=1, hidden_dim=16)
        importer = OnnxImporter(path)
        assert importer.opset_version == 23


class TestDetectModelConfig:
    """detect_model_config(): 从权重名称推断模型配置"""

    def test_num_layers(self, tmp_path):
        """正确推断层数"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=4, hidden_dim=64, ffn_dim=128)
        header = OnnxImporter(path).detect_model_config()
        assert header.num_layers == 4

    def test_hidden_dim(self, tmp_path):
        """正确推断 hidden_dim"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=64, ffn_dim=128)
        header = OnnxImporter(path).detect_model_config()
        assert header.hidden_dim == 64

    def test_ffn_dim(self, tmp_path):
        """正确推断 ffn_dim（gate_proj.weight 的输出维度）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32, ffn_dim=96)
        header = OnnxImporter(path).detect_model_config()
        assert header.ffn_dim == 96

    def test_head_dim_inferred(self, tmp_path):
        """能推断出合理的 head_dim（>0）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        # hidden_dim=64, num_heads=4 → head_dim=16
        _make_tiny_transformer_onnx(path, num_layers=1, hidden_dim=64, num_heads=4)
        header = OnnxImporter(path).detect_model_config()
        assert header.head_dim > 0

    def test_empty_model_defaults(self, tmp_path):
        """无 initializer 的模型返回全零配置（不崩溃）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "empty.onnx"
        _make_empty_onnx(path)
        header = OnnxImporter(path).detect_model_config()
        # 无权重时 num_layers 应为 0
        assert header.num_layers == 0

    def test_returns_compiler_header(self, tmp_path):
        """返回类型为 CompilerHeader"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.common.model import CompilerHeader

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        header = OnnxImporter(path).detect_model_config()
        assert isinstance(header, CompilerHeader)

    def test_multiple_layers_naming(self, tmp_path):
        """支持 model.layers.N. 命名格式（HuggingFace 标准）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=6, hidden_dim=32, ffn_dim=64)
        header = OnnxImporter(path).detect_model_config()
        assert header.num_layers == 6


class TestGeneratePlluHighIR:
    """generate_pllu_high_ir(): 生成的 IR 包含预期 ops"""

    def test_contains_gemm(self, tmp_path):
        """IR 中包含 pllu_high.gemm（投影操作）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)
        assert "pllu_high.gemm" in ir

    def test_contains_norm(self, tmp_path):
        """IR 中包含 rms_norm 或 layer_norm"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)
        assert "pllu_high.rms_norm" in ir or "pllu_high.layer_norm" in ir

    def test_contains_activation(self, tmp_path):
        """IR 中包含激活函数"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)
        assert "pllu_high.activation" in ir

    def test_contains_softmax(self, tmp_path):
        """IR 中包含 softmax（attention 计算）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)
        assert "pllu_high.softmax" in ir

    def test_contains_elementwise(self, tmp_path):
        """IR 中包含 elementwise（残差连接）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)
        assert "pllu_high.elementwise" in ir

    def test_contains_layer_loop(self, tmp_path):
        """IR 中包含 layer_loop（层循环）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=3, hidden_dim=32)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)
        assert "pllu_high.layer_loop" in ir

    def test_ir_is_func_wrapped(self, tmp_path):
        """IR 包含合法的 func.func 包装"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=1, hidden_dim=32)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)
        assert "func.func @" in ir
        assert ir.strip().endswith("}")

    def test_layer_count_in_ir(self, tmp_path):
        """IR 中的 layer_loop 参数与检测到的层数一致"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=5, hidden_dim=32)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)
        assert f"pllu_high.layer_loop {header.num_layers}" in ir


class TestImportModel:
    """import_model(): 完整导入流程"""

    def test_returns_tuple(self, tmp_path):
        """返回 (str, CompilerModel) 元组"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.common.model import CompilerModel

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        ir, model = OnnxImporter(path).import_model()
        assert isinstance(ir, str)
        assert isinstance(model, CompilerModel)

    def test_ir_nonempty(self, tmp_path):
        """返回的 IR 不为空"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        ir, _ = OnnxImporter(path).import_model()
        assert len(ir.strip()) > 0

    def test_model_header_populated(self, tmp_path):
        """CompilerModel.header 包含正确的层数和维度"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=3, hidden_dim=64, ffn_dim=128)
        _, model = OnnxImporter(path).import_model()
        assert model.header.num_layers == 3
        assert model.header.hidden_dim == 64
        assert model.header.ffn_dim == 128

    def test_model_layers_extracted(self, tmp_path):
        """CompilerModel.layers 包含正确数量的层"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        _, model = OnnxImporter(path).import_model()
        # 应有 2 个 Transformer 层的权重组
        assert len(model.layers) == 2

    def test_weight_blocks_nonempty(self, tmp_path):
        """每层至少包含一个权重 block"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=2, hidden_dim=32)
        _, model = OnnxImporter(path).import_model()
        for layer in model.layers:
            assert len(layer.blocks) > 0


class TestIRToLowering:
    """生成的 IR → lowering → ISA 编码（基本冒烟测试）"""

    def test_ir_can_be_lowered(self, tmp_path):
        """generate_pllu_high_ir() 输出能被 lower_high_to_low() 处理"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.lowering import lower_high_to_low

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=1, hidden_dim=32)
        importer = OnnxImporter(path)
        ir, _ = importer.import_model()

        # lower 不应抛出异常
        low_ir = lower_high_to_low(ir)
        assert "pllu_low." in low_ir

    def test_ir_can_be_encoded(self, tmp_path):
        """lowered IR 能被 ISA 编码器处理，返回非空指令列表"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.lowering import lower_high_to_low
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        path = tmp_path / "model.onnx"
        _make_tiny_transformer_onnx(path, num_layers=1, hidden_dim=32)
        importer = OnnxImporter(path)
        ir, _ = importer.import_model()

        low_ir = lower_high_to_low(ir)
        instructions = encode_pllu_low_ir(low_ir)
        assert len(instructions) > 0
        # 所有指令都是 32-bit 无符号整数
        for inst in instructions:
            assert isinstance(inst, int)
            assert 0 <= inst <= 0xFFFF_FFFF


class TestFullPipeline:
    """ONNX → PlluHigh IR → lower → encode → .pllu → 加载验证"""

    def test_full_pipeline_onnx_to_pllu(self, tmp_path):
        """ONNX → PlluHigh IR → lower → encode → .pllu → sim 加载"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        onnx_path = tmp_path / "model.onnx"
        pllu_path = tmp_path / "model.pllu"

        _make_tiny_transformer_onnx(onnx_path, num_layers=1, hidden_dim=32)
        importer = OnnxImporter(onnx_path)
        ir, _ = importer.import_model()

        # 编译为 .pllu
        model = compile_high_ir_to_pllu(ir, pllu_path)
        assert pllu_path.exists(), ".pllu 文件应已写出"
        assert len(model.programs) > 0
        assert len(model.programs[0].instructions) > 0

    def test_pllu_file_loadable(self, tmp_path):
        """生成的 .pllu 文件能被 sim.loader 正常加载"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu
        from sim.loader import PlluModelLoader

        onnx_path = tmp_path / "model.onnx"
        pllu_path = tmp_path / "model.pllu"

        _make_tiny_transformer_onnx(onnx_path, num_layers=1, hidden_dim=32)
        importer = OnnxImporter(onnx_path)
        ir, _ = importer.import_model()
        compile_high_ir_to_pllu(ir, pllu_path)

        # sim.loader 加载
        loaded = PlluModelLoader.load(pllu_path)
        assert len(loaded.programs) > 0
        assert len(loaded.programs[0].instructions) > 0

    def test_two_layer_model(self, tmp_path):
        """2 层模型能完整编译到 .pllu"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        onnx_path = tmp_path / "model.onnx"
        pllu_path = tmp_path / "model.pllu"

        _make_tiny_transformer_onnx(
            onnx_path, num_layers=2, hidden_dim=32, ffn_dim=64
        )
        importer = OnnxImporter(onnx_path)
        ir, _ = importer.import_model()
        model = compile_high_ir_to_pllu(ir, pllu_path)
        assert pllu_path.exists()
        assert len(model.programs[0].instructions) > 0
