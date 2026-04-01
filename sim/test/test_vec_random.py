"""VEC ALU 随机FP16测试"""
import pytest
import numpy as np
from sim.vec import VecOp, vec_execute


STANDARD_OPS = [VecOp.ADD, VecOp.SUB, VecOp.MUL, VecOp.MAX, VecOp.MIN,
                VecOp.ABS, VecOp.NEG, VecOp.SCALE, VecOp.CLAMP]


def _random_fp16(rng, size=8, special_prob=0.1):
    """生成随机FP16数组, 有一定概率插入特殊值"""
    vals = rng.standard_normal(size).astype(np.float16)
    specials = [np.float16(0), np.float16('inf'), np.float16('-inf'), np.float16('nan')]
    for i in range(size):
        if rng.random() < special_prob:
            vals[i] = rng.choice(specials)
    return vals


@pytest.mark.nightly
def test_vec_random_standard_ops(rng, rounds, cov):
    """随机标准操作×随机FP16输入×N轮"""
    for _ in range(rounds):
        op = STANDARD_OPS[int(rng.integers(0, len(STANDARD_OPS)))]
        a = _random_fp16(rng)
        b = _random_fp16(rng)

        # CLAMP需要b[0] <= b[1]
        if op == VecOp.CLAMP:
            lo = np.float16(min(float(b[0]), float(b[1])))
            hi = np.float16(max(float(b[0]), float(b[1])))
            b[0], b[1] = lo, hi

        result = vec_execute(op, a, b)

        assert result.shape == (8,), f"shape应为(8,), 实际{result.shape}"
        assert result.dtype == np.float16, f"dtype应为float16, 实际{result.dtype}"

        cov.hit("vec_op", op.name)


@pytest.mark.nightly
def test_vec_random_index_ops(rng, rounds, cov):
    """SELECT和GATHER随机测试"""
    for _ in range(rounds):
        a = _random_fp16(rng, special_prob=0.0)

        # SELECT: b非零位置选a, 零位置输出0
        mask_vals = rng.choice([np.float16(0), np.float16(1)], size=8)
        b_select = np.array(mask_vals, dtype=np.float16)
        result_select = vec_execute(VecOp.SELECT, a, b_select)
        assert result_select.shape == (8,)
        assert result_select.dtype == np.float16
        for i in range(8):
            if b_select[i] != 0:
                assert result_select[i] == a[i], f"SELECT lane {i}: 期望{a[i]}, 实际{result_select[i]}"
            else:
                assert result_select[i] == 0, f"SELECT lane {i}: 掩码为0时应输出0"
        cov.hit("vec_op", "SELECT")

        # GATHER: 用随机索引(0-7)从a中取值
        indices = rng.integers(0, 8, size=8).astype(np.float16)
        result_gather = vec_execute(VecOp.GATHER, a, indices)
        assert result_gather.shape == (8,)
        assert result_gather.dtype == np.float16
        for i in range(8):
            expected_idx = int(indices[i]) % 8
            assert result_gather[i] == a[expected_idx], \
                f"GATHER lane {i}: 索引{expected_idx}, 期望{a[expected_idx]}, 实际{result_gather[i]}"
        cov.hit("vec_op", "GATHER")


@pytest.mark.nightly
def test_vec_fp16_edge_cases(rng, rounds, cov):
    """FP16边界值×随机标准操作"""
    edge_values = {
        "zero": np.float16(0),
        "subnormal": np.float16(5.96e-8),
        "inf": np.float16('inf'),
        "nan": np.float16('nan'),
        "max": np.finfo(np.float16).max,
        "min": np.finfo(np.float16).tiny,  # 最小正规数
    }

    for _ in range(rounds):
        name, val = list(edge_values.items())[int(rng.integers(0, len(edge_values)))]
        op = STANDARD_OPS[int(rng.integers(0, len(STANDARD_OPS)))]

        # 构造包含边界值的输入
        a = rng.standard_normal(8).astype(np.float16)
        b = rng.standard_normal(8).astype(np.float16)
        # 在随机位置插入边界值
        pos_a = int(rng.integers(0, 8))
        pos_b = int(rng.integers(0, 8))
        a[pos_a] = val
        b[pos_b] = val

        # CLAMP需要b[0] <= b[1]
        if op == VecOp.CLAMP:
            lo = np.float16(min(float(b[0]), float(b[1]))) if np.isfinite(b[0]) and np.isfinite(b[1]) else np.float16(-1)
            hi = np.float16(max(float(b[0]), float(b[1]))) if np.isfinite(b[0]) and np.isfinite(b[1]) else np.float16(1)
            b[0], b[1] = lo, hi

        result = vec_execute(op, a, b)
        assert result.shape == (8,), f"shape应为(8,), 实际{result.shape}"
        assert result.dtype == np.float16, f"dtype应为float16, 实际{result.dtype}"

        cov.hit("fp16_edge", name)


@pytest.mark.smoke
def test_vec_all_ops_once(rng, cov):
    """所有VecOp各执行一次, 快速回归"""
    a = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
    b = np.array([8, 7, 6, 5, 4, 3, 2, 1], dtype=np.float16)

    for op in VecOp:
        try:
            # CLAMP需要b[0] <= b[1], 交换一下
            if op == VecOp.CLAMP:
                b_clamp = b.copy()
                b_clamp[0], b_clamp[1] = np.float16(2), np.float16(6)
                result = vec_execute(op, a, b_clamp)
            elif op == VecOp.GATHER:
                # GATHER需要合法索引
                idx = np.array([0, 1, 2, 3, 4, 5, 6, 7], dtype=np.float16)
                result = vec_execute(op, a, idx)
            elif op == VecOp.SCATTER:
                # SCATTER需要不冲突索引
                idx = np.array([0, 1, 2, 3, 4, 5, 6, 7], dtype=np.float16)
                result = vec_execute(op, a, idx)
            else:
                result = vec_execute(op, a, b)

            # CAST_F16_I4返回int8, 其余返回float16
            if op == VecOp.CAST_F16_I4:
                assert result.dtype == np.int8
            else:
                assert result.dtype == np.float16
            assert result.shape == (8,)
            cov.hit("vec_op", op.name)
        except (ValueError, RuntimeError):
            # 跳过不支持通用输入的操作(如保留操作码)
            pass


@pytest.mark.nightly
def test_vec_numerical_accuracy(rng, rounds, cov):
    """简单操作 vs numpy 参考值数值精度验证

    对 ADD/SUB/MUL/MAX/MIN 随机生成 FP16 8-lane 输入, 执行 vec_execute,
    对比 numpy 参考结果:
    - NaN 允许匹配 NaN
    - Inf 精确匹配
    - 其余用 rtol=1e-2 容差
    """
    simple_ops = [VecOp.ADD, VecOp.SUB, VecOp.MUL, VecOp.MAX, VecOp.MIN]

    def _numpy_ref(op, a_f32, b_f32):
        if op == VecOp.ADD:
            return a_f32 + b_f32
        elif op == VecOp.SUB:
            return a_f32 - b_f32
        elif op == VecOp.MUL:
            return a_f32 * b_f32
        elif op == VecOp.MAX:
            return np.maximum(a_f32, b_f32)
        elif op == VecOp.MIN:
            return np.minimum(a_f32, b_f32)
        raise ValueError(f"未知操作: {op}")

    for _ in range(rounds):
        op = simple_ops[int(rng.integers(0, len(simple_ops)))]
        a = rng.standard_normal(8).astype(np.float16)
        b = rng.standard_normal(8).astype(np.float16)

        result = vec_execute(op, a, b)

        # numpy 参考: FP16 → FP32 计算 → FP16 饱和截断
        a_f32 = a.astype(np.float32)
        b_f32 = b.astype(np.float32)
        ref_f32 = _numpy_ref(op, a_f32, b_f32)
        # 与硬件行为一致: 有限溢出截断到 ±65504
        ref_f32 = np.where(np.isfinite(ref_f32),
                           np.clip(ref_f32, -65504.0, 65504.0),
                           ref_f32)
        ref = ref_f32.astype(np.float16)

        res_f32 = result.astype(np.float32)
        ref_f32_cast = ref.astype(np.float32)

        for i in range(8):
            r = res_f32[i]
            e = ref_f32_cast[i]
            if np.isnan(e):
                assert np.isnan(r), \
                    f"{op.name} lane {i}: 期望 NaN, 实际 {r}"
            elif np.isinf(e):
                assert r == e, \
                    f"{op.name} lane {i}: 期望 {e}, 实际 {r}"
            else:
                assert abs(r - e) <= 1e-2 * max(abs(e), 1.0), \
                    f"{op.name} lane {i}: 期望 {e}, 实际 {r}, " \
                    f"误差 {abs(r - e):.6f}"

        cov.hit("vec_op", op.name)
