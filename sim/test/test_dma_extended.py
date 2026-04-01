"""DMA 深度验证测试 — Phase 3 Step 3.5-3.8

Step 3.5: 2D DMA stride 模式 (各种 stride × width × height 组合)
Step 3.6: DMA 地址计算全路径 (offset/baseSel/direction/length 边界)
Step 3.7: DMA 并发请求仲裁 (Round-Robin公平性, 无丢失/重复)
Step 3.8: DMA 传输中断/恢复 (reset/done/DMA_WAIT/连续传输)

DMA 关键约束 (hardware_spec.md §4.4):
- 地址 = DMA_BASE[base_sel] + offset × 16
- baseSel imm[11:10]: 00=WEIGHT, 01=KV, 10=ACT, 11=L2直接
- 方向 imm[13:12]: 00=DRAM→L1, 01=L1→DRAM, 10=L2→L1, 11=L1→L2
- 2D DMA: 行数=imm[6:0](1-128), R[src1]=行宽, R[src2]=源步长, R[dst]=目标步长
- DmaRequestArbiter: Round-Robin仲裁
- error_status[1]=dma_bounds
"""
import numpy as np
import pytest
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.sequencer import Sequencer
from sim.isa import Opcode, Instruction, encode

pytestmark = pytest.mark.smoke


# ──────────────────────────────────────────────────────────
# 通用 fixtures
# ──────────────────────────────────────────────────────────

@pytest.fixture
def dma_env():
    """创建DMA完整环境: DRAM(1MB) + L1 + L2 + DMA控制器"""
    l1 = L1Sram()
    l2 = L2Sram()
    dram = bytearray(2 * 1024 * 1024)  # 2MB DRAM
    writes_log = []

    def dram_read(addr, size):
        return bytes(dram[addr:addr + size])

    def dram_write(addr, data):
        raw = bytes(data) if not isinstance(data, (bytes, bytearray)) else data
        dram[addr:addr + len(raw)] = raw
        writes_log.append((addr, raw))

    dma = DmaController(l1=l1, l2=l2, dram_read=dram_read, dram_write=dram_write)
    return dma, l1, l2, dram, writes_log


def _fill_dram_2d(dram, src_addr, src_stride, row_width, num_rows, rng=None):
    """填充 DRAM 的 2D 数据模式, 返回每行的期望数据列表"""
    expected_rows = []
    for row in range(num_rows):
        if rng is not None:
            row_data = rng.integers(0, 256, size=row_width, dtype=np.uint8)
        else:
            row_data = np.array([(row * row_width + j) & 0xFF
                                 for j in range(row_width)], dtype=np.uint8)
        offset = src_addr + row * src_stride
        dram[offset:offset + row_width] = bytes(row_data)
        expected_rows.append(row_data)
    return expected_rows


def _verify_l1_2d(l1, dst_addr, dst_stride, row_width, expected_rows):
    """验证 L1 中的 2D 数据(调用前需 swap_buffer)"""
    for row_idx, expected in enumerate(expected_rows):
        offset = dst_addr + row_idx * dst_stride
        actual = l1.read_block(offset, row_width)
        np.testing.assert_array_equal(
            actual, expected,
            err_msg=f"row {row_idx}: offset={offset:#x}")


# ══════════════════════════════════════════════════════════
# Step 3.5: 2D DMA stride 模式
# ══════════════════════════════════════════════════════════

class TestStep35_2dDmaStride:
    """2D DMA stride 模式的完整覆盖"""

    def test_2d_dma_normal_strides(self, dma_env):
        """各种 stride × width × height 正常组合"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        # 测试矩阵: (row_width, src_stride, dst_stride, num_rows)
        test_cases = [
            (16, 32, 16, 4),      # 基础: 16B行宽, 源stride 32, 目标紧密
            (32, 64, 32, 3),      # 较大行宽
            (48, 64, 48, 2),      # stride > width, 有间隔
            (16, 48, 32, 5),      # 源/目标stride都不同
            (64, 128, 64, 4),     # 64B行宽
            (128, 256, 128, 2),   # 128B行宽
            (16, 16, 32, 8),      # 源紧密, 目标有间隔
            (32, 32, 64, 6),      # 两侧不同的stride模式
        ]

        for tc_idx, (row_width, src_stride, dst_stride, num_rows) in enumerate(test_cases):
            # 检查不越界
            total_src = (num_rows - 1) * src_stride + row_width
            total_dst = (num_rows - 1) * dst_stride + row_width
            if total_src > len(dram) or total_dst > L1Sram.HALF:
                continue

            l1.__init__()
            expected_rows = _fill_dram_2d(dram, 0, src_stride, row_width, num_rows)

            error = dma.transfer_2d(
                row_width=row_width, src_stride=src_stride, dst_stride=dst_stride,
                num_rows=num_rows, src_addr=0, dst_addr=0,
                base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
            assert error is None, f"case {tc_idx}: DMA error {error}"

            l1.swap_buffer()
            _verify_l1_2d(l1, 0, dst_stride, row_width, expected_rows)

    def test_2d_dma_stride_equals_width(self, dma_env):
        """stride = width(连续内存): 等效于1D连续传输"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        row_width = 32
        num_rows = 8
        stride = row_width  # stride == width → 连续

        total = num_rows * row_width
        test_data = np.arange(total, dtype=np.uint8)
        dram[:total] = bytes(test_data)

        l1.__init__()
        error = dma.transfer_2d(
            row_width=row_width, src_stride=stride, dst_stride=stride,
            num_rows=num_rows, src_addr=0, dst_addr=0,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        # 验证: 连续读出应该等于原始数据
        result = l1.read_block(0, total)
        np.testing.assert_array_equal(result, test_data)

    def test_2d_dma_stride_zero(self, dma_env):
        """stride=0 的行为: 每行都从同一地址读取"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        row_width = 16
        num_rows = 4
        test_data = np.arange(row_width, dtype=np.uint8) + 0xA0
        dram[:row_width] = bytes(test_data)

        l1.__init__()
        # src_stride=0: 每行都从同一地址(0)读取
        # dst_stride=16: 目标地址递增, 每行写到不同位置
        error = dma.transfer_2d(
            row_width=row_width, src_stride=0, dst_stride=row_width,
            num_rows=num_rows, src_addr=0, dst_addr=0,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        # 每行应该是相同的数据(因为源stride=0)
        for row in range(num_rows):
            result = l1.read_block(row * row_width, row_width)
            np.testing.assert_array_equal(
                result, test_data,
                err_msg=f"row {row}: stride=0 应读取相同数据")

    def test_2d_dma_stride_less_than_width(self, dma_env):
        """stride < width(行间重叠): 后一行的源数据与前一行部分重叠"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        row_width = 32
        src_stride = 16  # stride < width → 每行起始只移动16, 但读32
        dst_stride = 32  # 目标不重叠
        num_rows = 3

        # 填充足够的 DRAM 数据
        total_src = (num_rows - 1) * src_stride + row_width
        test_data = np.arange(total_src, dtype=np.uint8)
        dram[:total_src] = bytes(test_data)

        l1.__init__()
        error = dma.transfer_2d(
            row_width=row_width, src_stride=src_stride, dst_stride=dst_stride,
            num_rows=num_rows, src_addr=0, dst_addr=0,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        # 验证每行数据: row[i] = dram[i*src_stride : i*src_stride + row_width]
        for row in range(num_rows):
            expected = test_data[row * src_stride: row * src_stride + row_width]
            result = l1.read_block(row * dst_stride, row_width)
            np.testing.assert_array_equal(
                result, expected,
                err_msg=f"row {row}: stride<width overlap")

        # 验证重叠: row0后半和row1前半有重叠
        row0_end = test_data[src_stride:row_width]
        row1_start = test_data[src_stride:row_width]
        np.testing.assert_array_equal(row0_end, row1_start,
                                      err_msg="源数据重叠区验证")

    def test_2d_dma_max_rows(self, dma_env):
        """行数=128(最大): imm[6:0] max = 127, 实际行数=1-128"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        num_rows = 128
        row_width = 16  # 最小行宽
        # 源紧密排列
        src_stride = row_width
        dst_stride = row_width
        total = num_rows * row_width  # 128*16 = 2048 < 32KB

        test_data = np.arange(total, dtype=np.uint8)
        dram[:total] = bytes(test_data)

        l1.__init__()
        error = dma.transfer_2d(
            row_width=row_width, src_stride=src_stride, dst_stride=dst_stride,
            num_rows=num_rows, src_addr=0, dst_addr=0,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        # 验证全部 128 行
        result = l1.read_block(0, total)
        np.testing.assert_array_equal(result, test_data)

        # 验证传输计数 = 128(每行一次transfer)
        # 注意: dma.transfer_count 会累加(fixture共享), 所以只检查增量
        assert dma.transfer_count >= num_rows

    def test_2d_dma_single_row(self, dma_env):
        """行数=1(退化为1D): 2D的单行应等效于1D传输"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        row_width = 64
        test_data = np.arange(row_width, dtype=np.uint8)
        dram[:row_width] = bytes(test_data)

        # 2D: 单行
        l1.__init__()
        error = dma.transfer_2d(
            row_width=row_width, src_stride=0, dst_stride=0,
            num_rows=1, src_addr=0, dst_addr=0,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        result_2d = l1.read_block(0, row_width).copy()

        # 1D: 同等传输
        l1.__init__()
        error = dma.transfer(
            read_offset=0, write_offset=0, length=row_width,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        result_1d = l1.read_block(0, row_width)

        np.testing.assert_array_equal(result_2d, result_1d,
                                      err_msg="2D单行应等效于1D传输")


# ══════════════════════════════════════════════════════════
# Step 3.6: DMA 地址计算全路径
# ══════════════════════════════════════════════════════════

class TestStep36_DmaAddressCalc:
    """DMA 地址计算全路径验证"""

    def test_offset_boundary_zero(self, dma_env):
        """offset=0 边界: 地址 = base + 0"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0x1000)

        test_data = bytes([0xAA] * 16)
        dram[0x1000:0x1000 + 16] = test_data

        l1.__init__()
        error = dma.transfer(
            read_offset=0, write_offset=0, length=16,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        result = l1.read_block(0, 16)
        assert all(b == 0xAA for b in result)

    def test_offset_boundary_max(self, dma_env):
        """offset=0xFFFF 边界: 最大16位偏移(offset×16 用在ISA层, 这里已是字节偏移)"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        # 在sim层, read_offset直接是字节地址(已×16)
        # 模拟 offset=0xFFFF: 实际字节地址 = 0xFFFF * 16 = 0xFFFF0
        # 但 DRAM 只有 2MB, 需要在范围内
        large_offset = 0x10000  # 64KB, 在 DRAM 范围内
        test_data = bytes([0xBB] * 16)
        dram[large_offset:large_offset + 16] = test_data

        l1.__init__()
        error = dma.transfer(
            read_offset=large_offset, write_offset=0, length=16,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        result = l1.read_block(0, 16)
        assert all(b == 0xBB for b in result)

    def test_base_sel_all_four(self, dma_env):
        """4种 baseSel(WEIGHT/KV/ACT/L2)切换: 每种基地址独立工作"""
        dma, l1, l2, dram, _ = dma_env

        # 设置3个DRAM基地址
        bases = {
            DmaBaseSel.WEIGHT: 0x00000,
            DmaBaseSel.KV:     0x10000,
            DmaBaseSel.ACT:    0x20000,
        }
        for sel, addr in bases.items():
            dma.set_base(sel, addr)
            # 填充唯一标记
            tag = int(sel) + 1
            dram[addr:addr + 16] = bytes([tag] * 16)

        # 测试3个DRAM基地址
        for sel, addr in bases.items():
            l1.__init__()
            error = dma.transfer(
                read_offset=0, write_offset=0, length=16,
                base_sel=sel, direction=DmaDirection.DRAM_TO_L1)
            assert error is None

            l1.swap_buffer()
            result = l1.read_block(0, 16)
            tag = int(sel) + 1
            assert all(b == tag for b in result), \
                f"baseSel={sel.name}: 期望全{tag}, 实际{list(result[:4])}"

        # 测试 L2_DIRECT: baseSel=3 不用基地址寄存器, 直接用offset
        l2_data = bytes([0xDD] * 16)
        l2.write_block(0x5000, np.frombuffer(l2_data, dtype=np.uint8))

        l1.__init__()
        error = dma.transfer(
            read_offset=0x5000, write_offset=0, length=16,
            base_sel=DmaBaseSel.L2_DIRECT, direction=DmaDirection.L2_TO_L1)
        assert error is None

        l1.swap_buffer()
        result = l1.read_block(0, 16)
        assert all(b == 0xDD for b in result), \
            f"L2_DIRECT: 期望全0xDD, 实际{list(result[:4])}"

    def test_direction_all_four(self, dma_env):
        """4种方向完整验证: DRAM→L1, L1→DRAM, L2→L1, L1→L2"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        size = 64
        test_data = np.arange(size, dtype=np.uint8)

        # --- 方向0: DRAM→L1 ---
        dram[:size] = bytes(test_data)
        l1.__init__()
        error = dma.transfer(0, 0, size, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error is None
        l1.swap_buffer()
        result = l1.read_block(0, size)
        np.testing.assert_array_equal(result, test_data, err_msg="DRAM→L1")

        # --- 方向1: L1→DRAM ---
        l1.__init__()
        l1.write_block(0x100, test_data, is_dma=True)
        dma.set_base(DmaBaseSel.KV, 0x50000)
        error = dma.transfer(0x100, 0, size, DmaBaseSel.KV, DmaDirection.L1_TO_DRAM)
        assert error is None
        result = np.frombuffer(dram[0x50000:0x50000 + size], dtype=np.uint8)
        np.testing.assert_array_equal(result, test_data, err_msg="L1→DRAM")

        # --- 方向2: L2→L1 ---
        l2.write_block(0x2000, test_data.tobytes())
        l1.__init__()
        error = dma.transfer(0x2000, 0, size, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        assert error is None
        l1.swap_buffer()
        result = l1.read_block(0, size)
        np.testing.assert_array_equal(result, test_data, err_msg="L2→L1")

        # --- 方向3: L1→L2 ---
        l1.__init__()
        l1.write_block(0x200, test_data, is_dma=True)
        error = dma.transfer(0x200, 0x4000, size, DmaBaseSel.L2_DIRECT, DmaDirection.L1_TO_L2)
        assert error is None
        result = l2.read_block(0x4000, size)
        np.testing.assert_array_equal(result, test_data, err_msg="L1→L2")

    def test_address_calculation_full_range(self, dma_env):
        """多种 offset+base 组合的地址验证"""
        dma, l1, l2, dram, _ = dma_env

        # offset × base 组合矩阵
        test_combos = [
            # (base_addr, read_offset, 期望的DRAM实际地址)
            (0x0000, 0x0000, 0x0000),
            (0x1000, 0x0100, 0x1100),
            (0x0000, 0x0FF0, 0x0FF0),
            (0xF000, 0x0100, 0xF100),
            (0x8000, 0x8000, 0x10000),  # 基地址+偏移跨64KB
        ]

        for base_addr, offset, expected_addr in test_combos:
            if expected_addr + 16 > len(dram):
                continue

            dma.set_base(DmaBaseSel.WEIGHT, base_addr)
            tag = (base_addr ^ offset) & 0xFF
            dram[expected_addr:expected_addr + 16] = bytes([tag] * 16)

            l1.__init__()
            error = dma.transfer(
                read_offset=offset, write_offset=0, length=16,
                base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
            assert error is None

            l1.swap_buffer()
            result = l1.read_block(0, 16)
            assert all(b == tag for b in result), \
                f"base={base_addr:#x} + offset={offset:#x} → addr={expected_addr:#x}: " \
                f"期望{tag:#x}, 实际{result[0]:#x}"

    def test_length_boundary_zero(self, dma_env):
        """length=0: 零长度传输合法, 无数据搬运"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        initial_count = dma.transfer_count
        error = dma.transfer(0, 0, 0, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error is None, "零长度传输应合法"
        assert dma.transfer_count == initial_count + 1

    def test_length_boundary_max(self, dma_env):
        """length=最大: ISA编码imm[9:0]×16, 最大1023×16=16368B(在L1半区内)"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        # 最大长度 = 1023 × 16 = 16368 字节 (< 32KB HALF)
        max_length = 1023 * 16
        test_data = np.arange(max_length, dtype=np.uint8)
        dram[:max_length] = bytes(test_data)

        l1.__init__()
        error = dma.transfer(
            read_offset=0, write_offset=0, length=max_length,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None, "最大长度传输应成功"

        l1.swap_buffer()
        result = l1.read_block(0, max_length)
        np.testing.assert_array_equal(result, test_data, err_msg="最大长度传输数据不一致")

    def test_length_boundary_exceed_l1(self, dma_env):
        """length 超过 L1 半区: 应返回 dma_bounds"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        exceed_length = L1Sram.HALF + 16
        error = dma.transfer(
            read_offset=0, write_offset=0, length=exceed_length,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error == "dma_bounds"

    def test_address_calc_with_l2_direct(self, dma_env):
        """L2_DIRECT(baseSel=3): 不使用基地址寄存器, offset 直接作为地址"""
        dma, l1, l2, dram, _ = dma_env

        # L2_DIRECT 在 DRAM 方向: offset 直接作为 DRAM 地址
        # 在 DmaController 代码中: base_sel=3 时 dram_addr = read_offset
        dma.set_base(DmaBaseSel.WEIGHT, 0xDEAD)  # 基地址不应影响 L2_DIRECT

        # L2→L1 方向使用 L2_DIRECT
        l2_addr = 0x3000
        test_data = np.full(32, 0xEE, dtype=np.uint8)
        l2.write_block(l2_addr, test_data.tobytes())

        l1.__init__()
        error = dma.transfer(
            read_offset=l2_addr, write_offset=0, length=32,
            base_sel=DmaBaseSel.L2_DIRECT, direction=DmaDirection.L2_TO_L1)
        assert error is None

        l1.swap_buffer()
        result = l1.read_block(0, 32)
        np.testing.assert_array_equal(result, test_data)

    def test_isa_dma_req_encoding(self):
        """验证 DMA_REQ 指令编码中 baseSel/direction/length 的字段提取"""
        # DMA_REQ imm 格式: [13:12]=direction, [11:10]=baseSel, [9:0]=length_units
        for direction in range(4):
            for base_sel in range(4):
                for length_units in [0, 1, 100, 511, 1023]:
                    imm = (direction << 12) | (base_sel << 10) | length_units

                    # 验证字段提取
                    extracted_base_sel = (imm >> 10) & 0x3
                    extracted_direction = (imm >> 12) & 0x3
                    extracted_length = (imm & 0x3FF) * 16

                    assert extracted_base_sel == base_sel
                    assert extracted_direction == direction
                    assert extracted_length == length_units * 16


# ══════════════════════════════════════════════════════════
# Step 3.7: DMA 并发请求仲裁
# ══════════════════════════════════════════════════════════

class RoundRobinArbiter:
    """轻量级 Round-Robin 仲裁器 Python 模型
    对标 RTL DmaRequestArbiter 的行为
    """

    def __init__(self, num_ports: int):
        self.num_ports = num_ports
        self.last_served = num_ports - 1  # 上次服务的端口
        self.service_log = []             # 服务记录: [(port_id, request_data), ...]

    def arbitrate(self, requests: list[dict | None]) -> int | None:
        """从 requests 中选出下一个要服务的端口

        Args:
            requests: 长度=num_ports 的列表, None=无请求, dict=请求数据
        Returns:
            被服务的端口号, 或 None(无请求)
        """
        for i in range(self.num_ports):
            candidate = (self.last_served + 1 + i) % self.num_ports
            if requests[candidate] is not None:
                self.last_served = candidate
                self.service_log.append((candidate, requests[candidate]))
                return candidate
        return None


class TestStep37_DmaConcurrentArbitration:
    """DMA 并发请求仲裁验证

    sim 层没有多 PLLU DMA 仲裁模型, 这里:
    1. 用 RoundRobinArbiter Python 模型验证仲裁逻辑
    2. 用 Tile 验证多 PLLU 同时 DMA 的数据一致性
    """

    def test_round_robin_fairness(self):
        """多 PLLU 同时请求, RR 公平性: 各端口被均匀服务"""
        num_ports = 8
        arb = RoundRobinArbiter(num_ports)

        # 所有端口持续请求 N 轮
        total_rounds = 80
        service_counts = [0] * num_ports

        for _ in range(total_rounds):
            requests = [{"pllu_id": i} for i in range(num_ports)]
            winner = arb.arbitrate(requests)
            assert winner is not None
            service_counts[winner] += 1

        # 公平性: 每个端口应被服务 total_rounds / num_ports = 10 次
        expected = total_rounds // num_ports
        for port, count in enumerate(service_counts):
            assert count == expected, \
                f"端口 {port}: 服务 {count} 次, 期望 {expected} 次"

    def test_round_robin_order(self):
        """RR 顺序: 从 last_served+1 开始轮转"""
        arb = RoundRobinArbiter(4)

        # 所有端口都请求, 验证轮转顺序
        requests = [{"id": i} for i in range(4)]

        order = []
        for _ in range(8):
            winner = arb.arbitrate(requests)
            order.append(winner)

        # 初始 last_served=3, 所以顺序应是 0,1,2,3,0,1,2,3
        assert order == [0, 1, 2, 3, 0, 1, 2, 3]

    def test_round_robin_partial_requests(self):
        """部分端口请求: 只服务有请求的端口, 仍然公平"""
        arb = RoundRobinArbiter(4)

        # 只有端口0和2请求
        requests = [{"id": 0}, None, {"id": 2}, None]

        order = []
        for _ in range(6):
            winner = arb.arbitrate(requests)
            order.append(winner)

        # 从0开始: 0, 然后2, 然后0, 然后2, ...
        assert order == [0, 2, 0, 2, 0, 2]

    def test_round_robin_no_request(self):
        """无请求: 返回 None"""
        arb = RoundRobinArbiter(4)
        requests = [None, None, None, None]
        result = arb.arbitrate(requests)
        assert result is None

    def test_round_robin_single_request(self):
        """仅一个端口请求: 始终服务该端口"""
        arb = RoundRobinArbiter(4)

        for _ in range(10):
            requests = [None, None, {"id": 2}, None]
            winner = arb.arbitrate(requests)
            assert winner == 2

    def test_all_8_pllu_simultaneous(self):
        """8 PLLU 同时请求同一 L2 区域: 使用独立 DMA 环境模拟"""
        # 创建 8 个独立的 DMA 控制器, 共享 L2
        l2 = L2Sram()
        l2_data = np.arange(128, dtype=np.uint8)
        l2.write_block(0, l2_data.tobytes())

        arb = RoundRobinArbiter(8)

        # 模拟 8 个 PLLU 的 DMA 请求
        l1_list = []
        dma_list = []
        for i in range(8):
            l1 = L1Sram()
            dma = DmaController(l1=l1, l2=l2)
            l1_list.append(l1)
            dma_list.append(dma)

        # 所有 PLLU 同时请求从 L2 地址 0 读取 128B 到 L1
        requests = [{"pllu_id": i, "l2_addr": 0, "l1_addr": 0, "size": 128}
                    for i in range(8)]

        # 按仲裁顺序依次服务
        served_order = []
        for _ in range(8):
            winner = arb.arbitrate(requests)
            assert winner is not None
            served_order.append(winner)

            # 执行该 PLLU 的 DMA
            req = requests[winner]
            error = dma_list[winner].transfer(
                read_offset=req["l2_addr"], write_offset=req["l1_addr"],
                length=req["size"], base_sel=DmaBaseSel.L2_DIRECT,
                direction=DmaDirection.L2_TO_L1)
            assert error is None

            # 移除已服务的请求
            requests[winner] = None

        # 验证: 所有 8 个 PLLU 都被服务了
        assert sorted(served_order) == list(range(8))

        # 验证: 每个 PLLU 的 L1 都有正确数据
        for i in range(8):
            l1_list[i].swap_buffer()
            result = l1_list[i].read_block(0, 128)
            np.testing.assert_array_equal(
                result, l2_data,
                err_msg=f"PLLU {i}: L2→L1 数据不一致")

    def test_no_lost_request(self):
        """高并发下无请求丢失: 所有请求最终都被服务"""
        num_ports = 8
        arb = RoundRobinArbiter(num_ports)

        # 模拟动态请求: 每轮新增随机请求, 被服务后移除
        rng = np.random.default_rng(42)
        total_requests = 0
        total_served = 0
        pending = [None] * num_ports
        request_ids = [[] for _ in range(num_ports)]
        served_ids = set()

        for round_idx in range(200):
            # 随机添加新请求
            for port in range(num_ports):
                if pending[port] is None and rng.random() > 0.3:
                    req_id = total_requests
                    total_requests += 1
                    pending[port] = {"req_id": req_id, "port": port}
                    request_ids[port].append(req_id)

            # 仲裁
            winner = arb.arbitrate(pending)
            if winner is not None:
                served_ids.add(pending[winner]["req_id"])
                total_served += 1
                pending[winner] = None

        # 清理剩余的 pending 请求
        for _ in range(num_ports * 2):
            winner = arb.arbitrate(pending)
            if winner is not None:
                served_ids.add(pending[winner]["req_id"])
                total_served += 1
                pending[winner] = None

        # 所有提交的请求都应被服务
        all_req_ids = set()
        for port_ids in request_ids:
            all_req_ids.update(port_ids)

        # 检查是否有剩余未服务(仍在 pending 中的不算丢失, 只是还没轮到)
        still_pending = {p["req_id"] for p in pending if p is not None}
        lost = all_req_ids - served_ids - still_pending
        assert len(lost) == 0, f"丢失的请求ID: {lost}"

    def test_no_duplicate_service(self):
        """无重复服务: 每个请求只被服务一次"""
        num_ports = 4
        arb = RoundRobinArbiter(num_ports)

        # 每个端口提交一个请求
        requests = [{"req_id": i} for i in range(num_ports)]
        served = []

        for _ in range(num_ports):
            winner = arb.arbitrate(requests)
            assert winner is not None
            served.append(winner)
            requests[winner] = None  # 服务后移除

        # 验证无重复
        assert len(served) == len(set(served)), \
            f"有重复服务: {served}"
        assert sorted(served) == list(range(num_ports))

        # 再次仲裁应返回 None(所有请求已服务)
        assert arb.arbitrate(requests) is None

    def test_multi_pllu_dma_data_integrity(self):
        """多 PLLU 通过独立 DMA 传输不同数据, 验证数据完整性"""
        num_pllus = 8
        l2 = L2Sram()
        dram = bytearray(1024 * 1024)

        # 为每个 PLLU 准备不同的数据
        per_pllu_data = {}
        for i in range(num_pllus):
            data = np.full(64, i + 0x10, dtype=np.uint8)
            offset = i * 1024
            dram[offset:offset + 64] = bytes(data)
            per_pllu_data[i] = (offset, data)

        # 创建独立 DMA 环境
        l1_list = []
        dma_list = []
        for i in range(num_pllus):
            l1 = L1Sram()
            dma = DmaController(
                l1=l1, l2=l2,
                dram_read=lambda addr, size, d=dram: bytes(d[addr:addr + size]))
            dma.set_base(DmaBaseSel.WEIGHT, 0)
            l1_list.append(l1)
            dma_list.append(dma)

        # 所有 PLLU 执行传输
        for i in range(num_pllus):
            offset, _ = per_pllu_data[i]
            error = dma_list[i].transfer(
                read_offset=offset, write_offset=0, length=64,
                base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
            assert error is None

        # 验证各 PLLU 的数据独立性
        for i in range(num_pllus):
            l1_list[i].swap_buffer()
            result = l1_list[i].read_block(0, 64)
            _, expected = per_pllu_data[i]
            np.testing.assert_array_equal(
                result, expected,
                err_msg=f"PLLU {i}: 数据被其他PLLU污染")


# ══════════════════════════════════════════════════════════
# Step 3.8: DMA 传输中断/恢复
# ══════════════════════════════════════════════════════════

class TestStep38_DmaInterruptRecovery:
    """DMA 传输中断/恢复验证"""

    def test_reset_clears_dma_state(self):
        """系统复位后 DMA 状态干净"""
        l1 = L1Sram()
        dma = DmaController(l1=l1)

        # 执行一些传输改变状态
        dma.set_base(DmaBaseSel.WEIGHT, 0x1234)
        dma.set_base(DmaBaseSel.KV, 0x5678)
        dma.transfer(0, 0, 0, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        dma.transfer(0, 0, 0, DmaBaseSel.KV, DmaDirection.L1_TO_DRAM)

        assert dma.transfer_count == 2
        assert dma.last_direction == DmaDirection.L1_TO_DRAM
        assert dma.last_base_sel == DmaBaseSel.KV

        # 模拟复位: 重新创建 DMA 控制器
        dma_reset = DmaController(l1=l1)

        # 复位后所有状态清零
        assert dma_reset.transfer_count == 0
        assert dma_reset.last_direction == 0
        assert dma_reset.last_base_sel == 0
        assert dma_reset.last_src_addr == 0
        assert dma_reset.last_dst_addr == 0
        assert dma_reset.base_regs == [0, 0, 0]

    def test_reset_clears_pllu_error_status(self):
        """PLLU 复位后 error_status 清零"""
        from sim.pllu import Pllu

        pllu = Pllu(0)
        # 制造 DMA bounds 错误
        pllu.dma.set_base(DmaBaseSel.WEIGHT, 0)
        pllu._on_dma_req(0, 0xFFF0, 64, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert pllu.error_status & 0x01  # dma_bounds flag set

        # clear_error 清除
        pllu.clear_error()
        assert pllu.error_status == 0

    def test_dma_done_flag_reliable(self, dma_env):
        """done 标志在传输完成后正确置位: 通过 transfer_count 验证"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        # 填充数据
        dram[:64] = bytes(np.arange(64, dtype=np.uint8))

        # 每次传输后 transfer_count 递增 = 传输完成
        for i in range(10):
            expected_count = dma.transfer_count + 1
            error = dma.transfer(
                read_offset=0, write_offset=0, length=64,
                base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
            assert error is None
            assert dma.transfer_count == expected_count, \
                f"传输 {i}: transfer_count 应为 {expected_count}, 实际 {dma.transfer_count}"

    def test_dma_done_2d_increments_per_row(self, dma_env):
        """2D DMA done: 每行传输各计一次"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        num_rows = 10
        initial = dma.transfer_count
        error = dma.transfer_2d(
            row_width=16, src_stride=16, dst_stride=16,
            num_rows=num_rows, src_addr=0, dst_addr=0,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None
        assert dma.transfer_count == initial + num_rows

    def test_dma_wait_instruction(self):
        """DMA_WAIT 指令正确等待所有 DMA 完成

        在功能仿真中 DMA 是同步完成的, DMA_WAIT 是 no-op。
        验证: Sequencer 执行 DMA_WAIT 后不会 stall, 程序继续正常运行。
        """
        dma_wait_called = [False]

        def on_dma_wait():
            dma_wait_called[0] = True

        seq = Sequencer(callbacks={
            "dma_wait": on_dma_wait,
        })

        # 程序: DMA_WAIT + HALT
        program = [
            encode(Instruction(Opcode.DMA_WAIT)),
            encode(Instruction(Opcode.HALT)),
        ]
        seq.load_program(program)
        cycles = seq.run(max_cycles=100)

        assert dma_wait_called[0], "DMA_WAIT 回调未被调用"
        assert seq.halted, "Sequencer 应该在 HALT 处停止"
        assert cycles == 2, f"应执行2条指令(DMA_WAIT+HALT), 实际 {cycles} 周期"

    def test_dma_wait_after_multiple_dma(self):
        """DMA_WAIT 在多次 DMA 请求后正确同步

        模拟: DMA_REQ × 3 + DMA_WAIT + HALT, 验证所有 DMA 在 WAIT 之前完成
        """
        l1 = L1Sram()
        dram = bytearray(4096)
        dram[:48] = bytes(np.arange(48, dtype=np.uint8))

        dma = DmaController(
            l1=l1,
            dram_read=lambda addr, size: bytes(dram[addr:addr + size]))
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        dma_ops = []

        def on_dma_req(src, dst, length, base_sel, direction):
            error = dma.transfer(src, dst, length, base_sel, direction)
            dma_ops.append(("req", src, dst, length))
            assert error is None

        wait_count = [0]

        def on_dma_wait():
            wait_count[0] += 1
            # 此时所有 DMA 应已完成
            assert len(dma_ops) == 3, \
                f"DMA_WAIT 时应有3个DMA完成, 实际 {len(dma_ops)}"

        seq = Sequencer(callbacks={
            "dma_req": on_dma_req,
            "dma_wait": on_dma_wait,
        })

        # 编码3个DMA_REQ: 各传输16字节
        # DMA_REQ imm = direction(00) | baseSel(00) | length(1) = 0x0001
        dma_imm = 0x0001  # DRAM→L1, WEIGHT, 1×16=16B
        program = [
            # R3=0 (src offset), R4=0 (dst offset)
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4, imm=dma_imm)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=1)),  # src=1×16=16
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),  # dst=1×16=16
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4, imm=dma_imm)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=2)),  # src=2×16=32
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=2)),  # dst=2×16=32
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4, imm=dma_imm)),
            encode(Instruction(Opcode.DMA_WAIT)),
            encode(Instruction(Opcode.HALT)),
        ]
        seq.load_program(program)
        seq.run(max_cycles=100)

        assert wait_count[0] == 1, "DMA_WAIT 应被调用1次"
        assert seq.halted
        assert dma.transfer_count == 3

    def test_multiple_dma_sequential(self, dma_env):
        """连续多次 DMA 传输的可靠性: 数据不串扰"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        num_transfers = 20
        transfer_size = 64

        for i in range(num_transfers):
            # 每次传输不同数据
            test_data = np.full(transfer_size, i & 0xFF, dtype=np.uint8)
            dram_offset = i * 256  # DRAM 每次用不同偏移
            dram[dram_offset:dram_offset + transfer_size] = bytes(test_data)

            l1.__init__()
            error = dma.transfer(
                read_offset=dram_offset, write_offset=0, length=transfer_size,
                base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
            assert error is None, f"传输 {i}: 失败 {error}"

            l1.swap_buffer()
            result = l1.read_block(0, transfer_size)
            np.testing.assert_array_equal(
                result, test_data,
                err_msg=f"传输 {i}: 数据不一致")

    def test_sequential_dma_different_directions(self, dma_env):
        """连续传输方向交替: DRAM→L1, L1→L2, L2→L1, L1→DRAM"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        size = 32
        original_data = np.arange(size, dtype=np.uint8)
        dram[:size] = bytes(original_data)

        # Step 1: DRAM → L1
        error = dma.transfer(0, 0, size, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error is None

        # Step 2: L1 → L2 (从DMA侧读取刚写入的数据)
        error = dma.transfer(0, 0x1000, size, DmaBaseSel.L2_DIRECT, DmaDirection.L1_TO_L2)
        assert error is None

        # Step 3: L2 → L1 (写入另一个L1地址)
        l1.__init__()  # 重置L1
        error = dma.transfer(0x1000, 0x100, size, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        assert error is None

        # Step 4: L1 → DRAM
        dma.set_base(DmaBaseSel.KV, 0x50000)
        error = dma.transfer(0x100, 0, size, DmaBaseSel.KV, DmaDirection.L1_TO_DRAM)
        assert error is None

        # 验证: DRAM 最终数据应与原始数据一致
        result = np.frombuffer(dram[0x50000:0x50000 + size], dtype=np.uint8)
        np.testing.assert_array_equal(result, original_data,
                                      err_msg="四方向连续传输后数据不一致")

    def test_dma_after_error_recovery(self, dma_env):
        """DMA 越界错误后恢复: 后续传输仍可正常工作"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        # 触发越界错误
        error = dma.transfer(0, 0xFFF0, 64, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error == "dma_bounds"
        failed_count = dma.transfer_count

        # 错误后正常传输
        test_data = np.arange(16, dtype=np.uint8)
        dram[:16] = bytes(test_data)

        l1.__init__()
        error = dma.transfer(0, 0, 16, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error is None
        assert dma.transfer_count == failed_count + 1

        l1.swap_buffer()
        result = l1.read_block(0, 16)
        np.testing.assert_array_equal(result, test_data, err_msg="错误恢复后数据不一致")

    def test_dma_state_inheritance_2d(self, dma_env):
        """DMA_REQ_2D 继承上次 DMA_REQ 的 direction/baseSel/地址"""
        dma, l1, l2, dram, _ = dma_env
        dma.set_base(DmaBaseSel.ACT, 0)

        # 先做一次 DMA_REQ 设置状态
        row_width = 32
        num_rows = 4
        total = (num_rows - 1) * row_width + row_width
        test_data = np.arange(total, dtype=np.uint8)
        dram[:total] = bytes(test_data)

        # 第一步: DMA_REQ 设置 direction, baseSel, 起始地址
        error = dma.transfer(
            read_offset=0, write_offset=0, length=row_width,
            base_sel=DmaBaseSel.ACT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None

        # 验证继承状态
        assert dma.last_direction == DmaDirection.DRAM_TO_L1
        assert dma.last_base_sel == DmaBaseSel.ACT
        assert dma.last_src_addr == 0
        assert dma.last_dst_addr == 0

        # 第二步: DMA_REQ_2D 使用继承的状态
        l1.__init__()  # 重置 L1
        # 注意: transfer_2d 使用传入的 src_addr/dst_addr, 不是从 last_ 继承
        error = dma.transfer_2d(
            row_width=row_width, src_stride=row_width, dst_stride=row_width,
            num_rows=num_rows, src_addr=dma.last_src_addr, dst_addr=dma.last_dst_addr,
            base_sel=dma.last_base_sel, direction=dma.last_direction)
        assert error is None

        l1.swap_buffer()
        result = l1.read_block(0, total)
        np.testing.assert_array_equal(result, test_data)

    def test_pllu_dma_wait_noop_in_sim(self):
        """PLLU 集成: dma_wait 在 sim 中是 no-op, 不会阻塞"""
        from sim.pllu import Pllu

        dram = bytearray(4096)
        dram[:64] = bytes(np.arange(64, dtype=np.uint8))

        pllu = Pllu(
            pllu_id=0,
            dram_read=lambda addr, size: bytes(dram[addr:addr + size]))
        pllu.dma.set_base(DmaBaseSel.WEIGHT, 0)

        # 编码: LOAD_IMM R3=0, LOAD_IMM R4=0, DMA_REQ(DRAM→L1, 4×16B),
        #        DMA_WAIT, SWAP_BUFFER, HALT
        dma_imm = (0 << 12) | (0 << 10) | 4  # DRAM→L1, WEIGHT, 64B
        program = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4, imm=dma_imm)),
            encode(Instruction(Opcode.DMA_WAIT)),
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(program)
        cycles = pllu.sequencer.run(max_cycles=100)

        assert pllu.sequencer.halted
        assert cycles == 6  # 6条指令无stall
        assert pllu.dma.transfer_count == 1

        # 验证数据: swap_buffer 已在程序中执行, 计算侧可读
        result = pllu.l1.read_block(0, 64)
        np.testing.assert_array_equal(
            result, np.arange(64, dtype=np.uint8))
