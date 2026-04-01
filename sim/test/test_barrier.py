"""Barrier同步单元测试"""
import pytest
from sim.barrier import BarrierUnit

pytestmark = pytest.mark.smoke


class TestBarrierBasic:
    def test_create(self):
        bu = BarrierUnit(num_pllus=4)
        assert bu.num_pllus == 4
        assert not bu.is_waiting(0)

    def test_arrive_single(self):
        bu = BarrierUnit(num_pllus=4)
        bu.arrive(0, imm=0)
        assert bu.is_waiting(0)
        assert not bu.is_released()

    def test_all_arrive_triggers_countdown(self):
        bu = BarrierUnit(num_pllus=4)
        for i in range(4):
            bu.arrive(i, imm=0)
        assert bu.release_countdown == 6
        assert not bu.is_released()

    def test_release_after_6_ticks(self):
        bu = BarrierUnit(num_pllus=4)
        for i in range(4):
            bu.arrive(i, imm=0)
        for _ in range(5):
            bu.tick()
            assert not bu.is_released()
        bu.tick()
        assert bu.is_released()
        for i in range(4):
            assert not bu.is_waiting(i)

    def test_stall_counter(self):
        bu = BarrierUnit(num_pllus=2)
        bu.arrive(0, imm=0)
        for _ in range(3):
            bu.tick()
        assert bu.get_stall_count(0) == 3


class TestBarrierGroup:
    def test_group_barrier_mask(self):
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b00001111)
        for i in range(4):
            bu.arrive(i, imm=1)
        assert bu.release_countdown == 6

    def test_group_non_participant_ignored(self):
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b00000011)
        bu.arrive(0, imm=1)
        bu.arrive(1, imm=1)
        assert bu.release_countdown == 6


class TestBarrierTimeout:
    def test_timeout_triggers_error(self):
        bu = BarrierUnit(num_pllus=4, timeout_threshold=100)
        bu.arrive(0, imm=0)
        bu.arrive(1, imm=0)
        for _ in range(100):
            bu.tick()
        assert bu.error_barrier_timeout is True
        assert bu.is_released()

    def test_no_timeout_before_threshold(self):
        bu = BarrierUnit(num_pllus=4, timeout_threshold=100)
        bu.arrive(0, imm=0)
        for _ in range(99):
            bu.tick()
        assert bu.error_barrier_timeout is False

    def test_timeout_threshold_exact(self):
        """T29: 精确周期验证 — threshold-1周期无超时, threshold周期超时"""
        threshold = 50
        bu = BarrierUnit(num_pllus=4, timeout_threshold=threshold)
        bu.arrive(0, imm=0)  # 只有1个到达, 永远不会全部到齐

        # 执行 threshold-1 个tick, 不应超时
        for _ in range(threshold - 1):
            bu.tick()
        assert bu.error_barrier_timeout is False, (
            f"threshold-1={threshold-1}周期不应超时")
        assert not bu.is_released(), "threshold-1周期不应释放"

        # 再执行1个tick, 恰好达到threshold, 应超时
        bu.tick()
        assert bu.error_barrier_timeout is True, (
            f"恰好{threshold}周期应触发超时")
        assert bu.is_released(), "超时后应释放"

    def test_partial_arrive_timeout(self):
        """T30: 部分PLLU到达后超时, 验证error_barrier_timeout属性"""
        bu = BarrierUnit(num_pllus=8, timeout_threshold=200)
        # 8个中只有3个到达
        bu.arrive(0, imm=0)
        bu.arrive(2, imm=0)
        bu.arrive(5, imm=0)

        # 验证未释放
        assert not bu.is_released()
        assert bu.error_barrier_timeout is False

        # 跑满超时
        for _ in range(200):
            bu.tick()

        assert bu.error_barrier_timeout is True
        assert bu.is_released()

        # 验证stall计数: 所有到达的PLLU都应有stall
        for pid in [0, 2, 5]:
            assert bu.get_stall_count(pid) > 0, (
                f"PLLU {pid} 应有stall计数")

    def test_mask_zero_no_participants(self):
        """T32: mask=0 — 无参与者, 任何arrive应立即触发释放"""
        bu = BarrierUnit(num_pllus=4, timeout_threshold=1000)
        bu.set_barrier_mask(0)  # 无参与者

        # 空参与者集合: participants = {}
        # arrive后 participants.issubset(arrived) = True (空集是任何集合的子集)
        bu.arrive(0, imm=0)
        assert bu.release_countdown == 6, (
            f"mask=0时任何arrive应触发释放, countdown={bu.release_countdown}")

        # 6个tick后释放
        for _ in range(6):
            bu.tick()
        assert bu.is_released()


class TestBarrier64:
    def test_64_global_barrier(self):
        bu = BarrierUnit(num_pllus=64)
        for i in range(64):
            bu.arrive(i, imm=0)
        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_64_group_barrier(self):
        bu = BarrierUnit(num_pllus=64)
        bu.set_barrier_mask((1 << 16) - 1)
        for i in range(16):
            bu.arrive(i, imm=1)
        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()
