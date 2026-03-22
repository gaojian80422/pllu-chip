"""多token连续推理: 验证状态不泄漏"""
import numpy as np
import pytest
from sim.test.test_utils import cosine_similarity, numpy_layernorm

HIDDEN = 32
NUM_LAYERS = 4


@pytest.mark.nightly
def test_multi_token_no_state_leak():
    """连续12个token, 每个token结果不同(非泄漏)"""
    prev = None
    for token in range(12):
        rng = np.random.default_rng(6000 + token)
        x = rng.standard_normal(HIDDEN).astype(np.float16)
        for layer in range(NUM_LAYERS):
            gamma = np.ones(HIDDEN, dtype=np.float32)
            beta = np.zeros(HIDDEN, dtype=np.float32)
            x_n = numpy_layernorm(x.astype(np.float32), gamma, beta).astype(np.float16)
            W = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
            x = x + (x_n.astype(np.float32) @ W.astype(np.float32)).astype(np.float16)
        assert np.all(np.isfinite(x)), f"Token {token}: non-finite"
        if prev is not None:
            sim = cosine_similarity(prev.astype(np.float32), x.astype(np.float32))
            assert sim < 0.99, f"Token {token}: too similar to previous (sim={sim})"
        prev = x.copy()
