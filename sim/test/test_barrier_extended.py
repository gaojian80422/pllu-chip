"""Barrier 扩展测试: 随机延迟、连续重入、reset恢复 + Phase 3 Step 3.4 深度验证

覆盖空白:
- T29扩展: 64 PLLU随机延迟arrive
- T31: 连续barrier快速重入
- T33: 超时恢复后下一次barrier正常
- T34: 不同mask大小的barrier

Phase 3 Step 3.4:
- 全局barrier: 8 PLLU全参与, 6周期释放
- 部分barrier: 各种掩码子集(2/4/6 个PLLU)
- 超时 error_status[3] 置位
- 快速连续barrier: 刚完成立即再发
- 掩码只含1个PLLU(立即完成)
- 掩码=0 的行为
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


# ============================================================================
# Phase 3 Step 3.4: Barrier 部分/全局 深度验证
# ============================================================================

class TestBarrierGlobal8:
    """Step 3.4: 全局 barrier 8 个 PLLU 全参与"""

    def test_global_barrier_all_8(self):
        """8个PLLU全局barrier: 全部arrive后6周期释放"""
        bu = BarrierUnit(num_pllus=8)
        # 默认 mask = 0xFF (8位全1)

        for i in range(8):
            bu.arrive(i, imm=0)

        assert bu.release_countdown == 6, "全部到达后应开始6周期倒计时"
        assert not bu.is_released(), "倒计时中不应释放"

        for tick in range(5):
            bu.tick()
            assert not bu.is_released(), f"tick {tick+1}: 6周期内不应释放"

        bu.tick()
        assert bu.is_released(), "第6个tick后应释放"
        assert not bu.error_barrier_timeout, "正常完成不应超时"

    def test_global_barrier_8_staggered_arrive(self):
        """8个PLLU分散arrive: 每隔3周期来一个"""
        bu = BarrierUnit(num_pllus=8)

        for i in range(8):
            bu.arrive(i, imm=0)
            if i < 7:
                for _ in range(3):
                    bu.tick()

        # 第8个arrive触发倒计时
        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

        # 先到的stall更多
        stall_0 = bu.get_stall_count(0)
        stall_7 = bu.get_stall_count(7)
        assert stall_0 > stall_7, \
            f"PLLU 0(最早)stall={stall_0}应大于PLLU 7(最晚)stall={stall_7}"

    def test_global_barrier_8_exact_latency(self):
        """精确验证: 所有8个同时arrive → 恰好6 tick释放, 不多不少"""
        bu = BarrierUnit(num_pllus=8)
        for i in range(8):
            bu.arrive(i, imm=0)

        # tick 1-5: 不释放
        for t in range(5):
            bu.tick()
            assert not bu.is_released(), f"tick {t+1}/6不应释放"

        # tick 6: 释放
        bu.tick()
        assert bu.is_released(), "tick 6应释放"


class TestBarrierPartialMasks:
    """Step 3.4: 各种掩码子集"""

    def test_partial_barrier_2_pllus(self):
        """掩码: 只有PLLU 0和PLLU 1"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b00000011)  # PLLU 0,1

        bu.arrive(0, imm=1)
        assert bu.release_countdown == 0, "1/2到达, 不应触发释放"
        bu.arrive(1, imm=1)
        assert bu.release_countdown == 6, "2/2到达, 应触发释放"

        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_partial_barrier_4_pllus(self):
        """掩码: PLLU 0,2,4,6 (偶数)"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b01010101)  # PLLU 0,2,4,6

        # 奇数PLLU arrive不影响
        bu.arrive(1, imm=1)
        bu.arrive(3, imm=1)
        assert bu.release_countdown == 0, "非参与者arrive不应触发"

        # 偶数PLLU逐个arrive
        bu.arrive(0, imm=1)
        bu.arrive(2, imm=1)
        bu.arrive(4, imm=1)
        assert bu.release_countdown == 0, "3/4到达不应触发"
        bu.arrive(6, imm=1)
        assert bu.release_countdown == 6, "4/4到达应触发"

    def test_partial_barrier_6_pllus(self):
        """掩码: PLLU 0-5 (低6位)"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b00111111)  # PLLU 0-5

        for i in range(5):
            bu.arrive(i, imm=1)
        assert bu.release_countdown == 0, "5/6不够"

        bu.arrive(5, imm=1)
        assert bu.release_countdown == 6, "6/6应触发"

        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_partial_barrier_non_contiguous(self):
        """非连续掩码: PLLU 1, 3, 5, 7"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b10101010)  # PLLU 1,3,5,7

        for pid in [1, 3, 5, 7]:
            bu.arrive(pid, imm=1)

        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_partial_barrier_high_bits(self):
        """掩码: 只有PLLU 6,7 (高位)"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b11000000)

        bu.arrive(6, imm=1)
        assert bu.release_countdown == 0
        bu.arrive(7, imm=1)
        assert bu.release_countdown == 6

    @pytest.mark.parametrize("mask,participants", [
        (0b00000001, [0]),
        (0b00000011, [0, 1]),
        (0b00001111, [0, 1, 2, 3]),
        (0b11111111, [0, 1, 2, 3, 4, 5, 6, 7]),
        (0b10000001, [0, 7]),
        (0b01000010, [1, 6]),
        (0b00100100, [2, 5]),
    ])
    def test_parametrized_masks(self, mask, participants):
        """参数化: 各种掩码组合"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(mask)

        for pid in participants:
            bu.arrive(pid, imm=1)

        assert bu.release_countdown == 6, \
            f"mask=0b{mask:08b}, participants={participants}: 应触发释放"
        for _ in range(6):
            bu.tick()
        assert bu.is_released()


class TestBarrierTimeoutErrorStatus:
    """Step 3.4: 超时 → error_status[3] 置位"""

    def test_barrier_timeout_error_status(self):
        """一个PLLU不到达时 error_barrier_timeout=True (对应 error_status[3])"""
        bu = BarrierUnit(num_pllus=8, timeout_threshold=200)

        # 只有 7/8 到达
        for i in range(7):
            bu.arrive(i, imm=0)

        # PLLU 7 永远不到达
        for _ in range(199):
            bu.tick()
        assert not bu.error_barrier_timeout, "199周期不应超时"

        bu.tick()  # 第200周期
        assert bu.error_barrier_timeout is True, "200周期应超时"
        assert bu.is_released(), "超时后应释放"

    def test_barrier_timeout_error_status_bit3(self):
        """验证 error_status[3] = barrier_timeout 与 Pllu.sync_error_status 一致"""
        # 直接验证 BarrierUnit 的 error_barrier_timeout 属性
        bu = BarrierUnit(num_pllus=4, timeout_threshold=50)
        bu.arrive(0, imm=0)
        bu.arrive(1, imm=0)
        # 2/4 到达, 超时
        for _ in range(50):
            bu.tick()

        assert bu.error_barrier_timeout is True
        # 对应 Pllu 中: error_status |= 0x08 → bit3
        # 这里验证 BarrierUnit 属性正确, Pllu.sync_error_status 会读取此属性
        error_status = 0
        if bu.error_barrier_timeout:
            error_status |= 0x08
        assert error_status & 0x08, "error_status bit3 应置位"

    def test_timeout_with_various_partial_arrivals(self):
        """不同数量的部分到达, 验证都会超时"""
        for arrive_count in [1, 2, 3, 5, 7]:
            bu = BarrierUnit(num_pllus=8, timeout_threshold=100)
            for i in range(arrive_count):
                bu.arrive(i, imm=0)
            for _ in range(100):
                bu.tick()
            assert bu.error_barrier_timeout is True, \
                f"arrive_count={arrive_count}/8: 应超时"
            assert bu.is_released()


class TestBarrierRapidConsecutive:
    """Step 3.4: 快速连续 barrier"""

    def test_rapid_consecutive_barriers(self):
        """刚完成立即再发: 32次快速连续barrier"""
        bu = BarrierUnit(num_pllus=8)

        for round_idx in range(32):
            if round_idx > 0:
                bu.reset()

            # 所有8个同时arrive
            for i in range(8):
                bu.arrive(i, imm=0)

            assert bu.release_countdown == 6, \
                f"round {round_idx}: 应开始倒计时"

            for _ in range(6):
                bu.tick()

            assert bu.is_released(), f"round {round_idx}: 应释放"
            assert not bu.error_barrier_timeout, \
                f"round {round_idx}: 不应超时"

    def test_rapid_consecutive_with_varying_masks(self):
        """连续barrier使用不同掩码"""
        bu = BarrierUnit(num_pllus=8)

        masks_and_participants = [
            (0b11111111, list(range(8))),    # 全局
            (0b00001111, list(range(4))),    # 低4
            (0b11110000, list(range(4, 8))), # 高4
            (0b01010101, [0, 2, 4, 6]),      # 偶数
            (0b10101010, [1, 3, 5, 7]),      # 奇数
            (0b00000001, [0]),               # 单PLLU
        ]

        for mask, participants in masks_and_participants:
            bu.reset()
            bu.set_barrier_mask(mask)

            for pid in participants:
                bu.arrive(pid, imm=1)

            assert bu.release_countdown == 6, \
                f"mask=0b{mask:08b}: 应触发释放"

            for _ in range(6):
                bu.tick()
            assert bu.is_released(), f"mask=0b{mask:08b}: 应释放"

    def test_rapid_consecutive_no_reset_leakage(self):
        """连续barrier: reset后不应有前一轮的残留状态"""
        bu = BarrierUnit(num_pllus=8, timeout_threshold=100)

        # 第1轮: 部分到达 + 超时
        bu.arrive(0, imm=0)
        bu.arrive(1, imm=0)
        for _ in range(100):
            bu.tick()
        assert bu.error_barrier_timeout is True

        # reset
        bu.reset()
        assert not bu.error_barrier_timeout, "reset后不应超时"
        assert not bu.is_released(), "reset后不应释放"
        assert len(bu.arrived) == 0, "reset后arrived应清空"
        assert bu.cycle_count == 0, "reset后cycle_count应归零"

        # 第2轮: 正常完成
        for i in range(8):
            bu.arrive(i, imm=0)
        for _ in range(6):
            bu.tick()
        assert bu.is_released()
        assert not bu.error_barrier_timeout


class TestBarrierMaskSinglePllu:
    """Step 3.4: 掩码只含1个PLLU"""

    def test_barrier_mask_single_pllu(self):
        """掩码只含1个PLLU: 该PLLU arrive后立即触发倒计时"""
        for pllu_id in range(8):
            bu = BarrierUnit(num_pllus=8)
            bu.set_barrier_mask(1 << pllu_id)

            bu.arrive(pllu_id, imm=1)
            assert bu.release_countdown == 6, \
                f"PLLU {pllu_id}: 单PLLU掩码应立即触发倒计时"

            for _ in range(6):
                bu.tick()
            assert bu.is_released(), f"PLLU {pllu_id}: 应释放"

    def test_single_pllu_other_arrive_ignored(self):
        """单PLLU掩码: 其他PLLU的arrive不触发"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(1 << 3)  # 只有PLLU 3

        # 其他PLLU arrive
        bu.arrive(0, imm=1)
        bu.arrive(1, imm=1)
        bu.arrive(2, imm=1)
        # 注: 非参与者arrive加入arrived集合, 但不影响participants检查
        # 因为 participants={3}, arrived中没有3, 所以不触发

        # 实际上在当前实现中, arrive(0) 会检查 participants.issubset(arrived)
        # participants={3}, arrived={0,1,2} → 3 not in arrived → 不触发
        assert bu.release_countdown == 0, "PLLU 3未到达, 不应触发"

        bu.arrive(3, imm=1)
        # 现在 arrived={0,1,2,3}, participants={3}, 3 in arrived → 触发
        assert bu.release_countdown == 6, "PLLU 3到达后应触发"

    def test_single_pllu_minimum_latency(self):
        """单PLLU barrier的最小延迟: arrive + 6 tick"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(1 << 0)
        bu.arrive(0, imm=1)

        # 5 tick: 不释放
        for _ in range(5):
            bu.tick()
            assert not bu.is_released()

        # 第6个tick: 释放
        bu.tick()
        assert bu.is_released()
        assert bu.get_stall_count(0) == 6, "stall应等于6(释放延迟)"


class TestBarrierMaskEmpty:
    """Step 3.4: 掩码=0 的行为"""

    def test_barrier_mask_empty(self):
        """掩码=0: 无参与者, 任何arrive触发即时释放(空集是任何集合的子集)"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0)

        # 任何PLLU arrive → participants={}, arrived中空集永远是子集
        bu.arrive(0, imm=0)
        assert bu.release_countdown == 6, \
            "mask=0: arrive后应触发倒计时(空集是任何集合的子集)"

        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_barrier_mask_empty_no_arrive(self):
        """掩码=0且无人arrive: 永不激活"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0)

        # 不调用arrive
        for _ in range(100):
            bu.tick()

        assert not bu.is_released(), "无arrive时不应激活"
        assert not bu.error_barrier_timeout, "未激活不应超时"

    def test_barrier_mask_empty_multiple_arrives(self):
        """掩码=0: 多个PLLU arrive, 第一个就触发"""
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0)

        bu.arrive(0, imm=0)
        assert bu.release_countdown == 6, "第一个arrive就应触发"

        # 后续arrive不影响(已经在倒计时中)
        bu.arrive(1, imm=0)
        bu.arrive(2, imm=0)

        for _ in range(6):
            bu.tick()
        assert bu.is_released()


class TestBarrierWithPlluIntegration:
    """Step 3.4: Barrier + Pllu error_status 集成验证"""

    def test_error_status_bit3_via_pllu(self):
        """通过 Pllu 对象验证 error_status[3] = barrier_timeout"""
        from sim.pllu import Pllu
        from sim.mesh import MeshNetwork

        mesh = MeshNetwork(rows=1, cols=2)
        bu = BarrierUnit(num_pllus=2, timeout_threshold=50)

        pllu0 = Pllu(0, message_unit=mesh.units[0], barrier_unit=bu)
        pllu1 = Pllu(1, message_unit=mesh.units[1], barrier_unit=bu)

        # 只有 PLLU 0 arrive
        bu.arrive(0, imm=0)

        # 跑到超时
        for _ in range(50):
            bu.tick()

        assert bu.error_barrier_timeout is True

        # sync error status
        pllu0.sync_error_status()
        pllu1.sync_error_status()

        assert pllu0.error_status & 0x08, "PLLU 0: error_status[3]应置位"
        assert pllu1.error_status & 0x08, "PLLU 1: error_status[3]应置位"

    def test_normal_barrier_no_error_status(self):
        """正常完成的barrier不应设置error_status"""
        from sim.pllu import Pllu
        from sim.mesh import MeshNetwork

        mesh = MeshNetwork(rows=1, cols=2)
        bu = BarrierUnit(num_pllus=2)

        pllu0 = Pllu(0, message_unit=mesh.units[0], barrier_unit=bu)
        pllu1 = Pllu(1, message_unit=mesh.units[1], barrier_unit=bu)

        bu.arrive(0, imm=0)
        bu.arrive(1, imm=0)

        for _ in range(6):
            bu.tick()

        assert bu.is_released()
        assert not bu.error_barrier_timeout

        pllu0.sync_error_status()
        pllu1.sync_error_status()

        assert pllu0.error_status & 0x08 == 0, "正常完成不应设置error_status[3]"
        assert pllu1.error_status & 0x08 == 0, "正常完成不应设置error_status[3]"
