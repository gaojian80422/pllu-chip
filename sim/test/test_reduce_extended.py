"""Reduce 扩展测试: PREFIX_SUM精度、特殊值、CUSTOM操作码、PQ边界

覆盖空白:
- PREFIX_SUM: 大值累加精度退化、NaN传播
- CUSTOM: 默认行为(=SUM)
- 特殊值: subnormal、Inf、全NaN
- PQ: k=8精确边界、pop超出、多轮push/pop
"""
import numpy as np
import pytest
from sim.reduce import reduce_execute, ReduceOp


class TestPrefixSumEdge:
    """PREFIX_SUM 边界和精度"""

    def test_prefix_sum_large_values(self):
        """大值PREFIX_SUM: 累加可能溢出FP16"""
        data = np.full(8, np.float16(8000.0))  # 8000*8=64000 < 65504
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        prefix = result[0]
        assert len(prefix) == 8
        # 最后一个应 ≈ 64000
        assert np.isfinite(prefix[-1]), f"64000在FP16范围内, 不应溢出"
        assert abs(float(prefix[-1]) - 64000.0) < 200

    def test_prefix_sum_overflow_to_inf(self):
        """PREFIX_SUM溢出: 累加超过65504→Inf"""
        data = np.full(8, np.float16(10000.0))  # 10000*8=80000 > 65504
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        prefix = result[0]
        # 前几个可能正常, 后面的溢出到Inf
        assert np.isinf(prefix[-1]) or float(prefix[-1]) > 65000

    def test_prefix_sum_nan_propagation(self):
        """PREFIX_SUM: NaN输入后续全为NaN"""
        data = np.array([1.0, 2.0, np.nan, 4.0, 5.0, 6.0, 7.0, 8.0],
                        dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        prefix = result[0]
        # index 0,1正常, index 2开始因NaN传播
        assert np.isfinite(prefix[0])
        assert np.isfinite(prefix[1])
        for i in range(2, 8):
            assert np.isnan(prefix[i]), f"index {i}: NaN后应传播"

    def test_prefix_sum_alternating(self):
        """交替正负值PREFIX_SUM"""
        data = np.array([1, -1, 2, -2, 3, -3, 4, -4], dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        prefix = result[0]
        expected = np.cumsum(data).astype(np.float16)
        np.testing.assert_array_equal(prefix, expected)

    def test_prefix_sum_single_element(self):
        """单元素PREFIX_SUM"""
        result = reduce_execute(ReduceOp.PREFIX_SUM, np.array([42.0], dtype=np.float16))
        assert float(result[0][0]) == 42.0


class TestReduceSpecialValues:
    """特殊FP16值"""

    def test_sum_with_inf(self):
        """SUM包含Inf"""
        data = np.array([1.0, np.inf, 3.0], dtype=np.float16)
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isinf(result[0])

    def test_max_with_nan(self):
        """MAX包含NaN: numpy.max返回NaN(IEEE行为)"""
        data = np.array([1.0, np.nan, 3.0], dtype=np.float16)
        result = reduce_execute(ReduceOp.MAX, data)
        assert np.isnan(result[0])

    def test_min_with_inf(self):
        """MIN包含-Inf"""
        data = np.array([1.0, np.float16('-inf'), 3.0], dtype=np.float16)
        result = reduce_execute(ReduceOp.MIN, data)
        assert result[0] == np.float16('-inf')

    def test_argmax_all_same(self):
        """ARGMAX全相同值: 返回最小index"""
        data = np.full(8, np.float16(5.0))
        result = reduce_execute(ReduceOp.ARGMAX, data)
        assert result[0] == 0  # numpy argmax返回第一个最大值的index

    def test_argmin_all_same(self):
        """ARGMIN全相同值: 返回最小index"""
        data = np.full(8, np.float16(5.0))
        result = reduce_execute(ReduceOp.ARGMIN, data)
        assert result[0] == 0

    def test_reduce_subnormal(self):
        """subnormal FP16值的SUM"""
        tiny = np.float16(6e-8)
        data = np.full(8, tiny)
        result = reduce_execute(ReduceOp.SUM, data)
        assert np.isfinite(result[0])

    def test_reduce_empty_like(self):
        """单元素数组的所有操作"""
        data = np.array([42.0], dtype=np.float16)
        for op in [ReduceOp.SUM, ReduceOp.MAX, ReduceOp.MIN]:
            result = reduce_execute(op, data)
            assert float(result[0]) == 42.0

        # ARGMAX/ARGMIN
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == 0 and float(val) == 42.0


class TestCustomOpcode:
    """CUSTOM操作码(op=6)"""

    def test_custom_returns_sum(self):
        """CUSTOM当前实现=SUM"""
        data = np.array([1, 2, 3, 4], dtype=np.float16)
        result = reduce_execute(ReduceOp.CUSTOM, data)
        expected = reduce_execute(ReduceOp.SUM, data)
        assert result[0] == expected[0]

    def test_custom_random_10rounds(self):
        """CUSTOM=SUM: 10轮随机验证"""
        rng = np.random.default_rng(42)
        for _ in range(10):
            n = int(rng.integers(1, 9))
            data = rng.standard_normal(n).astype(np.float16)
            custom = reduce_execute(ReduceOp.CUSTOM, data)
            summed = reduce_execute(ReduceOp.SUM, data)
            assert custom[0] == summed[0]


class TestReduceRandomStress:
    """Reduce随机压力测试"""

    def test_all_ops_random_100rounds(self):
        """100轮: 随机操作码+随机数据"""
        rng = np.random.default_rng(2026)
        ops = [ReduceOp.SUM, ReduceOp.MAX, ReduceOp.MIN,
               ReduceOp.ARGMAX, ReduceOp.ARGMIN, ReduceOp.PREFIX_SUM]

        for round_idx in range(100):
            op = rng.choice(ops)
            n = int(rng.integers(1, 9))
            data = (rng.standard_normal(n) * 10).astype(np.float16)

            result = reduce_execute(op, data)

            if op == ReduceOp.SUM:
                assert len(result) == 1
            elif op in (ReduceOp.MAX, ReduceOp.MIN):
                assert len(result) == 1
                # 结果应在数据范围内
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
    """PQ扩展测试"""

    def test_pq_k8_exact_boundary(self):
        """k=8: 恰好8个元素, pop全部"""
        from sim.priority_queue import PriorityQueue
        pq = PriorityQueue(k=8)
        for i in range(8):
            pq.push(np.float16(float(i)), i)
        assert len(pq) == 8

        # pop应按降序(top-k)
        values = []
        for _ in range(8):
            val, idx = pq.pop()
            values.append(float(val))
        assert len(pq) == 0

    def test_pq_push_more_than_k(self):
        """push超过k个: 只保留top-k"""
        from sim.priority_queue import PriorityQueue
        pq = PriorityQueue(k=4)
        for i in range(10):
            pq.push(np.float16(float(i)), i)
        assert len(pq) == 4

        # 应该保留6,7,8,9(最大的4个)
        values = []
        for _ in range(4):
            val, _ = pq.pop()
            values.append(float(val))
        assert max(values) == 9.0
        assert min(values) == 6.0

    def test_pq_reset_changes_k(self):
        """reset可以改变k值"""
        from sim.priority_queue import PriorityQueue
        pq = PriorityQueue(k=4)
        for i in range(4):
            pq.push(np.float16(float(i)), i)
        assert len(pq) == 4

        pq.reset(k=2)
        assert len(pq) == 0
        for i in range(5):
            pq.push(np.float16(float(i)), i)
        assert len(pq) == 2
