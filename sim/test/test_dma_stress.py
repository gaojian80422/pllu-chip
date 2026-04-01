"""DMA 压力测试: 随机参数、所有方向、2D随机、队列边界

覆盖空白:
- T13: 随机1D传输50轮(大小/方向/地址随机)
- T14: 随机2D传输30轮(stride/行数随机)
- T15: 所有4个方向的完整数据一致性
- T20: DMA队列满连续提交(transfer_count验证)
"""
import numpy as np
import pytest
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram

pytestmark = pytest.mark.smoke


@pytest.fixture
def setup_dma():
    """创建带完整DRAM+L1+L2的DMA环境"""
    l1 = L1Sram()
    l2 = L2Sram()
    dram = bytearray(1024 * 1024)  # 1MB DRAM
    writes = []

    def dram_read(addr, size):
        return bytes(dram[addr:addr + size])

    def dram_write(addr, data):
        raw = bytes(data) if not isinstance(data, bytes) else data
        dram[addr:addr + len(raw)] = raw
        writes.append((addr, raw))

    dma = DmaController(l1=l1, l2=l2, dram_read=dram_read, dram_write=dram_write)
    return dma, l1, l2, dram, writes


class TestDmaRandom1D:
    """T13: 随机1D传输50轮"""

    def test_dram_to_l1_random_50rounds(self, setup_dma):
        """DRAM→L1: 随机大小(16-4096B)/偏移，数据一致性"""
        dma, l1, l2, dram, _ = setup_dma
        rng = np.random.default_rng(42)

        for round_idx in range(50):
            size = int(rng.integers(1, 256)) * 16  # 16-4096字节, 16对齐
            src_offset = int(rng.integers(0, (len(dram) - size) // 16)) * 16
            dst_offset = int(rng.integers(0, (L1Sram.HALF - size) // 16)) * 16

            # 填充DRAM
            test_data = rng.integers(0, 256, size=size, dtype=np.uint8)
            dram[src_offset:src_offset + size] = bytes(test_data)

            # 重置L1
            l1.__init__()
            dma.set_base(DmaBaseSel.WEIGHT, 0)

            error = dma.transfer(
                read_offset=src_offset, write_offset=dst_offset, length=size,
                base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
            assert error is None, f"round {round_idx}: DMA error {error}"

            l1.swap_buffer()
            result = l1.read_block(dst_offset, size)
            np.testing.assert_array_equal(
                result, test_data,
                err_msg=f"round {round_idx}: DRAM→L1数据不一致 "
                        f"(size={size}, src={src_offset:#x}, dst={dst_offset:#x})")

    def test_l1_to_dram_random_50rounds(self, setup_dma):
        """L1→DRAM: 随机大小/偏移，数据往返一致"""
        dma, l1, l2, dram, _ = setup_dma
        rng = np.random.default_rng(123)

        for round_idx in range(50):
            size = int(rng.integers(1, 256)) * 16
            l1_offset = int(rng.integers(0, (L1Sram.HALF - size) // 16)) * 16
            dram_offset = int(rng.integers(0, (len(dram) - size) // 16)) * 16

            # DMA侧写入L1
            test_data = rng.integers(0, 256, size=size, dtype=np.uint8)
            l1.write_block(l1_offset, test_data.tobytes(), is_dma=True)

            dma.set_base(DmaBaseSel.KV, 0)

            error = dma.transfer(
                read_offset=l1_offset, write_offset=dram_offset, length=size,
                base_sel=DmaBaseSel.KV, direction=DmaDirection.L1_TO_DRAM)
            assert error is None, f"round {round_idx}: DMA error {error}"

            result = np.frombuffer(dram[dram_offset:dram_offset + size], dtype=np.uint8)
            np.testing.assert_array_equal(
                result, test_data,
                err_msg=f"round {round_idx}: L1→DRAM数据不一致")


class TestDmaAllDirections:
    """T15: 所有4个方向的完整数据一致性"""

    def test_dram_to_l1_and_back(self, setup_dma):
        """DRAM→L1→DRAM往返一致"""
        dma, l1, l2, dram, _ = setup_dma
        test_data = np.arange(128, dtype=np.uint8)
        dram[:128] = bytes(test_data)
        dma.set_base(DmaBaseSel.WEIGHT, 0)
        dma.set_base(DmaBaseSel.KV, 0x10000)

        # DRAM→L1
        dma.transfer(0, 0, 128, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        # L1→DRAM(到不同位置)
        dma.transfer(0, 0, 128, DmaBaseSel.KV, DmaDirection.L1_TO_DRAM)

        result = np.frombuffer(dram[0x10000:0x10000 + 128], dtype=np.uint8)
        np.testing.assert_array_equal(result, test_data)

    def test_l2_to_l1_and_back(self, setup_dma):
        """L2→L1→L2往返一致"""
        dma, l1, l2, dram, _ = setup_dma
        test_data = np.arange(256, dtype=np.uint8)
        l2.write_block(0x1000, test_data.tobytes())

        # L2→L1
        dma.transfer(0x1000, 0, 256, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        # L1→L2(到不同位置)
        dma.transfer(0, 0x2000, 256, DmaBaseSel.L2_DIRECT, DmaDirection.L1_TO_L2)

        result = l2.read_block(0x2000, 256)
        np.testing.assert_array_equal(result, test_data)

    def test_l1_to_l2(self, setup_dma):
        """L1→L2: DMA侧数据正确写入L2"""
        dma, l1, l2, dram, _ = setup_dma
        test_data = np.full(64, 0xAB, dtype=np.uint8)
        l1.write_block(0x200, test_data.tobytes(), is_dma=True)

        error = dma.transfer(0x200, 0x3000, 64, DmaBaseSel.L2_DIRECT, DmaDirection.L1_TO_L2)
        assert error is None

        result = l2.read_block(0x3000, 64)
        np.testing.assert_array_equal(result, test_data)

    def test_all_base_selectors(self, setup_dma):
        """3个基地址寄存器(WEIGHT/KV/ACT)各自独立"""
        dma, l1, l2, dram, _ = setup_dma
        bases = [(DmaBaseSel.WEIGHT, 0x0000),
                 (DmaBaseSel.KV, 0x10000),
                 (DmaBaseSel.ACT, 0x20000)]

        for sel, base_addr in bases:
            dma.set_base(sel, base_addr)
            tag = int(sel) + 1
            dram[base_addr:base_addr + 16] = bytes([tag] * 16)

        for sel, base_addr in bases:
            l1.__init__()
            dma.transfer(0, 0, 16, sel, DmaDirection.DRAM_TO_L1)
            l1.swap_buffer()
            result = l1.read_block(0, 16)
            tag = int(sel) + 1
            assert all(b == tag for b in result), \
                f"base_sel={sel}: 期望全{tag}, 实际 {list(result[:4])}"


class TestDmaRandom2D:
    """T14: 随机2D传输30轮"""

    def test_2d_dram_to_l1_random_30rounds(self, setup_dma):
        """2D DRAM→L1: 随机row_width/stride/num_rows"""
        dma, l1, l2, dram, _ = setup_dma
        rng = np.random.default_rng(777)

        for round_idx in range(30):
            row_width = int(rng.integers(1, 32)) * 16  # 16-512B
            num_rows = int(rng.integers(1, 9))          # 1-8行
            src_stride = row_width + int(rng.integers(0, 8)) * 16  # stride >= row_width
            dst_stride = row_width  # 紧密排列

            total_src = (num_rows - 1) * src_stride + row_width
            total_dst = (num_rows - 1) * dst_stride + row_width

            if total_src > len(dram) or total_dst > L1Sram.HALF:
                continue  # 跳过超范围

            # 填充DRAM每行
            for row in range(num_rows):
                row_data = rng.integers(0, 256, size=row_width, dtype=np.uint8)
                offset = row * src_stride
                dram[offset:offset + row_width] = bytes(row_data)

            l1.__init__()
            dma.set_base(DmaBaseSel.WEIGHT, 0)

            error = dma.transfer_2d(
                row_width=row_width, src_stride=src_stride, dst_stride=dst_stride,
                num_rows=num_rows, src_addr=0, dst_addr=0,
                base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
            assert error is None, f"round {round_idx}: 2D DMA error {error}"

            l1.swap_buffer()
            for row in range(num_rows):
                expected = np.frombuffer(
                    dram[row * src_stride:row * src_stride + row_width], dtype=np.uint8)
                result = l1.read_block(row * dst_stride, row_width)
                np.testing.assert_array_equal(
                    result, expected,
                    err_msg=f"round {round_idx} row {row}: 数据不一致 "
                            f"(width={row_width}, rows={num_rows}, stride={src_stride})")

    def test_2d_l2_to_l1_random_20rounds(self, setup_dma):
        """2D L2→L1: 随机参数"""
        dma, l1, l2, dram, _ = setup_dma
        rng = np.random.default_rng(888)

        for round_idx in range(20):
            row_width = int(rng.integers(1, 16)) * 16
            num_rows = int(rng.integers(1, 5))
            src_stride = row_width + int(rng.integers(0, 4)) * 16
            dst_stride = row_width

            total_src = (num_rows - 1) * src_stride + row_width
            total_dst = (num_rows - 1) * dst_stride + row_width
            l2_base = 0x10000

            if l2_base + total_src > L2Sram.SIZE or total_dst > L1Sram.HALF:
                continue

            # 填充L2
            for row in range(num_rows):
                row_data = rng.integers(0, 256, size=row_width, dtype=np.uint8)
                l2.write_block(l2_base + row * src_stride, row_data.tobytes())

            l1.__init__()
            error = dma.transfer_2d(
                row_width=row_width, src_stride=src_stride, dst_stride=dst_stride,
                num_rows=num_rows, src_addr=l2_base, dst_addr=0,
                base_sel=DmaBaseSel.L2_DIRECT, direction=DmaDirection.L2_TO_L1)
            assert error is None, f"round {round_idx}: 2D L2→L1 error {error}"

            l1.swap_buffer()
            for row in range(num_rows):
                expected = l2.read_block(l2_base + row * src_stride, row_width)
                result = l1.read_block(row * dst_stride, row_width)
                np.testing.assert_array_equal(result, expected,
                                              err_msg=f"round {round_idx} row {row}")


class TestDmaTransferCount:
    """T20: 传输计数器与连续提交"""

    def test_continuous_transfers_count(self, setup_dma):
        """32次连续传输, 计数器递增正确"""
        dma, l1, l2, dram, _ = setup_dma
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        for i in range(32):
            dma.transfer(0, 0, 16, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)

        assert dma.transfer_count == 32

    def test_2d_transfer_counts_per_row(self, setup_dma):
        """2D传输: 每行算一次transfer"""
        dma, l1, l2, dram, _ = setup_dma
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        initial = dma.transfer_count
        dma.transfer_2d(
            row_width=16, src_stride=16, dst_stride=16,
            num_rows=5, src_addr=0, dst_addr=0,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)

        assert dma.transfer_count == initial + 5

    def test_failed_transfer_not_counted(self, setup_dma):
        """越界传输不计数"""
        dma, l1, l2, dram, _ = setup_dma
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        initial = dma.transfer_count
        error = dma.transfer(0, 0xFFF0, 64, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error == "dma_bounds"
        assert dma.transfer_count == initial


class TestDmaBoundsEdgeCases:
    """DMA边界条件"""

    def test_l1_half_boundary_exact(self, setup_dma):
        """恰好填满L1半区(32KB)"""
        dma, l1, l2, dram, _ = setup_dma
        dma.set_base(DmaBaseSel.WEIGHT, 0)
        size = L1Sram.HALF  # 32768

        test_data = np.arange(size, dtype=np.uint8)
        dram[:size] = bytes(test_data)

        error = dma.transfer(0, 0, size, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error is None

        l1.swap_buffer()
        result = l1.read_block(0, size)
        np.testing.assert_array_equal(result, test_data)

    def test_l1_half_boundary_exceed(self, setup_dma):
        """超过L1半区1字节"""
        dma, l1, l2, dram, _ = setup_dma
        dma.set_base(DmaBaseSel.WEIGHT, 0)
        size = L1Sram.HALF + 1

        error = dma.transfer(0, 0, size, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error == "dma_bounds"

    def test_l2_boundary_exact(self, setup_dma):
        """L2边界: 恰好到末尾"""
        dma, l1, l2, dram, _ = setup_dma
        size = 256
        addr = L2Sram.SIZE - size

        test_data = np.full(size, 0xCC, dtype=np.uint8)
        l2.write_block(addr, test_data.tobytes())

        error = dma.transfer(addr, 0, size, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        assert error is None

    def test_l2_boundary_exceed(self, setup_dma):
        """L2边界: 超出1字节"""
        dma, l1, l2, dram, _ = setup_dma
        addr = L2Sram.SIZE - 100

        error = dma.transfer(addr, 0, 200, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        assert error == "dma_bounds"

    def test_zero_length_transfer(self, setup_dma):
        """零长度传输"""
        dma, l1, l2, dram, _ = setup_dma
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        error = dma.transfer(0, 0, 0, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert error is None  # 零长度不越界, 正常完成
