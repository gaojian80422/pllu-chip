"""Input refresh barrier 扩展测试：gather 机制的多种拓扑/数据/地址/边界场景。"""

import numpy as np
import pytest

from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode

pytestmark = pytest.mark.smoke


# ---------------------------------------------------------------------------
# 辅助函数
# ---------------------------------------------------------------------------

def _barrier_program(imm: int) -> list:
    """生成 BARRIER(imm) + HALT 的最小微程序。"""
    return [
        encode(Instruction(Opcode.BARRIER, imm=imm)),
        encode(Instruction(Opcode.HALT)),
    ]


def _setup_tile(rows: int, cols: int, full_dim: int,
                src_addr: int = 0x0000, l2_base: int = 0x000000,
                vector_dims: set[int] | None = None,
                dram_size: int = 1 * 1024 * 1024) -> Tile:
    """创建 Tile 并配置 input refresh。"""
    tile = Tile(rows=rows, cols=cols, dram_size=dram_size)
    dims = vector_dims if vector_dims is not None else {full_dim}
    tile.configure_input_refresh(vector_dims=dims, src_addr=src_addr, l2_base=l2_base)
    return tile


def _write_shard(tile: Tile, pllu_idx: int, data: np.ndarray,
                 src_addr: int = 0x0000) -> None:
    """向指定 PLLU 的 L1 写入 FP16 数据。"""
    tile.pllus[pllu_idx].l1.write_block(src_addr, data.astype(np.float16).tobytes())


def _run_barrier(tile: Tile, imm: int, max_cycles: int = 200) -> int:
    """重置 sequencer 状态、加载 barrier 程序并运行。"""
    for pllu in tile.pllus:
        pllu.sequencer.reset()
    tile.load_program(_barrier_program(imm))
    tile.write_pllu_ids()
    return tile.run(max_cycles=max_cycles)


def _read_l2_fp16(tile: Tile, addr: int, count: int) -> np.ndarray:
    """从 L2 读取 count 个 FP16 元素。"""
    raw = tile.l2.read_block(addr, count * 2)
    return np.frombuffer(raw, dtype=np.float16).copy()


# ===========================================================================
# 基础 gather 测试 — 不同拓扑
# ===========================================================================

class TestBasicGather:
    """不同 Tile 尺寸下的 gather 功能。"""

    def test_gather_1x1(self):
        """1×1 拓扑 (单 PLLU)，dim=8 → L2 收到完全相同的 8 个元素。"""
        full_dim = 8
        tile = _setup_tile(1, 1, full_dim)
        data = np.arange(1, full_dim + 1, dtype=np.float16)
        _write_shard(tile, 0, data)

        cycles = _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        np.testing.assert_array_equal(gathered, data)
        assert cycles > 0

    def test_gather_2x2(self):
        """2×2 拓扑 (4 PLLU)，dim=32 (每 PLLU 8 元素) → L2 拼接 32 元素。"""
        full_dim = 32
        tile = _setup_tile(2, 2, full_dim)
        num_pllus = 4
        elems_per = full_dim // num_pllus  # 8

        expected_parts = []
        for i in range(num_pllus):
            shard = np.arange(i * elems_per, (i + 1) * elems_per, dtype=np.float16)
            _write_shard(tile, i, shard)
            expected_parts.append(shard)

        cycles = _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        expected = np.concatenate(expected_parts)
        np.testing.assert_array_equal(gathered, expected)
        assert cycles > 0

    def test_gather_4x4(self):
        """4×4 拓扑 (16 PLLU)，dim=128 (每 PLLU 8 元素) → L2 获得完整 128 元素。"""
        full_dim = 128
        tile = _setup_tile(4, 4, full_dim)
        num_pllus = 16
        elems_per = full_dim // num_pllus  # 8

        expected_parts = []
        for i in range(num_pllus):
            shard = np.arange(i * elems_per, (i + 1) * elems_per, dtype=np.float16)
            _write_shard(tile, i, shard)
            expected_parts.append(shard)

        cycles = _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        expected = np.concatenate(expected_parts)
        np.testing.assert_array_equal(gathered, expected)
        assert cycles > 0

    def test_gather_1x4(self):
        """1×4 拓扑 (4 PLLU 单行) — 非方阵同样正确 gather。"""
        full_dim = 16
        tile = _setup_tile(1, 4, full_dim)
        num_pllus = 4
        elems_per = full_dim // num_pllus  # 4

        expected_parts = []
        for i in range(num_pllus):
            shard = np.array([10.0 * i + j for j in range(elems_per)], dtype=np.float16)
            _write_shard(tile, i, shard)
            expected_parts.append(shard)

        cycles = _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        expected = np.concatenate(expected_parts)
        np.testing.assert_array_equal(gathered, expected)
        assert cycles > 0


# ===========================================================================
# 数据模式测试
# ===========================================================================

class TestDataPatterns:
    """不同数据模式下的 gather 正确性。"""

    def test_gather_sequential_values(self):
        """每个 PLLU 填入 [id*8, id*8+1, ..., id*8+7]，验证 L2 顺序拼接。"""
        full_dim = 32
        tile = _setup_tile(2, 2, full_dim)
        num_pllus = 4
        elems_per = full_dim // num_pllus  # 8

        for i in range(num_pllus):
            shard = np.arange(i * elems_per, (i + 1) * elems_per, dtype=np.float16)
            _write_shard(tile, i, shard)

        _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        expected = np.arange(0, full_dim, dtype=np.float16)
        np.testing.assert_array_equal(gathered, expected)

    def test_gather_zero_data(self):
        """所有 PLLU 数据为零 → L2 结果也全为零。"""
        full_dim = 8
        tile = _setup_tile(1, 2, full_dim)
        num_pllus = 2
        elems_per = full_dim // num_pllus  # 4

        for i in range(num_pllus):
            _write_shard(tile, i, np.zeros(elems_per, dtype=np.float16))

        _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        np.testing.assert_array_equal(gathered, np.zeros(full_dim, dtype=np.float16))

    def test_gather_negative_values(self):
        """负值 FP16 经过 gather 后保持不变。"""
        full_dim = 4
        tile = _setup_tile(1, 2, full_dim)
        # PLLU 0: [-1, -2], PLLU 1: [-3, -4]
        _write_shard(tile, 0, np.array([-1.0, -2.0], dtype=np.float16))
        _write_shard(tile, 1, np.array([-3.0, -4.0], dtype=np.float16))

        _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        expected = np.array([-1.0, -2.0, -3.0, -4.0], dtype=np.float16)
        np.testing.assert_array_equal(gathered, expected)

    def test_gather_mixed_magnitude(self):
        """不同 PLLU 持有不同量级的数据 — 验证无精度丢失。"""
        full_dim = 8
        tile = _setup_tile(1, 2, full_dim)
        # PLLU 0: 微小值
        small = np.array([0.001, 0.002, 0.003, 0.004], dtype=np.float16)
        # PLLU 1: 较大值
        large = np.array([100.0, 200.0, 300.0, 400.0], dtype=np.float16)
        _write_shard(tile, 0, small)
        _write_shard(tile, 1, large)

        _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        expected = np.concatenate([small, large])
        np.testing.assert_array_equal(gathered, expected)


# ===========================================================================
# 多维度 / 非标准维度
# ===========================================================================

class TestMultipleDimensions:
    """多维度配置与非 2 的幂维度。"""

    def test_gather_multiple_dims(self):
        """vector_dims 含多个维度 — 每个维度对应的 barrier imm 都触发 gather。"""
        tile = Tile(rows=1, cols=2)
        tile.configure_input_refresh(vector_dims={4, 8}, src_addr=0x0000, l2_base=0x000000)

        # --- 先测试 dim=4 ---
        _write_shard(tile, 0, np.array([1.0, 2.0], dtype=np.float16))
        _write_shard(tile, 1, np.array([3.0, 4.0], dtype=np.float16))
        _run_barrier(tile, imm=4)

        gathered_4 = _read_l2_fp16(tile, 0x000000, 4)
        np.testing.assert_array_equal(
            gathered_4, np.array([1.0, 2.0, 3.0, 4.0], dtype=np.float16))

        # --- 再测试 dim=8 ---
        _write_shard(tile, 0, np.array([10.0, 20.0, 30.0, 40.0], dtype=np.float16))
        _write_shard(tile, 1, np.array([50.0, 60.0, 70.0, 80.0], dtype=np.float16))
        _run_barrier(tile, imm=8)

        gathered_8 = _read_l2_fp16(tile, 0x000000, 8)
        np.testing.assert_array_equal(
            gathered_8,
            np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16))

    def test_gather_dim_not_power_of_2(self):
        """非 2 的幂维度 (dim=6, 2 PLLU, 各 3 元素)。"""
        full_dim = 6
        tile = _setup_tile(1, 2, full_dim)

        _write_shard(tile, 0, np.array([1.0, 2.0, 3.0], dtype=np.float16))
        _write_shard(tile, 1, np.array([4.0, 5.0, 6.0], dtype=np.float16))

        _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        expected = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], dtype=np.float16)
        np.testing.assert_array_equal(gathered, expected)


# ===========================================================================
# L2 地址测试
# ===========================================================================

class TestL2Addressing:
    """gather 目标地址/源地址偏移。"""

    def test_gather_nonzero_l2_base(self):
        """l2_base=0x1000 — 数据写入 L2 的正确偏移位置。"""
        full_dim = 4
        l2_base = 0x1000
        tile = _setup_tile(1, 2, full_dim, l2_base=l2_base)

        _write_shard(tile, 0, np.array([10.0, 20.0], dtype=np.float16))
        _write_shard(tile, 1, np.array([30.0, 40.0], dtype=np.float16))

        _run_barrier(tile, full_dim)

        # 正确地址处有数据
        gathered = _read_l2_fp16(tile, l2_base, full_dim)
        expected = np.array([10.0, 20.0, 30.0, 40.0], dtype=np.float16)
        np.testing.assert_array_equal(gathered, expected)

        # 原地址 0x000000 处不应有我们写入的数据 (仍为零)
        zero_region = _read_l2_fp16(tile, 0x000000, full_dim)
        np.testing.assert_array_equal(zero_region, np.zeros(full_dim, dtype=np.float16))

    def test_gather_nonzero_src_addr(self):
        """src_addr=0x100 — 从 L1 的正确偏移地址读取 shard。"""
        full_dim = 4
        src_addr = 0x100
        tile = _setup_tile(1, 2, full_dim, src_addr=src_addr)

        # 在 L1 地址 0x100 处写入数据
        tile.pllus[0].l1.write_block(src_addr,
                                     np.array([5.0, 6.0], dtype=np.float16).tobytes())
        tile.pllus[1].l1.write_block(src_addr,
                                     np.array([7.0, 8.0], dtype=np.float16).tobytes())

        # 在 L1 地址 0x000 处写入不同的数据（不应被读取）
        tile.pllus[0].l1.write_block(0x0000,
                                     np.array([99.0, 99.0], dtype=np.float16).tobytes())
        tile.pllus[1].l1.write_block(0x0000,
                                     np.array([99.0, 99.0], dtype=np.float16).tobytes())

        _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        # 应该读取的是 src_addr=0x100 处的数据，而非 0x0000 处的 99
        expected = np.array([5.0, 6.0, 7.0, 8.0], dtype=np.float16)
        np.testing.assert_array_equal(gathered, expected)


# ===========================================================================
# 额外 marker
# ===========================================================================

class TestExtraMarkers:
    """extra_markers 支持把 barrier imm 映射到自定义 gather 目标槽。"""

    def test_extra_marker_writes_to_custom_l2_offset(self):
        """自定义 marker 应写到 l2_base + l2_offset，而非默认 input_base。"""
        tile = Tile(rows=1, cols=2)
        tile.configure_input_refresh(
            vector_dims=set(),
            src_addr=0x0000,
            l2_base=0x1000,
            extra_markers={77: (4, 0x0200)},
        )

        _write_shard(tile, 0, np.array([1.0, 2.0], dtype=np.float16))
        _write_shard(tile, 1, np.array([3.0, 4.0], dtype=np.float16))

        _run_barrier(tile, imm=77)

        gathered = _read_l2_fp16(tile, 0x1200, 4)
        np.testing.assert_array_equal(
            gathered, np.array([1.0, 2.0, 3.0, 4.0], dtype=np.float16))

        default_slot = _read_l2_fp16(tile, 0x1000, 4)
        np.testing.assert_array_equal(
            default_slot, np.zeros(4, dtype=np.float16))


# ===========================================================================
# 边界 / 正确性
# ===========================================================================

class TestEdgeCases:
    """覆写、L1 不变性、排序等边界测试。"""

    def test_gather_overwrite(self):
        """两次 barrier，第二次用不同数据 → L2 保留最新结果。"""
        full_dim = 4
        tile = _setup_tile(1, 2, full_dim)

        # 第一轮
        _write_shard(tile, 0, np.array([1.0, 2.0], dtype=np.float16))
        _write_shard(tile, 1, np.array([3.0, 4.0], dtype=np.float16))
        _run_barrier(tile, full_dim)

        first = _read_l2_fp16(tile, 0x000000, full_dim)
        np.testing.assert_array_equal(
            first, np.array([1.0, 2.0, 3.0, 4.0], dtype=np.float16))

        # 第二轮 — 更换数据
        _write_shard(tile, 0, np.array([10.0, 20.0], dtype=np.float16))
        _write_shard(tile, 1, np.array([30.0, 40.0], dtype=np.float16))
        _run_barrier(tile, full_dim)

        second = _read_l2_fp16(tile, 0x000000, full_dim)
        np.testing.assert_array_equal(
            second, np.array([10.0, 20.0, 30.0, 40.0], dtype=np.float16))

    def test_gather_preserves_l1(self):
        """barrier 后各 PLLU 的 L1 数据不被修改。"""
        full_dim = 4
        src_addr = 0x0000
        tile = _setup_tile(1, 2, full_dim, src_addr=src_addr)

        shard0 = np.array([1.5, 2.5], dtype=np.float16)
        shard1 = np.array([3.5, 4.5], dtype=np.float16)
        _write_shard(tile, 0, shard0, src_addr)
        _write_shard(tile, 1, shard1, src_addr)

        _run_barrier(tile, full_dim)

        # 验证 L1 未被 gather 过程修改
        l1_0 = np.frombuffer(
            tile.pllus[0].l1.read_block(src_addr, 4), dtype=np.float16).copy()
        l1_1 = np.frombuffer(
            tile.pllus[1].l1.read_block(src_addr, 4), dtype=np.float16).copy()
        np.testing.assert_array_equal(l1_0, shard0)
        np.testing.assert_array_equal(l1_1, shard1)

    def test_gather_ordering(self):
        """验证 L2 中数据按 PLLU id 升序排列 — PLLU 0 在最前，依次排列。"""
        full_dim = 16
        tile = _setup_tile(2, 2, full_dim)
        num_pllus = 4
        elems_per = full_dim // num_pllus  # 4

        # 用明确可区分的数据：PLLU i 的 shard 全为 (i+1)*100
        for i in range(num_pllus):
            val = np.float16((i + 1) * 100.0)
            shard = np.full(elems_per, val, dtype=np.float16)
            _write_shard(tile, i, shard)

        _run_barrier(tile, full_dim)

        gathered = _read_l2_fp16(tile, 0x000000, full_dim)
        for i in range(num_pllus):
            segment = gathered[i * elems_per:(i + 1) * elems_per]
            expected_val = np.float16((i + 1) * 100.0)
            np.testing.assert_array_equal(
                segment, np.full(elems_per, expected_val, dtype=np.float16),
                err_msg=f"PLLU {i} 的数据段位置或值不正确")
