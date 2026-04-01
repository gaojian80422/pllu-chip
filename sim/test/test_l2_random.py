"""L2 SRAM 随机读写一致性测试"""
import pytest
import numpy as np
from sim.l2_sram import L2Sram

@pytest.mark.nightly
def test_l2_random_write_read(rng, rounds):
    """随机地址写入后读回, 验证数据一致"""
    l2 = L2Sram()
    for _ in range(rounds):
        addr = int(rng.integers(0, l2.SIZE - 256)) & ~0xF
        data = bytes(rng.integers(0, 256, size=128).astype(np.uint8))
        l2.write_block(addr, data)
        readback = l2.read_block(addr, len(data))
        assert bytes(readback) == data

@pytest.mark.smoke
def test_l2_basic():
    l2 = L2Sram()
    l2.write_block(0, b'\xAA' * 64)
    assert bytes(l2.read_block(0, 64)) == b'\xAA' * 64


# ---------------------------------------------------------------------------
# Nightly: 多种 size 随机写读
# ---------------------------------------------------------------------------

@pytest.mark.nightly
def test_l2_random_patterns(rng, rounds, cov):
    """多种 size 随机写入后读回，验证数据一致性"""
    l2 = L2Sram()
    sizes = [16, 32, 64, 128]
    for _ in range(rounds):
        size = sizes[int(rng.integers(0, len(sizes)))]
        # 16字节对齐地址，确保不越界
        max_addr = (L2Sram.SIZE - size) & ~0xF
        addr = int(rng.integers(0, max_addr // 16)) * 16
        data = rng.integers(0, 256, size=size, dtype=np.uint8)
        l2.write_block(addr, data)
        readback = l2.read_block(addr, size)
        np.testing.assert_array_equal(
            readback, data,
            err_msg=f"L2 随机读写不一致: addr={addr:#010x} size={size}",
        )
        cov.hit("l2_size", f"size_{size}")
        cov.hit("l2_addr_region", f"region_{addr // (L2Sram.SIZE // 4)}")


# ---------------------------------------------------------------------------
# Nightly: ECC 单比特纠正
# ---------------------------------------------------------------------------

@pytest.mark.nightly
def test_l2_ecc_single_bit_correction(rng, rounds, cov):
    """ECC 模式下写入数据，注入单比特翻转，读回验证数据被纠正"""
    l2 = L2Sram(ecc_enabled=True)
    for _ in range(rounds):
        # 16字节对齐，确保整块可用
        addr = int(rng.integers(0, L2Sram.SIZE // 16 - 1)) * 16
        size = 16  # ECC 粒度为 16 字节
        data = rng.integers(0, 256, size=size, dtype=np.uint8)
        l2.write_block(addr, data)

        # 注入单比特翻转（任意字节内任意 bit）
        flip_byte = addr + int(rng.integers(0, size))
        flip_bit = int(rng.integers(0, 8))
        l2.inject_bitflip(flip_byte, flip_bit)

        # 记录注入前的 ecc_corrected_count
        count_before = l2.ecc_corrected_count

        # 读回——ECC 应自动纠正
        readback = l2.read_block(addr, size)

        # 验证数据被纠正（与原始写入一致）
        np.testing.assert_array_equal(
            readback, data,
            err_msg=(
                f"ECC 未纠正: addr={addr:#010x} "
                f"flip_byte={flip_byte} flip_bit={flip_bit}"
            ),
        )
        # 验证 ecc_corrected_count 增加
        assert l2.ecc_corrected_count > count_before, (
            f"ecc_corrected_count 未增加: before={count_before} "
            f"after={l2.ecc_corrected_count}"
        )

        cov.hit("error_path", "ecc_corrected")
