"""L1 SRAM 双缓冲与参数表测试

验证 L1 SRAM 的双缓冲隔离和参数表区域读写。
"""
import numpy as np
import pytest
from sim.l1_sram import L1Sram

pytestmark = pytest.mark.smoke


@pytest.fixture
def l1():
    return L1Sram()


# === T25: 双缓冲隔离随机20轮 ===

def test_l1_double_buffer_xor_random(l1):
    """T25: 双缓冲XOR隔离, 随机20轮验证计算侧和DMA侧互不干扰"""
    rng = np.random.default_rng(2026)

    for round_idx in range(20):
        # 随机选择active_buf状态
        if rng.random() > 0.5:
            l1.swap_buffer()

        # 写入计算侧数据
        compute_data = rng.integers(0, 256, size=16, dtype=np.uint8).tobytes()
        addr = rng.integers(0, 0x7000) & ~0xF  # 16字节对齐, 避开高地址
        l1.write_block(addr, compute_data, is_dma=False)

        # 写入DMA侧数据(不同数据)
        dma_data = rng.integers(0, 256, size=16, dtype=np.uint8).tobytes()
        l1.write_block(addr, dma_data, is_dma=True)

        # 验证: 计算侧读回自己的数据
        readback_compute = bytes(l1.read_block(addr, 16, is_dma=False))
        assert readback_compute == compute_data, (
            f"round {round_idx} active_buf={l1.active_buf}: "
            f"计算侧数据被DMA写入破坏")

        # 验证: DMA侧读回自己的数据
        readback_dma = bytes(l1.read_block(addr, 16, is_dma=True))
        assert readback_dma == dma_data, (
            f"round {round_idx} active_buf={l1.active_buf}: "
            f"DMA侧数据不匹配")

        # SWAP后角色互换
        l1.swap_buffer()

        # SWAP后: 原计算侧数据现在在DMA侧
        readback_after = bytes(l1.read_block(addr, 16, is_dma=True))
        assert readback_after == compute_data, (
            f"round {round_idx}: SWAP后原计算侧数据应出现在DMA侧")

        # SWAP后: 原DMA侧数据现在在计算侧
        readback_after2 = bytes(l1.read_block(addr, 16, is_dma=False))
        assert readback_after2 == dma_data, (
            f"round {round_idx}: SWAP后原DMA侧数据应出现在计算侧")


# === T26: param_table区域读写 ===

def test_l1_param_table_area(l1):
    """T26: param_table区域(0x7E00-0x7FFF)正确读写, 512字节"""
    PARAM_BASE = 0x7E00
    PARAM_SIZE = 512  # 0x7E00-0x7FFF

    # 写入参数表 (计算侧, active_buf=0 → 低半区)
    param_data = np.arange(PARAM_SIZE, dtype=np.uint8)
    l1.write_block(PARAM_BASE, param_data.tobytes(), is_dma=False)

    # 读回验证
    readback = l1.read_block(PARAM_BASE, PARAM_SIZE, is_dma=False)
    np.testing.assert_array_equal(readback, param_data,
                                  err_msg="param_table区域读写不一致")

    # 验证DMA侧对应的不同物理区域未被影响
    dma_readback = l1.read_block(PARAM_BASE, PARAM_SIZE, is_dma=True)
    assert not np.array_equal(dma_readback, param_data), (
        "DMA侧不应包含计算侧的param_table数据(不同物理区域)")

    # 写入16-bit word到param_table边界
    l1.write_word(PARAM_BASE, 0xABCD, is_dma=False)
    assert l1.read_word(PARAM_BASE, is_dma=False) == 0xABCD

    # 最后2字节
    l1.write_word(0x7FFE, 0x1234, is_dma=False)
    assert l1.read_word(0x7FFE, is_dma=False) == 0x1234
