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
