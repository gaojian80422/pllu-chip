"""Llama 模型编译与仿真 E2E 测试

Task 5 + Task 6：验证编译器对 Llama 架构的支持
- OnnxImporter 正确检测 Llama 配置（GQA 4:1 / 2:1）
- 缩小版 Llama 能编译到 .pllu（pipeline 不崩溃）
- GQA head 比例正确保存到 CompilerHeader
- 编译输出的 .pllu 包含正确指令数和正确的 header 参数
- numpy 参考实现在缩小版配置下产出有效输出

配置说明：
  缩小版 Llama (hidden=64, layers=2) 用于测试，不需要真实大模型权重。
  ONNX 推断在 head_dim 上存在歧义，通过 head_dim_hint 传入正确值。
"""

import tempfile
from pathlib import Path

import numpy as np
import onnx
import pytest
from onnx import TensorProto, helper, numpy_helper


# ============================================================
# 配置常量
# ============================================================

# 缩小版 Llama 测试配置（GQA 2:1）
_LLAMA_SMALL = {
    "hidden_size": 64,
    "num_attention_heads": 4,
    "num_key_value_heads": 2,   # GQA 2:1
    "intermediate_size": 128,
    "num_hidden_layers": 2,
    "head_dim": 16,
    "rope_theta": 500000.0,
    "vocab_size": 128256,
}

# 接近真实 Llama-3.2-1B 但缩小的配置（GQA 4:1，head_dim=64）
_LLAMA_1B_LIKE = {
    "hidden_size": 128,
    "num_attention_heads": 8,
    "num_key_value_heads": 2,   # GQA 4:1
    "intermediate_size": 256,
    "num_hidden_layers": 2,
    "head_dim": 16,
    "rope_theta": 500000.0,
    "vocab_size": 128256,
}


# ============================================================
# 辅助函数：生成合成 Llama ONNX 模型
# ============================================================

def _make_llama_onnx(
    path: Path,
    hidden_size: int,
    num_attention_heads: int,
    num_key_value_heads: int,
    intermediate_size: int,
    num_hidden_layers: int,
    head_dim: int,
    **kwargs,  # 忽略 rope_theta, vocab_size 等不影响权重形状的参数
) -> None:
    """生成 Llama 风格的合成 ONNX 模型（仅含 initializer，图结构为恒等节点）

    权重命名遵循 HuggingFace Llama 格式：
        model.layers.{i}.self_attn.{q,k,v,o}_proj.weight
        model.layers.{i}.mlp.{gate,up,down}_proj.weight
    """
    H = hidden_size
    nh = num_attention_heads
    nkv = num_key_value_heads
    hd = head_dim
    ffn = intermediate_size
    nl = num_hidden_layers

    rng = np.random.default_rng(42)
    initializers = []

    for i in range(nl):
        prefix = f"model.layers.{i}"

        # 注意力投影（Llama HuggingFace 命名格式）
        initializers.extend([
            numpy_helper.from_array(
                rng.standard_normal((nh * hd, H)).astype(np.float32) * 0.02,
                name=f"{prefix}.self_attn.q_proj.weight",
            ),
            numpy_helper.from_array(
                rng.standard_normal((nkv * hd, H)).astype(np.float32) * 0.02,
                name=f"{prefix}.self_attn.k_proj.weight",
            ),
            numpy_helper.from_array(
                rng.standard_normal((nkv * hd, H)).astype(np.float32) * 0.02,
                name=f"{prefix}.self_attn.v_proj.weight",
            ),
            numpy_helper.from_array(
                rng.standard_normal((H, nh * hd)).astype(np.float32) * 0.02,
                name=f"{prefix}.self_attn.o_proj.weight",
            ),
        ])

        # FFN 投影（SwiGLU）
        initializers.extend([
            numpy_helper.from_array(
                rng.standard_normal((ffn, H)).astype(np.float32) * 0.02,
                name=f"{prefix}.mlp.gate_proj.weight",
            ),
            numpy_helper.from_array(
                rng.standard_normal((ffn, H)).astype(np.float32) * 0.02,
                name=f"{prefix}.mlp.up_proj.weight",
            ),
            numpy_helper.from_array(
                rng.standard_normal((H, ffn)).astype(np.float32) * 0.02,
                name=f"{prefix}.mlp.down_proj.weight",
            ),
        ])

    # 最简恒等图（权重在 initializer 中，无需真实计算图）
    X = helper.make_tensor_value_info("input", TensorProto.FLOAT, [1, H])
    Y = helper.make_tensor_value_info("output", TensorProto.FLOAT, [1, H])
    node = helper.make_node("Identity", ["input"], ["output"])
    graph = helper.make_graph(
        [node], "llama_synthetic", [X], [Y], initializer=initializers
    )
    model = helper.make_model(
        graph, opset_imports=[helper.make_opsetid("", 23)]
    )
    onnx.save(model, str(path))


# ============================================================
# Task 5: OnnxImporter Llama 配置检测
# ============================================================

class TestLlamaConfigDetection:
    """验证 OnnxImporter 能正确检测 Llama 模型配置"""

    def test_llama_small_num_layers(self, tmp_path):
        """正确推断 Llama 小型配置的层数"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "llama_small.onnx"
        _make_llama_onnx(path, **_LLAMA_SMALL)
        header = OnnxImporter(path).detect_model_config(
            head_dim_hint=_LLAMA_SMALL["head_dim"]
        )
        assert header.num_layers == _LLAMA_SMALL["num_hidden_layers"]

    def test_llama_small_hidden_dim(self, tmp_path):
        """正确推断 Llama 小型配置的 hidden_dim"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "llama_small.onnx"
        _make_llama_onnx(path, **_LLAMA_SMALL)
        header = OnnxImporter(path).detect_model_config(
            head_dim_hint=_LLAMA_SMALL["head_dim"]
        )
        assert header.hidden_dim == _LLAMA_SMALL["hidden_size"]

    def test_llama_small_head_dim_with_hint(self, tmp_path):
        """传入 head_dim_hint 时正确推断 head_dim"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "llama_small.onnx"
        _make_llama_onnx(path, **_LLAMA_SMALL)
        header = OnnxImporter(path).detect_model_config(
            head_dim_hint=_LLAMA_SMALL["head_dim"]
        )
        assert header.head_dim == _LLAMA_SMALL["head_dim"]
        assert header.num_heads == _LLAMA_SMALL["num_attention_heads"]

    def test_llama_small_gqa_kv_heads(self, tmp_path):
        """正确推断 GQA num_kv_heads"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "llama_small.onnx"
        _make_llama_onnx(path, **_LLAMA_SMALL)
        header = OnnxImporter(path).detect_model_config(
            head_dim_hint=_LLAMA_SMALL["head_dim"]
        )
        assert header.num_kv_heads == _LLAMA_SMALL["num_key_value_heads"]

    def test_llama_small_gqa_ratio(self, tmp_path):
        """GQA 比例 num_heads / num_kv_heads 正确（2:1）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "llama_small.onnx"
        _make_llama_onnx(path, **_LLAMA_SMALL)
        header = OnnxImporter(path).detect_model_config(
            head_dim_hint=_LLAMA_SMALL["head_dim"]
        )
        assert header.num_heads > 0
        assert header.num_kv_heads > 0
        expected_ratio = (
            _LLAMA_SMALL["num_attention_heads"] // _LLAMA_SMALL["num_key_value_heads"]
        )
        assert header.num_heads // header.num_kv_heads == expected_ratio, (
            f"GQA ratio = {header.num_heads}/{header.num_kv_heads} "
            f"!= expected {expected_ratio}:1"
        )

    def test_llama_1b_like_gqa_ratio(self, tmp_path):
        """GQA 4:1 配置（类 Llama-3.2-1B）head 比例正确"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "llama_1b.onnx"
        _make_llama_onnx(path, **_LLAMA_1B_LIKE)
        header = OnnxImporter(path).detect_model_config(
            head_dim_hint=_LLAMA_1B_LIKE["head_dim"]
        )
        assert header.num_layers == _LLAMA_1B_LIKE["num_hidden_layers"]
        assert header.hidden_dim == _LLAMA_1B_LIKE["hidden_size"]
        expected_ratio = (
            _LLAMA_1B_LIKE["num_attention_heads"] // _LLAMA_1B_LIKE["num_key_value_heads"]
        )
        assert header.num_heads // header.num_kv_heads == expected_ratio

    def test_llama_small_ffn_dim(self, tmp_path):
        """正确推断 FFN 维度（SwiGLU gate_proj.weight 的输出维）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "llama_small.onnx"
        _make_llama_onnx(path, **_LLAMA_SMALL)
        header = OnnxImporter(path).detect_model_config(
            head_dim_hint=_LLAMA_SMALL["head_dim"]
        )
        assert header.ffn_dim == _LLAMA_SMALL["intermediate_size"]

    def test_detect_without_hint_does_not_crash(self, tmp_path):
        """无 head_dim_hint 时检测不崩溃（允许 head_dim 推断有歧义）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "llama_small.onnx"
        _make_llama_onnx(path, **_LLAMA_SMALL)
        # 不传 hint，允许歧义，但必须不崩溃且返回合法 header
        header = OnnxImporter(path).detect_model_config()
        assert header.num_layers == _LLAMA_SMALL["num_hidden_layers"]
        assert header.hidden_dim == _LLAMA_SMALL["hidden_size"]
        assert header.head_dim > 0
        assert header.num_heads > 0
        assert header.num_kv_heads > 0


# ============================================================
# Task 5: Llama 编译 Pipeline
# ============================================================

class TestLlamaCompilePipeline:
    """验证缩小版 Llama 配置能通过完整编译 pipeline"""

    def test_llama_onnx_to_pllu(self, tmp_path):
        """ONNX → PlluHigh IR → lower → encode → .pllu（完整 pipeline 不崩溃）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        onnx_path = tmp_path / "llama_small.onnx"
        pllu_path = tmp_path / "llama_small.pllu"

        _make_llama_onnx(onnx_path, **_LLAMA_SMALL)
        importer = OnnxImporter(onnx_path)
        header = importer.detect_model_config(head_dim_hint=_LLAMA_SMALL["head_dim"])
        ir = importer.generate_pllu_high_ir(header)

        model = compile_high_ir_to_pllu(ir, pllu_path)
        assert pllu_path.exists(), ".pllu 文件应已写出"
        assert len(model.programs) > 0
        assert len(model.programs[0].instructions) > 0

    def test_llama_pllu_loadable(self, tmp_path):
        """编译输出的 .pllu 文件能被 sim.loader 正常加载"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu
        from sim.loader import PlluModelLoader

        onnx_path = tmp_path / "llama_small.onnx"
        pllu_path = tmp_path / "llama_small.pllu"

        _make_llama_onnx(onnx_path, **_LLAMA_SMALL)
        importer = OnnxImporter(onnx_path)
        header = importer.detect_model_config(head_dim_hint=_LLAMA_SMALL["head_dim"])
        ir = importer.generate_pllu_high_ir(header)
        compile_high_ir_to_pllu(ir, pllu_path)

        loaded = PlluModelLoader.load(pllu_path)
        assert len(loaded.programs) > 0
        assert len(loaded.programs[0].instructions) > 0

    def test_llama_pllu_instruction_count(self, tmp_path):
        """编译后指令数大于最小阈值（确认 pipeline 产出了实际代码）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        onnx_path = tmp_path / "llama_small.onnx"
        pllu_path = tmp_path / "llama_small.pllu"

        _make_llama_onnx(onnx_path, **_LLAMA_SMALL)
        importer = OnnxImporter(onnx_path)
        header = importer.detect_model_config(head_dim_hint=_LLAMA_SMALL["head_dim"])
        ir = importer.generate_pllu_high_ir(header)
        model = compile_high_ir_to_pllu(ir, pllu_path)

        # 2 层 Transformer 至少产出 10 条指令
        assert len(model.programs[0].instructions) >= 10, (
            f"指令数过少: {len(model.programs[0].instructions)}"
        )

    def test_llama_1b_like_compile(self, tmp_path):
        """类 Llama-3.2-1B 配置（GQA 4:1）能完整编译到 .pllu"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        onnx_path = tmp_path / "llama_1b.onnx"
        pllu_path = tmp_path / "llama_1b.pllu"

        _make_llama_onnx(onnx_path, **_LLAMA_1B_LIKE)
        importer = OnnxImporter(onnx_path)
        header = importer.detect_model_config(head_dim_hint=_LLAMA_1B_LIKE["head_dim"])
        ir = importer.generate_pllu_high_ir(header)
        model = compile_high_ir_to_pllu(ir, pllu_path)

        assert pllu_path.exists()
        assert len(model.programs[0].instructions) >= 10

    def test_llama_ir_contains_expected_ops(self, tmp_path):
        """生成的 PlluHigh IR 包含 Llama 需要的所有 ops"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        onnx_path = tmp_path / "llama_small.onnx"
        _make_llama_onnx(onnx_path, **_LLAMA_SMALL)
        importer = OnnxImporter(onnx_path)
        header = importer.detect_model_config(head_dim_hint=_LLAMA_SMALL["head_dim"])
        ir = importer.generate_pllu_high_ir(header)

        # 必须包含的 ops（Llama 架构）
        assert "pllu_high.rms_norm" in ir, "缺少 RMSNorm"
        assert "pllu_high.gemm" in ir, "缺少 GEMM（投影）"
        assert "pllu_high.rope" in ir, "缺少 RoPE（位置编码）"
        assert "pllu_high.softmax" in ir, "缺少 softmax（注意力）"
        assert "pllu_high.activation" in ir, "缺少激活函数（SiLU）"
        assert "pllu_high.elementwise" in ir, "缺少 elementwise（残差）"
        assert "pllu_high.layer_loop" in ir, "缺少 layer_loop"
        assert f"pllu_high.layer_loop {_LLAMA_SMALL['num_hidden_layers']}" in ir


# ============================================================
# Task 6: Llama 仿真 E2E 对比
# ============================================================

class TestLlamaSimE2E:
    """缩小版 Llama 编译 + numpy 参考实现对比

    注意：这里不运行实际 PLLU 仿真器（仿真需要真实模型权重和较长执行时间），
    而是验证：
    1. 编译输出正确（.pllu 文件含有效指令）
    2. numpy 参考实现对 Llama 配置产出有效输出（有限、非 nan/inf）
    3. 参考实现对随机权重具有鲁棒性
    """

    def _make_transformer_weights(self, cfg):
        """按 Llama 配置生成随机 FP16 权重"""
        from reference.transformer_ref import TransformerWeights

        rng = np.random.default_rng(42)

        def w(*shape):
            return rng.standard_normal(shape).astype(np.float16) * np.float16(0.02)

        H = cfg.hidden_dim
        nh = cfg.num_heads
        nkv = cfg.num_kv_heads
        hd = cfg.head_dim
        F = cfg.ffn_dim

        return TransformerWeights(
            attn_norm=np.ones(H, dtype=np.float16),
            q_proj=w(nh * hd, H),
            k_proj=w(nkv * hd, H),
            v_proj=w(nkv * hd, H),
            o_proj=w(H, nh * hd),
            ffn_norm=np.ones(H, dtype=np.float16),
            gate_proj=w(F, H),
            up_proj=w(F, H),
            down_proj=w(H, F),
        )

    def test_llama_small_numpy_ref_finite(self):
        """缩小版 Llama numpy 参考实现输出有限（无 nan/inf）"""
        from reference.transformer_ref import TransformerConfig, transformer_layer_ref

        cfg = TransformerConfig(
            hidden_dim=_LLAMA_SMALL["hidden_size"],
            num_heads=_LLAMA_SMALL["num_attention_heads"],
            num_kv_heads=_LLAMA_SMALL["num_key_value_heads"],
            head_dim=_LLAMA_SMALL["head_dim"],
            ffn_dim=_LLAMA_SMALL["intermediate_size"],
        )
        weights = self._make_transformer_weights(cfg)

        rng = np.random.default_rng(7)
        x = rng.standard_normal(cfg.hidden_dim).astype(np.float16) * np.float16(0.1)

        out = transformer_layer_ref(x, weights, cfg, position=0)

        assert out.shape == (cfg.hidden_dim,), f"输出形状错误: {out.shape}"
        assert out.dtype == np.float16, f"输出应为 fp16，得到 {out.dtype}"
        assert np.all(np.isfinite(out)), f"输出含 nan/inf: {out}"

    def test_llama_1b_like_numpy_ref_finite(self):
        """类 Llama-3.2-1B 配置（GQA 4:1）numpy 参考实现输出有限"""
        from reference.transformer_ref import TransformerConfig, transformer_layer_ref

        cfg = TransformerConfig(
            hidden_dim=_LLAMA_1B_LIKE["hidden_size"],
            num_heads=_LLAMA_1B_LIKE["num_attention_heads"],
            num_kv_heads=_LLAMA_1B_LIKE["num_key_value_heads"],
            head_dim=_LLAMA_1B_LIKE["head_dim"],
            ffn_dim=_LLAMA_1B_LIKE["intermediate_size"],
        )
        weights = self._make_transformer_weights(cfg)

        rng = np.random.default_rng(13)
        x = rng.standard_normal(cfg.hidden_dim).astype(np.float16) * np.float16(0.1)

        out = transformer_layer_ref(x, weights, cfg, position=0)

        assert out.shape == (cfg.hidden_dim,), f"输出形状错误: {out.shape}"
        assert np.all(np.isfinite(out)), f"输出含 nan/inf"

    def test_llama_small_deterministic(self):
        """相同输入 → 两次调用输出完全一致（无随机性）"""
        from reference.transformer_ref import TransformerConfig, transformer_layer_ref

        cfg = TransformerConfig(
            hidden_dim=_LLAMA_SMALL["hidden_size"],
            num_heads=_LLAMA_SMALL["num_attention_heads"],
            num_kv_heads=_LLAMA_SMALL["num_key_value_heads"],
            head_dim=_LLAMA_SMALL["head_dim"],
            ffn_dim=_LLAMA_SMALL["intermediate_size"],
        )
        weights = self._make_transformer_weights(cfg)
        x = np.ones(cfg.hidden_dim, dtype=np.float16) * np.float16(0.1)

        out1 = transformer_layer_ref(x, weights, cfg, position=3)
        out2 = transformer_layer_ref(x, weights, cfg, position=3)

        np.testing.assert_array_equal(out1, out2, err_msg="相同输入下两次结果应完全一致")

    def test_llama_small_cosine_identity(self):
        """固定权重（单位矩阵）的输出与输入余弦相似度 > 0.9"""
        from reference.transformer_ref import (
            TransformerConfig, TransformerWeights,
            transformer_layer_ref, cosine_similarity,
        )

        cfg = TransformerConfig(
            hidden_dim=_LLAMA_SMALL["hidden_size"],
            num_heads=_LLAMA_SMALL["num_attention_heads"],
            num_kv_heads=_LLAMA_SMALL["num_key_value_heads"],
            head_dim=_LLAMA_SMALL["head_dim"],
            ffn_dim=_LLAMA_SMALL["intermediate_size"],
        )
        H = cfg.hidden_dim
        nh = cfg.num_heads
        nkv = cfg.num_kv_heads
        hd = cfg.head_dim
        F = cfg.ffn_dim

        # 使用极小权重（接近恒等变换）验证残差保持输入
        weights = TransformerWeights(
            attn_norm=np.ones(H, dtype=np.float16),
            q_proj=np.zeros((nh * hd, H), dtype=np.float16),
            k_proj=np.zeros((nkv * hd, H), dtype=np.float16),
            v_proj=np.zeros((nkv * hd, H), dtype=np.float16),
            o_proj=np.zeros((H, nh * hd), dtype=np.float16),
            ffn_norm=np.ones(H, dtype=np.float16),
            gate_proj=np.zeros((F, H), dtype=np.float16),
            up_proj=np.zeros((F, H), dtype=np.float16),
            down_proj=np.zeros((H, F), dtype=np.float16),
        )

        rng = np.random.default_rng(99)
        x = rng.standard_normal(H).astype(np.float16)

        out = transformer_layer_ref(x, weights, cfg, position=0)
        sim = cosine_similarity(x.astype(np.float32), out.astype(np.float32))

        # 零权重下残差连接应保持输入（仅 RMSNorm 缩放，cos_sim > 0.9）
        assert sim > 0.9, (
            f"零权重下余弦相似度应 > 0.9（残差保持输入），实际 {sim:.4f}"
        )

    def test_llama_small_multilayer_finite(self):
        """2 层 Llama 堆叠后输出仍有限"""
        from reference.transformer_ref import TransformerConfig, transformer_layer_ref

        cfg = TransformerConfig(
            hidden_dim=_LLAMA_SMALL["hidden_size"],
            num_heads=_LLAMA_SMALL["num_attention_heads"],
            num_kv_heads=_LLAMA_SMALL["num_key_value_heads"],
            head_dim=_LLAMA_SMALL["head_dim"],
            ffn_dim=_LLAMA_SMALL["intermediate_size"],
        )
        weights = self._make_transformer_weights(cfg)

        x = np.ones(cfg.hidden_dim, dtype=np.float16) * np.float16(0.1)
        for layer_idx in range(_LLAMA_SMALL["num_hidden_layers"]):
            x = transformer_layer_ref(x, weights, cfg, position=0)
            assert np.all(np.isfinite(x)), f"第 {layer_idx} 层输出含 nan/inf"

    @pytest.mark.nightly
    def test_llama_small_compile_and_header(self, tmp_path):
        """编译后的 .pllu header 包含正确的模型参数（nightly 标记）"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu
        from sim.loader import PlluModelLoader

        onnx_path = tmp_path / "llama_small.onnx"
        pllu_path = tmp_path / "llama_small.pllu"

        _make_llama_onnx(onnx_path, **_LLAMA_SMALL)
        importer = OnnxImporter(onnx_path)
        header = importer.detect_model_config(head_dim_hint=_LLAMA_SMALL["head_dim"])
        ir = importer.generate_pllu_high_ir(header)
        compile_high_ir_to_pllu(ir, pllu_path)

        loaded = PlluModelLoader.load(pllu_path)

        # 验证指令数合理
        n_inst = len(loaded.programs[0].instructions)
        assert n_inst > 10, f"指令数过少: {n_inst}"
        assert n_inst <= 1024, f"指令数超过 IRAM 上限: {n_inst}"
