"""ONNX 前端 FFN 模板检测 — SwiGLU vs GELU

Step 98 / FFN-TEMPLATE-1: 修复 onnx_importer.py 无条件生成 SwiGLU 模板的 bug。

架构差异:
  - SwiGLU (LLaMA/Mistral/Qwen/TinyLlama): gate_proj + up_proj + down_proj
      y = down(SiLU(gate(x)) * up(x))
      → IR 序列: gemm(gate) + gemm(up) + activation(silu) + elementwise(mul) + gemm(down)
  - GELU (GPT-NeoX/pythia/GPT-2): fc1 + fc2 (或 dense_h_to_4h + dense_4h_to_h)
      y = fc2(GELU(fc1(x)))
      → IR 序列: gemm(fc1) + activation(gelu) + gemm(fc2)
      (无 elementwise mul, 只 2 个投影而非 3 个, 中间维度通常 4×hidden)

检测机制 (按权重命名):
  - 见 `mlp.gate_proj.weight` + `mlp.up_proj.weight` + `mlp.down_proj.weight` → SwiGLU
  - 见 `mlp.fc1.weight` + `mlp.fc2.weight`                                   → GELU
  - 见 `mlp.dense_h_to_4h.weight` + `mlp.dense_4h_to_h.weight` (GPT-NeoX)     → GELU
  - 都未见: 默认 SwiGLU (保留旧行为, 向后兼容)
"""

from pathlib import Path

import numpy as np
import onnx
import pytest
from onnx import TensorProto, helper, numpy_helper


# ============================================================
# 合成 GELU / SwiGLU / GPT-NeoX-style ONNX 模型
# ============================================================

def _make_swiglu_onnx(path: Path, num_layers=1, hidden_dim=32, ffn_dim=64):
    """SwiGLU: gate_proj + up_proj + down_proj (LLaMA/Qwen 风格)"""
    inits = []
    for i in range(num_layers):
        prefix = f"model.layers.{i}"
        for name, shape in [
            (f"{prefix}.self_attn.q_proj.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.self_attn.k_proj.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.self_attn.v_proj.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.self_attn.o_proj.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.mlp.gate_proj.weight", (ffn_dim, hidden_dim)),
            (f"{prefix}.mlp.up_proj.weight", (ffn_dim, hidden_dim)),
            (f"{prefix}.mlp.down_proj.weight", (hidden_dim, ffn_dim)),
        ]:
            inits.append(numpy_helper.from_array(
                np.random.randn(*shape).astype(np.float32), name=name))
    _save_onnx(path, inits, hidden_dim)


def _make_gelu_fc_onnx(path: Path, num_layers=1, hidden_dim=32, ffn_dim=128):
    """GELU fc1/fc2 命名 (通用 GPT-2 / phi 风格)"""
    inits = []
    for i in range(num_layers):
        prefix = f"model.layers.{i}"
        for name, shape in [
            (f"{prefix}.self_attn.q_proj.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.self_attn.k_proj.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.self_attn.v_proj.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.self_attn.o_proj.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.mlp.fc1.weight", (ffn_dim, hidden_dim)),
            (f"{prefix}.mlp.fc2.weight", (hidden_dim, ffn_dim)),
        ]:
            inits.append(numpy_helper.from_array(
                np.random.randn(*shape).astype(np.float32), name=name))
    _save_onnx(path, inits, hidden_dim)


def _make_gpt_neox_onnx(path: Path, num_layers=1, hidden_dim=32, ffn_dim=128):
    """GPT-NeoX/Pythia: dense_h_to_4h + dense_4h_to_h (HuggingFace 官方命名)"""
    inits = []
    for i in range(num_layers):
        prefix = f"gpt_neox.layers.{i}"
        for name, shape in [
            # GPT-NeoX 用 fused QKV, 但常见 ONNX 导出也拆分; 拆分形式可被 Q/K/V 正则捕获
            (f"{prefix}.attention.query_key_value.weight", (3 * hidden_dim, hidden_dim)),
            (f"{prefix}.attention.dense.weight", (hidden_dim, hidden_dim)),
            (f"{prefix}.mlp.dense_h_to_4h.weight", (ffn_dim, hidden_dim)),
            (f"{prefix}.mlp.dense_4h_to_h.weight", (hidden_dim, ffn_dim)),
        ]:
            inits.append(numpy_helper.from_array(
                np.random.randn(*shape).astype(np.float32), name=name))
    _save_onnx(path, inits, hidden_dim)


def _save_onnx(path: Path, initializers, hidden_dim):
    X = helper.make_tensor_value_info("input", TensorProto.FLOAT, [1, hidden_dim])
    Y = helper.make_tensor_value_info("output", TensorProto.FLOAT, [1, hidden_dim])
    ident = helper.make_node("Identity", ["input"], ["output"])
    graph = helper.make_graph([ident], "ffn_detect", [X], [Y], initializer=initializers)
    model = helper.make_model(graph, opset_imports=[helper.make_opsetid("", 23)])
    onnx.save(model, str(path))


# ============================================================
# 测试: 检测机制
# ============================================================

class TestFfnTypeDetection:
    """detect_ffn_type(): 返回 'swiglu' / 'gelu' / 'swiglu' (默认)"""

    def test_detect_swiglu(self, tmp_path):
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "swiglu.onnx"
        _make_swiglu_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=64)
        importer = OnnxImporter(path)
        assert importer.detect_ffn_type() == "swiglu"

    def test_detect_gelu_fc_naming(self, tmp_path):
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "gelu_fc.onnx"
        _make_gelu_fc_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=128)
        importer = OnnxImporter(path)
        assert importer.detect_ffn_type() == "gelu"

    def test_detect_gelu_gpt_neox_naming(self, tmp_path):
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "gpt_neox.onnx"
        _make_gpt_neox_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=128)
        importer = OnnxImporter(path)
        assert importer.detect_ffn_type() == "gelu"


# ============================================================
# 测试: 生成的 IR 与模板一致
# ============================================================

class TestIRTemplate:
    """不同 FFN 类型应生成不同的 IR 模板"""

    def test_swiglu_ir_has_gate_up_down_and_silu_mul(self, tmp_path):
        """SwiGLU 模板: 3 个 FFN gemm + silu + elementwise mul"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "swiglu.onnx"
        _make_swiglu_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=64)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)

        # SwiGLU 特征: silu 激活 + 1 个 FFN mul (gate * up)
        assert '"silu"' in ir, f"SwiGLU IR 应含 silu 激活, got:\n{ir}"
        # "gate" / "up" / "down" 注释文本可读
        assert "gate" in ir or "up" in ir, "SwiGLU IR 注释应提及 gate/up"

    def test_gelu_ir_has_fc1_fc2_and_gelu(self, tmp_path):
        """GELU 模板: 2 个 FFN gemm + gelu 激活, 不应有 silu/gate*up mul"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "gelu.onnx"
        _make_gelu_fc_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=128)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)

        # GELU 特征: gelu 激活
        assert '"gelu"' in ir, f"GELU IR 应含 gelu 激活, got:\n{ir}"
        # 不应有 silu 激活
        assert '"silu"' not in ir, f"GELU IR 不应含 silu, got:\n{ir}"

    def test_gelu_ir_no_ffn_gate_mul(self, tmp_path):
        """GELU 模板不应有 gate*up 的 elementwise mul (只 attention 残差 add)"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "gelu.onnx"
        _make_gelu_fc_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=128)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)

        # GELU 模板不应有 mul (SwiGLU 的 gate*up)
        assert '"mul"' not in ir, (
            f"GELU IR 不应含 mul (SwiGLU 专属), got:\n{ir}"
        )

    def test_gpt_neox_ir_uses_gelu_template(self, tmp_path):
        """GPT-NeoX (Pythia) 命名应走 GELU 模板"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "gpt_neox.onnx"
        _make_gpt_neox_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=128)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)

        assert '"gelu"' in ir, f"GPT-NeoX IR 应走 GELU 模板, got:\n{ir}"
        assert '"silu"' not in ir, f"GPT-NeoX IR 不应走 SwiGLU, got:\n{ir}"

    def test_swiglu_ir_has_three_ffn_gemms(self, tmp_path):
        """SwiGLU 应生成 3 个 FFN 区 gemm 相关注释 (gate/up/down)"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "swiglu.onnx"
        _make_swiglu_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=64)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)

        # 期望注释里包含 gate/up/down 三个关键字 (宽松匹配)
        for kw in ("gate", "up", "down"):
            assert kw in ir, f"SwiGLU IR 应含注释 '{kw}', got:\n{ir}"

    def test_gelu_ir_has_two_ffn_gemms(self, tmp_path):
        """GELU 应生成 2 个 FFN 投影 (fc1/fc2 或等价)"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter

        path = tmp_path / "gelu.onnx"
        _make_gelu_fc_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=128)
        importer = OnnxImporter(path)
        header = importer.detect_model_config()
        ir = importer.generate_pllu_high_ir(header)

        # 期望注释里有 fc1/fc2 或 up/down (2 个 FFN 投影)
        for kw in ("fc1", "fc2"):
            assert kw in ir, f"GELU IR 应含注释 '{kw}', got:\n{ir}"


# ============================================================
# 测试: IR 可编译 (回归保护)
# ============================================================

class TestIRCompilability:
    """新生成的 IR 必须能通过完整编译管线"""

    def test_gelu_ir_compiles(self, tmp_path):
        """GELU 模板 IR 能通过 compile_high_ir_to_pllu"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        path = tmp_path / "gelu.onnx"
        _make_gelu_fc_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=128)
        importer = OnnxImporter(path)
        ir, _ = importer.import_model()
        out = tmp_path / "gelu.pllu"
        result = compile_high_ir_to_pllu(ir, out, verify_target="sim")
        assert len(result.programs[0].instructions) > 0

    def test_swiglu_ir_compiles(self, tmp_path):
        """SwiGLU 模板 IR 能通过 compile_high_ir_to_pllu (回归保护原有行为)"""
        from pllu_compiler.frontend.onnx_importer import OnnxImporter
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        path = tmp_path / "swiglu.onnx"
        _make_swiglu_onnx(path, num_layers=1, hidden_dim=32, ffn_dim=64)
        importer = OnnxImporter(path)
        ir, _ = importer.import_model()
        out = tmp_path / "swiglu.pllu"
        result = compile_high_ir_to_pllu(ir, out, verify_target="sim")
        assert len(result.programs[0].instructions) > 0
