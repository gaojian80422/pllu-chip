"""Feedback + L1 SRAM + DMA测试

验收标准 (dev_guide.md §4 Step 7):
- SET_ROUTE配置后数据正确路由
- L1双缓冲: SWAP_BUFFER后地址映射正确切换
- DMA: 模拟DRAM→L1传输, 数据一致
"""
import numpy as np
import pytest
from sim.feedback import FeedbackBus
from sim.l1_sram import L1Sram
from sim.dma import DmaController, DmaDirection, DmaBaseSel

pytestmark = pytest.mark.smoke


# === Feedback Bus ===

def test_feedback_default_passthrough():
    """默认路由: 直通"""
    fb = FeedbackBus()
    data = np.arange(1, 9, dtype=np.float16)
    fb.set_output(FeedbackBus.SRC_MAC, data)
    np.testing.assert_array_equal(fb.get_input(FeedbackBus.SRC_MAC), data)


def test_feedback_cross_route():
    """交叉路由: MAC输入来自VEC输出"""
    fb = FeedbackBus()
    fb.configure(0b00_00_00_01)  # MAC_in源=VEC_out(01)
    vec_data = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
    fb.set_output(FeedbackBus.SRC_VEC, vec_data)
    np.testing.assert_array_equal(fb.get_input(FeedbackBus.SRC_MAC), vec_data)


def test_feedback_all_from_lut():
    """所有输入都来自LUT输出"""
    fb = FeedbackBus()
    # 10_10_10_10: 所有源=LUT_out(10)
    fb.configure(0b10_10_10_10)
    lut_data = np.ones(8, dtype=np.float16) * 42
    fb.set_output(FeedbackBus.SRC_LUT, lut_data)

    for dest in range(4):
        np.testing.assert_array_equal(fb.get_input(dest), lut_data)


def test_feedback_each_route():
    """每个目标不同源"""
    fb = FeedbackBus()
    fb.configure(0b11_10_01_00)  # MAC←MAC, VEC←VEC, LUT←LUT, Reduce←Reduce

    for i in range(4):
        data = np.full(8, float(i + 1), dtype=np.float16)
        fb.set_output(i, data)

    for i in range(4):
        result = fb.get_input(i)
        assert result[0] == np.float16(i + 1)


# === L1 SRAM ===

def test_l1_read_write_word():
    l1 = L1Sram()
    l1.write_word(0x100, 0xABCD)
    assert l1.read_word(0x100) == 0xABCD


def test_l1_double_buffer_swap():
    """双缓冲: 计算侧和DMA侧访问不同半区"""
    l1 = L1Sram()
    # active_buf=0: 计算访问低32KB, DMA访问高32KB
    l1.write_word(0x0000, 0x1111)  # 计算侧写低地址
    l1.write_word(0x0000, 0x2222, is_dma=True)  # DMA侧写同一逻辑地址, 实际写高32KB

    assert l1.read_word(0x0000) == 0x1111  # 计算侧读低
    assert l1.read_word(0x0000, is_dma=True) == 0x2222  # DMA侧读高

    # SWAP后翻转
    l1.swap_buffer()
    assert l1.read_word(0x0000) == 0x2222  # 计算侧现在读高32KB(之前DMA写的)
    assert l1.read_word(0x0000, is_dma=True) == 0x1111  # DMA侧现在读低32KB


def test_l1_block_read_write():
    l1 = L1Sram()
    data = np.arange(16, dtype=np.uint8)
    l1.write_block(0x200, data)
    result = l1.read_block(0x200, 16)
    np.testing.assert_array_equal(result, data)


def test_l1_param_table_area():
    """参数表区域: 0x7E00-0x7FFF"""
    l1 = L1Sram()
    l1.write_word(0x7E00, 0x1234)
    l1.write_word(0x7FFE, 0x5678)
    assert l1.read_word(0x7E00) == 0x1234
    assert l1.read_word(0x7FFE) == 0x5678


# === DMA ===

def test_dma_dram_to_l1():
    """DRAM→L1传输"""
    l1 = L1Sram()
    # 模拟DRAM: 地址→数据
    dram = bytearray(1024 * 1024)
    test_data = np.arange(64, dtype=np.uint8)
    dram[0x1000:0x1000+64] = bytes(test_data)

    def dram_read(addr, size):
        return bytes(dram[addr:addr+size])

    dma = DmaController(l1=l1, dram_read=dram_read)
    dma.set_base(DmaBaseSel.WEIGHT, 0x1000)

    # 传输: WEIGHT基地址+偏移0, 到L1地址0, 64字节
    dma.transfer(read_offset=0, write_offset=0, length=64,
                 base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)

    # DMA写入的是DMA侧(高32KB), swap后计算侧可读
    l1.swap_buffer()
    result = l1.read_block(0, 64)
    np.testing.assert_array_equal(result, test_data)


def test_dma_l1_to_dram():
    """L1→DRAM传输"""
    l1 = L1Sram()
    dram = bytearray(1024 * 1024)

    writes = []
    def dram_write(addr, data):
        writes.append((addr, bytes(data)))

    dma = DmaController(l1=l1, dram_write=dram_write)
    dma.set_base(DmaBaseSel.KV, 0x2000)

    # 先在DMA侧写入数据
    test_data = np.arange(32, dtype=np.uint8)
    l1.write_block(0x100, test_data, is_dma=True)

    # L1→DRAM
    dma.transfer(read_offset=0x100, write_offset=0, length=32,
                 base_sel=DmaBaseSel.KV, direction=DmaDirection.L1_TO_DRAM)

    assert len(writes) == 1
    assert writes[0][0] == 0x2000  # KV基地址
    np.testing.assert_array_equal(
        np.frombuffer(writes[0][1], dtype=np.uint8), test_data)


def test_dma_base_offset():
    """基地址+偏移正确"""
    l1 = L1Sram()
    dram = bytearray(1024 * 1024)
    test_data = bytes([0xAA] * 16)
    dram[0x5000 + 0x100:0x5000 + 0x100 + 16] = test_data

    dma = DmaController(l1=l1,
                        dram_read=lambda addr, size: bytes(dram[addr:addr+size]))
    dma.set_base(DmaBaseSel.ACT, 0x5000)

    # 偏移=0x100
    dma.transfer(read_offset=0x100, write_offset=0, length=16,
                 base_sel=DmaBaseSel.ACT, direction=DmaDirection.DRAM_TO_L1)

    l1.swap_buffer()
    result = l1.read_block(0, 16)
    assert all(b == 0xAA for b in result)


def test_dma_transfer_count():
    """传输计数器"""
    dma = DmaController()
    assert dma.transfer_count == 0
    # 没有l1/l2/dram, transfer不做实际传输但计数
    dma.transfer(0, 0, 16, 0, 0)
    dma.transfer(0, 0, 16, 0, 0)
    assert dma.transfer_count == 2


def test_dma_double_buffer_isolation():
    """DMA写入不影响计算侧(双缓冲隔离)"""
    l1 = L1Sram()
    dram = bytearray(1024)
    dram[:16] = bytes([0xFF] * 16)

    dma = DmaController(l1=l1,
                        dram_read=lambda addr, size: bytes(dram[addr:addr+size]))
    dma.set_base(0, 0)

    # 计算侧先写入数据
    l1.write_block(0, bytes([0x11] * 16))

    # DMA传输写入(到DMA侧, 即高32KB)
    dma.transfer(0, 0, 16, 0, DmaDirection.DRAM_TO_L1)

    # 计算侧数据不受影响
    result = l1.read_block(0, 16)
    assert all(b == 0x11 for b in result)

    # swap后可见DMA数据
    l1.swap_buffer()
    result = l1.read_block(0, 16)
    assert all(b == 0xFF for b in result)


def test_l1_bounds_check():
    """L1 地址越界检测"""
    l1 = L1Sram()
    assert not l1.check_bounds(0, 16)
    assert not l1.check_bounds(0x7FF0, 16)
    assert l1.check_bounds(0xFFF0, 32)
    assert l1.check_bounds(0x10000, 16)


def test_dma_bounds_error_l1():
    """DMA 传输超出 L1 范围触发 error"""
    l1 = L1Sram()
    dram = bytearray(1024)
    dma = DmaController(l1=l1,
                        dram_read=lambda addr, size: bytes(dram[addr:addr+size]))
    dma.set_base(0, 0)
    error = dma.transfer(read_offset=0, write_offset=0xFFF0, length=64,
                         base_sel=0, direction=DmaDirection.DRAM_TO_L1)
    assert error == "dma_bounds"
    assert dma.transfer_count == 0


def test_dma_bounds_error_l2():
    """DMA 传输超出 L2 范围触发 error"""
    from sim.l2_sram import L2Sram
    l1 = L1Sram()
    l2 = L2Sram()
    dma = DmaController(l1=l1, l2=l2)
    error = dma.transfer(read_offset=0x7FFFF0, write_offset=0, length=32,
                         base_sel=0, direction=DmaDirection.L2_TO_L1)
    assert error == "dma_bounds"


def test_dma_transfer_2d_basic():
    """2D DMA: 4 行, 每行 16B, stride 32B"""
    l1 = L1Sram()
    dram = bytearray(1024)
    for row in range(4):
        for j in range(16):
            dram[row * 32 + j] = row * 16 + j
    dma = DmaController(l1=l1,
                        dram_read=lambda addr, size: bytes(dram[addr:addr+size]))
    dma.set_base(0, 0)
    dma.transfer_2d(
        row_width=16, src_stride=32, dst_stride=16,
        num_rows=4, src_addr=0, dst_addr=0,
        base_sel=0, direction=DmaDirection.DRAM_TO_L1,
    )
    l1.swap_buffer()
    for row in range(4):
        block = l1.read_block(row * 16, 16)
        for j in range(16):
            assert block[j] == row * 16 + j, f"row={row}, j={j}"


def test_dma_transfer_2d_l2_to_l1():
    """2D DMA L2→L1 方向"""
    from sim.l2_sram import L2Sram
    l1 = L1Sram()
    l2 = L2Sram()
    for row in range(2):
        data = np.arange(16, dtype=np.uint8) + row * 100
        l2.write_block(0x1000 + row * 64, data)
    dma = DmaController(l1=l1, l2=l2)
    dma.transfer_2d(
        row_width=16, src_stride=64, dst_stride=16,
        num_rows=2, src_addr=0x1000, dst_addr=0,
        base_sel=DmaBaseSel.L2_DIRECT, direction=DmaDirection.L2_TO_L1,
    )
    l1.swap_buffer()
    row0 = l1.read_block(0, 16)
    row1 = l1.read_block(16, 16)
    np.testing.assert_array_equal(row0, np.arange(16, dtype=np.uint8))
    np.testing.assert_array_equal(row1, np.arange(16, dtype=np.uint8) + 100)


def test_dma_transfer_2d_l1_to_dram():
    """2D DMA L1→DRAM 方向"""
    l1 = L1Sram()
    writes = []
    def dram_write(addr, data):
        writes.append((addr, bytes(data)))
    dma = DmaController(l1=l1, dram_write=dram_write)
    dma.set_base(DmaBaseSel.KV, 0x2000)
    for row in range(2):
        data = np.full(16, row + 1, dtype=np.uint8)
        l1.write_block(row * 16, data, is_dma=True)
    dma.transfer_2d(
        row_width=16, src_stride=16, dst_stride=64,
        num_rows=2, src_addr=0, dst_addr=0,
        base_sel=DmaBaseSel.KV, direction=DmaDirection.L1_TO_DRAM,
    )
    assert len(writes) == 2
    assert writes[0][0] == 0x2000
    assert writes[1][0] == 0x2000 + 64


def test_l2_to_l1_with_base_sel():
    """L2→L1 方向 base_sel=1 (KV) 应加 DMA_BASE[1]"""
    from sim.l2_sram import L2Sram
    l1 = L1Sram()
    l2 = L2Sram()
    # 在 L2 的 0x101000 处写入测试数据
    test_data = np.arange(16, dtype=np.uint8)
    l2.write_block(0x101000, test_data)

    dma = DmaController(l1=l1, l2=l2)
    dma.set_base(DmaBaseSel.KV, 0x100000)

    # read_offset=0x1000, KV基地址=0x100000 => 实际L2地址 = 0x101000
    dma.transfer(read_offset=0x1000, write_offset=0, length=16,
                 base_sel=DmaBaseSel.KV, direction=DmaDirection.L2_TO_L1)

    l1.swap_buffer()
    result = l1.read_block(0, 16)
    np.testing.assert_array_equal(result, test_data)


def test_l1_to_l2_with_base_sel():
    """L1→L2 方向 base_sel=1 (KV) 应加 DMA_BASE[1]"""
    from sim.l2_sram import L2Sram
    l1 = L1Sram()
    l2 = L2Sram()
    test_data = np.arange(16, dtype=np.uint8) + 50

    # 在 L1 DMA侧写入数据
    l1.write_block(0x200, test_data, is_dma=True)

    dma = DmaController(l1=l1, l2=l2)
    dma.set_base(DmaBaseSel.KV, 0x100000)

    # write_offset=0x500, KV基地址=0x100000 => 实际L2写入地址 = 0x100500
    dma.transfer(read_offset=0x200, write_offset=0x500, length=16,
                 base_sel=DmaBaseSel.KV, direction=DmaDirection.L1_TO_L2)

    result = l2.read_block(0x100500, 16)
    np.testing.assert_array_equal(result, test_data)


def test_l2_direct_no_base():
    """base_sel=3 (L2_DIRECT) 不加基地址（向后兼容）"""
    from sim.l2_sram import L2Sram
    l1 = L1Sram()
    l2 = L2Sram()
    test_data = np.arange(16, dtype=np.uint8) + 99
    l2.write_block(0x2000, test_data)

    dma = DmaController(l1=l1, l2=l2)
    # 即使 KV 基地址不为 0，L2_DIRECT 也不加
    dma.set_base(DmaBaseSel.KV, 0x100000)

    # base_sel=L2_DIRECT => 直接使用 read_offset=0x2000，不加基地址
    dma.transfer(read_offset=0x2000, write_offset=0, length=16,
                 base_sel=DmaBaseSel.L2_DIRECT, direction=DmaDirection.L2_TO_L1)

    l1.swap_buffer()
    result = l1.read_block(0, 16)
    np.testing.assert_array_equal(result, test_data)


def test_dma_transfer_2d_non_aligned_stride():
    """2D DMA 非对齐 stride (stride != row_width)"""
    l1 = L1Sram()
    dram = bytearray(2048)
    for row in range(3):
        for j in range(16):
            dram[row * 48 + j] = row * 16 + j
    dma = DmaController(l1=l1,
                        dram_read=lambda addr, size: bytes(dram[addr:addr+size]))
    dma.set_base(0, 0)
    dma.transfer_2d(
        row_width=16, src_stride=48, dst_stride=16,
        num_rows=3, src_addr=0, dst_addr=0,
        base_sel=0, direction=DmaDirection.DRAM_TO_L1,
    )
    l1.swap_buffer()
    for row in range(3):
        block = l1.read_block(row * 16, 16)
        for j in range(16):
            assert block[j] == row * 16 + j
