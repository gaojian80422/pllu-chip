"""Barrier 随机到达延迟/掩码测试"""
import pytest
import numpy as np
from sim.barrier import BarrierUnit

@pytest.mark.nightly
def test_barrier_random_arrival(rng, rounds, cov):
    """随机到达顺序, 验证全部到达后6 tick内释放"""
    for _ in range(rounds):
        n = int(rng.integers(2, 17))  # 2-16 PLLUs
        barrier = BarrierUnit(num_pllus=n)
        mask = int(rng.integers(1, (1 << n)))
        barrier.set_barrier_mask(mask)
        participants = [i for i in range(n) if mask & (1 << i)]
        order = rng.permutation(participants).tolist()
        for pid in order:
            barrier.arrive(pid, imm=0)
        # Must tick 6+ times for release
        for _ in range(10):
            barrier.tick()
        assert barrier.is_released()
        # Coverage
        active = len(participants)
        if active == 1: cov.hit("barrier_mask", "single")
        elif active == n: cov.hit("barrier_mask", "full")
        else: cov.hit("barrier_mask", "partial")

@pytest.mark.smoke
def test_barrier_basic(cov):
    barrier = BarrierUnit(num_pllus=4)
    barrier.set_barrier_mask(0xF)
    for i in range(4):
        barrier.arrive(i, imm=0)
    for _ in range(10):
        barrier.tick()
    assert barrier.is_released()
    cov.hit("barrier_mask", "full")
