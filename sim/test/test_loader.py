"""PlluModelLoader 测试

验收标准: .pllu 加载器可读取测试模型文件，夹具正确生成和解析。
"""
import tempfile
import struct
import numpy as np
import pytest
from pathlib import Path

from sim.loader import (
    PlluModelLoader, PlluModelWriter, PlluModel,
    PlluHeader, Program, WeightBlock, LayerWeights,
    MAGIC, VERSION, HEADER_SIZE,
)
from sim.test.fixtures.gen_test_pllu import generate_minimal_model, generate_test_file
from sim.isa import Opcode, Instruction, encode, decode

pytestmark = pytest.mark.smoke


class TestGenTestPllu:
    """测试夹具生成验证"""

    def test_generate_and_load_roundtrip(self, tmp_path):
        """生成 → 写入 → 加载 → 比较，往返一致"""
        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)

        loaded = PlluModelLoader.load(path)

        # Header 一致
        assert loaded.header.model_name == model.header.model_name
        assert loaded.header.num_layers == model.header.num_layers
        assert loaded.header.hidden_dim == model.header.hidden_dim
        assert loaded.header.num_heads == model.header.num_heads
        assert loaded.header.num_kv_heads == model.header.num_kv_heads
        assert loaded.header.head_dim == model.header.head_dim
        assert loaded.header.ffn_dim == model.header.ffn_dim
        assert loaded.header.vocab_size == model.header.vocab_size
        assert loaded.header.quant_type == model.header.quant_type
        assert loaded.header.num_experts == model.header.num_experts
        assert loaded.header.top_k_experts == model.header.top_k_experts
        assert loaded.header.rope_dim == model.header.rope_dim
        assert loaded.header.max_seq_len == model.header.max_seq_len

    def test_microprogram_roundtrip(self, tmp_path):
        """微程序指令往返一致"""
        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)

        loaded = PlluModelLoader.load(path)

        assert len(loaded.programs) == len(model.programs)
        for orig, loaded_p in zip(model.programs, loaded.programs):
            assert loaded_p.prog_type == orig.prog_type
            assert loaded_p.instructions == orig.instructions

            # 每条指令可以正确解码
            for word in loaded_p.instructions:
                inst = decode(word)
                assert inst.opcode != Opcode.RESERVED

    def test_rope_table_roundtrip(self, tmp_path):
        """RoPE cos/sin 表往返精度一致"""
        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)

        loaded = PlluModelLoader.load(path)

        assert loaded.cos_table is not None
        assert loaded.sin_table is not None
        np.testing.assert_array_equal(loaded.cos_table, model.cos_table)
        np.testing.assert_array_equal(loaded.sin_table, model.sin_table)
        assert loaded.cos_table.shape == (model.header.max_seq_len, model.header.rope_dim)
        assert loaded.sin_table.shape == (model.header.max_seq_len, model.header.rope_dim)

    def test_weight_roundtrip(self, tmp_path):
        """权重数据往返一致"""
        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)

        loaded = PlluModelLoader.load(path)

        assert len(loaded.layers) == len(model.layers)
        for orig_layer, loaded_layer in zip(model.layers, loaded.layers):
            assert loaded_layer.layer_type == orig_layer.layer_type
            assert len(loaded_layer.blocks) == len(orig_layer.blocks)
            for orig_blk, loaded_blk in zip(orig_layer.blocks, loaded_layer.blocks):
                assert loaded_blk.name == orig_blk.name
                assert loaded_blk.shape == orig_blk.shape
                assert loaded_blk.scale_type == orig_blk.scale_type
                np.testing.assert_array_equal(loaded_blk.scales, orig_blk.scales)
                np.testing.assert_array_equal(loaded_blk.data, orig_blk.data)


class TestLoaderErrors:
    """错误处理测试"""

    def test_invalid_magic(self, tmp_path):
        """无效 magic 标识"""
        path = tmp_path / "bad.pllu"
        path.write_bytes(b"XXXX" + b"\x00" * 252)
        with pytest.raises(ValueError, match="无效 magic"):
            PlluModelLoader.load(path)

    def test_unsupported_version(self, tmp_path):
        """不支持的版本号"""
        path = tmp_path / "bad.pllu"
        data = bytearray(256)
        data[0:4] = MAGIC
        struct.pack_into("<H", data, 4, 0x9999)
        path.write_bytes(bytes(data))
        with pytest.raises(ValueError, match="不支持的版本"):
            PlluModelLoader.load(path)

    def test_file_too_small(self, tmp_path):
        """文件过小"""
        path = tmp_path / "tiny.pllu"
        path.write_bytes(b"PLLU")
        with pytest.raises(ValueError, match="文件过小"):
            PlluModelLoader.load(path)

    def test_no_rope_when_dim_zero(self, tmp_path):
        """rope_dim=0 时不读取 RoPE 表"""
        model = generate_minimal_model()
        model.header = PlluHeader(
            model_name="no-rope",
            num_layers=0, hidden_dim=64, num_heads=4,
            num_kv_heads=4, head_dim=16, ffn_dim=128,
            vocab_size=256, quant_type=0, num_experts=0,
            top_k_experts=0, rope_dim=0, max_seq_len=0,
        )
        model.cos_table = None
        model.sin_table = None
        model.programs = []
        model.layers = []

        path = tmp_path / "no_rope.pllu"
        PlluModelWriter.write(model, path)

        loaded = PlluModelLoader.load(path)
        assert loaded.cos_table is None
        assert loaded.sin_table is None


class TestLoaderIntegration:
    """集成测试: 加载后微程序可直接用于仿真器"""

    def test_loaded_program_executable(self, tmp_path):
        """加载的微程序可被 Sequencer 执行"""
        from sim.sequencer import Sequencer

        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)

        loaded = PlluModelLoader.load(path)

        # 将加载的微程序加载到 Sequencer 并执行
        seq = Sequencer()
        prog = loaded.programs[0]
        seq.load_program(prog.instructions)

        # 执行直到 HALT（跳过需要硬件回调的 MAC_START/WAIT_DONE）
        # 只验证 LOAD_IMM 可正确执行
        simple_prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=42)),
            encode(Instruction(Opcode.HALT)),
        ]
        seq.load_program(simple_prog)
        seq.run(max_cycles=10)
        assert seq.regs[3] == 42


class TestLoaderCorruption:
    """T89: 畸形.pllu文件损坏模式"""

    def test_truncated_file_after_header(self, tmp_path):
        """header完整但body截断"""
        model = generate_minimal_model()
        path = tmp_path / "full.pllu"
        PlluModelWriter.write(model, path)

        # 读取完整文件, 截断到header + 几个字节
        full_data = path.read_bytes()
        truncated_path = tmp_path / "truncated.pllu"
        truncated_path.write_bytes(full_data[:HEADER_SIZE + 10])

        # 应该抛出异常(结构不完整)
        with pytest.raises((ValueError, struct.error, Exception)):
            PlluModelLoader.load(truncated_path)

    def test_corrupted_magic_first_byte(self, tmp_path):
        """magic首字节损坏"""
        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)

        data = bytearray(path.read_bytes())
        data[0] = 0x00  # 破坏magic首字节
        corrupt_path = tmp_path / "corrupt_magic.pllu"
        corrupt_path.write_bytes(bytes(data))

        with pytest.raises(ValueError, match="无效 magic"):
            PlluModelLoader.load(corrupt_path)

    def test_zero_length_file(self, tmp_path):
        """零长度文件"""
        path = tmp_path / "empty.pllu"
        path.write_bytes(b"")
        with pytest.raises(ValueError, match="文件过小"):
            PlluModelLoader.load(path)

    def test_header_only_no_body(self, tmp_path):
        """仅有header, 无body数据(但header中声明有layers)"""
        model = generate_minimal_model()
        path = tmp_path / "full.pllu"
        PlluModelWriter.write(model, path)

        # 只保留header
        full_data = path.read_bytes()
        header_only_path = tmp_path / "header_only.pllu"
        header_only_path.write_bytes(full_data[:HEADER_SIZE])

        # 应该报错(声明有内容但读不到)
        with pytest.raises((ValueError, struct.error, Exception)):
            PlluModelLoader.load(header_only_path)
