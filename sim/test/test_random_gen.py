"""RandomGen 约束随机框架测试"""
import pytest
import numpy as np

pytestmark = pytest.mark.smoke


class TestRandomGen:

    def test_weighted_choice(self, rng):
        from random_gen import RandomGen
        gen = RandomGen(rng)
        counts = {0: 0, 1: 0}
        for _ in range(1000):
            v = gen.weighted_choice([0, 1], weights=[0.9, 0.1])
            counts[v] += 1
        assert counts[0] > 700

    def test_constrained_int(self, rng):
        from random_gen import RandomGen
        gen = RandomGen(rng)
        for _ in range(100):
            v = gen.constrained_int(lo=10, hi=20)
            assert 10 <= v <= 20

    def test_constrained_choice(self, rng):
        from random_gen import RandomGen
        gen = RandomGen(rng)
        choices = ["A", "B", "C"]
        for _ in range(100):
            v = gen.constrained_choice(choices)
            assert v in choices

    def test_fp16_with_edge_cases(self, rng):
        from random_gen import RandomGen
        gen = RandomGen(rng)
        values = [gen.fp16_value(edge_prob=0.5) for _ in range(200)]
        has_zero = any(v == 0.0 for v in values)
        has_inf = any(np.isinf(v) for v in values)
        assert has_zero or has_inf

    def test_coverage_feedback(self, rng):
        from random_gen import RandomGen
        from coverage_model import CoverPoint
        gen = RandomGen(rng)
        cp = CoverPoint("test_bins", bins=["A", "B", "C"])
        cp.sample("A")
        cp.sample("B")
        weights = gen.coverage_feedback_weights(cp)
        assert weights["C"] > weights["A"]
        assert weights["C"] > weights["B"]
