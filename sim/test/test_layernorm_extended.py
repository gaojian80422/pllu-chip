"""LayerNorm 扩展测试 — 15 个测试覆盖纯 numpy 参考、VEC 级操作、精度与边界情况

基于 test_layernorm.py 的 5 个核心测试，进一步验证:
  - 纯 numpy 参考: 多种输入分布和参数组合
  - VEC 级操作: vec_execute 单步与完整流水线
  - 精度与边界: FP16 精度、近常数输入、多随机种子、大维度
"""
import numpy as np
import pytest
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.vec import vec_execute, VecOp
from sim.test.test_utils import cosine_similarity, numpy_layernorm

pytestmark = pytest.mark.smoke


# ── 常量 ────────────────────────────────────────────────
ELEMS_PER_PLLU = 8
TOTAL_DIM = 32       # 4 PLLU × 8 元素
EPS = np.float32(1e-5)

# L1 slot 布局 (与 test_layernorm.py 一致)
L1_X_SLOT = 0
L1_MEAN_SLOT = 8
L1_SCALE_SLOT = 9
L1_GAMMA_SLOT = 11
L1_BETA_SLOT = 12
L1_TMP_SLOT = 15
NUM_PLLUS = 4


# ═══════════════════════════════════════════════════════════
# 第一组: 纯 numpy 参考测试 (无硬件, 只验证 numpy_layernorm)
# ═══════════════════════════════════════════════════════════

class TestLayerNormNumpyReference:
    """纯 numpy 参考测试, 验证 numpy_layernorm 在各种输入分布下的正确性"""

    def test_layernorm_standard_normal(self):
        """标准正态输入 — 归一化后 output 接近 gamma*normalized + beta"""
        rng = np.random.default_rng(1001)
        x = rng.standard_normal(TOTAL_DIM).astype(np.float16)
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        result = numpy_layernorm(x, gamma, beta, EPS)

        # 所有输出应有限
        assert np.all(np.isfinite(result)), "标准正态输入产生了 NaN/Inf"

        # gamma=1, beta=0 时输出应接近标准归一化 (均值约0, 方差约1)
        result_f32 = result.astype(np.float32)
        mean_out = np.mean(result_f32)
        var_out = np.var(result_f32)
        assert abs(mean_out) < 0.1, f"归一化后均值 {mean_out:.4f} 偏离0"
        assert abs(var_out - 1.0) < 0.2, f"归一化后方差 {var_out:.4f} 偏离1"

    def test_layernorm_large_variance(self):
        """大方差输入 — 归一化应将方差收敛到1附近"""
        rng = np.random.default_rng(1002)
        # FP16 最大约 65504, 用较大但不溢出的范围
        x = (rng.standard_normal(TOTAL_DIM) * 100).astype(np.float16)
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        result = numpy_layernorm(x, gamma, beta, EPS)
        assert np.all(np.isfinite(result)), "大方差输入产生了 NaN/Inf"

        # 归一化后方差应接近1
        result_f32 = result.astype(np.float32)
        var_out = np.var(result_f32)
        assert abs(var_out - 1.0) < 0.3, f"大方差归一化后方差 {var_out:.4f} 偏离1"

        # 输入方差远大于输出方差
        var_in = np.var(x.astype(np.float32))
        assert var_in > var_out * 10, "归一化未能有效降低方差"

    def test_layernorm_single_nonzero(self):
        """仅一个元素非零, 其余全零 — 验证稀疏输入"""
        x = np.zeros(TOTAL_DIM, dtype=np.float16)
        x[7] = np.float16(5.0)
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        result = numpy_layernorm(x, gamma, beta, EPS)
        assert np.all(np.isfinite(result)), "单非零元素输入产生了 NaN/Inf"

        # mean = 5/32 = 0.15625, 非零元素归一化后应远大于零元素
        result_f32 = result.astype(np.float32)
        assert result_f32[7] > 0, "唯一非零元素归一化后应为正"

        # 零元素归一化后 = (0 - mean) / std * 1 + 0, 应为负值
        zero_elements = np.delete(result_f32, 7)
        assert np.all(zero_elements < 0), "零输入元素归一化后应为负(减去正均值)"

    def test_layernorm_alternating_signs(self):
        """交替 +1/-1 模式 — 均值为0, 方差为1"""
        x = np.array([1, -1] * (TOTAL_DIM // 2), dtype=np.float16)
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        result = numpy_layernorm(x, gamma, beta, EPS)
        assert np.all(np.isfinite(result)), "交替符号输入产生了 NaN/Inf"

        # mean=0, var=1 → 输出应接近输入 (归一化是恒等变换)
        np.testing.assert_allclose(
            result.astype(np.float32), x.astype(np.float32),
            atol=1e-2,
            err_msg="均值0方差1的输入归一化后应接近自身"
        )

    def test_layernorm_ascending_sequence(self):
        """递增序列 [0,1,2,...,31] — 均匀分布的非对称输入"""
        x = np.arange(TOTAL_DIM, dtype=np.float16)
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        result = numpy_layernorm(x, gamma, beta, EPS)
        assert np.all(np.isfinite(result)), "递增序列输入产生了 NaN/Inf"

        result_f32 = result.astype(np.float32)

        # 归一化后均值应接近0
        assert abs(np.mean(result_f32)) < 0.1, "递增序列归一化后均值应接近0"

        # 归一化后应保持单调递增
        diffs = np.diff(result_f32)
        assert np.all(diffs > 0), "递增序列归一化后应保持单调递增"

    def test_layernorm_negative_gamma(self):
        """gamma=-1 — 输出符号翻转"""
        rng = np.random.default_rng(1006)
        x = rng.standard_normal(TOTAL_DIM).astype(np.float16)
        gamma_pos = np.ones(TOTAL_DIM, dtype=np.float16)
        gamma_neg = np.full(TOTAL_DIM, np.float16(-1.0), dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        result_pos = numpy_layernorm(x, gamma_pos, beta, EPS)
        result_neg = numpy_layernorm(x, gamma_neg, beta, EPS)

        # gamma=-1 时输出应是 gamma=1 时的符号翻转
        np.testing.assert_allclose(
            result_neg.astype(np.float32), -result_pos.astype(np.float32),
            atol=1e-3,
            err_msg="gamma=-1 应使输出符号翻转"
        )

    def test_layernorm_large_beta(self):
        """beta=100 — 输出整体偏移"""
        rng = np.random.default_rng(1007)
        x = rng.standard_normal(TOTAL_DIM).astype(np.float16)
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta_zero = np.zeros(TOTAL_DIM, dtype=np.float16)
        beta_large = np.full(TOTAL_DIM, np.float16(100.0), dtype=np.float16)

        result_zero = numpy_layernorm(x, gamma, beta_zero, EPS)
        result_large = numpy_layernorm(x, gamma, beta_large, EPS)

        # 差值应接近 beta=100
        diff = result_large.astype(np.float32) - result_zero.astype(np.float32)
        np.testing.assert_allclose(
            diff, np.full(TOTAL_DIM, 100.0, dtype=np.float32),
            atol=0.5,  # FP16 精度限制
            err_msg="beta=100 应使输出整体偏移约100"
        )

    def test_layernorm_output_mean_zero(self):
        """gamma=1, beta=0 时, 输出均值应接近0"""
        rng = np.random.default_rng(1008)
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        # 多组输入验证
        for seed in range(5):
            rng_inner = np.random.default_rng(2000 + seed)
            x = (rng_inner.standard_normal(TOTAL_DIM) * 3).astype(np.float16)
            result = numpy_layernorm(x, gamma, beta, EPS)
            mean_out = np.mean(result.astype(np.float32))
            assert abs(mean_out) < 0.15, \
                f"seed={2000+seed}: gamma=1,beta=0 时输出均值 {mean_out:.4f} 应接近0"


# ═══════════════════════════════════════════════════════════
# 第二组: VEC 级测试 (使用 vec_execute 直接调用)
# ═══════════════════════════════════════════════════════════

class TestLayerNormVecLevel:
    """VEC ALU 级测试, 用 vec_execute 验证 LayerNorm 各步骤"""

    def test_vec_sub_mean(self):
        """VEC SUB: 逐元素减均值"""
        rng = np.random.default_rng(2001)
        x = rng.standard_normal(ELEMS_PER_PLLU).astype(np.float16)
        mean_val = np.float16(np.mean(x.astype(np.float32)))
        mean_vec = np.full(ELEMS_PER_PLLU, mean_val, dtype=np.float16)

        result = vec_execute(VecOp.SUB, x, mean_vec)

        expected = (x.astype(np.float32) - mean_val).astype(np.float16)
        np.testing.assert_array_equal(
            result, expected,
            err_msg="VEC SUB 逐元素减均值结果不匹配"
        )

    def test_vec_mul_scale(self):
        """VEC MUL: 乘以 rsqrt(var+eps) 缩放因子"""
        rng = np.random.default_rng(2002)
        # 已减均值的向量
        centered = rng.standard_normal(ELEMS_PER_PLLU).astype(np.float16)
        var_val = np.float32(1.5)
        rsqrt_val = np.float16(1.0 / np.sqrt(var_val + EPS))
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_val, dtype=np.float16)

        result = vec_execute(VecOp.MUL, centered, scale_vec)

        expected = (centered.astype(np.float32) * rsqrt_val).astype(np.float16)
        np.testing.assert_array_equal(
            result, expected,
            err_msg="VEC MUL 缩放结果不匹配"
        )

    def test_vec_layernorm_4steps(self):
        """完整 4 步 VEC 流水线: SUB(mean), MUL(rsqrt), MUL(gamma), ADD(beta)"""
        rng = np.random.default_rng(2003)
        x = rng.standard_normal(ELEMS_PER_PLLU).astype(np.float16)
        gamma = rng.uniform(0.5, 1.5, ELEMS_PER_PLLU).astype(np.float16)
        beta = rng.uniform(-0.5, 0.5, ELEMS_PER_PLLU).astype(np.float16)

        # 计算全局统计量 (模拟单 PLLU, dim=8 的情况)
        x_f32 = x.astype(np.float32)
        mean_val = np.float16(np.mean(x_f32))
        var_val = np.var(x_f32)
        rsqrt_val = np.float16(1.0 / np.sqrt(var_val + EPS))

        mean_vec = np.full(ELEMS_PER_PLLU, mean_val, dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_val, dtype=np.float16)

        # 4 步 VEC 流水线
        step1 = vec_execute(VecOp.SUB, x, mean_vec)           # x - mean
        step2 = vec_execute(VecOp.MUL, step1, scale_vec)      # * rsqrt
        step3 = vec_execute(VecOp.MUL, step2, gamma)          # * gamma
        step4 = vec_execute(VecOp.ADD, step3, beta)            # + beta

        # numpy 参考
        ref = numpy_layernorm(x, gamma, beta, EPS)

        sim = cosine_similarity(step4, ref)
        assert sim > 0.99, f"VEC 4步流水线余弦相似度 {sim:.6f} < 0.99"

        np.testing.assert_allclose(
            step4.astype(np.float32), ref.astype(np.float32),
            rtol=5e-2, atol=5e-3,
            err_msg="VEC 4步流水线与 numpy 参考偏差过大"
        )


# ═══════════════════════════════════════════════════════════
# 第三组: 精度与边界测试
# ═══════════════════════════════════════════════════════════

class TestLayerNormPrecisionEdge:
    """精度和边界情况测试"""

    def test_layernorm_fp16_precision(self):
        """FP16 LayerNorm vs FP64 参考 — 量化精度分析"""
        rng = np.random.default_rng(3001)
        x = rng.standard_normal(TOTAL_DIM).astype(np.float16)
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        # FP16 结果 (通过 numpy_layernorm, 内部用 FP32 计算后截断到 FP16)
        result_fp16 = numpy_layernorm(x, gamma, beta, EPS)

        # FP64 参考
        x_f64 = x.astype(np.float64)
        mean_f64 = np.mean(x_f64)
        var_f64 = np.var(x_f64)
        ref_f64 = (x_f64 - mean_f64) / np.sqrt(var_f64 + 1e-5)

        # FP16 结果应与 FP64 参考高度相关
        sim = cosine_similarity(result_fp16, ref_f64.astype(np.float16))
        assert sim > 0.999, f"FP16 vs FP64 余弦相似度 {sim:.6f} < 0.999"

        # 最大绝对误差应在 FP16 合理范围内
        max_err = np.max(np.abs(
            result_fp16.astype(np.float64) - ref_f64
        ))
        assert max_err < 0.1, f"FP16 vs FP64 最大绝对误差 {max_err:.6f} 过大"

    def test_layernorm_nearly_constant(self):
        """近常数输入 — 极小方差不应导致数值爆炸"""
        # 元素仅相差 1e-3
        base = np.float16(2.0)
        x = np.full(TOTAL_DIM, base, dtype=np.float16)
        # 给几个元素加微小扰动
        x[0] = np.float16(2.001)
        x[15] = np.float16(1.999)
        x[31] = np.float16(2.002)

        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        result = numpy_layernorm(x, gamma, beta, EPS)

        # 不应有 NaN/Inf
        assert np.all(np.isfinite(result)), \
            f"近常数输入产生了 NaN/Inf: {result[~np.isfinite(result)]}"

        # 输出值不应过大 (eps 保护下不会除以零)
        max_abs = np.max(np.abs(result.astype(np.float32)))
        assert max_abs < 100, f"近常数输入输出绝对值 {max_abs:.2f} 过大(eps 保护失效?)"

    def test_layernorm_random_10seeds(self):
        """10 种随机种子 — 全部通过 cosine_similarity > 0.99"""
        gamma = np.ones(TOTAL_DIM, dtype=np.float16)
        beta = np.zeros(TOTAL_DIM, dtype=np.float16)

        for seed in range(10):
            rng = np.random.default_rng(4000 + seed)
            x = (rng.standard_normal(TOTAL_DIM) * 2).astype(np.float16)

            ref = numpy_layernorm(x, gamma, beta, EPS)

            # 模拟硬件 VEC 流水线 (4 PLLU, 每 PLLU 8 元素)
            x_f32 = x.astype(np.float32)
            mean_val = np.float16(np.mean(x_f32))
            var_val = np.var(x_f32)
            rsqrt_val = np.float16(1.0 / np.sqrt(var_val + EPS))

            mean_vec = np.full(ELEMS_PER_PLLU, mean_val, dtype=np.float16)
            scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_val, dtype=np.float16)

            hw_results = []
            for i in range(NUM_PLLUS):
                chunk = x[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
                s1 = vec_execute(VecOp.SUB, chunk, mean_vec)
                s2 = vec_execute(VecOp.MUL, s1, scale_vec)
                s3 = vec_execute(VecOp.MUL, s2,
                                 gamma[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU])
                s4 = vec_execute(VecOp.ADD, s3,
                                 beta[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU])
                hw_results.append(s4)

            hw_all = np.concatenate(hw_results)
            sim = cosine_similarity(hw_all, ref)
            assert sim > 0.99, \
                f"seed={4000+seed}: VEC 流水线余弦相似度 {sim:.6f} < 0.99"

    def test_layernorm_large_dim(self):
        """大维度 dim=64 (8 PLLU x 8 元素) — 验证多 PLLU 协作正确性"""
        num_pllus_large = 8
        total_dim_large = num_pllus_large * ELEMS_PER_PLLU  # 64

        rng = np.random.default_rng(5001)
        x = rng.standard_normal(total_dim_large).astype(np.float16)
        gamma = rng.uniform(0.8, 1.2, total_dim_large).astype(np.float16)
        beta = rng.uniform(-0.1, 0.1, total_dim_large).astype(np.float16)

        # numpy 参考
        ref = numpy_layernorm(x, gamma, beta, EPS)

        # 模拟 8 PLLU VEC 流水线
        x_f32 = x.astype(np.float32)
        mean_val = np.float16(np.mean(x_f32))
        var_val = np.var(x_f32)
        rsqrt_val = np.float16(1.0 / np.sqrt(var_val + EPS))

        mean_vec = np.full(ELEMS_PER_PLLU, mean_val, dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_val, dtype=np.float16)

        hw_results = []
        for i in range(num_pllus_large):
            chunk = x[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            gamma_chunk = gamma[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            beta_chunk = beta[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]

            s1 = vec_execute(VecOp.SUB, chunk, mean_vec)
            s2 = vec_execute(VecOp.MUL, s1, scale_vec)
            s3 = vec_execute(VecOp.MUL, s2, gamma_chunk)
            s4 = vec_execute(VecOp.ADD, s3, beta_chunk)
            hw_results.append(s4)

        hw_all = np.concatenate(hw_results)

        sim = cosine_similarity(hw_all, ref)
        assert sim > 0.99, f"dim=64 余弦相似度 {sim:.6f} < 0.99"

        np.testing.assert_allclose(
            hw_all.astype(np.float32), ref.astype(np.float32),
            rtol=5e-2, atol=5e-3,
            err_msg="dim=64 VEC 流水线与 numpy 参考偏差过大"
        )
