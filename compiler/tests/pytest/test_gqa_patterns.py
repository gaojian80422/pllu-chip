"""GQA (Grouped-Query Attention) pattern matching 单元测试。

验证 linalg_to_pllu_high 能正确处理 GQA 场景:
  - num_kv_heads < num_heads（K/V 头数少于 Q 头数）
  - torch-mlir 产出的 GQA broadcast/reshape pattern 正确跳过或匹配
  - 完整 attention composite 产出正确的 KV cache ops 和 symbolic GEMM
  - 从 Qwen 风格 decoder layer 到 PlluHigh 的端到端编译

运行:
    unset PYTHONPATH && source compiler/.venv311/bin/activate && \
    python -m pytest compiler/tests/pytest/test_gqa_patterns.py -v
"""

import pytest


def _has_torch_mlir():
    """检查 torch + torch-mlir + transformers 是否全部可用。"""
    try:
        import torch  # noqa: F401
        import torch_mlir  # noqa: F401
        import transformers  # noqa: F401
        return True
    except ImportError:
        return False


# ============================================================
# 辅助函数
# ============================================================

def _run_pass(linalg_ir: str, model_config: dict | None = None) -> str:
    """解析 linalg IR 并运行 linalg_to_pllu_high，返回简单格式 IR 文本。"""
    from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
    from pllu_compiler.backend.ir_format import module_to_simple_high_ir
    from pllu import register_pllu_dialects
    from mlir.ir import Context, Module

    with Context() as ctx:
        ctx.allow_unregistered_dialects = True
        register_pllu_dialects(ctx)
        linalg_module = Module.parse(linalg_ir, ctx)
        pllu_high_module = linalg_to_pllu_high(
            linalg_module, model_config=model_config)
        return module_to_simple_high_ir(pllu_high_module)


def _build_gqa_attention_tail_ir(
    num_heads: int = 4,
    num_kv_heads: int = 2,
    head_dim: int = 16,
    seq_len: int = 512,
) -> str:
    """构造 GQA attention tail 子图的 linalg IR (bmm1 → scale → softmax → bmm2)。

    注意: 在 GQA 中, torch-mlir 的 attention tail 子图在 K/V broadcast 之后，
    batch_matmul 的 batch_dim 已经等于 num_heads（不是 num_kv_heads）。
    这里直接构造 broadcast 后的形状。
    """
    nh = num_heads
    hd = head_dim
    sl = seq_len
    return f"""\
module {{
  func.func @main(
      %q: tensor<{nh}x1x{hd}xf32>,
      %k: tensor<{nh}x{hd}x{sl}xf32>,
      %v: tensor<{nh}x{sl}x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32> {{
    %cst = arith.constant 0.000000e+00 : f32
    %cst_scale = arith.constant 8.000000e+00 : f32
    %cst_ninf = arith.constant 0xFF800000 : f32

    // bmm1: Q @ K^T
    %bmm1_init = tensor.empty() : tensor<{nh}x1x{sl}xf32>
    %bmm1_fill = linalg.fill ins(%cst : f32) outs(%bmm1_init : tensor<{nh}x1x{sl}xf32>) -> tensor<{nh}x1x{sl}xf32>
    %bmm1 = linalg.batch_matmul ins(%q, %k : tensor<{nh}x1x{hd}xf32>, tensor<{nh}x{hd}x{sl}xf32>)
                                 outs(%bmm1_fill : tensor<{nh}x1x{sl}xf32>) -> tensor<{nh}x1x{sl}xf32>

    // scale
    %scale_init = tensor.empty() : tensor<{nh}x1x{sl}xf32>
    %scaled = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    }} ins(%bmm1 : tensor<{nh}x1x{sl}xf32>) outs(%scale_init : tensor<{nh}x1x{sl}xf32>) {{
    ^bb0(%in: f32, %out: f32):
      %d = arith.divf %in, %cst_scale : f32
      linalg.yield %d : f32
    }} -> tensor<{nh}x1x{sl}xf32>

    // softmax: max_reduce
    %max_init = tensor.empty() : tensor<{nh}x1x1xf32>
    %max_fill = linalg.fill ins(%cst_ninf : f32) outs(%max_init : tensor<{nh}x1x1xf32>) -> tensor<{nh}x1x1xf32>
    %max_val = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>],
      iterator_types = ["parallel", "parallel", "reduction"]
    }} ins(%scaled : tensor<{nh}x1x{sl}xf32>) outs(%max_fill : tensor<{nh}x1x1xf32>) {{
    ^bb0(%in: f32, %out: f32):
      %m = arith.maximumf %in, %out : f32
      linalg.yield %m : f32
    }} -> tensor<{nh}x1x1xf32>

    // softmax: exp(x - max)
    %exp_init = tensor.empty() : tensor<{nh}x1x{sl}xf32>
    %exp_val = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    }} ins(%scaled, %max_val : tensor<{nh}x1x{sl}xf32>, tensor<{nh}x1x1xf32>)
      outs(%exp_init : tensor<{nh}x1x{sl}xf32>) {{
    ^bb0(%x: f32, %mx: f32, %out: f32):
      %sub = arith.subf %x, %mx : f32
      %e = math.exp %sub : f32
      linalg.yield %e : f32
    }} -> tensor<{nh}x1x{sl}xf32>

    // softmax: sum_reduce
    %sum_init = tensor.empty() : tensor<{nh}x1x1xf32>
    %sum_fill = linalg.fill ins(%cst : f32) outs(%sum_init : tensor<{nh}x1x1xf32>) -> tensor<{nh}x1x1xf32>
    %sum_val = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>],
      iterator_types = ["parallel", "parallel", "reduction"]
    }} ins(%exp_val : tensor<{nh}x1x{sl}xf32>) outs(%sum_fill : tensor<{nh}x1x1xf32>) {{
    ^bb0(%in: f32, %out: f32):
      %s = arith.addf %in, %out : f32
      linalg.yield %s : f32
    }} -> tensor<{nh}x1x1xf32>

    // softmax: div
    %div_init = tensor.empty() : tensor<{nh}x1x{sl}xf32>
    %softmax = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    }} ins(%exp_val, %sum_val : tensor<{nh}x1x{sl}xf32>, tensor<{nh}x1x1xf32>)
      outs(%div_init : tensor<{nh}x1x{sl}xf32>) {{
    ^bb0(%e: f32, %sv: f32, %out: f32):
      %r = arith.divf %e, %sv : f32
      linalg.yield %r : f32
    }} -> tensor<{nh}x1x{sl}xf32>

    // bmm2: scores @ V
    %bmm2_init = tensor.empty() : tensor<{nh}x1x{hd}xf32>
    %bmm2_fill = linalg.fill ins(%cst : f32) outs(%bmm2_init : tensor<{nh}x1x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32>
    %bmm2 = linalg.batch_matmul ins(%softmax, %v : tensor<{nh}x1x{sl}xf32>, tensor<{nh}x{sl}x{hd}xf32>)
                                 outs(%bmm2_fill : tensor<{nh}x1x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32>

    return %bmm2 : tensor<{nh}x1x{hd}xf32>
  }}
}}
"""


# ============================================================
# 测试类
# ============================================================

class TestGQAAttentionTail:
    """GQA attention tail pattern 匹配:
    bmm (batch_dim=num_heads) → scale → softmax → bmm。
    """

    @pytest.mark.parametrize("num_heads,num_kv_heads,head_dim", [
        (4, 2, 16),     # group_size=2
        (14, 2, 64),    # Qwen2.5-0.5B 实际配置
        (32, 8, 128),   # Llama-7B 风格
        (8, 1, 64),     # MQA (极端 GQA: 只有 1 个 KV head)
        (16, 16, 64),   # MHA (非 GQA, 退化情况)
    ])
    def test_gqa_attention_tail_configs(self, num_heads, num_kv_heads, head_dim):
        """各种 GQA 配置的 attention tail 都能被正确匹配。

        注意: attention tail 的 batch_matmul batch_dim 始终等于 num_heads
        （broadcast 已在上游完成），所以 pattern 匹配本身不区分 GQA/MHA。
        关键是 model_config 中的 num_kv_heads 影响 KV cache ops 的生成。
        """
        model_config = {
            "num_heads": num_heads,
            "num_kv_heads": num_kv_heads,
            "head_dim": head_dim,
            "max_seq_len": 512,
            "hidden_dim": num_heads * head_dim,
        }

        linalg_ir = _build_gqa_attention_tail_ir(
            num_heads=num_heads,
            num_kv_heads=num_kv_heads,
            head_dim=head_dim,
        )

        result = _run_pass(linalg_ir, model_config=model_config)

        # 验证 attention composite 正确生成
        assert "pllu_high.dma_store_result" in result, "缺少 KV cache store"
        assert "pllu_high.input_load" in result, "缺少 KV cache load"
        assert "pllu_high.softmax 2" in result, "缺少 symbolic softmax"

        # 验证 symbolic GEMM 维度
        lines = result.strip().split("\n")
        gemm_lines = [l for l in lines if l.startswith("pllu_high.gemm")]
        assert len(gemm_lines) == 2, f"期望 2 个 GEMM, 实际 {len(gemm_lines)}"

        # Q@K^T: m=512(symbolic), k=head_dim, n=1
        assert f"512, {head_dim}, 1, 2, 2, 0, 2, 1" in gemm_lines[0]
        # scores@V: m=1, k=512(symbolic), n=head_dim
        assert f"1, 512, {head_dim}, 2, 0, 2, 2, 1" in gemm_lines[1]

        # 验证 KV cache store 的 size 使用 num_kv_heads
        dsr_lines = [l for l in lines if l.startswith("pllu_high.dma_store_result")]
        assert len(dsr_lines) == 2
        # kv_dim = num_kv_heads * head_dim, 但 attention tail 只看到
        # post-broadcast 的 num_heads*head_dim，KV store size 是单 head 的
        assert dsr_lines[0].endswith(", 1")  # kv_store=1 (K)
        assert dsr_lines[1].endswith(", 2")  # kv_store=2 (V)


class TestGQABroadcastSkip:
    """验证 GQA 中 K/V broadcast (identity linalg.generic) 被正确跳过。"""

    def test_broadcast_identity_skipped(self):
        """broadcast identity generic (body 只有 linalg.yield) 不生成 PlluHigh op。"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x2x1x16xf16>) -> tensor<1x2x2x1x16xf16> {
    %init = tensor.empty() : tensor<1x2x2x1x16xf16>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2, d3, d4) -> (d0, d1, d3, d4)>,
                       affine_map<(d0, d1, d2, d3, d4) -> (d0, d1, d2, d3, d4)>],
      iterator_types = ["parallel", "parallel", "parallel", "parallel", "parallel"]
    } ins(%arg0 : tensor<1x2x1x16xf16>) outs(%init : tensor<1x2x2x1x16xf16>) {
    ^bb0(%in: f16, %out: f16):
      linalg.yield %in : f16
    } -> tensor<1x2x2x1x16xf16>
    return %0 : tensor<1x2x2x1x16xf16>
  }
}
"""
        result = _run_pass(linalg_ir)
        # broadcast 被跳过，只有 halt
        lines = [l.strip() for l in result.strip().split("\n") if l.strip()]
        non_halt = [l for l in lines if l != "pllu_high.halt"]
        assert len(non_halt) == 0, (
            f"broadcast 应该被跳过，但生成了: {non_halt}"
        )


@pytest.mark.skipif(not _has_torch_mlir(), reason="需要 torch + torch-mlir + transformers")
class TestGQATorchMlirE2E:
    """通过 torch-mlir 从 Qwen 风格模型端到端验证 GQA pattern matching。"""

    @staticmethod
    def _make_qwen_config(
        hidden_size=64,
        num_heads=4,
        num_kv_heads=2,
        ffn_dim=128,
        max_seq_len=512,
    ):
        """构造缩小版 Qwen2 config。"""
        from transformers import AutoConfig
        config = AutoConfig.from_pretrained("Qwen/Qwen2.5-0.5B")
        config.hidden_size = hidden_size
        config.intermediate_size = ffn_dim
        config.num_hidden_layers = 1
        config.num_attention_heads = num_heads
        config.num_key_value_heads = num_kv_heads
        config.max_position_embeddings = max_seq_len
        return config

    @staticmethod
    def _export_layer(config):
        """构造 Qwen decoder layer wrapper 并导出为 linalg IR。"""
        import torch
        from transformers import AutoModelForCausalLM
        from torch_mlir.fx import export_and_import
        from pllu_compiler.frontend.torch_mlir_importer import (
            _get_transformer_decompositions, _bridge_mlir_contexts,
        )

        model = AutoModelForCausalLM.from_config(
            config, attn_implementation="eager"
        ).eval().to(torch.float16)
        layer = model.model.layers[0].eval()
        rotary_emb = model.model.rotary_emb.eval()

        class QwenLayerWrapper(torch.nn.Module):
            def __init__(self, decoder_layer, rotary):
                super().__init__()
                self.decoder_layer = decoder_layer
                self.rotary = rotary

            def forward(self, hidden_states):
                position_ids = torch.zeros(
                    1, hidden_states.shape[1],
                    dtype=torch.long, device=hidden_states.device,
                )
                cos_sin = self.rotary(hidden_states, position_ids)
                return self.decoder_layer(
                    hidden_states, position_embeddings=cos_sin,
                )

        wrapper = QwenLayerWrapper(layer, rotary_emb).eval()
        x = torch.randn(1, 1, config.hidden_size, dtype=torch.float16)
        decomp = _get_transformer_decompositions()
        with torch.no_grad():
            linalg_module = export_and_import(
                wrapper, x,
                output_type="linalg-on-tensors",
                decomposition_table=decomp,
            )
        return _bridge_mlir_contexts(linalg_module)

    @pytest.mark.parametrize("num_heads,num_kv_heads", [
        (4, 2),    # group_size=2
        (4, 1),    # MQA
        (4, 4),    # MHA（退化情况，无 GQA broadcast）
        (8, 2),    # group_size=4
    ])
    def test_gqa_decoder_layer_compile(self, num_heads, num_kv_heads):
        """缩小版 Qwen decoder layer 的 GQA pattern 能被正确匹配。"""
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir

        head_dim = 16
        hidden_size = num_heads * head_dim
        config = self._make_qwen_config(
            hidden_size=hidden_size,
            num_heads=num_heads,
            num_kv_heads=num_kv_heads,
            ffn_dim=hidden_size * 2,
        )

        project_module = self._export_layer(config)
        model_config = {
            "num_heads": num_heads,
            "num_kv_heads": num_kv_heads,
            "head_dim": head_dim,
            "max_seq_len": 512,
            "hidden_dim": hidden_size,
            "num_pllus": 8,
        }

        pllu_high = linalg_to_pllu_high(project_module, model_config=model_config)
        ir_text = module_to_simple_high_ir(pllu_high)

        # 所有配置都应产出 attention 核心组件
        assert "pllu_high.dma_store_result" in ir_text, "缺少 KV cache store"
        assert "pllu_high.input_load" in ir_text, "缺少 KV cache load"
        assert "pllu_high.softmax 2" in ir_text, "缺少 symbolic softmax"
        assert "pllu_high.rope" in ir_text, "缺少 RoPE"

        # GQA（num_kv_heads < num_heads）匹配 attention_full，产出 head remap barriers
        # MHA（num_kv_heads == num_heads）匹配 attention_tail，无需 barriers
        is_gqa = num_kv_heads < num_heads
        if is_gqa:
            assert "pllu_high.barrier" in ir_text, "GQA 缺少 head remap barriers"

        # 验证 FFN 子图
        assert "pllu_high.activation silu" in ir_text, "缺少 SiLU 激活"
        assert "pllu_high.rms_norm" in ir_text, "缺少 RMSNorm"

        # 验证 elementwise add（residual connections）
        add_count = ir_text.count("pllu_high.elementwise add")
        assert add_count == 2, f"期望 2 个 residual add, 实际 {add_count}"

    def test_gqa_full_compile_pipeline(self):
        """GQA decoder layer 能通过完整编译管线生成 .pllu 文件。"""
        import tempfile
        from pathlib import Path
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.passes.compile_pipeline import compile_high_module_to_pllu

        config = self._make_qwen_config(
            hidden_size=64,
            num_heads=4,
            num_kv_heads=2,
            ffn_dim=128,
        )

        project_module = self._export_layer(config)
        model_config = {
            "num_heads": 4,
            "num_kv_heads": 2,
            "head_dim": 16,
            "max_seq_len": 512,
            "hidden_dim": 64,
            "num_pllus": 8,
        }

        pllu_high = linalg_to_pllu_high(project_module, model_config=model_config)

        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "gqa_layer.pllu"
            result = compile_high_module_to_pllu(pllu_high, out)

        assert len(result.programs) > 0
        assert len(result.programs[0].instructions) > 0

    def test_gqa_qwen_real_dims(self):
        """Qwen2.5-0.5B 实际维度 (hidden=896, heads=14, kv_heads=2) 的 GQA。"""
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir

        config = self._make_qwen_config(
            hidden_size=896,
            num_heads=14,
            num_kv_heads=2,
            ffn_dim=4864,
            max_seq_len=32768,
        )

        project_module = self._export_layer(config)
        model_config = {
            "num_heads": 14,
            "num_kv_heads": 2,
            "head_dim": 64,
            "max_seq_len": 32768,
            "hidden_dim": 896,
            "num_pllus": 64,
        }

        pllu_high = linalg_to_pllu_high(project_module, model_config=model_config)
        ir_text = module_to_simple_high_ir(pllu_high)

        # Qwen2.5-0.5B 特有验证
        assert "pllu_high.rms_norm 896" in ir_text
        assert "pllu_high.gemm 1, 896, 896" in ir_text   # Q 投影
        assert "pllu_high.gemm 1, 896, 128" in ir_text   # K/V 投影 (2*64)
        assert "pllu_high.gemm 1, 896, 4864" in ir_text  # FFN gate/up
        assert "pllu_high.gemm 1, 4864, 896" in ir_text  # FFN down

        # symbolic GEMM for attention
        assert "32768, 64, 1, 2, 2, 0, 2, 1" in ir_text  # Q@K^T
        assert "1, 32768, 64, 2, 0, 2, 2, 1" in ir_text  # scores@V
