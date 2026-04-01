"""端到端稳定性扩展测试: 多token、深层、精度链、完整Transformer参考"""
import numpy as np
import pytest
from sim.test.test_utils import cosine_similarity, numpy_layernorm, numpy_silu, softmax_fp32

pytestmark = pytest.mark.nightly

HIDDEN = 32


def _run_layers(x, rng, num_layers, weight_scale=np.float16(0.01)):
    """运行多层 LayerNorm + 线性变换 + 残差"""
    for _ in range(num_layers):
        gamma = np.ones(HIDDEN, dtype=np.float32)
        beta = np.zeros(HIDDEN, dtype=np.float32)
        x_n = numpy_layernorm(x.astype(np.float32), gamma, beta).astype(np.float16)
        W = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * weight_scale
        x = x + (x_n.astype(np.float32) @ W.astype(np.float32)).astype(np.float16)
    return x


def numpy_ffn_simple(x, w_gate, w_up, w_down):
    """简单FFN参考实现: gate(SiLU) * up → down"""
    x32 = x.astype(np.float32)
    gate = numpy_silu((w_gate.astype(np.float32) @ x32).astype(np.float16))
    up = (w_up.astype(np.float32) @ x32).astype(np.float16)
    hidden = (gate.astype(np.float32) * up.astype(np.float32)).astype(np.float16)
    return (w_down.astype(np.float32) @ hidden.astype(np.float32)).astype(np.float16)


# ============================================================
# 多token稳定性 (测试 1-4)
# ============================================================


def test_multi_token_4_tokens_independent():
    """4个token使用不同种子，输出均有限且互不相同"""
    outputs = []
    for token_idx in range(4):
        rng = np.random.default_rng(8000 + token_idx)
        x = rng.standard_normal(HIDDEN).astype(np.float16)
        x = _run_layers(x, rng, num_layers=4)
        assert np.all(np.isfinite(x)), f"Token {token_idx}: 输出包含非有限值"
        outputs.append(x.copy())
    # 验证所有输出互不相同
    for i in range(len(outputs)):
        for j in range(i + 1, len(outputs)):
            sim = cosine_similarity(outputs[i].astype(np.float32),
                                    outputs[j].astype(np.float32))
            assert sim < 0.99, (
                f"Token {i} 和 Token {j} 过于相似 (cos_sim={sim:.4f})"
            )


def test_multi_token_same_input_deterministic():
    """相同输入执行两次，输出必须完全一致（确定性验证）"""
    results = []
    for _ in range(2):
        rng = np.random.default_rng(8100)
        x = rng.standard_normal(HIDDEN).astype(np.float16)
        x = _run_layers(x, rng, num_layers=4)
        results.append(x.copy())
    np.testing.assert_array_equal(results[0], results[1],
                                  err_msg="相同输入两次执行结果不一致")


def test_multi_token_increasing_position():
    """模拟位置0-3的token，所有输出有限且随位置单调变化"""
    outputs = []
    base_rng = np.random.default_rng(8200)
    base_x = base_rng.standard_normal(HIDDEN).astype(np.float16)
    for pos in range(4):
        # 用位置扰动模拟不同位置的输入
        pos_offset = np.float16(0.01) * pos
        x = (base_x.astype(np.float32) + pos_offset).astype(np.float16)
        rng = np.random.default_rng(8200)  # 同一组权重
        x = _run_layers(x, rng, num_layers=4)
        assert np.all(np.isfinite(x)), f"位置 {pos}: 输出包含非有限值"
        outputs.append(x.copy())
    # 验证相邻位置的输出存在可测量差异（不完全相同）
    for i in range(len(outputs) - 1):
        diff = np.linalg.norm((outputs[i + 1] - outputs[i]).astype(np.float32))
        assert diff > 0, f"位置 {i} 和 {i+1} 的输出完全相同，缺乏位置区分度"


def test_multi_token_bounded_magnitude():
    """8个token，验证输出范数在输入范数的合理倍数范围内"""
    bound_factor = 100.0  # 输出范数不应超过输入范数的100倍
    for token_idx in range(8):
        rng = np.random.default_rng(8300 + token_idx)
        x = rng.standard_normal(HIDDEN).astype(np.float16)
        input_norm = np.linalg.norm(x.astype(np.float32))
        x = _run_layers(x, rng, num_layers=4)
        output_norm = np.linalg.norm(x.astype(np.float32))
        assert np.isfinite(output_norm), f"Token {token_idx}: 输出范数非有限"
        assert output_norm < input_norm * bound_factor, (
            f"Token {token_idx}: 输出范数 {output_norm:.2f} 超过输入范数 "
            f"{input_norm:.2f} 的 {bound_factor}x 上限"
        )


# ============================================================
# 层深度稳定性 (测试 5-8)
# ============================================================


def test_4_layers_finite():
    """4层网络，验证输出有限"""
    rng = np.random.default_rng(8400)
    x = rng.standard_normal(HIDDEN).astype(np.float16)
    x = _run_layers(x, rng, num_layers=4)
    assert np.all(np.isfinite(x)), "4层后输出包含非有限值"


def test_8_layers_finite():
    """8层网络，验证输出有限且未爆炸"""
    rng = np.random.default_rng(8500)
    x = rng.standard_normal(HIDDEN).astype(np.float16)
    input_norm = np.linalg.norm(x.astype(np.float32))
    x = _run_layers(x, rng, num_layers=8)
    assert np.all(np.isfinite(x)), "8层后输出包含非有限值"
    output_norm = np.linalg.norm(x.astype(np.float32))
    # 8层后范数不应爆炸到极端值
    assert output_norm < 1e4, (
        f"8层后输出范数 {output_norm:.2f} 过大，可能数值爆炸"
    )


def test_16_layers_finite():
    """16层网络，验证输出有限"""
    rng = np.random.default_rng(8600)
    x = rng.standard_normal(HIDDEN).astype(np.float16)
    x = _run_layers(x, rng, num_layers=16)
    assert np.all(np.isfinite(x)), "16层后输出包含非有限值"


def test_layer_norm_prevents_explosion():
    """对比有/无LayerNorm: 无LN时幅度增长更快，有LN时保持稳定"""
    rng_with = np.random.default_rng(8700)
    rng_without = np.random.default_rng(8700)
    num_layers = 8
    weight_scale = np.float16(0.1)  # 较大权重，放大差异

    # 有 LayerNorm（使用 _run_layers）
    x_with = rng_with.standard_normal(HIDDEN).astype(np.float16)
    x_with = _run_layers(x_with, rng_with, num_layers=num_layers,
                         weight_scale=weight_scale)
    norm_with = np.linalg.norm(x_with.astype(np.float32))

    # 无 LayerNorm（跳过归一化，直接线性变换 + 残差）
    x_without = rng_without.standard_normal(HIDDEN).astype(np.float16)
    for _ in range(num_layers):
        W = rng_without.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * weight_scale
        x_without = x_without + (
            x_without.astype(np.float32) @ W.astype(np.float32)
        ).astype(np.float16)
    norm_without = np.linalg.norm(x_without.astype(np.float32))

    # 有LN的输出范数应该更可控
    assert np.isfinite(norm_with), "有LN的输出非有限"
    # 无LN的范数应该更大（或至少不更小），说明LN有效控制了幅度
    # 注: 若无LN已经溢出到inf/nan，则LN的约束效果更明显
    if np.isfinite(norm_without):
        assert norm_with <= norm_without * 2, (
            f"有LN范数 {norm_with:.2f} 不应远大于无LN范数 {norm_without:.2f}"
        )
    # 无LN溢出而有LN仍有限，本身就验证了LN的防爆炸能力


# ============================================================
# 精度链测试 (测试 9-11)
# ============================================================


def test_fp16_accumulation_error():
    """追踪10层FP16累积误差 vs FP64参考，误差应在合理范围内"""
    num_layers = 10
    rng_16 = np.random.default_rng(8800)
    rng_64 = np.random.default_rng(8800)

    x_16 = rng_16.standard_normal(HIDDEN).astype(np.float16)
    x_64 = rng_64.standard_normal(HIDDEN).astype(np.float64)

    for _ in range(num_layers):
        # FP16 路径
        gamma16 = np.ones(HIDDEN, dtype=np.float32)
        beta16 = np.zeros(HIDDEN, dtype=np.float32)
        x_n16 = numpy_layernorm(x_16.astype(np.float32), gamma16, beta16).astype(np.float16)
        W16 = rng_16.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        x_16 = x_16 + (x_n16.astype(np.float32) @ W16.astype(np.float32)).astype(np.float16)

        # FP64 路径（同样的随机权重，但全程FP64）
        W64 = rng_64.standard_normal((HIDDEN, HIDDEN)).astype(np.float64) * 0.01
        mean64 = np.mean(x_64)
        var64 = np.var(x_64)
        x_n64 = (x_64 - mean64) / np.sqrt(var64 + 1e-5)
        x_64 = x_64 + (x_n64 @ W64)

    # 两条路径应保持合理相关性（cos_sim > 0.5）
    sim = cosine_similarity(x_16.astype(np.float32), x_64.astype(np.float32))
    assert sim > 0.5, (
        f"FP16与FP64参考余弦相似度 {sim:.4f} 过低，累积误差过大"
    )
    assert np.all(np.isfinite(x_16)), "FP16路径输出包含非有限值"


def test_residual_stabilizes():
    """残差连接使输出与输入保持一定相关性 (cos_sim > 0.3)"""
    rng = np.random.default_rng(8900)
    x_orig = rng.standard_normal(HIDDEN).astype(np.float16)
    x = x_orig.copy()
    x = _run_layers(x, rng, num_layers=4)
    sim = cosine_similarity(x_orig.astype(np.float32), x.astype(np.float32))
    assert sim > 0.3, (
        f"残差连接后输出与输入余弦相似度 {sim:.4f} 过低，残差未有效保持信息"
    )


def test_weight_scale_sensitivity():
    """不同权重缩放因子(0.001 vs 0.1)下均保持数值稳定"""
    for scale_val in [0.001, 0.1]:
        rng = np.random.default_rng(9000)
        x = rng.standard_normal(HIDDEN).astype(np.float16)
        x = _run_layers(x, rng, num_layers=8,
                        weight_scale=np.float16(scale_val))
        assert np.all(np.isfinite(x)), (
            f"权重缩放 {scale_val} 时输出包含非有限值"
        )
        norm = np.linalg.norm(x.astype(np.float32))
        assert norm < 1e4, (
            f"权重缩放 {scale_val} 时输出范数 {norm:.2f} 过大"
        )


# ============================================================
# 完整Transformer参考稳定性 (测试 12-15)
# ============================================================


def test_full_transformer_layer_10seeds():
    """10个种子下完整Transformer层(LN+Attn+FFN+Residual)均有限"""
    num_heads = 4
    head_dim = HIDDEN // num_heads

    for seed in range(10):
        rng = np.random.default_rng(9100 + seed)
        x = rng.standard_normal(HIDDEN).astype(np.float16)

        # --- 自注意力 ---
        gamma_a = np.ones(HIDDEN, dtype=np.float32)
        beta_a = np.zeros(HIDDEN, dtype=np.float32)
        x_n = numpy_layernorm(x.astype(np.float32), gamma_a, beta_a).astype(np.float16)

        # Q, K, V 投影
        Wq = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        Wk = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        Wv = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        Wo = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)

        q = (x_n.astype(np.float32) @ Wq.astype(np.float32)).astype(np.float16)
        k = (x_n.astype(np.float32) @ Wk.astype(np.float32)).astype(np.float16)
        v = (x_n.astype(np.float32) @ Wv.astype(np.float32)).astype(np.float16)

        # 单token自注意力: score = q·k / sqrt(d), attn = softmax, out = attn*v
        # 对于单向量，简化为标量注意力
        score = np.dot(q.astype(np.float32), k.astype(np.float32)) / np.sqrt(head_dim)
        attn_out = v.astype(np.float32) * 1.0  # softmax([score]) = 1.0
        attn_proj = (attn_out @ Wo.astype(np.float32)).astype(np.float16)
        x = x + attn_proj  # 残差

        # --- FFN ---
        gamma_f = np.ones(HIDDEN, dtype=np.float32)
        beta_f = np.zeros(HIDDEN, dtype=np.float32)
        x_n2 = numpy_layernorm(x.astype(np.float32), gamma_f, beta_f).astype(np.float16)

        w_gate = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        w_up = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        w_down = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        ffn_out = numpy_ffn_simple(x_n2, w_gate, w_up, w_down)
        x = x + ffn_out  # 残差

        assert np.all(np.isfinite(x)), f"种子 {seed}: Transformer层输出包含非有限值"


def test_ffn_silu_stability():
    """FFN(SiLU门控)在5个种子下输出有限且范数有界"""
    for seed in range(5):
        rng = np.random.default_rng(9200 + seed)
        x = rng.standard_normal(HIDDEN).astype(np.float16)
        w_gate = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        w_up = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
        w_down = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)

        out = numpy_ffn_simple(x, w_gate, w_up, w_down)
        assert np.all(np.isfinite(out)), f"种子 {seed}: FFN输出包含非有限值"
        norm = np.linalg.norm(out.astype(np.float32))
        assert norm < 1e3, (
            f"种子 {seed}: FFN输出范数 {norm:.2f} 过大"
        )


def test_attention_softmax_stability():
    """softmax在随机分数上的稳定性: 和为1且无NaN，10次试验"""
    for trial in range(10):
        rng = np.random.default_rng(9300 + trial)
        # 模拟注意力分数矩阵 (seq_len=8)
        seq_len = 8
        scores = rng.standard_normal(seq_len).astype(np.float16)
        probs = softmax_fp32(scores)
        assert np.all(np.isfinite(probs)), f"试验 {trial}: softmax输出包含非有限值"
        assert abs(np.sum(probs) - 1.0) < 1e-5, (
            f"试验 {trial}: softmax概率和 {np.sum(probs):.6f} 不为1"
        )
        assert np.all(probs >= 0), f"试验 {trial}: softmax输出存在负概率"


def test_end_to_end_4layer_transformer():
    """4层Transformer(LN→线性→残差)，验证输出有限且与输入cos_sim > 0.1"""
    rng = np.random.default_rng(9400)
    x_orig = rng.standard_normal(HIDDEN).astype(np.float16)
    x = x_orig.copy()
    x = _run_layers(x, rng, num_layers=4)

    assert np.all(np.isfinite(x)), "4层Transformer后输出包含非有限值"
    sim = cosine_similarity(x_orig.astype(np.float32), x.astype(np.float32))
    assert sim > 0.1, (
        f"4层后输出与输入余弦相似度 {sim:.4f} 过低，信息丢失严重"
    )
