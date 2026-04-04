"""RoPE cos/sin 预计算表生成测试

验证 generate_rope_tables 函数的输出形状、dtype 以及数值正确性。
"""
import math

import numpy as np
import pytest

from pllu_compiler.backend.rope_gen import generate_rope_tables


class TestRopeGen:
    """generate_rope_tables 功能测试"""

    def test_basic_shape(self):
        """shape 和 dtype 检查：输出应为 (max_seq_len, rope_dim) 的 float16 数组"""
        max_seq_len = 128
        head_dim = 64
        rope_dim = head_dim // 2  # 默认值

        cos_table, sin_table = generate_rope_tables(max_seq_len, head_dim)

        # shape 验证
        assert cos_table.shape == (max_seq_len, rope_dim), (
            f"cos_table shape 期望 ({max_seq_len}, {rope_dim})，实际 {cos_table.shape}"
        )
        assert sin_table.shape == (max_seq_len, rope_dim), (
            f"sin_table shape 期望 ({max_seq_len}, {rope_dim})，实际 {sin_table.shape}"
        )

        # dtype 验证：必须是 float16
        assert cos_table.dtype == np.float16, (
            f"cos_table dtype 期望 float16，实际 {cos_table.dtype}"
        )
        assert sin_table.dtype == np.float16, (
            f"sin_table dtype 期望 float16，实际 {sin_table.dtype}"
        )

    def test_basic_shape_explicit_rope_dim(self):
        """显式指定 rope_dim 时的 shape 验证"""
        max_seq_len = 64
        head_dim = 128
        rope_dim = 48  # 非默认值

        cos_table, sin_table = generate_rope_tables(max_seq_len, head_dim, rope_dim=rope_dim)

        assert cos_table.shape == (max_seq_len, rope_dim)
        assert sin_table.shape == (max_seq_len, rope_dim)

    def test_position_zero(self):
        """position=0 时 cos≈1.0, sin≈0.0（对所有频率分量均成立）"""
        max_seq_len = 10
        head_dim = 32

        cos_table, sin_table = generate_rope_tables(max_seq_len, head_dim)

        # position=0 → angle=0 → cos(0)=1, sin(0)=0
        # float16 精度下 cos(0)=1.0 精确表示，sin(0)=0.0 精确表示
        cos_row0 = cos_table[0]  # shape: (rope_dim,)
        sin_row0 = sin_table[0]

        assert np.all(cos_row0 == np.float16(1.0)), (
            f"position=0 的 cos 值期望全为 1.0，实际最大偏差: {np.max(np.abs(cos_row0 - 1.0))}"
        )
        assert np.all(sin_row0 == np.float16(0.0)), (
            f"position=0 的 sin 值期望全为 0.0，实际最大偏差: {np.max(np.abs(sin_row0))}"
        )

    def test_frequency_formula(self):
        """position=1, j=0 时数值正确性验证

        theta_0 = 1 / 10000^(0 * 2 / head_dim) = 1 / 1 = 1.0
        angle = position * theta_0 = 1 * 1.0 = 1.0 rad
        cos(1.0) ≈ 0.5403
        """
        max_seq_len = 10
        head_dim = 64

        cos_table, sin_table = generate_rope_tables(max_seq_len, head_dim)

        # position=1, j=0 → angle = 1.0 rad
        cos_val = float(cos_table[1, 0])
        expected_cos = math.cos(1.0)  # ≈ 0.5403023058681398

        # float16 绝对误差容限：cos(1.0) ≈ 0.5403，float16 精度约 1e-3
        assert abs(cos_val - expected_cos) < 1e-2, (
            f"position=1, j=0 的 cos 值期望约 {expected_cos:.4f}，"
            f"实际 {cos_val:.4f}，偏差 {abs(cos_val - expected_cos):.4f}"
        )

    def test_frequency_formula_sin(self):
        """position=1, j=0 时 sin 数值验证

        sin(1.0) ≈ 0.8415
        """
        max_seq_len = 10
        head_dim = 64

        cos_table, sin_table = generate_rope_tables(max_seq_len, head_dim)

        sin_val = float(sin_table[1, 0])
        expected_sin = math.sin(1.0)  # ≈ 0.8414709848078965

        assert abs(sin_val - expected_sin) < 1e-2, (
            f"position=1, j=0 的 sin 值期望约 {expected_sin:.4f}，"
            f"实际 {sin_val:.4f}，偏差 {abs(sin_val - expected_sin):.4f}"
        )

    def test_high_frequency_last_position(self):
        """后半维重复前半维的频率。

        标准 RoPE / GPT-NeoX 语义下，rope_dim 维只生成 rope_dim/2 个独立频率，
        后半维重复前半维，对应 rotate_half 的前/后半配对。
        因此 j=rope_dim-1 与 j=rope_dim/2-1 使用同一频率。
        """
        head_dim = 64
        rope_dim = head_dim // 2  # = 32
        max_seq_len = 4

        cos_table, sin_table = generate_rope_tables(max_seq_len, head_dim, rope_dim=rope_dim)

        # j=rope_dim-1 对应最后一个重复频率，其独立频率索引是 half_dim-1
        half_dim = rope_dim // 2
        j = rope_dim - 1
        theta = 1.0 / (10000.0 ** (2.0 * (half_dim - 1) / rope_dim))
        angle_pos1 = 1.0 * theta
        expected_cos = math.cos(angle_pos1)
        expected_sin = math.sin(angle_pos1)

        cos_val = float(cos_table[1, j])
        sin_val = float(sin_table[1, j])

        assert abs(cos_val - expected_cos) < 1e-2, (
            f"j={j}: cos 期望 {expected_cos:.6f}，实际 {cos_val:.6f}"
        )
        assert abs(sin_val - expected_sin) < 1e-2, (
            f"j={j}: sin 期望 {expected_sin:.6f}，实际 {sin_val:.6f}"
        )

    def test_second_half_repeats_first_half(self):
        """后半维应与前半维逐元素相同。"""
        max_seq_len = 8
        head_dim = 64
        rope_dim = 16

        cos_table, sin_table = generate_rope_tables(max_seq_len, head_dim, rope_dim=rope_dim)

        half = rope_dim // 2
        np.testing.assert_array_equal(cos_table[:, :half], cos_table[:, half:])
        np.testing.assert_array_equal(sin_table[:, :half], sin_table[:, half:])

    def test_default_rope_dim_is_half_head_dim(self):
        """默认 rope_dim 应为 head_dim // 2"""
        for head_dim in [32, 64, 128, 256]:
            cos_table, sin_table = generate_rope_tables(
                max_seq_len=16, head_dim=head_dim
            )
            expected_rope_dim = head_dim // 2
            assert cos_table.shape[1] == expected_rope_dim, (
                f"head_dim={head_dim}: rope_dim 期望 {expected_rope_dim}，"
                f"实际 {cos_table.shape[1]}"
            )

    def test_custom_base(self):
        """自定义 base 参数验证（如 Llama3 用 base=500000）"""
        max_seq_len = 8
        head_dim = 32
        custom_base = 500000.0

        cos_table, sin_table = generate_rope_tables(
            max_seq_len, head_dim, base=custom_base
        )

        # position=1, j=0: theta = 1/500000^0 = 1.0，不受 base 影响（指数为0）
        # j=0 时 2j/head_dim = 0，所以 theta_0 = 1/base^0 = 1.0 对任何 base 成立
        assert abs(float(cos_table[1, 0]) - math.cos(1.0)) < 1e-2
