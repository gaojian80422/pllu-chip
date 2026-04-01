"""真实模型 E2E 验证: Qwen2.5-0.5B。

标记 @pytest.mark.slow, 日常 CI 不跑。
需要网络访问下载模型（~1GB）。

运行:
    unset PYTHONPATH && source compiler/.venv311/bin/activate && \
    python -m pytest compiler/tests/pytest/test_real_model_e2e.py -v -m slow --timeout=300
"""

import pytest


def _has_all_deps():
    """检查 torch + torch-mlir + transformers 是否全部可用。"""
    try:
        import torch  # noqa: F401
        import torch_mlir  # noqa: F401
        import transformers  # noqa: F401
        return True
    except ImportError:
        return False


@pytest.mark.slow
@pytest.mark.skipif(not _has_all_deps(), reason="需要 torch + torch-mlir + transformers")
class TestQwen05BE2E:
    """Qwen2.5-0.5B 真实模型验证。

    模型参数: hidden=896, heads=14, kv_heads=2, head_dim=64, ffn=4864, layers=24
    """

    MODEL_ID = "Qwen/Qwen2.5-0.5B"

    # -- 辅助 ----------------------------------------------------------------

    @staticmethod
    def _load_model():
        """加载 Qwen2.5-0.5B 模型（FP16, eager attention）。"""
        import torch
        from transformers import AutoModelForCausalLM
        return AutoModelForCausalLM.from_pretrained(
            TestQwen05BE2E.MODEL_ID,
            dtype=torch.float16,
            attn_implementation="eager",
        )

    # -- 测试 ----------------------------------------------------------------

    def test_config_extraction(self):
        """验证 config 从 HuggingFace 正确提取，参数与已知值匹配。"""
        import torch
        from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter

        model = self._load_model()
        x = torch.randn(1, model.config.hidden_size, dtype=torch.float16)
        importer = TorchMlirImporter(model, x)
        header = importer._extract_config()

        assert header.model_name == "qwen2"
        assert header.hidden_dim == 896
        assert header.num_heads == 14
        assert header.num_kv_heads == 2
        assert header.head_dim == 64
        assert header.ffn_dim == 4864
        assert header.num_layers == 24
        assert header.vocab_size == 151936
        assert header.rope_dim == 64
        assert header.max_seq_len == 32768

    def test_weight_extraction(self):
        """验证从真实模型提取权重：24 个 decoder 层 + 非层权重。"""
        import torch
        from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter

        model = self._load_model()
        x = torch.randn(1, model.config.hidden_size, dtype=torch.float16)
        importer = TorchMlirImporter(model, x)
        weights = importer._extract_weights()

        # 24 个 decoder 层（layer_type=0）
        decoder_layers = [w for w in weights if w.layer_type == 0]
        assert len(decoder_layers) == 24, (
            f"Expected 24 decoder layers, got {len(decoder_layers)}"
        )

        # 非层权重（embed_tokens, norm, lm_head）
        non_layers = [w for w in weights if w.layer_type == 2]
        assert len(non_layers) == 1, (
            f"Expected 1 non-layer group, got {len(non_layers)}"
        )

        # 第一个 decoder 层应包含 Q/K/V/O + gate/up/down + norms
        first_layer = decoder_layers[0]
        weight_names = [b.name for b in first_layer.blocks]

        expected_keys = ["q_proj", "k_proj", "v_proj", "o_proj",
                         "gate_proj", "up_proj", "down_proj",
                         "input_layernorm", "post_attention_layernorm"]
        for key in expected_keys:
            assert any(key in n for n in weight_names), (
                f"Missing {key} in layer 0 weights. Found: {weight_names}"
            )

        # 每层 12 个权重块（Q/K/V 各带 bias + O + gate/up/down + 2 norms）
        assert len(first_layer.blocks) == 12, (
            f"Expected 12 weight blocks per layer, got {len(first_layer.blocks)}"
        )

        # 验证关键权重形状
        # Q 投影: (896, 896) = (num_heads * head_dim, hidden_size)
        q_block = next(b for b in first_layer.blocks if "q_proj.weight" in b.name)
        assert q_block.shape == (896, 896), f"Q proj shape mismatch: {q_block.shape}"
        # K 投影: (128, 896) = (num_kv_heads * head_dim, hidden_size)
        k_block = next(b for b in first_layer.blocks if "k_proj.weight" in b.name)
        assert k_block.shape == (128, 896), f"K proj shape mismatch: {k_block.shape}"
        # gate_proj: (4864, 896) = (ffn_dim, hidden_size)
        gate_block = next(b for b in first_layer.blocks if "gate_proj.weight" in b.name)
        assert gate_block.shape == (4864, 896), f"gate_proj shape mismatch: {gate_block.shape}"

    def test_single_layer_torch_mlir_export(self):
        """torch-mlir: 单个 decoder layer → linalg-on-tensors IR 导出成功。

        将 Qwen layer 包装为只接受 hidden_states 的简单 Module，
        position_embeddings 在内部计算（position=0），使 torch-mlir 可以 trace。
        """
        import torch
        from torch_mlir.fx import export_and_import

        model = self._load_model()
        layer = model.model.layers[0].eval()
        rotary_emb = model.model.rotary_emb
        hidden_size = model.config.hidden_size

        class QwenLayerWrapper(torch.nn.Module):
            """简化包装：只接受 hidden_states，内部计算 position_embeddings。"""
            def __init__(self, decoder_layer, rotary, config):
                super().__init__()
                self.decoder_layer = decoder_layer
                self.rotary = rotary
                self.config = config

            def forward(self, hidden_states):
                position_ids = torch.zeros(
                    1, hidden_states.shape[1],
                    dtype=torch.long, device=hidden_states.device,
                )
                cos_sin = self.rotary(hidden_states, position_ids)
                return self.decoder_layer(
                    hidden_states, position_embeddings=cos_sin,
                )

        wrapper = QwenLayerWrapper(layer, rotary_emb, model.config).eval()
        x = torch.randn(1, 1, hidden_size, dtype=torch.float16)

        # 验证 wrapper forward 正常工作
        with torch.no_grad():
            ref_out = wrapper(x)
        assert ref_out.shape == (1, 1, hidden_size)

        # torch-mlir export
        from pllu_compiler.frontend.torch_mlir_importer import (
            _get_transformer_decompositions,
        )
        decomp = _get_transformer_decompositions()
        with torch.no_grad():
            linalg_module = export_and_import(
                wrapper, x,
                output_type="linalg-on-tensors",
                decomposition_table=decomp,
            )

        ir_text = str(linalg_module)
        # 59MB IR，包含大量嵌入权重数据
        assert len(ir_text) > 1_000_000, (
            f"IR too small ({len(ir_text)} chars), expected > 1M for full layer"
        )
        # 应包含 linalg 和 arith 操作
        assert "linalg." in ir_text
        assert "arith." in ir_text

    @staticmethod
    def _build_model_config(config):
        """从 HuggingFace config 构建 model_config 字典。"""
        num_heads = config.num_attention_heads
        hidden_size = config.hidden_size
        return {
            "num_heads": num_heads,
            "num_kv_heads": getattr(config, "num_key_value_heads", num_heads),
            "head_dim": hidden_size // max(num_heads, 1),
            "max_seq_len": getattr(config, "max_position_embeddings", 2048),
            "hidden_dim": hidden_size,
            "num_pllus": 64,
        }

    def test_single_layer_linalg_to_pllu_high(self):
        """linalg_to_pllu_high: 真实 decoder layer 的 linalg IR 转换。

        验证 Qwen2.5-0.5B 的 GQA attention（num_heads=14, num_kv_heads=2）
        能被正确匹配为完整的 attention composite，包含 KV cache store/load、
        symbolic GEMM、head remap barriers 等。
        """
        import torch
        from torch_mlir.fx import export_and_import
        from pllu_compiler.frontend.torch_mlir_importer import (
            _bridge_mlir_contexts,
            _get_transformer_decompositions,
        )
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir

        model = self._load_model()
        layer = model.model.layers[0].eval()
        rotary_emb = model.model.rotary_emb
        hidden_size = model.config.hidden_size

        class QwenLayerWrapper(torch.nn.Module):
            def __init__(self, decoder_layer, rotary, config):
                super().__init__()
                self.decoder_layer = decoder_layer
                self.rotary = rotary
                self.config = config

            def forward(self, hidden_states):
                position_ids = torch.zeros(
                    1, hidden_states.shape[1],
                    dtype=torch.long, device=hidden_states.device,
                )
                cos_sin = self.rotary(hidden_states, position_ids)
                return self.decoder_layer(
                    hidden_states, position_embeddings=cos_sin,
                )

        wrapper = QwenLayerWrapper(layer, rotary_emb, model.config).eval()
        x = torch.randn(1, 1, hidden_size, dtype=torch.float16)

        decomp = _get_transformer_decompositions()
        with torch.no_grad():
            linalg_module = export_and_import(
                wrapper, x,
                output_type="linalg-on-tensors",
                decomposition_table=decomp,
            )

        project_module = _bridge_mlir_contexts(linalg_module)
        model_config = self._build_model_config(model.config)
        pllu_high = linalg_to_pllu_high(project_module, model_config=model_config)

        ir_text = module_to_simple_high_ir(pllu_high)
        assert "pllu_high." in ir_text

        # GQA attention composite 应包含完整的 attention 子图
        assert "pllu_high.barrier" in ir_text, "缺少 head remap barriers"
        assert "pllu_high.dma_store_result" in ir_text, "缺少 KV cache store"
        assert "pllu_high.input_load" in ir_text, "缺少 KV cache load"
        assert "pllu_high.softmax 2" in ir_text, "缺少 symbolic softmax"
        assert "pllu_high.rope" in ir_text, "缺少 RoPE"

        # 验证 FFN 子图也正确
        assert "pllu_high.activation silu" in ir_text, "缺少 SiLU 激活"
        assert "pllu_high.rms_norm" in ir_text, "缺少 RMSNorm"

    @pytest.mark.xfail(
        reason=(
            "P2 设计债务: 旧 lowering 路径（use_new_lowering=False）缺少 tile_analysis，"
            "大 K（如 hidden_size=896）直接写入 mac_start imm 超出 14-bit 有符号范围 [-8192, 8191]。"
            "触发 V6 静态验证 error。需要迁移到 use_new_lowering=True 路径后修复。"
            "see: compiler/python/pllu_compiler/passes/lowering.py GemmOp lowering"
        ),
        strict=True,
    )
    def test_single_layer_full_compile(self):
        """端到端: 单个 decoder layer → torch-mlir → PlluHigh → .pllu。

        完整编译管线: Qwen2.5-0.5B decoder layer (GQA: 14 Q heads, 2 KV heads)
        经过 linalg_to_pllu_high + compile_high_module_to_pllu 生成 .pllu 文件。
        """
        import torch
        import tempfile
        from pathlib import Path
        from torch_mlir.fx import export_and_import
        from pllu_compiler.frontend.torch_mlir_importer import (
            _bridge_mlir_contexts,
            _get_transformer_decompositions,
        )
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.passes.compile_pipeline import compile_high_module_to_pllu

        model = self._load_model()
        layer = model.model.layers[0].eval()
        rotary_emb = model.model.rotary_emb
        hidden_size = model.config.hidden_size

        class QwenLayerWrapper(torch.nn.Module):
            def __init__(self, decoder_layer, rotary, config):
                super().__init__()
                self.decoder_layer = decoder_layer
                self.rotary = rotary
                self.config = config

            def forward(self, hidden_states):
                position_ids = torch.zeros(
                    1, hidden_states.shape[1],
                    dtype=torch.long, device=hidden_states.device,
                )
                cos_sin = self.rotary(hidden_states, position_ids)
                return self.decoder_layer(
                    hidden_states, position_embeddings=cos_sin,
                )

        wrapper = QwenLayerWrapper(layer, rotary_emb, model.config).eval()
        x = torch.randn(1, 1, hidden_size, dtype=torch.float16)

        decomp = _get_transformer_decompositions()
        with torch.no_grad():
            linalg_module = export_and_import(
                wrapper, x,
                output_type="linalg-on-tensors",
                decomposition_table=decomp,
            )

        project_module = _bridge_mlir_contexts(linalg_module)
        model_config = self._build_model_config(model.config)
        pllu_high = linalg_to_pllu_high(project_module, model_config=model_config)

        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "qwen_layer0.pllu"
            result = compile_high_module_to_pllu(pllu_high, out)

        assert len(result.programs) > 0
        assert len(result.programs[0].instructions) > 0
        print(
            f"Qwen layer0 compiled: "
            f"{len(result.programs[0].instructions)} instructions"
        )
