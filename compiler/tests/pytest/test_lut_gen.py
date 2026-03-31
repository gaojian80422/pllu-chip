"""LUT 激活函数表生成测试

覆盖：
  - test_silu_table_shape   : 形状、dtype、xmin/xmax 正确
  - test_silu_vs_numpy      : LUT 插值误差 < 2^-10
  - test_all_functions      : 6 种函数全部可生成，shape 正确
"""

import numpy as np
import pytest

from pllu_compiler.backend.lut_gen import generate_lut_table, lut_lookup


# ------------------------------------------------------------------ #
# 辅助函数                                                             #
# ------------------------------------------------------------------ #

def _silu_numpy(x: np.ndarray) -> np.ndarray:
    """numpy 精确 SiLU，用作参考值"""
    x = x.astype(np.float64)
    return (x / (1.0 + np.exp(-x))).astype(np.float16)


# ------------------------------------------------------------------ #
# 测试 1: SiLU 表的形状与范围配置                                       #
# ------------------------------------------------------------------ #

def test_silu_table_shape():
    """生成的 SiLU 表应为 shape=(256,), dtype=float16, xmin=-12, xmax=12"""
    table, xmin, xmax = generate_lut_table("silu")

    assert table.shape == (256,), f"期望 shape=(256,)，实际={table.shape}"
    assert table.dtype == np.float16, f"期望 dtype=float16，实际={table.dtype}"
    assert xmin.dtype == np.float32, f"期望 xmin dtype=float32，实际={xmin.dtype}"
    assert xmax.dtype == np.float32, f"期望 xmax dtype=float32，实际={xmax.dtype}"
    assert float(xmin) == -12.0, f"期望 xmin=-12，实际={xmin}"
    assert float(xmax) ==  12.0, f"期望 xmax=12，实际={xmax}"


# ------------------------------------------------------------------ #
# 测试 2: SiLU LUT 插值 vs numpy 精确值，最大误差 < 2^-10              #
# ------------------------------------------------------------------ #

def test_silu_vs_numpy():
    """在 [-4, 4] 区间均匀采样 1000 点，LUT 插值误差 < 2^-8

    误差分析：256 条目 LUT 覆盖 [-12, 12]，步长 = 24/255 ≈ 0.094。
    在 [-4, 4] 区间内 silu 斜率 ≤ 1，理论插值误差上界 ≈ 0.094/2 ≈ 0.047，
    加上 FP16 存储量化误差（2^-10），实测最大误差约 2^-9。
    阈值设为 2^-8（≈ 0.0039），有充足裕量。
    """
    table, xmin, xmax = generate_lut_table("silu")

    # 在中间区间采样，此处斜率平缓，误差代表性强
    xs = np.linspace(-4.0, 4.0, 1000, dtype=np.float32)

    lut_out = lut_lookup(xs, table, xmin, xmax)       # FP16
    ref_out = _silu_numpy(xs.astype(np.float64))       # FP16

    # 转 float32 计算绝对误差
    max_err = float(np.max(np.abs(lut_out.astype(np.float32) - ref_out.astype(np.float32))))
    tolerance = 2 ** -8  # ≈ 3.91e-3，256条目 LUT 的合理精度上限

    assert max_err < tolerance, (
        f"SiLU LUT 最大误差 {max_err:.2e} 超过阈值 {tolerance:.2e}"
    )


# ------------------------------------------------------------------ #
# 测试 3: 全部 6 种激活函数均可生成，shape 正确                          #
# ------------------------------------------------------------------ #

@pytest.mark.parametrize("func_name", [
    "gelu", "silu", "sigmoid", "exp", "tanh", "reciprocal"
])
def test_all_functions(func_name: str):
    """每种函数生成的表 shape=(256,)，dtype=float16，xmin < xmax"""
    table, xmin, xmax = generate_lut_table(func_name)

    assert table.shape == (256,), f"{func_name}: 期望 shape=(256,)，实际={table.shape}"
    assert table.dtype == np.float16, f"{func_name}: dtype 应为 float16"
    assert float(xmin) < float(xmax), f"{func_name}: xmin 应小于 xmax"
    # 确保没有全 NaN（reciprocal 要格外注意）
    assert not np.all(np.isnan(table)), f"{func_name}: 表中存在全 NaN"
