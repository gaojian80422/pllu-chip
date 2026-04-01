"""PlluModelLoader 扩展测试

覆盖多层模型、权重数据完整性、RoPE 表、微程序边界、错误处理等场景。
"""
import struct
import numpy as np
import pytest
from pathlib import Path

from sim.loader import (
    PlluModelLoader, PlluModelWriter, PlluModel,
    PlluHeader, Program, WeightBlock, LayerWeights,
    MAGIC, VERSION, HEADER_SIZE,
)
from sim.test.fixtures.gen_test_pllu import generate_minimal_model
from sim.isa import Opcode, Instruction, encode, decode

pytestmark = pytest.mark.smoke


# ---------------------------------------------------------------------------
# 辅助函数
# ---------------------------------------------------------------------------

def _make_header(**overrides) -> PlluHeader:
    """构造 PlluHeader，可覆盖任意字段"""
    defaults = dict(
        model_name="test-ext",
        num_layers=1,
        hidden_dim=64,
        num_heads=4,
        num_kv_heads=4,
        head_dim=16,
        ffn_dim=128,
        vocab_size=256,
        quant_type=2,       # FP16，方便精确比对
        num_experts=0,
        top_k_experts=0,
        rope_dim=0,
        max_seq_len=0,
    )
    defaults.update(overrides)
    return PlluHeader(**defaults)


def _make_fp16_weight_block(name: str, shape: tuple[int, ...],
                            rng: np.random.RandomState | None = None) -> WeightBlock:
    """生成 FP16 权重块（quant_type=2 时直接保存 FP16 原始字节）"""
    if rng is None:
        rng = np.random.RandomState(0)
    total = 1
    for s in shape:
        total *= s
    # 生成 FP16 数据，按 uint8 存储（每元素 2 字节）
    fp16_data = rng.uniform(-1.0, 1.0, size=total).astype(np.float16)
    raw = np.frombuffer(fp16_data.tobytes(), dtype=np.uint8)
    scale = np.array([1.0], dtype=np.float16)
    return WeightBlock(name=name, shape=shape, scale_type=0,
                       scales=scale, data=raw)


def _make_w4a4_weight_block(name: str, shape: tuple[int, ...],
                            rng: np.random.RandomState | None = None) -> WeightBlock:
    """生成 W4A4 权重块（4-bit 量化，每元素 0.5 字节）"""
    if rng is None:
        rng = np.random.RandomState(0)
    total = 1
    for s in shape:
        total *= s
    data_bytes = total // 2
    data = rng.randint(0, 256, size=data_bytes, dtype=np.uint8)
    scale = np.array([0.125], dtype=np.float16)
    return WeightBlock(name=name, shape=shape, scale_type=0,
                       scales=scale, data=data)


def _write_and_load(model: PlluModel, tmp_path: Path) -> PlluModel:
    """写入 → 加载的便捷封装"""
    path = tmp_path / "test.pllu"
    PlluModelWriter.write(model, path)
    return PlluModelLoader.load(path)


# ===========================================================================
# 多层模型测试
# ===========================================================================

class TestMultiLayerModels:
    """多层模型结构和数据往返"""

    def test_multi_layer_roundtrip(self, tmp_path):
        """4 层模型，每层权重不同，验证所有层往返一致"""
        rng = np.random.RandomState(123)
        header = _make_header(num_layers=4, quant_type=2)
        layers = []
        for i in range(4):
            blk = _make_fp16_weight_block(f"proj_{i}", (32, 64), rng)
            layers.append(LayerWeights(layer_type=0, blocks=[blk]))

        model = PlluModel(
            header=header, programs=[], cos_table=None,
            sin_table=None, layers=layers,
        )
        loaded = _write_and_load(model, tmp_path)

        assert len(loaded.layers) == 4
        for i, (orig, got) in enumerate(zip(model.layers, loaded.layers)):
            assert len(got.blocks) == 1, f"第 {i} 层块数不匹配"
            np.testing.assert_array_equal(got.blocks[0].data, orig.blocks[0].data)
            assert got.blocks[0].name == f"proj_{i}"

    def test_large_model_header(self, tmp_path):
        """大参数 header（hidden_dim=4096, vocab_size=32000 等）往返"""
        header = _make_header(
            model_name="llama-7b-like",
            num_layers=0,       # 不生成层数据，只验证 header
            hidden_dim=4096,
            num_heads=32,
            num_kv_heads=8,
            head_dim=128,
            ffn_dim=11008,
            vocab_size=32000,
            quant_type=0,
            num_experts=0,
            top_k_experts=0,
            rope_dim=64,
            max_seq_len=0,      # 不写 RoPE 表
        )
        model = PlluModel(
            header=header, programs=[], cos_table=None,
            sin_table=None, layers=[],
        )
        loaded = _write_and_load(model, tmp_path)

        assert loaded.header.hidden_dim == 4096
        assert loaded.header.num_heads == 32
        assert loaded.header.num_kv_heads == 8
        assert loaded.header.head_dim == 128
        assert loaded.header.ffn_dim == 11008
        assert loaded.header.vocab_size == 32000

    def test_many_weight_blocks_per_layer(self, tmp_path):
        """单层 8 个权重块，验证名称和形状均正确"""
        rng = np.random.RandomState(77)
        block_specs = [
            ("q_proj", (64, 64)),
            ("k_proj", (64, 16)),
            ("v_proj", (64, 16)),
            ("o_proj", (64, 64)),
            ("gate_proj", (128, 64)),
            ("up_proj", (128, 64)),
            ("down_proj", (64, 128)),
            ("norm_weight", (64,)),
        ]
        blocks = []
        for name, shape in block_specs:
            blocks.append(_make_fp16_weight_block(name, shape, rng))

        header = _make_header(num_layers=1, quant_type=2)
        layer = LayerWeights(layer_type=0, blocks=blocks)
        model = PlluModel(
            header=header, programs=[], cos_table=None,
            sin_table=None, layers=[layer],
        )
        loaded = _write_and_load(model, tmp_path)

        assert len(loaded.layers) == 1
        loaded_blocks = loaded.layers[0].blocks
        assert len(loaded_blocks) == 8
        for (exp_name, exp_shape), got in zip(block_specs, loaded_blocks):
            assert got.name == exp_name
            assert got.shape == exp_shape


# ===========================================================================
# 权重数据完整性测试
# ===========================================================================

class TestWeightDataIntegrity:
    """权重数据精度、特殊值、大矩阵"""

    def test_weight_data_precision(self, tmp_path):
        """FP16 权重精确 bit 级别往返（非近似）"""
        rng = np.random.RandomState(42)
        shape = (16, 32)
        total = shape[0] * shape[1]
        fp16_values = rng.uniform(-2.0, 2.0, size=total).astype(np.float16)
        raw = np.frombuffer(fp16_values.tobytes(), dtype=np.uint8)
        scale = np.array([1.0], dtype=np.float16)
        blk = WeightBlock(name="precision", shape=shape, scale_type=0,
                          scales=scale, data=raw)

        header = _make_header(num_layers=1, quant_type=2)
        model = PlluModel(
            header=header, programs=[], cos_table=None,
            sin_table=None,
            layers=[LayerWeights(layer_type=0, blocks=[blk])],
        )
        loaded = _write_and_load(model, tmp_path)

        loaded_raw = loaded.layers[0].blocks[0].data
        # 字节级精确比对
        np.testing.assert_array_equal(loaded_raw, raw)
        # 还原为 FP16 后与原始值 bit-exact
        loaded_fp16 = np.frombuffer(loaded_raw.tobytes(), dtype=np.float16)
        np.testing.assert_array_equal(loaded_fp16, fp16_values)

    def test_large_weight_matrix(self, tmp_path):
        """128x128 FP16 权重矩阵往返"""
        rng = np.random.RandomState(99)
        shape = (128, 128)
        blk = _make_fp16_weight_block("large_mat", shape, rng)

        header = _make_header(num_layers=1, quant_type=2)
        model = PlluModel(
            header=header, programs=[], cos_table=None,
            sin_table=None,
            layers=[LayerWeights(layer_type=0, blocks=[blk])],
        )
        loaded = _write_and_load(model, tmp_path)

        got = loaded.layers[0].blocks[0]
        assert got.shape == (128, 128)
        np.testing.assert_array_equal(got.data, blk.data)

    def test_weight_special_values(self, tmp_path):
        """权重包含 0, -0, inf, -inf, NaN 等特殊值的往返"""
        shape = (8,)
        special = np.array([0.0, -0.0, np.inf, -np.inf,
                            np.nan, 1.0, -1.0, 65504.0],
                           dtype=np.float16)
        raw = np.frombuffer(special.tobytes(), dtype=np.uint8)
        scale = np.array([1.0], dtype=np.float16)
        blk = WeightBlock(name="special", shape=shape, scale_type=0,
                          scales=scale, data=raw)

        header = _make_header(num_layers=1, quant_type=2)
        model = PlluModel(
            header=header, programs=[], cos_table=None,
            sin_table=None,
            layers=[LayerWeights(layer_type=0, blocks=[blk])],
        )
        loaded = _write_and_load(model, tmp_path)

        loaded_fp16 = np.frombuffer(
            loaded.layers[0].blocks[0].data.tobytes(), dtype=np.float16)
        # 字节级比对（NaN 的 bit pattern 也必须一致）
        np.testing.assert_array_equal(
            loaded.layers[0].blocks[0].data, raw)
        # 逐元素语义验证
        assert loaded_fp16[0] == 0.0    # +0
        assert loaded_fp16[1] == 0.0    # -0（数值相等）
        assert np.signbit(loaded_fp16[1])  # -0 的符号位
        assert np.isinf(loaded_fp16[2]) and loaded_fp16[2] > 0
        assert np.isinf(loaded_fp16[3]) and loaded_fp16[3] < 0
        assert np.isnan(loaded_fp16[4])

    def test_different_quant_types(self, tmp_path):
        """quant_type=0,1,2 分别往返正确（3 为未知类型，期望报错或不出现）"""
        rng = np.random.RandomState(55)
        for qt in (0, 1, 2):
            header = _make_header(num_layers=1, quant_type=qt)
            shape = (32, 32)
            total = shape[0] * shape[1]
            if qt in (0, 1):
                # 4-bit: 0.5 B/elem
                data_bytes = total // 2
                data = rng.randint(0, 256, size=data_bytes, dtype=np.uint8)
            else:
                # FP16: 2 B/elem
                data = np.frombuffer(
                    rng.uniform(-1, 1, total).astype(np.float16).tobytes(),
                    dtype=np.uint8)
            scale = np.array([0.5], dtype=np.float16)
            blk = WeightBlock(name="w", shape=shape, scale_type=0,
                              scales=scale, data=data)
            model = PlluModel(
                header=header, programs=[], cos_table=None,
                sin_table=None,
                layers=[LayerWeights(layer_type=0, blocks=[blk])],
            )
            qt_dir = tmp_path / f"qt{qt}"
            qt_dir.mkdir()
            loaded = _write_and_load(model, qt_dir)

            assert loaded.header.quant_type == qt
            np.testing.assert_array_equal(loaded.layers[0].blocks[0].data, data)


# ===========================================================================
# RoPE 表测试
# ===========================================================================

class TestRopeTable:
    """RoPE cos/sin 预计算表"""

    def test_large_rope_table(self, tmp_path):
        """rope_dim=128, max_seq_len=2048，验证表大小和数值"""
        rope_dim = 128
        max_seq_len = 2048
        header = _make_header(
            num_layers=0, rope_dim=rope_dim, max_seq_len=max_seq_len)

        freqs = 1.0 / (10000.0 ** (2.0 * np.arange(rope_dim) / 256))
        positions = np.arange(max_seq_len).reshape(-1, 1)
        angles = positions * freqs.reshape(1, -1)
        cos_table = np.cos(angles).astype(np.float16)
        sin_table = np.sin(angles).astype(np.float16)

        model = PlluModel(
            header=header, programs=[], cos_table=cos_table,
            sin_table=sin_table, layers=[],
        )
        loaded = _write_and_load(model, tmp_path)

        assert loaded.cos_table is not None
        assert loaded.sin_table is not None
        assert loaded.cos_table.shape == (max_seq_len, rope_dim)
        assert loaded.sin_table.shape == (max_seq_len, rope_dim)
        np.testing.assert_array_equal(loaded.cos_table, cos_table)
        np.testing.assert_array_equal(loaded.sin_table, sin_table)

    def test_rope_cos_sin_independence(self, tmp_path):
        """cos 和 sin 表是独立的，不会互相混淆"""
        rope_dim = 16
        max_seq_len = 64
        header = _make_header(
            num_layers=0, rope_dim=rope_dim, max_seq_len=max_seq_len)

        # 故意让 cos 全为 1.0，sin 全为 -1.0，确保不会混淆
        cos_table = np.ones((max_seq_len, rope_dim), dtype=np.float16)
        sin_table = np.full((max_seq_len, rope_dim), -1.0, dtype=np.float16)

        model = PlluModel(
            header=header, programs=[], cos_table=cos_table,
            sin_table=sin_table, layers=[],
        )
        loaded = _write_and_load(model, tmp_path)

        # cos 全为 1.0
        assert np.all(loaded.cos_table == np.float16(1.0))
        # sin 全为 -1.0
        assert np.all(loaded.sin_table == np.float16(-1.0))
        # 两者不相等
        assert not np.array_equal(loaded.cos_table, loaded.sin_table)


# ===========================================================================
# 微程序测试
# ===========================================================================

class TestProgramSection:
    """微程序段的边界和内容"""

    def test_empty_program(self, tmp_path):
        """空微程序（0 条指令）写入和加载"""
        header = _make_header(num_layers=0)
        empty_prog = Program(prog_type=0, instructions=[])
        model = PlluModel(
            header=header, programs=[empty_prog], cos_table=None,
            sin_table=None, layers=[],
        )
        loaded = _write_and_load(model, tmp_path)

        assert len(loaded.programs) == 1
        assert loaded.programs[0].prog_type == 0
        assert loaded.programs[0].instructions == []

    def test_large_program(self, tmp_path):
        """1024 条指令的微程序，验证全部往返"""
        rng = np.random.RandomState(7)
        header = _make_header(num_layers=0)
        # 生成 1024 条 LOAD_IMM 指令，imm 各不相同
        instructions = []
        for i in range(1024):
            imm_val = i & 0x3FFF  # 14-bit 立即数范围
            instructions.append(
                encode(Instruction(Opcode.LOAD_IMM, dst=(i % 16), imm=imm_val)))
        prog = Program(prog_type=0, instructions=instructions)
        model = PlluModel(
            header=header, programs=[prog], cos_table=None,
            sin_table=None, layers=[],
        )
        loaded = _write_and_load(model, tmp_path)

        assert len(loaded.programs) == 1
        assert len(loaded.programs[0].instructions) == 1024
        assert loaded.programs[0].instructions == instructions
        # 验证每条指令可解码
        for word in loaded.programs[0].instructions:
            inst = decode(word)
            assert inst.opcode == Opcode.LOAD_IMM

    def test_program_all_opcodes(self, tmp_path):
        """包含多种不同 opcode 的微程序，验证多样性往返"""
        header = _make_header(num_layers=0)
        diverse_opcodes = [
            Opcode.NOP,
            Opcode.LOAD_IMM,
            Opcode.MOVE,
            Opcode.MAC_START,
            Opcode.VEC_OP,
            Opcode.LUT_EXEC,
            Opcode.REDUCE_OP,
            Opcode.SET_ROUTE,
            Opcode.DMA_REQ,
            Opcode.SWAP_BUFFER,
            Opcode.WAIT_DONE,
            Opcode.BARRIER,
            Opcode.LOOP_START,
            Opcode.LOOP_END,
            Opcode.BRANCH,
            Opcode.HALT,
        ]
        instructions = []
        for op in diverse_opcodes:
            instructions.append(encode(Instruction(op, dst=0, src1=0,
                                                   src2=0, imm=0)))
        prog = Program(prog_type=0, instructions=instructions)
        model = PlluModel(
            header=header, programs=[prog], cos_table=None,
            sin_table=None, layers=[],
        )
        loaded = _write_and_load(model, tmp_path)

        assert len(loaded.programs[0].instructions) == len(diverse_opcodes)
        for orig_word, loaded_word in zip(instructions,
                                          loaded.programs[0].instructions):
            assert orig_word == loaded_word
            orig_inst = decode(orig_word)
            loaded_inst = decode(loaded_word)
            assert orig_inst.opcode == loaded_inst.opcode


# ===========================================================================
# 错误处理边界测试
# ===========================================================================

class TestErrorEdgeCases:
    """错误和边界条件"""

    def test_partial_weight_data(self, tmp_path):
        """文件在权重数据中间截断，应抛出异常"""
        # 先写一个正常模型
        rng = np.random.RandomState(11)
        header = _make_header(num_layers=1, quant_type=2)
        blk = _make_fp16_weight_block("big", (64, 64), rng)
        model = PlluModel(
            header=header, programs=[], cos_table=None,
            sin_table=None,
            layers=[LayerWeights(layer_type=0, blocks=[blk])],
        )
        full_path = tmp_path / "full.pllu"
        PlluModelWriter.write(model, full_path)
        full_data = full_path.read_bytes()

        # 截断：保留 header + 部分权重段（比完整文件短很多）
        truncated = full_data[:HEADER_SIZE + 50]
        trunc_path = tmp_path / "truncated_weight.pllu"
        trunc_path.write_bytes(truncated)

        with pytest.raises((ValueError, struct.error, IndexError, Exception)):
            PlluModelLoader.load(trunc_path)

    def test_negative_dimensions(self, tmp_path):
        """header 中写入溢出的维度值，加载器应能处理或报错"""
        # 构造一个合法文件，然后手动篡改 hidden_dim 为 0xFFFF（无符号 65535）
        # 由于 header 字段是 uint16，真正的"负值"表现为大正数
        model = PlluModel(
            header=_make_header(num_layers=0),
            programs=[], cos_table=None, sin_table=None, layers=[],
        )
        path = tmp_path / "neg_dim.pllu"
        PlluModelWriter.write(model, path)

        data = bytearray(path.read_bytes())
        # hidden_dim 在 offset 72 (5H 从 70 开始: num_layers@70, hidden_dim@72)
        struct.pack_into("<H", data, 72, 0xFFFF)
        path.write_bytes(bytes(data))

        # 不应崩溃——可能加载成功（hidden_dim=65535）或抛出有意义的异常
        try:
            loaded = PlluModelLoader.load(path)
            # 如果加载成功，验证值被正确读取
            assert loaded.header.hidden_dim == 0xFFFF
        except (ValueError, OverflowError, MemoryError) as e:
            # 合理的错误也可接受
            assert str(e)  # 确保有错误信息

    def test_double_write_load(self, tmp_path):
        """写入 → 加载 → 修改 → 再写入 → 再加载，验证最终状态"""
        rng = np.random.RandomState(33)
        header = _make_header(num_layers=1, quant_type=2)
        blk1 = _make_fp16_weight_block("original", (16, 16), rng)
        model = PlluModel(
            header=header, programs=[], cos_table=None,
            sin_table=None,
            layers=[LayerWeights(layer_type=0, blocks=[blk1])],
        )

        # 第一轮: 写入 → 加载
        path1 = tmp_path / "v1.pllu"
        PlluModelWriter.write(model, path1)
        loaded1 = PlluModelLoader.load(path1)
        np.testing.assert_array_equal(loaded1.layers[0].blocks[0].data,
                                      blk1.data)

        # 修改: 替换权重块
        rng2 = np.random.RandomState(99)
        blk2 = _make_fp16_weight_block("modified", (16, 16), rng2)
        loaded1.layers[0].blocks = [blk2]
        loaded1.header.model_name = "modified-model"

        # 第二轮: 写入 → 加载
        path2 = tmp_path / "v2.pllu"
        PlluModelWriter.write(loaded1, path2)
        loaded2 = PlluModelLoader.load(path2)

        # 验证最终状态是修改后的版本
        assert loaded2.header.model_name == "modified-model"
        assert loaded2.layers[0].blocks[0].name == "modified"
        np.testing.assert_array_equal(loaded2.layers[0].blocks[0].data,
                                      blk2.data)
        # 确保不是旧数据
        assert not np.array_equal(loaded2.layers[0].blocks[0].data,
                                  blk1.data)
