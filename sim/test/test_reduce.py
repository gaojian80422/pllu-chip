"""Reduce + PriorityQueue测试

验收标准 (dev_guide.md §4 Step 6):
- SUM/MAX/ARGMAX对8个随机值正确
- PREFIX_SUM正确
- 多轮归约(256个值做全局ARGMAX)
- 优先队列: push 100个值, pop得到top-8, 排序正确
"""
import numpy as np
import pytest
from sim.reduce import reduce_execute, ReduceOp
from sim.priority_queue import PriorityQueue

pytestmark = pytest.mark.smoke


# === SUM ===

def test_sum_basic():
    data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
    result = reduce_execute(ReduceOp.SUM, data)
    assert result[0] == np.float16(36)


def test_sum_negative():
    data = np.array([-1, -2, -3, -4, 1, 2, 3, 4], dtype=np.float16)
    result = reduce_execute(ReduceOp.SUM, data)
    assert result[0] == np.float16(0)


def test_sum_single():
    data = np.array([42], dtype=np.float16)
    assert reduce_execute(ReduceOp.SUM, data)[0] == np.float16(42)


def test_sum_random():
    rng = np.random.default_rng(42)
    data = rng.standard_normal(8).astype(np.float16)
    assert reduce_execute(ReduceOp.SUM, data)[0] == np.sum(data)


# === MAX ===

def test_max_basic():
    data = np.array([3, 1, 4, 1, 5, 9, 2, 6], dtype=np.float16)
    assert reduce_execute(ReduceOp.MAX, data)[0] == np.float16(9)


def test_max_negative():
    data = np.array([-3, -1, -4, -1, -5, -9, -2, -6], dtype=np.float16)
    assert reduce_execute(ReduceOp.MAX, data)[0] == np.float16(-1)


def test_max_all_same():
    data = np.full(8, 5.0, dtype=np.float16)
    assert reduce_execute(ReduceOp.MAX, data)[0] == np.float16(5)


# === MIN ===

def test_min_basic():
    data = np.array([3, 1, 4, 1, 5, 9, 2, 6], dtype=np.float16)
    assert reduce_execute(ReduceOp.MIN, data)[0] == np.float16(1)


def test_min_negative():
    data = np.array([-3, -1, -4, -1, -5, -9, -2, -6], dtype=np.float16)
    assert reduce_execute(ReduceOp.MIN, data)[0] == np.float16(-9)


# === ARGMAX ===

def test_argmax_basic():
    data = np.array([3, 1, 4, 1, 5, 9, 2, 6], dtype=np.float16)
    idx, val = reduce_execute(ReduceOp.ARGMAX, data)
    assert idx == 5
    assert val == np.float16(9)


def test_argmax_first_max():
    """多个相同最大值, argmax返回第一个"""
    data = np.array([9, 1, 9, 1, 9, 1, 9, 1], dtype=np.float16)
    idx, val = reduce_execute(ReduceOp.ARGMAX, data)
    assert idx == 0
    assert val == np.float16(9)


def test_argmax_random():
    rng = np.random.default_rng(77)
    data = rng.standard_normal(8).astype(np.float16)
    idx, val = reduce_execute(ReduceOp.ARGMAX, data)
    assert idx == int(np.argmax(data))
    assert val == data[idx]


# === ARGMIN ===

def test_argmin_basic():
    data = np.array([3, 1, 4, 1, 5, 9, 2, 6], dtype=np.float16)
    idx, val = reduce_execute(ReduceOp.ARGMIN, data)
    assert idx == 1
    assert val == np.float16(1)


def test_argmin_tie_returns_first():
    """多个相同最小值, argmin返回第一个索引"""
    data = np.array([5, 1, 3, 1, 7, 1, 2, 4], dtype=np.float16)
    idx, val = reduce_execute(ReduceOp.ARGMIN, data)
    assert idx == 1, f"expected first min index 1, got {idx}"
    assert val == np.float16(1)


def test_argmin_random_vs_numpy():
    """随机数据 ARGMIN vs np.argmin 参考"""
    rng = np.random.default_rng(99)
    data = rng.standard_normal(8).astype(np.float16)
    idx, val = reduce_execute(ReduceOp.ARGMIN, data)
    assert idx == int(np.argmin(data))
    assert val == data[idx]


# === PREFIX_SUM ===

def test_prefix_sum_basic():
    data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
    result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
    expected = np.array([1, 3, 6, 10, 15, 21, 28, 36], dtype=np.float16)
    np.testing.assert_array_equal(result, expected)


def test_prefix_sum_single():
    data = np.array([42], dtype=np.float16)
    result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
    np.testing.assert_array_equal(result, np.array([42], dtype=np.float16))


def test_prefix_sum_negative():
    data = np.array([1, -1, 1, -1, 1, -1, 1, -1], dtype=np.float16)
    result = reduce_execute(ReduceOp.PREFIX_SUM, data)[0]
    expected = np.array([1, 0, 1, 0, 1, 0, 1, 0], dtype=np.float16)
    np.testing.assert_array_equal(result, expected)


# === 多轮归约 ===

def test_multi_round_argmax():
    """256个值做全局ARGMAX: 分32轮, 每轮8个"""
    rng = np.random.default_rng(42)
    all_data = rng.standard_normal(256).astype(np.float16)

    global_max_idx = 0
    global_max_val = np.float16(-np.inf)

    for i in range(32):
        chunk = all_data[i*8:(i+1)*8]
        idx, val = reduce_execute(ReduceOp.ARGMAX, chunk)
        if val > global_max_val:
            global_max_val = val
            global_max_idx = i * 8 + idx

    assert global_max_idx == int(np.argmax(all_data))
    assert global_max_val == all_data[global_max_idx]


# === PriorityQueue ===

def test_pq_basic():
    pq = PriorityQueue(k=3)
    pq.reset(3)
    pq.push(1.0, 0)
    pq.push(3.0, 1)
    pq.push(2.0, 2)

    v1, i1 = pq.pop()
    v2, i2 = pq.pop()
    v3, i3 = pq.pop()
    assert float(v1) == 3.0 and i1 == 1
    assert float(v2) == 2.0 and i2 == 2
    assert float(v3) == 1.0 and i3 == 0


def test_pq_top8():
    """push 100个值, pop得到top-8, 排序正确"""
    rng = np.random.default_rng(42)
    values = rng.standard_normal(100).astype(np.float16)

    pq = PriorityQueue()
    pq.reset(8)
    for i, v in enumerate(values):
        pq.push(float(v), i)

    # pop 8个, 应从大到小
    results = []
    for _ in range(8):
        val, idx = pq.pop()
        results.append((float(val), idx))

    # 验证排序: 从大到小
    for i in range(len(results) - 1):
        assert results[i][0] >= results[i+1][0]

    # 验证是top-8
    sorted_indices = np.argsort(values)[::-1][:8]
    result_indices = set(r[1] for r in results)
    expected_indices = set(sorted_indices)
    assert result_indices == expected_indices


def test_pq_k1():
    """k=1: 只保留最大值"""
    pq = PriorityQueue()
    pq.reset(1)
    for i in range(50):
        pq.push(float(i), i)

    val, idx = pq.pop()
    assert float(val) == 49.0
    assert idx == 49


def test_pq_empty_pop():
    """空队列pop返回(0, 0)"""
    pq = PriorityQueue()
    pq.reset(4)
    val, idx = pq.pop()
    assert float(val) == 0.0
    assert idx == 0


def test_pq_reset_clears():
    """reset清空队列"""
    pq = PriorityQueue()
    pq.reset(4)
    pq.push(10.0, 0)
    pq.push(20.0, 1)
    assert len(pq) == 2

    pq.reset(2)
    assert len(pq) == 0


# === T07: SUM含NaN ===

def test_sum_with_nan():
    """T07: SUM操作含NaN元素, NaN应传播"""
    data = np.array([1, 2, np.float16('nan'), 4, 5, 6, 7, 8], dtype=np.float16)
    result = reduce_execute(ReduceOp.SUM, data)
    assert np.isnan(result[0]), f"SUM含NaN应返回NaN, 实际 {result[0]}"


# === T08: MAX/ARGMAX含Inf ===

def test_max_argmax_with_inf():
    """T08: MAX/ARGMAX操作含Inf元素"""
    # MAX含+Inf
    data = np.array([1, 2, np.float16('inf'), 4, 5, 6, 7, 8], dtype=np.float16)
    result = reduce_execute(ReduceOp.MAX, data)
    assert np.isinf(result[0]) and result[0] > 0, f"MAX含Inf应返回Inf, 实际 {result[0]}"

    # ARGMAX含+Inf
    idx, val = reduce_execute(ReduceOp.ARGMAX, data)
    assert idx == 2, f"ARGMAX应定位Inf在index=2, 实际 {idx}"
    assert np.isinf(val), f"ARGMAX值应为Inf, 实际 {val}"

    # MAX含-Inf和正常值
    data2 = np.array([np.float16('-inf'), -1, -2, -3, -4, -5, -6, -7],
                     dtype=np.float16)
    result2 = reduce_execute(ReduceOp.MAX, data2)
    assert result2[0] == np.float16(-1), f"MAX含-Inf应返回-1, 实际 {result2[0]}"

    # ARGMAX含多个Inf
    data3 = np.array([np.float16('inf'), 1, np.float16('inf'), 2, 3, 4, 5, 6],
                     dtype=np.float16)
    idx3, val3 = reduce_execute(ReduceOp.ARGMAX, data3)
    assert idx3 == 0, f"多个Inf时ARGMAX应返回第一个, 实际 {idx3}"
    assert np.isinf(val3), f"ARGMAX值应为Inf, 实际 {val3}"


# === T09: PQ NaN/Inf排序 ===

def test_pq_nan_inf_sorting():
    """T09: PQ对含NaN/Inf值的排序行为"""
    pq = PriorityQueue()
    pq.reset(4)

    # 推入包含Inf和正常值
    pq.push(float('inf'), 0)
    pq.push(10.0, 1)
    pq.push(float('-inf'), 2)
    pq.push(5.0, 3)

    # pop顺序: Inf > 10 > 5 > -Inf
    results = []
    for _ in range(4):
        val, idx = pq.pop()
        results.append((float(val), idx))

    # Inf应该最先被pop出
    assert results[0][1] == 0, f"Inf应第一个pop, 实际index={results[0][1]}"
    assert np.isinf(np.float16(results[0][0])), f"第一个pop应为Inf"
    assert results[1][1] == 1, f"10.0应第二个pop"
    assert results[2][1] == 3, f"5.0应第三个pop"


# === T85: 随机长度数据30轮 ===

def test_reduce_random_length_30rounds():
    """T85: 随机长度(1-8)数据30轮, 全操作码验证"""
    rng = np.random.default_rng(2026)

    for round_idx in range(30):
        n = rng.integers(1, 9)
        data = (rng.standard_normal(n) * 10).astype(np.float16)

        # SUM
        result = reduce_execute(ReduceOp.SUM, data)
        expected = np.sum(data)
        assert result[0] == expected, (
            f"round {round_idx} SUM: {result[0]} != {expected}")

        # MAX
        result = reduce_execute(ReduceOp.MAX, data)
        assert result[0] == np.max(data), (
            f"round {round_idx} MAX: {result[0]} != {np.max(data)}")

        # MIN
        result = reduce_execute(ReduceOp.MIN, data)
        assert result[0] == np.min(data), (
            f"round {round_idx} MIN: {result[0]} != {np.min(data)}")

        # ARGMAX
        idx, val = reduce_execute(ReduceOp.ARGMAX, data)
        assert idx == int(np.argmax(data)), (
            f"round {round_idx} ARGMAX idx: {idx} != {np.argmax(data)}")
        assert val == data[idx]

        # ARGMIN
        idx, val = reduce_execute(ReduceOp.ARGMIN, data)
        assert idx == int(np.argmin(data)), (
            f"round {round_idx} ARGMIN idx: {idx} != {np.argmin(data)}")
        assert val == data[idx]

        # PREFIX_SUM
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        expected = np.cumsum(data).astype(np.float16)
        np.testing.assert_array_equal(result[0], expected,
                                      err_msg=f"round {round_idx} PREFIX_SUM")


# === FP32 累积模式 ===

class TestFp32Accumulate:
    """Reduce SUM/PREFIX_SUM 的 FP32 累积模式"""

    def test_sum_fp32_basic(self):
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        result = reduce_execute(ReduceOp.SUM, data, fp32_accum=True)
        assert result[0] == np.float16(36)

    def test_sum_fp32_precision(self):
        """FP32 累积精度高于 FP16: 大值求和"""
        data = np.full(8, np.float16(4000.0), dtype=np.float16)
        result_fp32 = reduce_execute(ReduceOp.SUM, data, fp32_accum=True)
        result_fp16 = reduce_execute(ReduceOp.SUM, data, fp32_accum=False)
        # FP32 累积: 4000*8=32000, FP16 能表示
        assert result_fp32[0] == np.float16(32000.0)

    def test_sum_fp32_vs_fp16_difference(self):
        """构造 FP32 和 FP16 累积结果不同的 case"""
        # 大量小值: FP16 逐步累加可能丢精度
        rng = np.random.default_rng(42)
        data = rng.uniform(0.01, 0.02, 8).astype(np.float16)
        r32 = reduce_execute(ReduceOp.SUM, data, fp32_accum=True)[0]
        r16 = reduce_execute(ReduceOp.SUM, data, fp32_accum=False)[0]
        # 两者都应该接近真实值，FP32 更精确
        ref = np.float16(np.sum(data.astype(np.float32)))
        assert r32 == ref

    def test_prefix_sum_fp32(self):
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        result = reduce_execute(ReduceOp.PREFIX_SUM, data, fp32_accum=True)
        expected = np.cumsum(data.astype(np.float32)).astype(np.float16)
        np.testing.assert_array_equal(result[0], expected)

    def test_max_ignores_fp32_flag(self):
        """MAX 操作不受 fp32_accum 影响"""
        data = np.array([1, 5, 3, 7, 2, 8, 4, 6], dtype=np.float16)
        r_default = reduce_execute(ReduceOp.MAX, data, fp32_accum=False)
        r_fp32 = reduce_execute(ReduceOp.MAX, data, fp32_accum=True)
        assert r_default == r_fp32
