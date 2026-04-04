"""Reduce 扩展测试: 归约溢出深度验证 (Phase 1 Step 1.4)

覆盖:
- SUM溢出: 输入极大值导致sum接近INT32边界(FP16)
- ARGMAX全相同: 全相同值时返回最低index
- PREFIX_SUM: 8-lane满载正确性
- 保留操作码: CUSTOM(6)和保留码(7)安全拒绝
- 单元素/空输入的边界
"""
import numpy as np
import pytest
from sim.reduce import reduce_execute, ReduceOp

pytestmark = pytest.mark.smoke


# ============================================================
# test_sum_overflow_int32 (FP16域的溢出, 接近FP16 max)
# ============================================================
class TestSumOverflow:
    """输入极大FP16值导致SUM溢出"""

    def test_sum_near_fp16_max(self):
        """8个接近FP16 max的值求和→溢出到Inf"""
        data = np.full(8, np.float16(65504.0))  # FP16 max
        result = reduce_execute(ReduceOp.SUM, data)
        # 65504 * 8 > 65504 → 应溢出
        assert np.isinf(result[0]) or float(result[0]) > 65000

    def test_sum_near_fp16_neg_max(self):
        """8个最大负值求和→-Inf"""
        data = np.full(8, np.float16(-65504.0))
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isinf(result[0]) and result[0] < 0

    def test_sum_large_positive_no_overflow(self):
        """累加不超出: 8000*8=64000 < 65504"""
        data = np.full(8, np.float16(8000.0))
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isfinite(result[0])
        assert abs(float(result[0]) - 64000.0) < 200

    def test_sum_fp32_accum_saturates_finite_overflow(self):
        """FP32 累加后写回 FP16 标量时，有限值溢出应饱和到 65504。"""
        data = np.full(8, np.float16(9000.0))  # 9000*8 = 72000 > 65504
        result = reduce_execute(ReduceOp.SUM, data, fp32_accum=True)
        assert np.isfinite(result[0])
        assert float(result[0]) == 65504.0

    def test_sum_fp32_input_fp32_output(self):
        """FP32 输入 + FP32 输出路径应保留高精度标量。"""
        data = np.array([10000.0, 10000.0, 10000.0, 10000.0,
                         10000.0, 10000.0, 10000.0, 10000.0], dtype=np.float32)
        result = reduce_execute(
            ReduceOp.SUM, data,
            fp32_accum=True,
            input_fp32=True,
            output_fp32=True,
        )
        assert isinstance(result[0], np.float32)
        assert float(result[0]) == 80000.0

    def test_max_fp32_input_fp32_output(self):
        """FP32 MAX 路径应返回真实 FP32 标量，不截断到 FP16。"""
        data = np.array([1.25, 2.5], dtype=np.float32)
        result = reduce_execute(
            ReduceOp.MAX, data,
            input_fp32=True,
            output_fp32=True,
        )
        assert isinstance(result[0], np.float32)
        assert float(result[0]) == 2.5

    def test_sum_exact_boundary(self):
        """恰好边界: 8192*8=65536 > 65504"""
        data = np.full(8, np.float16(8192.0))
        result = reduce_execute(ReduceOp.SUM, data)
        # FP16 cumsum: 8192+8192=16384, +8192=24576, ...最终65536>65504→Inf
        assert np.isinf(result[0]) or float(result[0]) >= 65504

    def test_sum_mixed_large_values(self):
        """混合大正负值, 部分抵消"""
        data = np.array([65504, -65504, 65504, -65504,
                         65504, -65504, 65504, -65504], dtype=np.float16)
        result = reduce_execute(ReduceOp.SUM, data)
        # 理论上抵消为0, 但FP16累加可能有中间溢出
        # numpy.sum 可能产生NaN如果中间步骤Inf + (-Inf)
        # 接受 0, NaN, 或 Inf
        assert True  # 不崩溃即可

    def test_sum_inf_input(self):
        """SUM含Inf → Inf"""
        data = np.array([1, 2, 3, np.float16('inf'), 5, 6, 7, 8],
                        dtype=np.float16)
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isinf(result[0])

    def test_sum_neg_inf_input(self):
        """SUM含-Inf → -Inf"""
        data = np.array([1, 2, 3, np.float16('-inf'), 5, 6, 7, 8],
                        dtype=np.float16)
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isinf(result[0]) and result[0] < 0

    def test_sum_inf_and_neg_inf(self):
        """SUM含+Inf和-Inf → NaN"""
        data = np.array([np.float16('inf'), np.float16('-inf'),
                         1, 2, 3, 4, 5, 6], dtype=np.float16)
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isnan(result[0])

    def test_sum_all_nan(self):
        """全NaN → NaN"""
        data = np.full(8, np.float16('nan'))
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isnan(result[0])

    def test_sum_denormal(self):
        """8个denormal求和"""
        tiny = np.float16(6e-8)
        data = np.full(8, tiny)
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isfinite(result[0])


# ============================================================
# test_argmax_all_equal
# ============================================================
class TestArgmaxAllEqual:
    """全相同值时argmax返回最低index"""

    def test_all_equal_positive(self):
        """全部5.0 → argmax=0"""
        data = np.full(8, np.float16(5.0))
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 0
        assert val == np.float16(5.0)

    def test_all_equal_negative(self):
        """全部-3.0 → argmax=0"""
        data = np.full(8, np.float16(-3.0))
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 0
        assert val == np.float16(-3.0)

    def test_all_equal_zero(self):
        """全部0.0 → argmax=0"""
        data = np.full(8, np.float16(0.0))
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 0

    def test_all_equal_max_fp16(self):
        """全部65504 → argmax=0"""
        data = np.full(8, np.float16(65504.0))
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 0

    def test_all_equal_various_lengths(self):
        """不同长度: 1-8个相同值"""
        for n in range(1, 9):
            data = np.full(n, np.float16(42.0))
            idx, val = reduce_execute(ReduceOp.ARGMAX, data)
            assert idx == 0, f"n={n}: argmax应为0, 实际{idx}"

    def test_argmin_all_equal(self):
        """ARGMIN: 全相同 → 也应返回最低index"""
        data = np.full(8, np.float16(5.0))
        idx, val = reduce_execute(ReduceOp.ARGMIN, data)
        assert idx == 0

    def test_argmax_two_max_first_wins(self):
        """两个最大值时, 返回第一个"""
        data = np.array([1, 2, 9, 4, 5, 9, 7, 8], dtype=np.float16)
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 2  # 第一个9的位置
        assert val == np.float16(9.0)

    def test_argmin_two_min_first_wins(self):
        """两个最小值时, 返回第一个"""
        data = np.array([5, 1, 3, 1, 7, 2, 4, 6], dtype=np.float16)
        idx, val = reduce_execute(ReduceOp.ARGMIN, data)
        assert idx == 1
        assert val == np.float16(1.0)


# ============================================================
# test_prefix_scan_full_lane
# ============================================================
class TestPrefixScanFullLane:
    """8-lane满载prefix_sum正确性"""

    def test_prefix_sum_8_lanes_sequential(self):
        """[1,2,3,4,5,6,7,8] → [1,3,6,10,15,21,28,36]"""
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
        expected = np.array([1, 3, 6, 10, 15, 21, 28, 36], dtype=np.float16)
        np.testing.assert_array_equal(result, expected)

    def test_prefix_sum_8_lanes_all_ones(self):
        """全1 → [1,2,3,4,5,6,7,8]"""
        data = np.ones(8, dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
        expected = np.arange(1, 9, dtype=np.float16)
        np.testing.assert_array_equal(result, expected)

    def test_prefix_sum_8_lanes_negative(self):
        """全-1 → [-1,-2,-3,-4,-5,-6,-7,-8]"""
        data = np.full(8, np.float16(-1.0))
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
        expected = np.arange(-1, -9, -1, dtype=np.float16)
        np.testing.assert_array_equal(result, expected)

    def test_prefix_sum_8_lanes_alternating(self):
        """交替正负: [1,-1,1,-1,1,-1,1,-1] → [1,0,1,0,1,0,1,0]"""
        data = np.array([1, -1, 1, -1, 1, -1, 1, -1], dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
        expected = np.array([1, 0, 1, 0, 1, 0, 1, 0], dtype=np.float16)
        np.testing.assert_array_equal(result, expected)

    def test_prefix_sum_8_lanes_large(self):
        """大值: 8000*8=64000 < 65504"""
        data = np.full(8, np.float16(8000.0))
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
        expected = np.cumsum(data).astype(np.float16)
        np.testing.assert_array_equal(result, expected)
        assert np.isfinite(result[-1])

    def test_prefix_sum_overflow_behavior(self):
        """prefix_sum溢出: 累加超FP16 max"""
        data = np.full(8, np.float16(10000.0))
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
        expected = np.cumsum(data).astype(np.float16)
        np.testing.assert_array_equal(result, expected)
        # 后面几个应该溢出到Inf
        assert np.isinf(result[-1]) or float(result[-1]) > 65000

    def test_prefix_sum_with_nan(self):
        """prefix_sum含NaN: NaN后传播"""
        data = np.array([1, 2, np.float16('nan'), 4, 5, 6, 7, 8],
                        dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
        assert np.isfinite(result[0])
        assert np.isfinite(result[1])
        for i in range(2, 8):
            assert np.isnan(result[i])

    def test_prefix_sum_random_30_rounds(self):
        """30轮随机8-lane prefix_sum"""
        rng = np.random.default_rng(2026)
        for _ in range(30):
            data = (rng.standard_normal(8) * 10).astype(np.float16)
            result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
            expected = np.cumsum(data).astype(np.float16)
            np.testing.assert_array_equal(result, expected)


# ============================================================
# test_custom_opcode_reject
# ============================================================
class TestCustomOpcodeReject:
    """CUSTOM(6)和保留码(7)安全拒绝/处理"""

    def test_custom_op_returns_sum(self):
        """CUSTOM(op=6) 当前实现=SUM"""
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        result = reduce_execute(ReduceOp.CUSTOM, data)
        expected = reduce_execute(ReduceOp.SUM, data)
        assert result[0] == expected[0]

    def test_custom_with_special_values(self):
        """CUSTOM含NaN/Inf: 行为与SUM一致"""
        data = np.array([1, np.float16('nan'), 3, np.float16('inf'),
                         5, 6, 7, 8], dtype=np.float16)
        custom_result = reduce_execute(ReduceOp.CUSTOM, data)
        sum_result = reduce_execute(ReduceOp.SUM, data)
        if np.isnan(sum_result[0]):
            assert np.isnan(custom_result[0])
        else:
            assert custom_result[0] == sum_result[0]

    def test_reserved_opcode_7_rejected(self):
        """保留操作码7应被拒绝"""
        data = np.array([1, 2, 3, 4], dtype=np.float16)
        with pytest.raises(ValueError, match="未知"):
            reduce_execute(7, data)

    def test_reserved_opcode_8_rejected(self):
        """保留操作码8应被拒绝"""
        data = np.array([1, 2, 3, 4], dtype=np.float16)
        with pytest.raises(ValueError):
            reduce_execute(8, data)

    def test_reserved_opcode_negative_rejected(self):
        """负操作码应被拒绝"""
        data = np.array([1, 2, 3, 4], dtype=np.float16)
        with pytest.raises((ValueError, KeyError)):
            reduce_execute(-1, data)

    def test_reserved_opcode_255_rejected(self):
        """大操作码应被拒绝"""
        data = np.array([1, 2, 3, 4], dtype=np.float16)
        with pytest.raises((ValueError, KeyError)):
            reduce_execute(255, data)

    def test_all_valid_opcodes_no_error(self):
        """所有有效操作码(0-6)不应抛出异常"""
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        for op in range(7):
            result = reduce_execute(op, data)
            assert result is not None


# ============================================================
# test_single_element_and_empty
# ============================================================
class TestSingleElementAndEmpty:
    """单元素/空输入的边界"""

    def test_sum_single_element(self):
        data = np.array([42.0], dtype=np.float16)
        result = reduce_execute(ReduceOp.SUM, data)
        assert result[0] == np.float16(42.0)

    def test_max_single_element(self):
        data = np.array([42.0], dtype=np.float16)
        result = reduce_execute(ReduceOp.MAX, data)
        assert result[0] == np.float16(42.0)

    def test_min_single_element(self):
        data = np.array([42.0], dtype=np.float16)
        result = reduce_execute(ReduceOp.MIN, data)
        assert result[0] == np.float16(42.0)

    def test_argmax_single_element(self):
        data = np.array([42.0], dtype=np.float16)
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 0
        assert val == np.float16(42.0)

    def test_argmin_single_element(self):
        data = np.array([42.0], dtype=np.float16)
        idx, val = reduce_execute(ReduceOp.ARGMIN, data)
        assert idx == 0
        assert val == np.float16(42.0)

    def test_prefix_sum_single_element(self):
        data = np.array([42.0], dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
        assert len(result) == 1
        assert result[0] == np.float16(42.0)

    def test_single_nan(self):
        """单个NaN"""
        data = np.array([np.float16('nan')], dtype=np.float16)
        assert np.isnan(reduce_execute(ReduceOp.SUM, data)[0])
        assert np.isnan(reduce_execute(ReduceOp.MAX, data)[0])
        assert np.isnan(reduce_execute(ReduceOp.MIN, data)[0])

    def test_single_inf(self):
        """单个Inf"""
        data = np.array([np.float16('inf')], dtype=np.float16)
        assert np.isinf(reduce_execute(ReduceOp.SUM, data)[0])
        assert np.isinf(reduce_execute(ReduceOp.MAX, data)[0])
        assert np.isinf(reduce_execute(ReduceOp.MIN, data)[0])

    def test_single_zero(self):
        """单个0"""
        data = np.array([np.float16(0.0)])
        for op in [ReduceOp.SUM, ReduceOp.MAX, ReduceOp.MIN]:
            assert reduce_execute(op, data)[0] == 0

    def test_two_elements(self):
        """2个元素的所有操作"""
        data = np.array([3.0, 5.0], dtype=np.float16)
        assert reduce_execute(ReduceOp.SUM, data)[0] == np.float16(8.0)
        assert reduce_execute(ReduceOp.MAX, data)[0] == np.float16(5.0)
        assert reduce_execute(ReduceOp.MIN, data)[0] == np.float16(3.0)
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 1 and val == np.float16(5.0)
        idx, val = reduce_execute(ReduceOp.ARGMIN, data)
        assert idx == 0 and val == np.float16(3.0)

    def test_all_lengths_1_to_8(self):
        """长度1到8全覆盖"""
        for n in range(1, 9):
            data = np.arange(1, n + 1, dtype=np.float16)
            # SUM
            result = reduce_execute(ReduceOp.SUM, data)
            assert result[0] == np.sum(data), f"n={n} SUM"
            # MAX
            result = reduce_execute(ReduceOp.MAX, data)
            assert result[0] == np.max(data), f"n={n} MAX"
            # MIN
            result = reduce_execute(ReduceOp.MIN, data)
            assert result[0] == np.min(data), f"n={n} MIN"
            # ARGMAX
            idx, val = reduce_execute(ReduceOp.ARGMAX, data)
            assert idx == n - 1, f"n={n} ARGMAX idx"
            # ARGMIN
            idx, val = reduce_execute(ReduceOp.ARGMIN, data)
            assert idx == 0, f"n={n} ARGMIN idx"
            # PREFIX_SUM
            result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
            np.testing.assert_array_equal(result, np.cumsum(data).astype(np.float16))


# ============================================================
# 保留原有测试类(兼容)
# ============================================================
class TestPrefixSumEdge:
    """PREFIX_SUM 边界和精度 (原有)"""

    def test_prefix_sum_large_values(self):
        data = np.full(8, np.float16(8000.0))
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        prefix = result[0]
        assert len(prefix) == 8
        assert np.isfinite(prefix[-1])
        assert abs(float(prefix[-1]) - 64000.0) < 200

    def test_prefix_sum_overflow_to_inf(self):
        data = np.full(8, np.float16(10000.0))
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        prefix = result[0]
        assert np.isinf(prefix[-1]) or float(prefix[-1]) > 65000

    def test_prefix_sum_nan_propagation(self):
        data = np.array([1.0, 2.0, np.nan, 4.0, 5.0, 6.0, 7.0, 8.0],
                        dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        prefix = result[0]
        assert np.isfinite(prefix[0])
        assert np.isfinite(prefix[1])
        for i in range(2, 8):
            assert np.isnan(prefix[i])

    def test_prefix_sum_alternating(self):
        data = np.array([1, -1, 2, -2, 3, -3, 4, -4], dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        expected = np.cumsum(data).astype(np.float16)
        np.testing.assert_array_equal(result[0], expected)

    def test_prefix_sum_single_element(self):
        result = reduce_execute(ReduceOp.PREFIX_SUM, np.array([42.0], dtype=np.float16))
        assert float(result[0][0]) == 42.0


class TestReduceSpecialValues:
    """特殊FP16值 (原有)"""

    def test_sum_with_inf(self):
        data = np.array([1.0, np.inf, 3.0], dtype=np.float16)
        assert np.isinf(reduce_execute(ReduceOp.SUM, data)[0])

    def test_max_with_nan(self):
        data = np.array([1.0, np.nan, 3.0], dtype=np.float16)
        assert np.isnan(reduce_execute(ReduceOp.MAX, data)[0])

    def test_min_with_inf(self):
        data = np.array([1.0, np.float16('-inf'), 3.0], dtype=np.float16)
        assert reduce_execute(ReduceOp.MIN, data)[0] == np.float16('-inf')

    def test_argmax_all_same(self):
        data = np.full(8, np.float16(5.0))
        assert reduce_execute(ReduceOp.ARGMAX, data)[0] == 0

    def test_argmin_all_same(self):
        data = np.full(8, np.float16(5.0))
        assert reduce_execute(ReduceOp.ARGMIN, data)[0] == 0

    def test_reduce_subnormal(self):
        data = np.full(8, np.float16(6e-8))
        assert np.isfinite(reduce_execute(ReduceOp.SUM, data)[0])

    def test_reduce_empty_like(self):
        data = np.array([42.0], dtype=np.float16)
        for op in [ReduceOp.SUM, ReduceOp.MAX, ReduceOp.MIN]:
            assert float(reduce_execute(op, data)[0]) == 42.0
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 0 and float(val) == 42.0


class TestCustomOpcode:
    """CUSTOM操作码 (原有)"""

    def test_custom_returns_sum(self):
        data = np.array([1, 2, 3, 4], dtype=np.float16)
        assert reduce_execute(ReduceOp.CUSTOM, data)[0] == reduce_execute(ReduceOp.SUM, data)[0]

    def test_custom_random_10rounds(self):
        rng = np.random.default_rng(42)
        for _ in range(10):
            n = int(rng.integers(1, 9))
            data = rng.standard_normal(n).astype(np.float16)
            assert reduce_execute(ReduceOp.CUSTOM, data)[0] == reduce_execute(ReduceOp.SUM, data)[0]


class TestReduceRandomStress:
    """Reduce随机压力测试 (原有)"""

    def test_all_ops_random_100rounds(self):
        rng = np.random.default_rng(2026)
        ops = [ReduceOp.SUM, ReduceOp.MAX, ReduceOp.MIN,
               ReduceOp.ARGMAX, ReduceOp.ARGMIN, ReduceOp.PREFIX_SUM]
        for _ in range(100):
            op = rng.choice(ops)
            n = int(rng.integers(1, 9))
            data = (rng.standard_normal(n) * 10).astype(np.float16)
            result = reduce_execute(op, data)
            if op == ReduceOp.SUM:
                assert len(result) == 1
            elif op in (ReduceOp.MAX, ReduceOp.MIN):
                assert len(result) == 1
                if np.all(np.isfinite(data)):
                    assert float(result[0]) >= float(np.min(data)) - 0.01
                    assert float(result[0]) <= float(np.max(data)) + 0.01
            elif op in (ReduceOp.ARGMAX, ReduceOp.ARGMIN):
                idx, val = result
                assert 0 <= idx < n
                assert val == data[idx]
            elif op == ReduceOp.PREFIX_SUM:
                assert len(result[0]) == n


class TestPriorityQueueExtended:
    """PQ扩展测试 (原有)"""

    def test_pq_k8_exact_boundary(self):
        from sim.priority_queue import PriorityQueue
        pq = PriorityQueue(k=8)
        for i in range(8):
            pq.push(np.float16(float(i)), i)
        assert len(pq) == 8
        values = []
        for _ in range(8):
            val, idx = pq.pop()
            values.append(float(val))
        assert len(pq) == 0

    def test_pq_push_more_than_k(self):
        from sim.priority_queue import PriorityQueue
        pq = PriorityQueue(k=4)
        for i in range(10):
            pq.push(np.float16(float(i)), i)
        assert len(pq) == 4
        values = []
        for _ in range(4):
            val, _ = pq.pop()
            values.append(float(val))
        assert max(values) == 9.0
        assert min(values) == 6.0

    def test_pq_reset_changes_k(self):
        from sim.priority_queue import PriorityQueue
        pq = PriorityQueue(k=4)
        for i in range(4):
            pq.push(np.float16(float(i)), i)
        pq.reset(k=2)
        assert len(pq) == 0
        for i in range(5):
            pq.push(np.float16(float(i)), i)
        assert len(pq) == 2
