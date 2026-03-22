"""Barrier 扩展测试: 随机延迟、连续重入、reset恢复

覆盖空白:
- T29扩展: 64 PLLU随机延迟arrive
- T31: 连续barrier快速重入
- T33: 超时恢复后下一次barrier正常
- T34: 不同mask大小的barrier
"""
import pytest
from sim.barrier import BarrierUnit


class TestBarrierRandomDelay:
    """64 PLLU 随机延迟到达"""

    def test_64_random_order_arrive(self):
        """64个PLLU以随机顺序arrive, 最终全部释放"""
        import random
        rng = random.Random(42)
        bu = BarrierUnit(num_pllus=64)

        order = list(range(64))
        rng.shuffle(order)

        for i, pllu_id in enumerate(order):
            bu.arrive(pllu_id, imm=0)
            if i < 63:
                assert not bu.is_released(), f"第{i+1}/64个arrive不应释放"
                # 模拟延迟: arrive之间tick若干周期
                for _ in range(rng.randint(0, 5)):
                    bu.tick()

        # 最后一个arrive后应进入countdown
        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_64_sequential_arrive_stall_counts(self):
        """64个PLLU顺序arrive, 先到的stall更多"""
        bu = BarrierUnit(num_pllus=64)

        # 每arrive一个PLLU后tick 2个周期
        for i in range(64):
            bu.arrive(i, imm=0)
            bu.tick()
            bu.tick()

        # 6个release周期
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

        # PLLU 0 到最早, stall最多; PLLU 63 到最晚, stall最少
        stall_0 = bu.get_stall_count(0)
        stall_63 = bu.get_stall_count(63)
        assert stall_0 > stall_63, \
            f"PLLU 0 stall({stall_0})应大于PLLU 63 stall({stall_63})"

    def test_32_random_groups(self):
        """分组barrier: 32个PLLU (mask=低32位) 随机到达"""
        import random
        rng = random.Random(123)
        bu = BarrierUnit(num_pllus=64)
        bu.set_barrier_mask((1 << 32) - 1)  # 低32位

        order = list(range(32))
        rng.shuffle(order)

        for pllu_id in order:
            bu.arrive(pllu_id, imm=1)

        assert bu.release_countdown == 6

        # 非参与者(PLLU 32-63)的arrive不应影响
        bu2 = BarrierUnit(num_pllus=64)
        bu2.set_barrier_mask((1 << 32) - 1)
        for pllu_id in range(32, 64):
            bu2.arrive(pllu_id, imm=1)
        assert bu2.release_countdown == 0  # 非参与者arrive不触发释放


class TestBarrierConsecutiveReentry:
    """连续 barrier 快速重入"""

    def test_back_to_back_barriers(self):
        """2个连续barrier: 第1个释放后立即第2个"""
        bu = BarrierUnit(num_pllus=4)

        # 第1个barrier
        for i in range(4):
            bu.arrive(i, imm=0)
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

        # reset后第2个barrier
        bu.reset()
        assert not bu.is_released()
        assert bu.error_barrier_timeout is False

        for i in range(4):
            bu.arrive(i, imm=0)
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_10_consecutive_barriers(self):
        """10次连续barrier, 每次都正常完成"""
        bu = BarrierUnit(num_pllus=8)

        for round_idx in range(10):
            bu.reset()
            for i in range(8):
                bu.arrive(i, imm=0)
            for _ in range(6):
                bu.tick()
            assert bu.is_released(), f"round {round_idx}: 应释放"
            assert not bu.error_barrier_timeout, f"round {round_idx}: 不应超时"


class TestBarrierTimeoutRecovery:
    """超时恢复"""

    def test_timeout_then_reset_then_normal(self):
        """T33: 第1个barrier超时, reset后第2个正常工作"""
        bu = BarrierUnit(num_pllus=4, timeout_threshold=50)

        # 只有2个arrive → 超时
        bu.arrive(0, imm=0)
        bu.arrive(1, imm=0)
        for _ in range(50):
            bu.tick()
        assert bu.error_barrier_timeout is True
        assert bu.is_released()

        # reset后第2个barrier正常
        bu.reset()
        assert bu.error_barrier_timeout is False
        assert not bu.is_released()

        for i in range(4):
            bu.arrive(i, imm=0)
        for _ in range(6):
            bu.tick()
        assert bu.is_released()
        assert bu.error_barrier_timeout is False

    def test_timeout_stall_counts_accumulated(self):
        """超时时所有等待PLLU的stall计数 = timeout_threshold"""
        bu = BarrierUnit(num_pllus=4, timeout_threshold=100)
        bu.arrive(0, imm=0)
        bu.arrive(1, imm=0)

        for _ in range(100):
            bu.tick()

        assert bu.error_barrier_timeout is True
        # PLLU 0和1都等了100周期
        assert bu.get_stall_count(0) == 100
        assert bu.get_stall_count(1) == 100


class TestBarrierMaskVariations:
    """不同mask大小"""

    def test_single_pllu_mask(self):
        """只有1个PLLU参与 → 该PLLU arrive后立即释放"""
        bu = BarrierUnit(num_pllus=64)
        bu.set_barrier_mask(1 << 7)  # 只有PLLU 7
        bu.arrive(7, imm=1)
        assert bu.release_countdown == 6

    def test_alternating_mask(self):
        """交替mask: 只有偶数PLLU参与"""
        bu = BarrierUnit(num_pllus=8)
        mask = 0b01010101  # PLLU 0,2,4,6
        bu.set_barrier_mask(mask)

        for pllu_id in [0, 2, 4, 6]:
            bu.arrive(pllu_id, imm=1)
        assert bu.release_countdown == 6

    def test_full_mask_64(self):
        """全64位mask"""
        bu = BarrierUnit(num_pllus=64)
        bu.set_barrier_mask((1 << 64) - 1)
        for i in range(64):
            bu.arrive(i, imm=0)
        assert bu.release_countdown == 6
