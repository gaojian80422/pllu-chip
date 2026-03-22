"""LUT 扩展测试: 边界插值、范围切换、特殊输入

覆盖空白:
- P1: 边界值插值端点(index=0, index=255)
- P1: 函数切换后range正确更新
- P1: 短表填充行为
- P2: 极小范围精度
"""
import numpy as np
import pytest
from sim.lut import (LutUnit, make_gelu_table, make_sigmoid_table,
                     make_tanh_table, make_exp_table, make_silu_table,
                     make_reciprocal_table)


@pytest.fixture
def lut():
    return LutUnit()


class TestLutBoundaryInterpolation:
    """边界值插值端点"""

    def test_input_at_range_min(self, lut):
        """x = range_min: 应返回table[0]"""
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=-8.0, input_max=8.0)
        result = lut.lookup(np.array([-8.0], dtype=np.float16))
        assert result[0] == table[0], f"range_min应返回table[0]={table[0]}, 实际{result[0]}"

    def test_input_at_range_max(self, lut):
        """x = range_max: idx clipped to 254, frac=0 → table[254]
        (LUT插值设计: 最后条目仅作为上插值点)"""
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=-8.0, input_max=8.0)
        result = lut.lookup(np.array([8.0], dtype=np.float16))
        # normalized=1.0, mapped=255, floor=255 clipped to 254, frac=0.0
        # result = table[254]*1 + table[255]*0 = table[254]
        assert result[0] == table[254], \
            f"range_max应返回table[254]={table[254]}, 实际{result[0]}"

    def test_input_beyond_range_clamps(self, lut):
        """超出范围的输入被clamp"""
        table = np.linspace(0, 100, 256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=10.0)

        # 小于range_min
        result_lo = lut.lookup(np.array([-5.0], dtype=np.float16))
        assert result_lo[0] == table[0]

        # 大于range_max: 同样clamp到idx=254
        result_hi = lut.lookup(np.array([20.0], dtype=np.float16))
        assert result_hi[0] == table[254]

    def test_midpoint_interpolation(self, lut):
        """中间点精确插值验证"""
        # 线性表: table[i] = i
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=255.0)

        # x=127.5 → normalized=0.5, index=127.5, lerp(127, 128, 0.5) = 127.5
        result = lut.lookup(np.array([127.5], dtype=np.float16))
        assert abs(float(result[0]) - 127.5) < 1.0, \
            f"中间点应≈127.5, 实际{result[0]}"


class TestLutFunctionSwitch:
    """函数切换后range正确更新"""

    def test_gelu_then_sigmoid_range_update(self, lut):
        """先加载GELU(range[-8,8]), 再加载Sigmoid(range[-12,12])"""
        # GELU
        table_g, min_g, max_g = make_gelu_table()
        lut.load_table(table_g, min_g, max_g)
        assert float(lut.range_min) == pytest.approx(-8.0, abs=0.01)
        assert float(lut.range_max) == pytest.approx(8.0, abs=0.01)

        # Sigmoid
        table_s, min_s, max_s = make_sigmoid_table()
        lut.load_table(table_s, min_s, max_s)
        assert float(lut.range_min) == pytest.approx(-12.0, abs=0.01)
        assert float(lut.range_max) == pytest.approx(12.0, abs=0.01)

        # 验证切换后查表正确
        result = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(result[0]) - 0.5) < 0.02, \
            f"Sigmoid(0)应≈0.5, 实际{result[0]}"

    def test_switch_6_functions_sequentially(self, lut):
        """连续切换6个函数, 每个的关键点正确"""
        functions = [
            (make_gelu_table, 0.0, 0.0),       # GELU(0) = 0
            (make_sigmoid_table, 0.0, 0.5),     # Sigmoid(0) = 0.5
            (make_tanh_table, 0.0, 0.0),        # Tanh(0) = 0
            (make_exp_table, 0.0, 1.0),         # Exp(0) = 1
            (make_silu_table, 0.0, 0.0),        # SiLU(0) = 0
        ]

        for make_fn, test_x, expected_y in functions:
            table, xmin, xmax = make_fn()
            lut.load_table(table, xmin, xmax)
            result = lut.lookup(np.array([test_x], dtype=np.float16))
            assert abs(float(result[0]) - expected_y) < 0.05, \
                f"{make_fn.__name__}({test_x})应≈{expected_y}, 实际{result[0]}"


class TestLutShortTable:
    """短表行为"""

    def test_short_table_128_entries(self, lut):
        """只加载128个条目, 后128个为0"""
        short_table = np.ones(128, dtype=np.float16) * 42.0
        lut.load_table(short_table, input_min=0.0, input_max=1.0)

        # 前半范围应返回42
        result_lo = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(result_lo[0]) - 42.0) < 1.0

        # 后半范围: 因为table[128:]=0, 插值会趋向0
        result_hi = lut.lookup(np.array([1.0], dtype=np.float16))
        # index=255, table[254]=0, table[255]=0 → result=0
        assert float(result_hi[0]) == 0.0

    def test_single_entry_table(self, lut):
        """只有1个条目的表"""
        lut.load_table(np.array([5.0], dtype=np.float16), 0.0, 1.0)
        # table[0]=5.0, table[1:]=0
        result = lut.lookup(np.array([0.0], dtype=np.float16))
        assert float(result[0]) == pytest.approx(5.0, abs=0.1)


class TestLutTinyRange:
    """极小范围精度"""

    def test_narrow_range_precision(self, lut):
        """范围[0.9, 1.1]: 高分辨率查表"""
        x = np.linspace(0.9, 1.1, 256, dtype=np.float64)
        table = np.tanh(x).astype(np.float16)
        lut.load_table(table, input_min=0.9, input_max=1.1)

        # 在范围内查表
        test_inputs = np.array([0.95, 1.0, 1.05], dtype=np.float16)
        results = lut.lookup(test_inputs)
        refs = np.tanh(test_inputs.astype(np.float64)).astype(np.float16)

        for i in range(3):
            assert abs(float(results[i]) - float(refs[i])) < 0.01, \
                f"x={test_inputs[i]}: 期望{refs[i]}, 实际{results[i]}"

    def test_wide_range_exp(self, lut):
        """宽范围[-17, 11]: exp表仍正确"""
        table, xmin, xmax = make_exp_table()
        lut.load_table(table, xmin, xmax)

        # exp(0) = 1
        result = lut.lookup(np.array([0.0], dtype=np.float16))
        assert abs(float(result[0]) - 1.0) < 0.1

        # exp(-10) ≈ 4.5e-5
        result = lut.lookup(np.array([-10.0], dtype=np.float16))
        assert float(result[0]) < 0.001


class TestLutBatchProcessing:
    """批量查表"""

    def test_batch_1000_elements(self, lut):
        """1000个元素批量查表"""
        table, xmin, xmax = make_sigmoid_table()
        lut.load_table(table, xmin, xmax)

        inputs = np.linspace(-10, 10, 1000, dtype=np.float16)
        results = lut.lookup(inputs)

        assert len(results) == 1000
        assert all(np.isfinite(results))
        # Sigmoid: 负大值→0, 正大值→1
        assert float(results[0]) < 0.01
        assert float(results[-1]) > 0.99

    def test_all_same_input(self, lut):
        """全相同输入: 结果应一致"""
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, 0.0, 255.0)
        inputs = np.full(100, 128.0, dtype=np.float16)
        results = lut.lookup(inputs)
        assert len(set(results.tolist())) == 1, "全相同输入应产生全相同输出"
