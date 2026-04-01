"""DMA 随机测试: 4方向 × 随机长度 × N轮

覆盖:
- DRAM↔L1, L2↔L1 四个方向随机传输
- 双缓冲: DMA写入后swap_buffer再从计算侧读取
- 随机大小(16对齐, 16-2048B)数据一致性
"""
import numpy as np
import pytest
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram


@pytest.fixture
def dma_env():
    """创建DMA环境: DRAM(1MB) + L1 + L2 + DMA控制器"""
    dram = bytearray(1 << 20)
    l1 = L1Sram()
    l2 = L2Sram()
    def dram_write(addr, data):
        raw = bytes(data) if not isinstance(data, (bytes, bytearray)) else data
        dram[addr:addr + len(raw)] = raw

    dma = DmaController(
        l1=l1, l2=l2,
        dram_read=lambda addr, size: bytes(dram[addr:addr + size]),
        dram_write=dram_write,
    )
    return dma, l1, l2, dram


def _size_bucket(size: int) -> str:
    """将大小分桶用于覆盖统计"""
    if size <= 64:
        return "tiny_16-64"
    elif size <= 256:
        return "small_80-256"
    elif size <= 1024:
        return "medium_272-1024"
    else:
        return "large_1040-2048"


@pytest.mark.nightly
def test_dma_random_1d_roundtrip(rng, rounds, dma_env, cov):
    """随机大小×4方向×N轮, 数据往返一致性"""
    dma, l1, l2, dram = dma_env

    for round_idx in range(rounds):
        # 随机大小, 16对齐, 16-2048B
        size = int(rng.integers(1, 129)) * 16

        # --- DRAM → L1 ---
        test_data = rng.integers(0, 256, size=size, dtype=np.uint8)
        src_offset = int(rng.integers(0, (len(dram) - size) // 16)) * 16
        dst_offset = int(rng.integers(0, (L1Sram.HALF - size) // 16)) * 16

        # 写入DRAM
        dram[src_offset:src_offset + size] = bytes(test_data)
        dma.set_base(DmaBaseSel.WEIGHT, 0)

        # 重置L1缓冲状态
        l1.__init__()

        error = dma.transfer(
            read_offset=src_offset, write_offset=dst_offset, length=size,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert error is None, f"round {round_idx} DRAM→L1: {error}"

        # DMA写入对面缓冲, swap后从计算侧读取
        l1.swap_buffer()
        result = l1.read_block(dst_offset, size)
        np.testing.assert_array_equal(
            result, test_data,
            err_msg=f"round {round_idx} DRAM→L1 数据不一致 (size={size})")

        cov.hit("dma_direction", "DRAM_TO_L1")
        cov.hit("dma_size", _size_bucket(size))

        # --- L1 → DRAM ---
        # 当前compute侧有刚验证过的数据, swap回去让DMA侧能读到
        l1.swap_buffer()
        dram_dst = int(rng.integers(0, (len(dram) - size) // 16)) * 16
        dma.set_base(DmaBaseSel.KV, 0)

        error = dma.transfer(
            read_offset=dst_offset, write_offset=dram_dst, length=size,
            base_sel=DmaBaseSel.KV, direction=DmaDirection.L1_TO_DRAM)
        assert error is None, f"round {round_idx} L1→DRAM: {error}"

        result_dram = np.frombuffer(
            bytes(dram[dram_dst:dram_dst + size]), dtype=np.uint8)
        np.testing.assert_array_equal(
            result_dram, test_data,
            err_msg=f"round {round_idx} L1→DRAM 数据不一致 (size={size})")

        cov.hit("dma_direction", "L1_TO_DRAM")

        # --- L2 → L1 ---
        l2_data = rng.integers(0, 256, size=size, dtype=np.uint8)
        l2_offset = int(rng.integers(0, (L2Sram.SIZE - size) // 16)) * 16
        l1_offset2 = int(rng.integers(0, (L1Sram.HALF - size) // 16)) * 16

        l2.write_block(l2_offset, l2_data.tobytes())
        l1.__init__()

        error = dma.transfer(
            read_offset=l2_offset, write_offset=l1_offset2, length=size,
            base_sel=DmaBaseSel.L2_DIRECT, direction=DmaDirection.L2_TO_L1)
        assert error is None, f"round {round_idx} L2→L1: {error}"

        l1.swap_buffer()
        result_l2 = l1.read_block(l1_offset2, size)
        np.testing.assert_array_equal(
            result_l2, l2_data,
            err_msg=f"round {round_idx} L2→L1 数据不一致 (size={size})")

        cov.hit("dma_direction", "L2_TO_L1")

        # --- L1 → L2 ---
        l1_data = rng.integers(0, 256, size=size, dtype=np.uint8)
        l1_src = int(rng.integers(0, (L1Sram.HALF - size) // 16)) * 16
        l2_dst = int(rng.integers(0, (L2Sram.SIZE - size) // 16)) * 16

        # 写入DMA侧(当前swap过, 所以is_dma=True写另一半)
        l1.swap_buffer()
        l1.write_block(l1_src, l1_data.tobytes(), is_dma=True)

        error = dma.transfer(
            read_offset=l1_src, write_offset=l2_dst, length=size,
            base_sel=DmaBaseSel.L2_DIRECT, direction=DmaDirection.L1_TO_L2)
        assert error is None, f"round {round_idx} L1→L2: {error}"

        result_l1l2 = l2.read_block(l2_dst, size)
        np.testing.assert_array_equal(
            result_l1l2, l1_data,
            err_msg=f"round {round_idx} L1→L2 数据不一致 (size={size})")

        cov.hit("dma_direction", "L1_TO_L2")


@pytest.mark.smoke
def test_dma_basic_roundtrip(dma_env, cov):
    """基本往返: DRAM→L1→读取验证, 快速回归"""
    dma, l1, l2, dram = dma_env

    # 准备64字节测试数据
    test_data = np.arange(64, dtype=np.uint8)
    dram[:64] = bytes(test_data)
    dma.set_base(DmaBaseSel.WEIGHT, 0)

    # DRAM → L1
    error = dma.transfer(0, 0, 64, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
    assert error is None, f"DRAM→L1失败: {error}"

    # swap后从计算侧读取
    l1.swap_buffer()
    result = l1.read_block(0, 64)
    np.testing.assert_array_equal(result, test_data, err_msg="DRAM→L1 数据不一致")

    cov.hit("dma_direction", "DRAM_TO_L1")
    cov.hit("dma_size", "tiny_16-64")


# ---------------------------------------------------------------------------
# Nightly: 对齐覆盖 × 4方向 × 多种size
# ---------------------------------------------------------------------------

@pytest.mark.nightly
def test_dma_alignment_coverage(rng, dma_env, cov):
    """对齐偏移×size×全部DmaDirection传输验证数据完整性"""
    dma, l1, l2, dram = dma_env

    align_offsets = [0, 4, 8, 16]   # 16字节对齐后的额外偏移（单位字节, 均为16倍数）
    sizes = [16, 32, 64, 128]
    all_directions = list(DmaDirection)

    for align in align_offsets:
        for size in sizes:
            for direction in all_directions:
                # 重置 l1 状态
                l1.__init__()

                test_data = rng.integers(0, 256, size=size, dtype=np.uint8)

                if direction == DmaDirection.DRAM_TO_L1:
                    # 写入DRAM指定偏移，DMA搬到L1
                    dram_offset = align
                    l1_offset = 0
                    dram[dram_offset:dram_offset + size] = bytes(test_data)
                    dma.set_base(DmaBaseSel.WEIGHT, 0)
                    error = dma.transfer(
                        read_offset=dram_offset, write_offset=l1_offset,
                        length=size, base_sel=DmaBaseSel.WEIGHT,
                        direction=DmaDirection.DRAM_TO_L1,
                    )
                    assert error is None, (
                        f"DRAM→L1 align={align} size={size}: {error}"
                    )
                    l1.swap_buffer()
                    result = l1.read_block(l1_offset, size)
                    np.testing.assert_array_equal(
                        result, test_data,
                        err_msg=f"DRAM→L1 align={align} size={size} 数据不一致",
                    )

                elif direction == DmaDirection.L1_TO_DRAM:
                    # 写入L1计算侧，swap后DMA侧可见，再搬到DRAM
                    l1_offset = align
                    dram_offset = align + size  # 避免与写入区域重叠
                    l1.write_block(l1_offset, test_data.tobytes(), is_dma=False)
                    # 让DMA侧能读到该数据
                    l1.swap_buffer()
                    dma.set_base(DmaBaseSel.KV, 0)
                    error = dma.transfer(
                        read_offset=l1_offset, write_offset=dram_offset,
                        length=size, base_sel=DmaBaseSel.KV,
                        direction=DmaDirection.L1_TO_DRAM,
                    )
                    assert error is None, (
                        f"L1→DRAM align={align} size={size}: {error}"
                    )
                    result = np.frombuffer(
                        bytes(dram[dram_offset:dram_offset + size]), dtype=np.uint8
                    )
                    np.testing.assert_array_equal(
                        result, test_data,
                        err_msg=f"L1→DRAM align={align} size={size} 数据不一致",
                    )

                elif direction == DmaDirection.L2_TO_L1:
                    l2_offset = align
                    l1_offset = 0
                    l2.write_block(l2_offset, test_data.tobytes())
                    error = dma.transfer(
                        read_offset=l2_offset, write_offset=l1_offset,
                        length=size, base_sel=DmaBaseSel.L2_DIRECT,
                        direction=DmaDirection.L2_TO_L1,
                    )
                    assert error is None, (
                        f"L2→L1 align={align} size={size}: {error}"
                    )
                    l1.swap_buffer()
                    result = l1.read_block(l1_offset, size)
                    np.testing.assert_array_equal(
                        result, test_data,
                        err_msg=f"L2→L1 align={align} size={size} 数据不一致",
                    )

                elif direction == DmaDirection.L1_TO_L2:
                    l1_offset = align
                    l2_offset = size + align  # 避免与 L2_TO_L1 测试数据重叠
                    # 写入L1 DMA侧
                    l1.write_block(l1_offset, test_data.tobytes(), is_dma=True)
                    error = dma.transfer(
                        read_offset=l1_offset, write_offset=l2_offset,
                        length=size, base_sel=DmaBaseSel.L2_DIRECT,
                        direction=DmaDirection.L1_TO_L2,
                    )
                    assert error is None, (
                        f"L1→L2 align={align} size={size}: {error}"
                    )
                    result = l2.read_block(l2_offset, size)
                    np.testing.assert_array_equal(
                        result, test_data,
                        err_msg=f"L1→L2 align={align} size={size} 数据不一致",
                    )

                cov.hit("dma_alignment", f"align_{align}")
                cov.hit("dma_direction", direction.name)
