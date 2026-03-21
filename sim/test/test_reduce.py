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
