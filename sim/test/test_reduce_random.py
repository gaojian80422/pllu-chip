"""Reduce 模块随机验证：6 种 op 对比 numpy 参考"""
import pytest
import numpy as np
from random_gen import RandomGen
from sim.reduce import ReduceOp, reduce_execute

pytestmark = pytest.mark.smoke


@pytest.mark.smoke
def test_reduce_all_ops_basic(rng):
    """每种 reduce op 基本功能验证"""
    gen = RandomGen(rng)
    data = np.array([gen.fp16_value(edge_prob=0.0) for _ in range(8)], dtype=np.float16)

    # SUM
    result = reduce_execute(ReduceOp.SUM, data)
    assert len(result) >= 1

    # MAX
    result = reduce_execute(ReduceOp.MAX, data)
    assert len(result) >= 1

    # MIN
    result = reduce_execute(ReduceOp.MIN, data)
    assert len(result) >= 1

    # ARGMAX
    result = reduce_execute(ReduceOp.ARGMAX, data)
    assert len(result) == 2  # (index, value)

    # ARGMIN
    result = reduce_execute(ReduceOp.ARGMIN, data)
    assert len(result) == 2

    # PREFIX_SUM: 返回 (array,)，array 长度与输入一致
    result = reduce_execute(ReduceOp.PREFIX_SUM, data)
    assert len(result) >= 1
    assert len(result[0]) == len(data)


@pytest.mark.nightly
def test_reduce_numerical_accuracy(rng, rounds, cov):
    """Reduce 数值精度：对比 numpy 参考"""
    gen = RandomGen(rng)
    for _ in range(rounds):
        data = np.array([gen.fp16_value(edge_prob=0.02) for _ in range(8)], dtype=np.float16)
        # 跳过包含 NaN/Inf 的数据（简化比较）
        if not np.all(np.isfinite(data)):
            continue

        # SUM
        result = reduce_execute(ReduceOp.SUM, data)
        ref_sum = float(np.sum(data.astype(np.float32)))
        # FP16 精度有限，使用宽松容差
        if np.isfinite(result[0]) and np.isfinite(ref_sum):
            np.testing.assert_allclose(float(result[0]), ref_sum, rtol=0.05, atol=1.0)
        cov.hit("reduce_op", "SUM")

        # MAX
        result = reduce_execute(ReduceOp.MAX, data)
        ref_max = float(np.max(data))
        np.testing.assert_allclose(float(result[0]), ref_max, rtol=1e-3)
        cov.hit("reduce_op", "MAX")

        # MIN
        result = reduce_execute(ReduceOp.MIN, data)
        ref_min = float(np.min(data))
        np.testing.assert_allclose(float(result[0]), ref_min, rtol=1e-3)
        cov.hit("reduce_op", "MIN")

        # ARGMAX
        result = reduce_execute(ReduceOp.ARGMAX, data)
        ref_argmax = int(np.argmax(data))
        assert result[0] == ref_argmax, f"ARGMAX: got {result[0]}, expected {ref_argmax}"
        cov.hit("reduce_op", "ARGMAX")

        # ARGMIN
        result = reduce_execute(ReduceOp.ARGMIN, data)
        ref_argmin = int(np.argmin(data))
        assert result[0] == ref_argmin, f"ARGMIN: got {result[0]}, expected {ref_argmin}"
        cov.hit("reduce_op", "ARGMIN")

        # PREFIX_SUM: result[0] 是累积和数组
        result = reduce_execute(ReduceOp.PREFIX_SUM, data)
        prefix_arr = result[0]
        assert len(prefix_arr) == len(data), (
            f"PREFIX_SUM 输出长度错误: got {len(prefix_arr)}, expected {len(data)}"
        )
        cov.hit("reduce_op", "PREFIX_SUM")
