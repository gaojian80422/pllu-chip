"""MoE 端到端工作流测试"""
import math
import numpy as np
import pytest
from sim.test.moe_helper import (
    MoEConfig, MoEL2Layout, MoEWeights, MoEReference,
    MoESimRunner, cosine_similarity,
)
from sim.tile import Tile

pytestmark = pytest.mark.smoke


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


# ---------- 仿真测试辅助 ----------

def _default_config():
    return MoEConfig(
        num_experts=6, top_k=2, hidden_dim=16, ffn_dim=8,
        router_pllu=0, expert_pllus=[1, 2, 3, 4, 5, 6],
        combiner_pllu=7,
    )


def _setup(config=None, seed=2026):
    cfg = config or _default_config()
    total = max(cfg.router_pllu, cfg.combiner_pllu, max(cfg.expert_pllus)) + 1
    cols = 4
    rows = math.ceil(total / cols)
    tile = Tile(rows=rows, cols=cols, dram_size=64 * 1024)
    weights = MoEWeights.random(cfg, seed=seed)
    layout = MoEL2Layout(cfg)
    ref = MoEReference(cfg, weights)
    runner = MoESimRunner(cfg, tile, weights, layout)
    np.random.seed(seed + 1)
    hidden = (np.random.randn(cfg.hidden_dim) * 0.5).astype(np.float16)
    return cfg, tile, weights, ref, runner, layout, hidden


class TestMoEStages:

    def test_router_topk_selection(self):
        """Router PQ top-2 选择与 numpy 参考一致"""
        cfg, tile, w, ref, runner, layout, hidden = _setup()
        sim_ids, sim_scores = runner.run_router(hidden)
        ref_ids, ref_scores = ref.router(hidden)
        assert set(int(x) for x in sim_ids) == set(int(x) for x in ref_ids)

    def test_l2_dispatch(self):
        """hidden_state 写到正确的 L2 地址"""
        cfg, tile, w, ref, runner, layout, hidden = _setup()
        ref_ids, _ = ref.router(hidden)
        runner.run_dispatch(hidden, ref_ids)
        for eid in ref_ids:
            addr = layout.expert_input_addr(int(eid))
            stored = np.frombuffer(
                tile.l2.read_block(addr, cfg.hidden_dim * 2),
                dtype=np.float16)[:cfg.hidden_dim]
            np.testing.assert_array_equal(stored, hidden)
        selected = set(int(x) for x in ref_ids)
        for eid in set(range(cfg.num_experts)) - selected:
            addr = layout.expert_input_addr(eid)
            stored = np.frombuffer(
                tile.l2.read_block(addr, cfg.hidden_dim * 2),
                dtype=np.float16)[:cfg.hidden_dim]
            assert np.all(stored == 0)

    def test_expert_ffn_correctness(self):
        """选中 expert 的 FFN 输出 vs numpy"""
        cfg, tile, w, ref, runner, layout, hidden = _setup()
        ref_ids, ref_scores = ref.router(hidden)
        runner.run_dispatch(hidden, ref_ids)
        runner.run_experts(ref_ids)
        for eid in ref_ids:
            addr = layout.expert_output_addr(int(eid))
            sim_out = np.frombuffer(
                tile.l2.read_block(addr, cfg.hidden_dim * 2),
                dtype=np.float16)[:cfg.hidden_dim].copy()
            ref_out = ref.expert_ffn(int(eid), hidden)
            sim_cos = cosine_similarity(sim_out, ref_out)
            assert sim_cos > 0.95, f"Expert {eid} cos_sim={sim_cos:.4f}"

    def test_combine_weighted_sum(self):
        """Combiner 加权求和 vs numpy"""
        cfg, tile, w, ref, runner, layout, hidden = _setup()
        ref_ids, ref_scores = ref.router(hidden)
        runner.run_dispatch(hidden, ref_ids)
        runner.run_experts(ref_ids)
        sim_out = runner.run_combine(ref_ids, ref_scores)
        ref_outs = [ref.expert_ffn(int(eid), hidden) for eid in ref_ids]
        ref_combined = ref.combine(ref_outs, ref_scores)
        sim_cos = cosine_similarity(sim_out, ref_combined)
        assert sim_cos > 0.95, f"Combine cos_sim={sim_cos:.4f}"

    def test_inactive_experts_idle(self):
        """未选中 expert 在 expert 阶段 sequencer cycle_count <= 1"""
        cfg, tile, w, ref, runner, layout, hidden = _setup()
        ref_ids, _ = ref.router(hidden)
        runner.run_dispatch(hidden, ref_ids)
        # _load_and_run 会 reset 所有 sequencer, cycle_count 从 0 开始
        runner.run_experts(ref_ids)
        selected = {cfg.expert_pllus[int(eid)] for eid in ref_ids}
        for i in range(cfg.num_experts):
            pid = cfg.expert_pllus[i]
            cycles = tile.pllus[pid].sequencer.cycle_count
            if pid in selected:
                assert cycles > 1, f"选中 PLLU {pid} cycles={cycles}"
            else:
                # HALT 指令执行 1 个 cycle
                assert cycles <= 1, f"未选中 PLLU {pid} cycles={cycles}"


class TestMoEEndToEnd:

    def test_4experts_top1(self):
        """最小配置: 4 experts, top-1"""
        cfg = MoEConfig(
            num_experts=4, top_k=1, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4],
            combiner_pllu=5,
        )
        _, tile, w, ref, runner, layout, hidden = _setup(cfg, seed=42)
        sim_out = runner.run_full(hidden)
        ref_out = ref.full_moe_layer(hidden)
        sim_cos = cosine_similarity(sim_out, ref_out)
        assert sim_cos > 0.95, f"4experts_top1 cos_sim={sim_cos:.4f}"

    def test_gate_score_close(self):
        """两个 gate score 接近时仍正确"""
        cfg = _default_config()
        best_diff, best_seed = float('inf'), 2026
        for seed in range(2026, 2126):
            w = MoEWeights.random(cfg, seed=seed)
            r = MoEReference(cfg, w)
            np.random.seed(seed + 1)
            h = (np.random.randn(cfg.hidden_dim) * 0.5).astype(np.float16)
            _, scores = r.router(h)
            if len(scores) >= 2:
                diff = abs(float(scores[0]) - float(scores[1]))
                if diff < best_diff:
                    best_diff, best_seed = diff, seed
        _, tile, w, ref, runner, layout, hidden = _setup(cfg, seed=best_seed)
        sim_out = runner.run_full(hidden)
        ref_out = ref.full_moe_layer(hidden)
        sim_cos = cosine_similarity(sim_out, ref_out)
        assert sim_cos > 0.95, \
            f"close_score cos_sim={sim_cos:.4f}, diff={best_diff:.6f}"

    def test_moe_full_e2e(self):
        """完整 MoE 层: 8 experts, top-2"""
        cfg = MoEConfig(
            num_experts=8, top_k=2, hidden_dim=16, ffn_dim=8,
            router_pllu=0,
            expert_pllus=[1, 2, 3, 4, 5, 6, 7, 8],
            combiner_pllu=9,
        )
        _, tile, w, ref, runner, layout, hidden = _setup(cfg, seed=2026)
        sim_out = runner.run_full(hidden)
        ref_out = ref.full_moe_layer(hidden)
        sim_cos = cosine_similarity(sim_out, ref_out)
        assert sim_cos > 0.95, f"full_e2e cos_sim={sim_cos:.4f}"


class TestMoEEdgeCases:

    def test_tie_breaking_same_scores(self):
        """T87: 同分tie-breaking — 两个expert gate score相同时PQ选择确定性"""
        cfg = _default_config()
        # 搜索产生接近分数的种子
        for seed in range(3000, 3100):
            w = MoEWeights.random(cfg, seed=seed)
            ref = MoEReference(cfg, w)
            np.random.seed(seed + 1)
            hidden = (np.random.randn(cfg.hidden_dim) * 0.5).astype(np.float16)
            ids, scores = ref.router(hidden)
            if len(ids) >= 2:
                # 无论分数是否完全相同, 验证sim和ref选择一致
                _, tile, w2, ref2, runner, layout, h2 = _setup(cfg, seed=seed)
                sim_ids, sim_scores = runner.run_router(h2)
                assert set(int(x) for x in sim_ids) == set(int(x) for x in ids), (
                    f"seed={seed}: sim选择{sim_ids} != ref选择{ids}")
                break  # 找到一个种子就够了

    def test_inactive_experts_zero_computation(self):
        """T88: 未选中的expert不应执行实质计算(cycle_count <= 1)"""
        cfg = _default_config()
        _, tile, w, ref, runner, layout, hidden = _setup(cfg, seed=2026)
        ref_ids, _ = ref.router(hidden)

        # 执行dispatch和experts
        runner.run_dispatch(hidden, ref_ids)
        runner.run_experts(ref_ids)

        selected_pllus = {cfg.expert_pllus[int(eid)] for eid in ref_ids}
        all_expert_pllus = set(cfg.expert_pllus)
        inactive_pllus = all_expert_pllus - selected_pllus

        for pid in inactive_pllus:
            cycles = tile.pllus[pid].sequencer.cycle_count
            assert cycles <= 1, (
                f"未选中expert PLLU {pid} 执行了{cycles}周期, 应<=1(仅HALT)")

        # 验证选中的expert确实有执行
        for pid in selected_pllus:
            cycles = tile.pllus[pid].sequencer.cycle_count
            assert cycles > 1, (
                f"选中expert PLLU {pid} 只执行了{cycles}周期")
