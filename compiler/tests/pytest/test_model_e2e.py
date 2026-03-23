"""
numpy Transformer 参考实现自测。

验证 reference/transformer_ref.py 的各个算子和完整层的正确性。
这些测试是 E2E 验证的基础：确保参考实现本身无误。
"""

import numpy as np
import pytest

from reference.transformer_ref import (
    TransformerConfig,
    TransformerWeights,
    apply_rope_ref,
    cosine_similarity,
    rms_norm_ref,
    silu_ref,
    softmax_ref,
    transformer_layer_ref,
)


# ---------------------------------------------------------------------------
# 辅助：构造小规模 Transformer 权重（用于形状/确定性测试）
# ---------------------------------------------------------------------------


def _make_config(seed: int = 0) -> TransformerConfig:
    """返回小规模测试用 TransformerConfig（hidden=64，4头，2KV头，head_dim=16，ffn=128）。"""
    return TransformerConfig(
        hidden_dim=64,
        num_heads=4,
        num_kv_heads=2,
        head_dim=16,
        ffn_dim=128,
        eps=1e-5,
        max_seq_len=512,
    )


def _make_weights(cfg: TransformerConfig, seed: int = 42) -> TransformerWeights:
    """用固定随机种子生成 FP16 权重。"""
    rng = np.random.default_rng(seed)

    def w(*shape):
        return rng.standard_normal(shape).astype(np.float16) * np.float16(0.02)

    H, nh, nkv, hd, F = (
        cfg.hidden_dim,
        cfg.num_heads,
        cfg.num_kv_heads,
        cfg.head_dim,
        cfg.ffn_dim,
    )
    return TransformerWeights(
        attn_norm=np.ones(H, dtype=np.float16),
        q_proj=w(nh * hd, H),
        k_proj=w(nkv * hd, H),
        v_proj=w(nkv * hd, H),
        o_proj=w(H, nh * hd),
        ffn_norm=np.ones(H, dtype=np.float16),
        gate_proj=w(F, H),
        up_proj=w(F, H),
        down_proj=w(H, F),
    )


# ---------------------------------------------------------------------------
# TestReferenceImpl
# ---------------------------------------------------------------------------


class TestReferenceImpl:
    """参考实现自测套件。"""

    # --- 单算子测试 ---

    def test_rms_norm_unit_input(self):
        """全 1 输入 + 全 1 gamma → 输出应接近全 1（RMSNorm 不缩放）。"""
        H = 64
        x = np.ones(H, dtype=np.float16)
        gamma = np.ones(H, dtype=np.float16)
        out = rms_norm_ref(x, gamma, eps=1e-5)

        assert out.shape == (H,), f"形状不匹配: {out.shape}"
        assert out.dtype == np.float16, f"输出类型应为 fp16，得到 {out.dtype}"
        np.testing.assert_allclose(
            out.astype(np.float32),
            np.ones(H, dtype=np.float32),
            atol=1e-2,
            err_msg="RMSNorm(ones, ones) 应约等于 ones",
        )

    def test_silu_zero(self):
        """零输入 → SiLU 输出为零。"""
        x = np.zeros(32, dtype=np.float16)
        out = silu_ref(x)
        assert out.shape == x.shape
        np.testing.assert_array_equal(out, np.zeros_like(out), err_msg="SiLU(0) 应为 0")

    def test_softmax_uniform(self):
        """等值输入 → softmax 输出均匀分布。"""
        n = 16
        x = np.full(n, 3.0, dtype=np.float16)
        out = softmax_ref(x)

        assert out.shape == (n,), f"形状不匹配: {out.shape}"
        expected = np.full(n, 1.0 / n, dtype=np.float32)
        np.testing.assert_allclose(
            out.astype(np.float32),
            expected,
            atol=1e-3,
            err_msg="等值输入 softmax 应均匀分布",
        )
        # 概率和为 1
        np.testing.assert_allclose(
            float(out.astype(np.float32).sum()),
            1.0,
            atol=1e-4,
            err_msg="softmax 输出之和应为 1",
        )

    def test_cosine_identical(self):
        """完全相同的向量 → 余弦相似度 > 0.999。"""
        rng = np.random.default_rng(0)
        a = rng.standard_normal(128).astype(np.float32)
        sim = cosine_similarity(a, a)
        assert sim > 0.999, f"相同向量余弦相似度应 > 0.999，得到 {sim:.6f}"

    # --- 完整层测试 ---

    def test_transformer_layer_shape(self):
        """完整层：输出形状与输入一致，dtype=fp16，无 nan/inf。"""
        cfg = _make_config()
        weights = _make_weights(cfg)

        rng = np.random.default_rng(7)
        x = rng.standard_normal(cfg.hidden_dim).astype(np.float16)

        out = transformer_layer_ref(x, weights, cfg, position=0)

        assert out.shape == (cfg.hidden_dim,), f"输出形状应为 ({cfg.hidden_dim},)，得到 {out.shape}"
        assert out.dtype == np.float16, f"输出应为 fp16，得到 {out.dtype}"
        assert np.all(np.isfinite(out)), "输出含 nan 或 inf"

    def test_transformer_layer_deterministic(self):
        """相同输入 → 两次调用输出完全一致（无随机性）。"""
        cfg = _make_config()
        weights = _make_weights(cfg)

        rng = np.random.default_rng(13)
        x = rng.standard_normal(cfg.hidden_dim).astype(np.float16)

        out1 = transformer_layer_ref(x, weights, cfg, position=5)
        out2 = transformer_layer_ref(x, weights, cfg, position=5)

        np.testing.assert_array_equal(out1, out2, err_msg="相同输入下两次结果应完全相同")
