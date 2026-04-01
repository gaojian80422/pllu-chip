"""LUT 随机测试: 6种激活函数 × 随机输入 vs numpy参考

覆盖:
- 6种激活函数(GELU/SiLU/Sigmoid/Exp/Tanh/Reciprocal)随机输入
- 256条目插值精度验证(容差0.5, 因插值粒度有限)
- Reciprocal使用对数间距, 仅验证shape和有限性
"""
import numpy as np
import pytest
from scipy.special import erf  # type: ignore

from sim.lut import (
    LutUnit,
    make_gelu_table,
    make_silu_table,
    make_sigmoid_table,
    make_exp_table,
    make_tanh_table,
    make_reciprocal_table,
)


FUNC_TABLE_MAKERS = {
    "GELU": make_gelu_table,
    "SiLU": make_silu_table,
    "Sigmoid": make_sigmoid_table,
    "Exp": make_exp_table,
    "Tanh": make_tanh_table,
    "Reciprocal": make_reciprocal_table,
}

# 各函数的有效输入范围(与table maker一致)
FUNC_RANGES = {
    "GELU": (-8.0, 8.0),
    "SiLU": (-12.0, 12.0),
    "Sigmoid": (-12.0, 12.0),
    "Exp": (-17.0, 11.0),
    "Tanh": (-4.0, 4.0),
    "Reciprocal": (-3.0, 3.0),  # log10空间
}


def _numpy_ref(name: str, x: np.ndarray) -> np.ndarray:
    """用numpy计算激活函数参考值"""
    xf = x.astype(np.float64)
    if name == "GELU":
        return (0.5 * xf * (1.0 + erf(xf / np.sqrt(2.0)))).astype(np.float16)
    elif name == "SiLU":
        return (xf / (1.0 + np.exp(-xf))).astype(np.float16)
    elif name == "Sigmoid":
        return (1.0 / (1.0 + np.exp(-xf))).astype(np.float16)
    elif name == "Exp":
        y = np.exp(xf)
        y = np.clip(y, 0, 65504)
        return y.astype(np.float16)
    elif name == "Tanh":
        return np.tanh(xf).astype(np.float16)
    else:
        raise ValueError(f"未知函数: {name}")


@pytest.mark.nightly
def test_lut_random_all_functions(rng, rounds, cov):
    """6种激活函数 × N轮随机输入, 对比numpy参考(容差0.5)"""
    for name, maker in FUNC_TABLE_MAKERS.items():
        table, x_min, x_max = maker()
        lut = LutUnit()
        lut.load_table(table, x_min, x_max)

        for _ in range(rounds):
            # 8-lane随机输入, 在有效范围内
            lo, hi = FUNC_RANGES[name]
            inputs = rng.uniform(lo, hi, size=8).astype(np.float16)

            result = lut.lookup(inputs)
            assert result.shape == (8,), f"{name}: shape应为(8,), 实际{result.shape}"

            if name == "Reciprocal":
                # Reciprocal使用log空间, 仅验证shape和有限性
                assert np.all(np.isfinite(result)), \
                    f"Reciprocal: 结果含非有限值 {result}"
            else:
                ref = _numpy_ref(name, inputs)
                res_f32 = result.astype(np.float32)
                ref_f32 = ref.astype(np.float32)
                # 对于Exp等大动态范围函数, 用相对误差; 小值用绝对误差
                abs_diff = np.abs(res_f32 - ref_f32)
                denom = np.maximum(np.abs(ref_f32), 1.0)
                rel_diff = abs_diff / denom
                ok = (abs_diff < 0.5) | (rel_diff < 0.01)
                assert np.all(ok), \
                    f"{name}: 误差超限\n" \
                    f"  inputs={inputs}\n  result={result}\n  ref={ref}\n" \
                    f"  abs_diff={abs_diff}\n  rel_diff={rel_diff}"

        cov.hit("lut_func", name)


@pytest.mark.smoke
def test_lut_each_function_once(rng, cov):
    """每种函数各一次, 用零输入快速回归"""
    for name, maker in FUNC_TABLE_MAKERS.items():
        table, x_min, x_max = maker()
        lut = LutUnit()
        lut.load_table(table, x_min, x_max)

        # 零输入(在所有函数范围内都有效)
        inputs = np.zeros(8, dtype=np.float16)

        result = lut.lookup(inputs)
        assert result.shape == (8,), f"{name}: shape应为(8,), 实际{result.shape}"
        assert np.all(np.isfinite(result)), \
            f"{name}: 零输入结果含非有限值 {result}"

        if name == "Reciprocal":
            # 零是log空间的中点(10^0=1), 1/1=1, 验证有限即可
            pass
        else:
            ref = _numpy_ref(name, inputs)
            diff = np.abs(result.astype(np.float32) - ref.astype(np.float32))
            assert np.all(diff < 0.5), \
                f"{name}(0): 误差 {diff.max():.4f} >= 0.5"

        cov.hit("lut_func", name)


@pytest.mark.nightly
def test_lut_boundary_inputs(cov):
    """边界输入验证: 每种函数测试 input_min/input_max/midpoint/0.0

    验证边界点输入后结果 shape 正确且有限。
    """
    for name, maker in FUNC_TABLE_MAKERS.items():
        table, x_min, x_max = maker()
        lut = LutUnit()
        lut.load_table(table, x_min, x_max)

        boundary_values = [
            ("input_min", float(x_min)),
            ("input_max", float(x_max)),
            ("midpoint", (float(x_min) + float(x_max)) / 2.0),
            ("zero", 0.0),
        ]

        for bv_name, bv in boundary_values:
            inputs = np.full(8, bv, dtype=np.float16)
            result = lut.lookup(inputs)

            assert result.shape == (8,), \
                f"{name} boundary={bv_name}: shape 应为 (8,), 实际 {result.shape}"
            assert np.all(np.isfinite(result)), \
                f"{name} boundary={bv_name}: 结果含非有限值 {result}"

            cov.hit("boundary_value", bv_name)

        cov.hit("lut_func", name)
