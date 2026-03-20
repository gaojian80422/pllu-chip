"""MoE 端到端工作流测试"""
import math
import numpy as np
import pytest
from sim.test.moe_helper import (
    MoEConfig, MoEL2Layout, MoEWeights, MoEReference,
)


class TestMoEInfra:

    def test_l2_layout_non_overlapping(self):
        """L2 地址布局各区域不重叠"""
        cfg = MoEConfig(
            num_experts=6, top_k=2, hidden_dim=32, ffn_dim=16,
            router_pllu=0, expert_pllus=[1, 2, 3, 4, 5, 6],
            combiner_pllu=7,
        )
        layout = MoEL2Layout(cfg)
        h_bytes = cfg.hidden_dim * 2
        regions = [
            ("hidden", layout.hidden_addr(), h_bytes),
            ("scores", layout.scores_addr(), cfg.num_experts * 2),
            ("topk_ids", layout.topk_ids_addr(), cfg.top_k * 2),
            ("topk_scores", layout.topk_scores_addr(), cfg.top_k * 2),
            ("combine", layout.combine_output_addr(), h_bytes),
        ]
        for e in range(cfg.num_experts):
            regions.append((f"exp_in_{e}", layout.expert_input_addr(e), h_bytes))
            regions.append((f"exp_out_{e}", layout.expert_output_addr(e), h_bytes))
        for i, (n1, s1, sz1) in enumerate(regions):
            for j, (n2, s2, sz2) in enumerate(regions):
                if i >= j:
                    continue
                assert s1 + sz1 <= s2 or s2 + sz2 <= s1, \
                    f"{n1}[{s1}:{s1+sz1}] 与 {n2}[{s2}:{s2+sz2}] 重叠"

    def test_reference_router(self):
        """router 返回正确的 top_k ids 和 scores"""
        cfg = MoEConfig(
            num_experts=6, top_k=2, hidden_dim=32, ffn_dim=16,
            router_pllu=0, expert_pllus=[1, 2, 3, 4, 5, 6],
            combiner_pllu=7,
        )
        weights = MoEWeights.random(cfg, seed=2026)
        ref = MoEReference(cfg, weights)
        np.random.seed(2027)
        hidden = (np.random.randn(32) * 0.5).astype(np.float16)
        ids, scores = ref.router(hidden)
        assert len(ids) == 2
        assert len(scores) == 2
        assert scores[0] >= scores[1]
        assert abs(float(np.sum(scores)) - 1.0) < 0.1

    def test_reference_expert_ffn(self):
        """expert FFN 输出维度和类型正确"""
        cfg = MoEConfig(
            num_experts=6, top_k=2, hidden_dim=32, ffn_dim=16,
            router_pllu=0, expert_pllus=[1, 2, 3, 4, 5, 6],
            combiner_pllu=7,
        )
        weights = MoEWeights.random(cfg, seed=2026)
        ref = MoEReference(cfg, weights)
        np.random.seed(2027)
        hidden = (np.random.randn(32) * 0.5).astype(np.float16)
        out = ref.expert_ffn(0, hidden)
        assert out.shape == (32,)
        assert out.dtype == np.float16

    def test_reference_full_moe(self):
        """完整 MoE 层输出非零"""
        cfg = MoEConfig(
            num_experts=6, top_k=2, hidden_dim=32, ffn_dim=16,
            router_pllu=0, expert_pllus=[1, 2, 3, 4, 5, 6],
            combiner_pllu=7,
        )
        weights = MoEWeights.random(cfg, seed=2026)
        ref = MoEReference(cfg, weights)
        np.random.seed(2027)
        hidden = (np.random.randn(32) * 0.5).astype(np.float16)
        result = ref.full_moe_layer(hidden)
        assert result.shape == (32,)
        assert np.any(result != 0)
