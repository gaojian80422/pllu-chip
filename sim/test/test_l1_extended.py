"""L1 SRAM 扩展测试: 满载、bank边界、地址映射完整性

覆盖空白:
- T21: L1满载64KB全读写一致性
- T22: bank边界对齐(8KB边界)
- T24: 双缓冲addr[15]映射所有组合
- T28: 连续swap后数据持久性
"""
import numpy as np
import pytest
from sim.l1_sram import L1Sram


@pytest.fixture
def l1():
    return L1Sram()


class TestL1FullCapacity:
    """T21: 满载测试"""

    def test_full_half_write_read(self, l1):
        """写满一个半区(32KB)后全读回验证"""
        size = L1Sram.HALF  # 32768
        test_data = np.arange(size, dtype=np.uint8)
        l1.write_block(0, test_data.tobytes(), is_dma=False)

        result = l1.read_block(0, size, is_dma=False)
        np.testing.assert_array_equal(result, test_data)

    def test_both_halves_independent(self, l1):
        """两个半区同时写入不同数据，互不干扰"""
        size = L1Sram.HALF
        data_compute = np.full(size, 0xAA, dtype=np.uint8)
        data_dma = np.full(size, 0x55, dtype=np.uint8)

        l1.write_block(0, data_compute.tobytes(), is_dma=False)
        l1.write_block(0, data_dma.tobytes(), is_dma=True)

        result_compute = l1.read_block(0, size, is_dma=False)
        result_dma = l1.read_block(0, size, is_dma=True)

        np.testing.assert_array_equal(result_compute, data_compute)
        np.testing.assert_array_equal(result_dma, data_dma)


class TestL1BankBoundary:
    """T22: 8KB bank边界"""

    def test_bank_boundaries(self, l1):
        """在每个8KB bank边界附近读写"""
        bank_size = 8 * 1024  # 8KB
        num_banks = 4  # 半区32KB / 8KB = 4 banks

        for bank in range(num_banks):
            base = bank * bank_size
            # 写bank起始
            l1.write_word(base, 0x1000 + bank)
            # 写bank末尾
            l1.write_word(base + bank_size - 2, 0x2000 + bank)

        for bank in range(num_banks):
            base = bank * bank_size
            assert l1.read_word(base) == 0x1000 + bank
            assert l1.read_word(base + bank_size - 2) == 0x2000 + bank

    def test_cross_bank_block(self, l1):
        """跨bank边界的连续块读写"""
        bank_size = 8 * 1024
        # 跨第一和第二bank边界
        cross_addr = bank_size - 32
        cross_size = 64  # 跨越边界

        test_data = np.arange(cross_size, dtype=np.uint8)
        l1.write_block(cross_addr, test_data.tobytes())

        result = l1.read_block(cross_addr, cross_size)
        np.testing.assert_array_equal(result, test_data)


class TestL1AddressMapping:
    """T24: addr[15] XOR active_buf 映射完整性"""

    def test_addr_bit15_xor_all_combinations(self, l1):
        """4种组合: (active_buf, is_dma) × addr有/无bit15"""
        # active_buf=0: 计算侧物理addr=addr, DMA侧物理addr=addr^0x8000
        # active_buf=1: 计算侧物理addr=addr^0x8000, DMA侧物理addr=addr

        for active_buf in [0, 1]:
            l1.__init__()
            if active_buf == 1:
                l1.swap_buffer()

            # 写4个不同位置
            l1.write_word(0x0010, 0xAAAA, is_dma=False)  # 计算侧低地址
            l1.write_word(0x0010, 0xBBBB, is_dma=True)   # DMA侧低地址
            l1.write_word(0x4000, 0xCCCC, is_dma=False)  # 计算侧中间
            l1.write_word(0x4000, 0xDDDD, is_dma=True)   # DMA侧中间

            # 验证隔离
            assert l1.read_word(0x0010, is_dma=False) == 0xAAAA, \
                f"active_buf={active_buf}: 计算侧0x0010应为0xAAAA"
            assert l1.read_word(0x0010, is_dma=True) == 0xBBBB, \
                f"active_buf={active_buf}: DMA侧0x0010应为0xBBBB"
            assert l1.read_word(0x4000, is_dma=False) == 0xCCCC
            assert l1.read_word(0x4000, is_dma=True) == 0xDDDD

    def test_physical_address_verification(self, l1):
        """直接验证物理地址映射正确性"""
        # active_buf=0:
        #   计算侧addr=0x100 → 物理=0x100 (addr ^ (0<<15))
        #   DMA侧addr=0x100 → 物理=0x8100 (addr ^ ((1-0)<<15))

        l1.write_word(0x0100, 0x1234, is_dma=False)
        assert int(l1.data[0x0100]) | (int(l1.data[0x0101]) << 8) == 0x1234

        l1.write_word(0x0100, 0x5678, is_dma=True)
        assert int(l1.data[0x8100]) | (int(l1.data[0x8101]) << 8) == 0x5678

        # swap后
        l1.swap_buffer()
        # 计算侧addr=0x100 → 物理=0x8100 (addr ^ (1<<15))
        assert l1.read_word(0x0100, is_dma=False) == 0x5678
        # DMA侧addr=0x100 → 物理=0x0100 (addr ^ ((1-1)<<15))
        assert l1.read_word(0x0100, is_dma=True) == 0x1234


class TestL1SwapPersistence:
    """T28: 多次swap后数据持久性"""

    def test_multiple_swaps_data_intact(self, l1):
        """连续swap 10次, 数据不丢失"""
        data_a = np.full(64, 0x11, dtype=np.uint8)
        data_b = np.full(64, 0x22, dtype=np.uint8)

        l1.write_block(0, data_a.tobytes(), is_dma=False)
        l1.write_block(0, data_b.tobytes(), is_dma=True)

        for i in range(10):
            l1.swap_buffer()
            if i % 2 == 0:
                # 奇数次swap: 计算侧=B, DMA侧=A
                assert all(b == 0x22 for b in l1.read_block(0, 64, is_dma=False)), \
                    f"swap {i+1}: 计算侧应为data_b"
                assert all(b == 0x11 for b in l1.read_block(0, 64, is_dma=True)), \
                    f"swap {i+1}: DMA侧应为data_a"
            else:
                # 偶数次swap: 回到初始
                assert all(b == 0x11 for b in l1.read_block(0, 64, is_dma=False)), \
                    f"swap {i+1}: 计算侧应为data_a"
                assert all(b == 0x22 for b in l1.read_block(0, 64, is_dma=True)), \
                    f"swap {i+1}: DMA侧应为data_b"

    def test_write_during_swap_sequence(self, l1):
        """swap间穿插写入, 数据正确"""
        l1.write_word(0x100, 0x1111, is_dma=False)

        l1.swap_buffer()
        # 现在计算侧看到的是另一半区(空)
        assert l1.read_word(0x100, is_dma=False) == 0x0000
        l1.write_word(0x100, 0x2222, is_dma=False)

        l1.swap_buffer()
        # 回到初始, 计算侧看到原来的0x1111
        assert l1.read_word(0x100, is_dma=False) == 0x1111
        # DMA侧看到上一步写的0x2222
        assert l1.read_word(0x100, is_dma=True) == 0x2222


class TestL1WordBoundary:
    """word 边界和对齐测试"""

    def test_odd_address_word(self, l1):
        """奇数地址word读写"""
        l1.write_word(0x0001, 0xABCD)
        assert l1.read_word(0x0001) == 0xABCD

    def test_max_address_word(self, l1):
        """半区最大地址word"""
        max_addr = L1Sram.HALF - 2  # 0x7FFE
        l1.write_word(max_addr, 0xBEEF)
        assert l1.read_word(max_addr) == 0xBEEF
