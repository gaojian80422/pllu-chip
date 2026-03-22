"""PlluWriter 往返正确性测试

验证 PlluWriter.write() 写出的 .pllu 文件能被 sim/loader.py 的
PlluModelLoader.load() 正确解析，确保二进制格式完全兼容。
"""
import tempfile
from pathlib import Path

import numpy as np
import pytest

from pllu_compiler.common.model import (
    CompilerHeader,
    CompilerModel,
    CompilerProgram,
    CompilerWeightBlock,
    CompilerLayerWeights,
)
from pllu_compiler.backend.pllu_writer import PlluWriter
from sim.loader import PlluModelLoader


def _make_minimal_model() -> CompilerModel:
    """构造最小合法模型：1 层 FP16，1 个 q_proj 权重块"""
    header = CompilerHeader(
        model_name="test_model",
        num_layers=1,
        hidden_dim=64,
        num_heads=4,
        num_kv_heads=4,
        head_dim=16,
        ffn_dim=128,
        vocab_size=256,
        quant_type=2,       # FP16
        num_experts=0,
        top_k_experts=0,
        rope_dim=0,         # 无 RoPE 表
        max_seq_len=0,
    )
    # 简单程序: 2 条指令
    program = CompilerProgram(
        prog_type=0,
        instructions=[0xDEADBEEF, 0xCAFEBABE],
    )
    # FP16 权重块: shape=(4, 16)，per-tensor scale
    weight_data = np.arange(4 * 16 * 2, dtype=np.uint8)   # FP16 每元素 2 字节
    weight_block = CompilerWeightBlock(
        name="q_proj",
        shape=(4, 16),
        scale_type=0,                                        # per-tensor
        scales=np.array([1.0], dtype=np.float16),
        data=weight_data,
    )
    layer = CompilerLayerWeights(layer_type=0, blocks=[weight_block])
    return CompilerModel(
        header=header,
        programs=[program],
        layers=[layer],
    )


class TestPlluWriterRoundtrip:
    """测试写入-读取往返正确性"""

    def test_write_read_roundtrip(self, tmp_path):
        """写入最小模型，通过 PlluModelLoader 加载，验证 header 和指令一致"""
        model = _make_minimal_model()
        pllu_path = tmp_path / "test_minimal.pllu"

        PlluWriter.write(model, pllu_path)
        loaded = PlluModelLoader.load(pllu_path)

        # 验证 header 字段
        assert loaded.header.model_name == "test_model"
        assert loaded.header.num_layers == 1
        assert loaded.header.hidden_dim == 64
        assert loaded.header.num_heads == 4
        assert loaded.header.num_kv_heads == 4
        assert loaded.header.head_dim == 16
        assert loaded.header.ffn_dim == 128
        assert loaded.header.vocab_size == 256
        assert loaded.header.quant_type == 2
        assert loaded.header.num_experts == 0
        assert loaded.header.top_k_experts == 0
        assert loaded.header.rope_dim == 0
        assert loaded.header.max_seq_len == 0

        # 验证微程序
        assert len(loaded.programs) == 1
        assert loaded.programs[0].prog_type == 0
        assert loaded.programs[0].instructions == [0xDEADBEEF, 0xCAFEBABE]

        # 验证 RoPE 表不存在
        assert loaded.cos_table is None
        assert loaded.sin_table is None

        # 验证权重层
        assert len(loaded.layers) == 1
        assert loaded.layers[0].layer_type == 0
        assert len(loaded.layers[0].blocks) == 1
        block = loaded.layers[0].blocks[0]
        assert block.name == "q_proj"
        assert block.shape == (4, 16)
        assert block.scale_type == 0
        np.testing.assert_array_equal(
            block.scales,
            np.array([1.0], dtype=np.float16),
        )
        np.testing.assert_array_equal(block.data, model.layers[0].blocks[0].data)

    def test_write_with_rope(self, tmp_path):
        """写入含 RoPE 表的模型，验证 cos/sin 表 shape 和数值一致"""
        rope_dim = 8
        max_seq_len = 16

        # 生成有意义的 cos/sin 值（不是全零，便于验证数值）
        positions = np.arange(max_seq_len, dtype=np.float32)[:, None]
        freqs = np.arange(1, rope_dim + 1, dtype=np.float32)[None, :]
        angles = positions * freqs * 0.01
        cos_table = np.cos(angles).astype(np.float16)
        sin_table = np.sin(angles).astype(np.float16)

        header = CompilerHeader(
            model_name="rope_test",
            num_layers=0,
            hidden_dim=32,
            num_heads=2,
            num_kv_heads=2,
            head_dim=16,
            ffn_dim=64,
            vocab_size=128,
            quant_type=2,
            num_experts=0,
            top_k_experts=0,
            rope_dim=rope_dim,
            max_seq_len=max_seq_len,
        )
        model = CompilerModel(
            header=header,
            programs=[],
            cos_table=cos_table,
            sin_table=sin_table,
            layers=[],
        )

        pllu_path = tmp_path / "test_rope.pllu"
        PlluWriter.write(model, pllu_path)
        loaded = PlluModelLoader.load(pllu_path)

        # 验证 RoPE 表 shape
        assert loaded.cos_table is not None
        assert loaded.sin_table is not None
        assert loaded.cos_table.shape == (max_seq_len, rope_dim)
        assert loaded.sin_table.shape == (max_seq_len, rope_dim)

        # 验证 RoPE 表数值（FP16 往返后完全一致）
        np.testing.assert_array_equal(loaded.cos_table, cos_table)
        np.testing.assert_array_equal(loaded.sin_table, sin_table)

    def test_write_multiple_layers(self, tmp_path):
        """写入 2 层模型，每层 2 个权重块，验证层数和权重名称"""
        header = CompilerHeader(
            model_name="multi_layer",
            num_layers=2,
            hidden_dim=32,
            num_heads=2,
            num_kv_heads=2,
            head_dim=16,
            ffn_dim=64,
            vocab_size=128,
            quant_type=2,   # FP16
            num_experts=0,
            top_k_experts=0,
            rope_dim=0,
            max_seq_len=0,
        )

        layers = []
        # 每层名称稍有区分，便于验证
        layer_block_names = [
            ["q_proj", "v_proj"],
            ["gate_proj", "down_proj"],
        ]
        for layer_idx, block_names in enumerate(layer_block_names):
            blocks = []
            for bname in block_names:
                # shape=(8, 8)，FP16 → 每元素 2 字节 → 128 字节数据
                raw = np.full(8 * 8 * 2, layer_idx + 1, dtype=np.uint8)
                blocks.append(CompilerWeightBlock(
                    name=bname,
                    shape=(8, 8),
                    scale_type=1,           # per-channel
                    scales=np.ones(8, dtype=np.float16),
                    data=raw,
                ))
            layers.append(CompilerLayerWeights(layer_type=layer_idx, blocks=blocks))

        model = CompilerModel(
            header=header,
            programs=[
                CompilerProgram(prog_type=0, instructions=[0x00000001]),
                CompilerProgram(prog_type=3, instructions=[0x00000002, 0x00000003]),
            ],
            layers=layers,
        )

        pllu_path = tmp_path / "test_multi.pllu"
        PlluWriter.write(model, pllu_path)
        loaded = PlluModelLoader.load(pllu_path)

        # 验证层数
        assert loaded.header.num_layers == 2
        assert len(loaded.layers) == 2

        # 验证每层的权重名称
        for layer_idx, block_names in enumerate(layer_block_names):
            loaded_blocks = loaded.layers[layer_idx].blocks
            assert len(loaded_blocks) == 2, (
                f"第 {layer_idx} 层应有 2 个权重块，实际 {len(loaded_blocks)} 个"
            )
            for i, expected_name in enumerate(block_names):
                assert loaded_blocks[i].name == expected_name, (
                    f"第 {layer_idx} 层第 {i} 块名称应为 {expected_name!r}，"
                    f"实际为 {loaded_blocks[i].name!r}"
                )

        # 验证微程序数量和指令
        assert len(loaded.programs) == 2
        assert loaded.programs[0].instructions == [0x00000001]
        assert loaded.programs[1].instructions == [0x00000002, 0x00000003]
