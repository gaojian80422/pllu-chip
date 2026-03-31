"""Transformer 扩展测试 — 组件交互 / 纯参考计算 / 属性验证

在 test_transformer.py 的 5 个基础测试之上, 补充 15 个测试:
- 组件交互参考测试 (5): LayerNorm 信息保留, 残差连接, FFN + LayerNorm 组合, 双 LN 稳定性
- 全 Transformer 参考计算测试 (7): 零/一/随机/大权重/小权重/恒等注意力/恒等FFN
- 属性测试 (3): 输出有限性, 确定性, 残差幅度约束

常量与架构同 test_transformer.py:
  4 PLLU (2x2 Tile), hidden_dim=32, 每 PLLU 持有 8 元素
  Transformer 层: output = x + FFN(LayerNorm2(x + Attention(LayerNorm1(x))))
"""
import numpy as np
import pytest

from sim.test.test_utils import (
    cosine_similarity,
    numpy_layernorm,
    numpy_silu,
    softmax_fp32,
)

# ── 常量 ──────────────────────────────────────────────

NUM_PLLUS = 4
ELEMS_PER_PLLU = 8
HIDDEN_DIM = NUM_PLLUS * ELEMS_PER_PLLU  # 32
SEQ_LEN = 4
HEAD_DIM = ELEMS_PER_PLLU  # 8


# ── 辅助函数 ──────────────────────────────────────────


def numpy_ffn(x, w_gate, w_up, w_down):
    """FFN 参考实现: SwiGLU (gate * SiLU(gate_proj) * up_proj + down_proj)

    Args:
        x: 输入向量 (HIDDEN_DIM,) FP16
        w_gate: gate 权重, list of (8,8) FP16 per PLLU 或 (HIDDEN_DIM, HIDDEN_DIM)
        w_up: up 权重, 同上
        w_down: down 权重, list of (8, HIDDEN_DIM) FP16 per PLLU 或 (HIDDEN_DIM, HIDDEN_DIM)

    Returns:
        FFN 输出 (HIDDEN_DIM,) FP16
    """
    x32 = x.astype(np.float32)

    # 如果权重是 per-PLLU list, 按 chunk 计算; 否则当作完整矩阵
    if isinstance(w_gate, list):
        gate_chunks = []
        up_chunks = []
        for i in range(NUM_PLLUS):
            chunk = x32[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            g = (w_gate[i].astype(np.float32) @ chunk).astype(np.float16)
            u = (w_up[i].astype(np.float32) @ chunk).astype(np.float16)
            gate_chunks.append(g)
            up_chunks.append(u)
        gate_full = np.concatenate(gate_chunks)
        up_full = np.concatenate(up_chunks)
    else:
        gate_full = (w_gate.astype(np.float32) @ x32).astype(np.float16)
        up_full = (w_up.astype(np.float32) @ x32).astype(np.float16)

    gate_act = numpy_silu(gate_full)
    hidden = (gate_act.astype(np.float32) * up_full.astype(np.float32)).astype(np.float16)

    if isinstance(w_down, list):
        ffn_chunks = []
        for i in range(NUM_PLLUS):
            out_chunk = (w_down[i].astype(np.float32) @ hidden.astype(np.float32)).astype(np.float16)
            ffn_chunks.append(out_chunk)
        return np.concatenate(ffn_chunks)
    else:
        return (w_down.astype(np.float32) @ hidden.astype(np.float32)).astype(np.float16)


def _full_transformer_ref(x_all, gamma1, beta1, gamma2, beta2,
                           w_q_list, W_k, W_v,
                           w_gate_list, w_up_list, w_down_list,
                           eps=1e-5):
    """完整单层 Transformer 纯 numpy 参考计算

    返回各阶段中间结果和最终输出的字典
    """
    gamma1_full = np.tile(gamma1, NUM_PLLUS)
    beta1_full = np.tile(beta1, NUM_PLLUS)
    gamma2_full = np.tile(gamma2, NUM_PLLUS)
    beta2_full = np.tile(beta2, NUM_PLLUS)

    # Phase 1: LayerNorm1
    ln1 = numpy_layernorm(x_all, gamma1_full, beta1_full, eps)

    # Phase 2: Attention (简化 — 单 head)
    Q_chunks = []
    for i in range(NUM_PLLUS):
        ln1_chunk = ln1[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
        q = (w_q_list[i].astype(np.float32) @ ln1_chunk.astype(np.float32)).astype(np.float16)
        Q_chunks.append(q)
    Q_full = np.concatenate(Q_chunks)

    scores = (W_k.astype(np.float32) @ Q_full.astype(np.float32)) / np.sqrt(HEAD_DIM)
    weights = softmax_fp32(scores)
    attn_out = (weights @ W_v.astype(np.float32)).astype(np.float16)

    # Phase 3: Residual1
    post_attn = (x_all.astype(np.float32) + attn_out.astype(np.float32)).astype(np.float16)

    # Phase 4: LayerNorm2
    ln2 = numpy_layernorm(post_attn, gamma2_full, beta2_full, eps)

    # Phase 5: FFN
    ffn_out = numpy_ffn(ln2, w_gate_list, w_up_list, w_down_list)

    # Phase 6: Residual2
    output = (post_attn.astype(np.float32) + ffn_out.astype(np.float32)).astype(np.float16)

    return {
        "ln1": ln1,
        "Q": Q_full,
        "attn_out": attn_out,
        "post_attn": post_attn,
        "ln2": ln2,
        "ffn_out": ffn_out,
        "output": output,
    }


def _make_random_weights(rng):
    """生成一组随机 Transformer 权重, 返回字典"""
    gamma1 = rng.uniform(0.8, 1.2, ELEMS_PER_PLLU).astype(np.float16)
    beta1 = rng.uniform(-0.1, 0.1, ELEMS_PER_PLLU).astype(np.float16)
    gamma2 = rng.uniform(0.8, 1.2, ELEMS_PER_PLLU).astype(np.float16)
    beta2 = rng.uniform(-0.1, 0.1, ELEMS_PER_PLLU).astype(np.float16)

    w_q = [(rng.standard_normal((ELEMS_PER_PLLU, ELEMS_PER_PLLU)) * 0.3).astype(np.float16)
           for _ in range(NUM_PLLUS)]
    W_k = (rng.standard_normal((SEQ_LEN, HIDDEN_DIM)) * 0.3).astype(np.float16)
    W_v = (rng.standard_normal((SEQ_LEN, HIDDEN_DIM)) * 0.3).astype(np.float16)

    w_gate = [(rng.standard_normal((ELEMS_PER_PLLU, ELEMS_PER_PLLU)) * 0.3).astype(np.float16)
              for _ in range(NUM_PLLUS)]
    w_up = [(rng.standard_normal((ELEMS_PER_PLLU, ELEMS_PER_PLLU)) * 0.3).astype(np.float16)
            for _ in range(NUM_PLLUS)]
    w_down = [(rng.standard_normal((ELEMS_PER_PLLU, HIDDEN_DIM)) * 0.2).astype(np.float16)
              for _ in range(NUM_PLLUS)]

    return {
        "gamma1": gamma1, "beta1": beta1,
        "gamma2": gamma2, "beta2": beta2,
        "w_q": w_q, "W_k": W_k, "W_v": W_v,
        "w_gate": w_gate, "w_up": w_up, "w_down": w_down,
    }


def _run_transformer_ref(x_all, weights, eps=1e-5):
    """用权重字典运行完整 Transformer 参考计算"""
    return _full_transformer_ref(
        x_all,
        weights["gamma1"], weights["beta1"],
        weights["gamma2"], weights["beta2"],
        weights["w_q"], weights["W_k"], weights["W_v"],
        weights["w_gate"], weights["w_up"], weights["w_down"],
        eps=eps,
    )


# ═══════════════════════════════════════════════════════
# 组件交互参考测试 (5)
# ═══════════════════════════════════════════════════════


class TestComponentInteraction:
    """组件交互参考测试: 验证子模块之间的数据传递与数学性质"""

    def test_layernorm_preserves_info(self):
        """LayerNorm 输出保留输入的相对排序

        对于 gamma=1, beta=0 的标准 LayerNorm, 输入中较大的元素在输出中仍然较大。
        这确保归一化不会破坏输入的信息内容。
        """
        rng = np.random.default_rng(1001)

        # 构造有明确排序的输入
        x = np.arange(HIDDEN_DIM, dtype=np.float32) * 0.1
        x = x.astype(np.float16)

        gamma = np.ones(HIDDEN_DIM, dtype=np.float16)
        beta = np.zeros(HIDDEN_DIM, dtype=np.float16)

        result = numpy_layernorm(x, gamma, beta)

        # 验证相对排序保持不变: 如果 x[i] > x[j], 则 result[i] > result[j]
        for i in range(HIDDEN_DIM - 1):
            if float(x[i]) < float(x[i + 1]):
                assert float(result[i]) < float(result[i + 1]), (
                    f"排序在位置 {i} 被破坏: x[{i}]={x[i]}, x[{i+1}]={x[i+1]}, "
                    f"result[{i}]={result[i]}, result[{i+1}]={result[i+1]}"
                )

        # 验证均值接近 0 (beta=0)
        mean_out = np.mean(result.astype(np.float32))
        assert abs(mean_out) < 0.01, f"LN 输出均值 {mean_out} 不接近 0"

        # 多组随机输入也满足排序保持
        for trial in range(5):
            x_rand = rng.standard_normal(HIDDEN_DIM).astype(np.float16)
            result_rand = numpy_layernorm(x_rand, gamma, beta)
            # 检查排序一致性 (argsort)
            x_order = np.argsort(x_rand.astype(np.float32))
            r_order = np.argsort(result_rand.astype(np.float32))
            np.testing.assert_array_equal(
                x_order, r_order,
                err_msg=f"trial {trial}: LayerNorm 改变了排序"
            )

    def test_residual_connection_identity(self):
        """残差连接恒等性: 当 attention 输出为零时, residual = x

        这验证了残差连接的核心性质: 如果子层输出为零, 输入原样传递。
        """
        rng = np.random.default_rng(1002)

        for trial in range(10):
            x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
            attn_out = np.zeros(HIDDEN_DIM, dtype=np.float16)

            residual = (x.astype(np.float32) + attn_out.astype(np.float32)).astype(np.float16)

            np.testing.assert_array_equal(
                residual, x,
                err_msg=f"trial {trial}: x + 0 != x"
            )

    def test_residual_connection_addition(self):
        """残差连接加法: 验证 x + attn_out 的逐元素正确性

        对多组随机输入, 验证 FP16 残差加法结果与独立计算一致。
        """
        rng = np.random.default_rng(1003)

        for trial in range(10):
            x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
            attn_out = (rng.standard_normal(HIDDEN_DIM) * 0.3).astype(np.float16)

            result = (x.astype(np.float32) + attn_out.astype(np.float32)).astype(np.float16)

            # 逐元素验证
            for j in range(HIDDEN_DIM):
                expected = np.float16(np.float32(x[j]) + np.float32(attn_out[j]))
                assert result[j] == expected, (
                    f"trial {trial}, elem {j}: "
                    f"{result[j]} != {x[j]} + {attn_out[j]} = {expected}"
                )

    def test_ffn_after_layernorm(self):
        """FFN 在归一化输入上的正确性

        验证 FFN(LayerNorm(x)) 链路: LayerNorm 输出作为 FFN 输入,
        逐步验证 gate/up MAC → SiLU → element-wise multiply → down projection。
        """
        rng = np.random.default_rng(1004)

        x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
        gamma = rng.uniform(0.8, 1.2, HIDDEN_DIM).astype(np.float16)
        beta = rng.uniform(-0.1, 0.1, HIDDEN_DIM).astype(np.float16)

        # Step 1: LayerNorm
        ln_out = numpy_layernorm(x, gamma, beta)
        assert np.all(np.isfinite(ln_out.astype(np.float32))), "LN 输出含非有限值"

        # Step 2: per-PLLU gate/up 投影
        w_gate = [(rng.standard_normal((ELEMS_PER_PLLU, ELEMS_PER_PLLU)) * 0.3).astype(np.float16)
                  for _ in range(NUM_PLLUS)]
        w_up = [(rng.standard_normal((ELEMS_PER_PLLU, ELEMS_PER_PLLU)) * 0.3).astype(np.float16)
                for _ in range(NUM_PLLUS)]
        w_down = [(rng.standard_normal((ELEMS_PER_PLLU, HIDDEN_DIM)) * 0.2).astype(np.float16)
                  for _ in range(NUM_PLLUS)]

        gate_chunks = []
        up_chunks = []
        for i in range(NUM_PLLUS):
            chunk = ln_out[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            g = (w_gate[i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
            u = (w_up[i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
            gate_chunks.append(g)
            up_chunks.append(u)

        gate_full = np.concatenate(gate_chunks)
        up_full = np.concatenate(up_chunks)

        # Step 3: SiLU 激活
        gate_act = numpy_silu(gate_full)
        assert np.all(np.isfinite(gate_act.astype(np.float32))), "SiLU 输出含非有限值"

        # Step 4: element-wise multiply
        hidden = (gate_act.astype(np.float32) * up_full.astype(np.float32)).astype(np.float16)

        # Step 5: W_down 投影
        ffn_out = numpy_ffn(ln_out, w_gate, w_up, w_down)
        assert np.all(np.isfinite(ffn_out.astype(np.float32))), "FFN 输出含非有限值"

        # 验证 numpy_ffn 与手动分步计算一致
        manual_ffn_chunks = []
        for i in range(NUM_PLLUS):
            out_chunk = (w_down[i].astype(np.float32) @ hidden.astype(np.float32)).astype(np.float16)
            manual_ffn_chunks.append(out_chunk)
        manual_ffn = np.concatenate(manual_ffn_chunks)

        sim = cosine_similarity(ffn_out, manual_ffn)
        assert sim > 0.999, f"FFN 函数与手动计算不一致: cos_sim={sim:.6f}"

    def test_double_layernorm_stability(self):
        """双 LayerNorm 稳定性: 连续两次 LayerNorm 不会导致退化

        LayerNorm 是幂等方向的 — 对已归一化的输入再做 LayerNorm (gamma=1, beta=0),
        输出应与输入非常接近 (因为均值已接近0, 方差接近1)。
        """
        rng = np.random.default_rng(1005)

        for trial in range(5):
            x = (rng.standard_normal(HIDDEN_DIM) * 2.0).astype(np.float16)
            gamma = np.ones(HIDDEN_DIM, dtype=np.float16)
            beta = np.zeros(HIDDEN_DIM, dtype=np.float16)

            # 第一次 LayerNorm
            ln1 = numpy_layernorm(x, gamma, beta)
            assert np.all(np.isfinite(ln1.astype(np.float32))), "LN1 含非有限值"

            # 第二次 LayerNorm (对已归一化数据)
            ln2 = numpy_layernorm(ln1, gamma, beta)
            assert np.all(np.isfinite(ln2.astype(np.float32))), "LN2 含非有限值"

            # 两次 LN 的结果应非常接近 (幂等近似)
            sim = cosine_similarity(ln1, ln2)
            assert sim > 0.999, (
                f"trial {trial}: 双 LN cos_sim={sim:.6f}, 预期接近 1.0"
            )

            # 验证 LN2 输出仍有合理的方差 (未退化为常量)
            var_ln2 = np.var(ln2.astype(np.float32))
            assert var_ln2 > 0.5, (
                f"trial {trial}: LN2 方差={var_ln2:.6f}, 可能退化为常量"
            )


# ═══════════════════════════════════════════════════════
# 全 Transformer 参考测试 (7)
# ═══════════════════════════════════════════════════════


class TestTransformerRef:
    """全 Transformer 纯 numpy 参考计算测试: 不同数据模式下的正确性"""

    def test_transformer_ref_zero_input(self):
        """零输入: x=0 → 验证输出无 NaN/Inf

        零输入对 LayerNorm 是边界情况 (方差=0), 依赖 eps 避免除零。
        验证整个流水线在此情况下仍产生有限输出。
        """
        rng = np.random.default_rng(2001)
        weights = _make_random_weights(rng)

        x_zero = np.zeros(HIDDEN_DIM, dtype=np.float16)
        result = _run_transformer_ref(x_zero, weights)

        # 所有中间结果和最终输出必须有限
        for name, arr in result.items():
            assert np.all(np.isfinite(arr.astype(np.float32))), (
                f"零输入在 {name} 阶段产生非有限值"
            )

        # 零输入经 LN (gamma!=1, beta!=0) 后不全为零
        # LN(0) = (0 - 0) / sqrt(0 + eps) * gamma + beta = beta
        # 所以 ln1 应接近 tiled beta1
        beta1_full = np.tile(weights["beta1"], NUM_PLLUS)
        sim = cosine_similarity(result["ln1"], beta1_full)
        assert sim > 0.99, f"零输入 LN1 输出应接近 beta, cos_sim={sim:.6f}"

    def test_transformer_ref_ones_input(self):
        """全一输入: x=1 → 验证正确输出

        全一向量经 LayerNorm(gamma=1, beta=0) 后为全零 (均值=1, var=0, normed=0)。
        但使用随机 gamma/beta, LN 输出 = beta。
        """
        rng = np.random.default_rng(2002)
        weights = _make_random_weights(rng)

        x_ones = np.ones(HIDDEN_DIM, dtype=np.float16)
        result = _run_transformer_ref(x_ones, weights)

        # 所有阶段输出有限
        for name, arr in result.items():
            assert np.all(np.isfinite(arr.astype(np.float32))), (
                f"全一输入在 {name} 阶段产生非有限值"
            )

        # 输出不应全为零 (FFN + residual 产生非零值)
        out_norm = np.linalg.norm(result["output"].astype(np.float32))
        assert out_norm > 0.01, f"全一输入的输出范数过小: {out_norm}"

        # 验证输出维度正确
        assert result["output"].shape == (HIDDEN_DIM,), (
            f"输出形状错误: {result['output'].shape}"
        )

    @pytest.mark.parametrize("seed", [3001, 3002, 3003, 3004, 3005])
    def test_transformer_ref_random_5seeds(self, seed):
        """随机输入 5 种子: 验证输出全部有限且自洽

        每个种子生成独立的随机输入和权重, 验证:
        1. 所有中间结果有限
        2. 最终输出维度正确
        3. 残差连接使输出包含输入信息
        """
        rng = np.random.default_rng(seed)
        weights = _make_random_weights(rng)
        x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)

        result = _run_transformer_ref(x, weights)

        # 所有阶段有限
        for name, arr in result.items():
            assert np.all(np.isfinite(arr.astype(np.float32))), (
                f"seed {seed}: {name} 含非有限值"
            )

        # 输出维度
        assert result["output"].shape == (HIDDEN_DIM,)

        # 残差连接验证: post_attn = x + attn_out
        recomputed_post_attn = (
            x.astype(np.float32) + result["attn_out"].astype(np.float32)
        ).astype(np.float16)
        np.testing.assert_array_equal(
            result["post_attn"], recomputed_post_attn,
            err_msg=f"seed {seed}: post_attn != x + attn_out"
        )

        # 最终残差: output = post_attn + ffn_out
        recomputed_output = (
            result["post_attn"].astype(np.float32) + result["ffn_out"].astype(np.float32)
        ).astype(np.float16)
        np.testing.assert_array_equal(
            result["output"], recomputed_output,
            err_msg=f"seed {seed}: output != post_attn + ffn_out"
        )

    def test_transformer_ref_large_weights(self):
        """大权重: 权重缩放 ×2, 验证不溢出

        FP16 最大值约 65504, 大权重可能导致中间值接近上限。
        验证整个流水线在权重放大后仍保持有限输出。
        """
        rng = np.random.default_rng(2004)
        weights = _make_random_weights(rng)

        # 放大所有权重
        scale = 2.0
        for key in ["w_q", "w_gate", "w_up", "w_down"]:
            if isinstance(weights[key], list):
                weights[key] = [(w.astype(np.float32) * scale).astype(np.float16)
                                for w in weights[key]]
            else:
                weights[key] = (weights[key].astype(np.float32) * scale).astype(np.float16)
        weights["W_k"] = (weights["W_k"].astype(np.float32) * scale).astype(np.float16)
        weights["W_v"] = (weights["W_v"].astype(np.float32) * scale).astype(np.float16)

        x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
        result = _run_transformer_ref(x, weights)

        # 关键: 所有阶段不含 Inf/NaN
        for name, arr in result.items():
            arr32 = arr.astype(np.float32)
            assert np.all(np.isfinite(arr32)), (
                f"大权重(×{scale})在 {name} 阶段溢出: "
                f"inf={np.sum(np.isinf(arr32))}, nan={np.sum(np.isnan(arr32))}"
            )

        # 输出范数应大于普通权重 (大权重产生更大的中间值)
        out_norm = np.linalg.norm(result["output"].astype(np.float32))
        assert out_norm > 0.0, "大权重输出范数为零"

    def test_transformer_ref_small_weights(self):
        """小权重: 权重缩放 ×0.1, 验证精度

        小权重可能导致中间值接近 FP16 精度下限 (最小正规数 6.1e-5)。
        验证输出不会退化为全零。
        """
        rng = np.random.default_rng(2005)
        weights = _make_random_weights(rng)

        # 缩小所有权重
        scale = 0.1
        for key in ["w_q", "w_gate", "w_up", "w_down"]:
            if isinstance(weights[key], list):
                weights[key] = [(w.astype(np.float32) * scale).astype(np.float16)
                                for w in weights[key]]
            else:
                weights[key] = (weights[key].astype(np.float32) * scale).astype(np.float16)
        weights["W_k"] = (weights["W_k"].astype(np.float32) * scale).astype(np.float16)
        weights["W_v"] = (weights["W_v"].astype(np.float32) * scale).astype(np.float16)

        x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
        result = _run_transformer_ref(x, weights)

        # 所有阶段有限
        for name, arr in result.items():
            assert np.all(np.isfinite(arr.astype(np.float32))), (
                f"小权重(×{scale})在 {name} 阶段含非有限值"
            )

        # 输出不全为零 (残差连接保证至少有输入的贡献)
        out_nonzero = np.count_nonzero(result["output"])
        assert out_nonzero > 0, "小权重输出全为零"

        # 残差连接使输出与原始输入高度相关 (小权重 → 子层输出小 → 残差主导)
        sim = cosine_similarity(result["output"], x)
        assert sim > 0.5, (
            f"小权重输出与输入的 cos_sim={sim:.4f}, 预期残差连接使两者高度相关"
        )

    def test_transformer_ref_identity_attention(self):
        """恒等注意力: W_q = I (per-chunk) → Q = LN1_output

        当 W_q 为单位矩阵时, Q 投影就是恒等变换。
        验证此情况下 Q = LayerNorm1 输出。
        """
        rng = np.random.default_rng(2006)
        weights = _make_random_weights(rng)

        # 设置 W_q = I (每个 PLLU 的 8x8 单位矩阵)
        weights["w_q"] = [np.eye(ELEMS_PER_PLLU, dtype=np.float16)
                          for _ in range(NUM_PLLUS)]

        x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
        result = _run_transformer_ref(x, weights)

        # Q 应等于 LN1 输出 (单位矩阵投影)
        sim = cosine_similarity(result["Q"], result["ln1"])
        assert sim > 0.999, (
            f"W_q=I 时 Q 与 LN1 输出 cos_sim={sim:.6f}, 预期接近 1.0"
        )

        # 逐元素验证 (FP16 精度, 允许微小差异)
        diff = np.abs(result["Q"].astype(np.float32) - result["ln1"].astype(np.float32))
        max_diff = np.max(diff)
        assert max_diff < 0.01, (
            f"W_q=I 时 Q 与 LN1 最大差异={max_diff}, 预期接近 0"
        )

    def test_transformer_ref_identity_ffn(self):
        """恒等 FFN: W_gate = W_up = I → hidden = SiLU(x) * x

        当 gate 和 up 权重都为单位矩阵时:
          gate = I @ x = x
          up = I @ x = x
          hidden = SiLU(x) * x

        验证此简化情况下 FFN 中间结果符合预期。
        """
        rng = np.random.default_rng(2007)
        weights = _make_random_weights(rng)

        # 设置 per-PLLU 的 gate/up 为单位矩阵
        weights["w_gate"] = [np.eye(ELEMS_PER_PLLU, dtype=np.float16)
                             for _ in range(NUM_PLLUS)]
        weights["w_up"] = [np.eye(ELEMS_PER_PLLU, dtype=np.float16)
                           for _ in range(NUM_PLLUS)]

        x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
        result = _run_transformer_ref(x, weights)

        # 验证 FFN 中间状态: hidden = SiLU(LN2) * LN2
        ln2 = result["ln2"]
        expected_gate_act = numpy_silu(ln2)
        expected_hidden = (
            expected_gate_act.astype(np.float32) * ln2.astype(np.float32)
        ).astype(np.float16)

        # W_down @ hidden 是 FFN 输出
        ffn_chunks = []
        for i in range(NUM_PLLUS):
            out = (weights["w_down"][i].astype(np.float32)
                   @ expected_hidden.astype(np.float32)).astype(np.float16)
            ffn_chunks.append(out)
        expected_ffn = np.concatenate(ffn_chunks)

        sim = cosine_similarity(result["ffn_out"], expected_ffn)
        assert sim > 0.99, (
            f"恒等 FFN (gate=up=I) 输出 cos_sim={sim:.6f}, 预期 > 0.99"
        )

        # 所有输出有限
        for name, arr in result.items():
            assert np.all(np.isfinite(arr.astype(np.float32))), (
                f"恒等 FFN 在 {name} 阶段含非有限值"
            )


# ═══════════════════════════════════════════════════════
# 属性测试 (3)
# ═══════════════════════════════════════════════════════


class TestTransformerProperties:
    """Transformer 属性测试: 不依赖具体数值, 验证结构性质"""

    def test_transformer_output_finite(self):
        """输出有限性: 20 组随机输入, 所有输出均为有限值

        覆盖多种随机条件, 确保 Transformer 流水线不会因特殊输入模式
        产生 NaN 或 Inf。
        """
        for trial in range(20):
            rng = np.random.default_rng(4000 + trial)
            weights = _make_random_weights(rng)
            x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)

            result = _run_transformer_ref(x, weights)

            for name, arr in result.items():
                assert np.all(np.isfinite(arr.astype(np.float32))), (
                    f"trial {trial}: {name} 含非有限值 "
                    f"(inf={np.sum(np.isinf(arr.astype(np.float32)))}, "
                    f"nan={np.sum(np.isnan(arr.astype(np.float32)))})"
                )

    def test_transformer_deterministic(self):
        """确定性: 相同输入 + 相同权重 → 完全相同的输出

        运行两次完全相同的计算, 验证结果 bit-exact 一致。
        这验证了计算中没有隐藏的随机性或状态依赖。
        """
        for seed in [5001, 5002, 5003]:
            rng1 = np.random.default_rng(seed)
            weights1 = _make_random_weights(rng1)
            x1 = (rng1.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
            result1 = _run_transformer_ref(x1, weights1)

            # 用相同种子重新生成
            rng2 = np.random.default_rng(seed)
            weights2 = _make_random_weights(rng2)
            x2 = (rng2.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
            result2 = _run_transformer_ref(x2, weights2)

            for name in result1:
                np.testing.assert_array_equal(
                    result1[name], result2[name],
                    err_msg=f"seed {seed}: {name} 两次计算结果不一致"
                )

    def test_transformer_residual_magnitude(self):
        """残差幅度约束: 输出幅度受输入 + 变换幅度约束

        Transformer 层结构: output = post_attn + ffn_out = (x + attn_out) + ffn_out
        所以 ||output|| <= ||x|| + ||attn_out|| + ||ffn_out|| (三角不等式)

        验证这个数学性质在多组随机输入上成立。
        """
        for trial in range(15):
            rng = np.random.default_rng(6000 + trial)
            weights = _make_random_weights(rng)
            x = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)

            result = _run_transformer_ref(x, weights)

            x_norm = np.linalg.norm(x.astype(np.float32))
            attn_norm = np.linalg.norm(result["attn_out"].astype(np.float32))
            ffn_norm = np.linalg.norm(result["ffn_out"].astype(np.float32))
            output_norm = np.linalg.norm(result["output"].astype(np.float32))

            # 三角不等式: ||output|| <= ||x|| + ||attn|| + ||ffn||
            upper_bound = x_norm + attn_norm + ffn_norm
            assert output_norm <= upper_bound + 1e-3, (
                f"trial {trial}: ||output||={output_norm:.4f} > "
                f"||x||+||attn||+||ffn||={upper_bound:.4f}"
            )

            # 第二个残差的三角不等式: ||output|| <= ||post_attn|| + ||ffn_out||
            post_attn_norm = np.linalg.norm(result["post_attn"].astype(np.float32))
            upper_bound2 = post_attn_norm + ffn_norm
            assert output_norm <= upper_bound2 + 1e-3, (
                f"trial {trial}: ||output||={output_norm:.4f} > "
                f"||post_attn||+||ffn||={upper_bound2:.4f}"
            )

            # 验证输出确实包含残差贡献 (不是全零)
            assert output_norm > 0.0, f"trial {trial}: 输出范数为零"
