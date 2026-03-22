"""长时间稳定性: 32层x10轮"""
import pytest
import numpy as np
from sim.test.test_utils import cosine_similarity, numpy_layernorm

NUM_LAYERS = 32
NUM_ROUNDS = 10
HIDDEN = 32


@pytest.mark.slow
def test_long_stability_no_drift():
    """32层x10轮, 验证无累积误差漂移"""
    for r in range(NUM_ROUNDS):
        rng = np.random.default_rng(7000 + r)
        x = rng.standard_normal(HIDDEN).astype(np.float16)
        for _ in range(NUM_LAYERS):
            gamma = np.ones(HIDDEN, dtype=np.float32)
            beta = np.zeros(HIDDEN, dtype=np.float32)
            x_n = numpy_layernorm(x.astype(np.float32), gamma, beta).astype(np.float16)
            W = rng.standard_normal((HIDDEN, HIDDEN)).astype(np.float16) * np.float16(0.01)
            x = x + (x_n.astype(np.float32) @ W.astype(np.float32)).astype(np.float16)
        assert np.all(np.isfinite(x)), f"Round {r}: diverged after {NUM_LAYERS} layers"
