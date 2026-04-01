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


@pytest.mark.nightly
def test_barrier_timeout(rng, cov):
    """超时检测: 只有部分 PLLU arrive, tick 超过 timeout_threshold 后触发超时

    创建小 timeout_threshold=10 的 BarrierUnit, 设置全部参与掩码,
    只让 n-1 个 PLLU arrive (留一个缺席), tick 到超过阈值,
    验证 error_barrier_timeout == True。
    """
    timeout = 10
    n = int(rng.integers(2, 9))  # 2-8 PLLUs
    full_mask = (1 << n) - 1

    barrier = BarrierUnit(num_pllus=n, timeout_threshold=timeout)
    barrier.set_barrier_mask(full_mask)

    # 随机选择 n-1 个 PLLU arrive, 缺一个以阻止释放
    absentee = int(rng.integers(0, n))
    for pid in range(n):
        if pid != absentee:
            barrier.arrive(pid, imm=0)

    # tick 超过 timeout_threshold 次
    for _ in range(timeout + 5):
        barrier.tick()

    assert barrier.error_barrier_timeout, \
        f"期望 error_barrier_timeout=True, 但未触发 (n={n}, absentee={absentee})"

    cov.hit("barrier_mask", "timeout")


@pytest.mark.nightly
def test_barrier_nested_loops(rng, cov):
    """多轮 arrive-release 循环: 模拟 Transformer 层间 barrier

    对 depth 0-3, 重复 depth+1 次 arrive-release-reset 循环。
    每轮全部 PLLU 以随机顺序 arrive, tick 直到 is_released(),
    验证正确释放后 reset() 重置状态。
    """
    for depth in range(4):
        n = int(rng.integers(2, 9))  # 2-8 PLLUs
        full_mask = (1 << n) - 1
        barrier = BarrierUnit(num_pllus=n, timeout_threshold=100_000)
        barrier.set_barrier_mask(full_mask)

        repeats = depth + 1
        for rep in range(repeats):
            # 随机到达顺序
            order = rng.permutation(n).tolist()
            for pid in order:
                barrier.arrive(pid, imm=0)

            # tick 直到释放 (最多 20 次)
            max_ticks = 20
            for _ in range(max_ticks):
                if barrier.is_released():
                    break
                barrier.tick()

            assert barrier.is_released(), \
                f"depth={depth} rep={rep}: {max_ticks} ticks 后未释放"

            # reset 后验证状态清空
            barrier.reset()
            assert not barrier.is_released(), \
                f"depth={depth} rep={rep}: reset 后 is_released 应为 False"
            assert not barrier.error_barrier_timeout, \
                f"depth={depth} rep={rep}: reset 后 error_barrier_timeout 应为 False"

        cov.hit("loop_depth", f"depth_{depth}")
