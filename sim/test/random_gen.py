"""约束随机生成框架

封装 numpy RNG，提供约束选择、加权选择、FP16 特殊值生成、
覆盖率驱动权重反馈。与 CoverPoint/CoverCross 集成。
"""
import numpy as np


class RandomGen:
    """约束随机生成器"""

    def __init__(self, rng: np.random.Generator):
        self._rng = rng

    def weighted_choice(self, items: list, weights: list[float] | None = None):
        """加权随机选择"""
        if weights is None:
            return items[self._rng.integers(len(items))]
        w = np.array(weights, dtype=float)
        w /= w.sum()
        idx = self._rng.choice(len(items), p=w)
        return items[idx]

    def constrained_int(self, lo: int, hi: int) -> int:
        """约束范围内的随机整数 [lo, hi]"""
        return int(self._rng.integers(lo, hi + 1))

    def constrained_choice(self, items: list):
        """等权随机选择"""
        return items[self._rng.integers(len(items))]

    def fp16_value(self, edge_prob: float = 0.1) -> float:
        """生成 FP16 值，edge_prob 概率生成特殊值"""
        if self._rng.random() < edge_prob:
            edges = [0.0, -0.0, float('inf'), float('-inf'),
                     float('nan'), 65504.0, -65504.0, 6.1e-5, -6.1e-5]
            return edges[self._rng.integers(len(edges))]
        return float(np.float16(self._rng.standard_normal()))

    def coverage_feedback_weights(self, cover_point) -> dict[str, float]:
        """根据覆盖率反馈生成权重，未命中的 bin 权重更高"""
        weights = {}
        for b in sorted(cover_point.bins):  # sorted 保证确定性
            if b in cover_point.hits:
                weights[b] = 1.0
            else:
                weights[b] = 10.0
        return weights

    def coverage_driven_choice(self, cover_point) -> str:
        """覆盖率驱动选择：偏向未命中的 bin"""
        weights = self.coverage_feedback_weights(cover_point)
        items = sorted(weights.keys())  # sorted 保证可复现
        w = [weights[k] for k in items]
        return self.weighted_choice(items, w)
