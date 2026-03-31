"""MoE 扩展测试 — 参考模型、仿真阶段、L2布局、端到端"""
import math
import numpy as np
import pytest
from sim.test.moe_helper import (
    MoEConfig, MoEL2Layout, MoEWeights, MoEReference,
    MoESimRunner, cosine_similarity,
)
from sim.tile import Tile


# ---------- 公共辅助 ----------

def _setup(config=None, seed=2026):
    """构建测试环境: 配置、Tile、权重、参考模型、仿真运行器、隐藏向量"""
    cfg = config or MoEConfig(
        num_experts=6, top_k=2, hidden_dim=16, ffn_dim=8,
        router_pllu=0, expert_pllus=[1, 2, 3, 4, 5, 6], combiner_pllu=7,
    )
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


# ============================================================
# 参考模型测试（纯 numpy，多种配置）
# ============================================================

class TestRefModel:

    def test_ref_single_expert_top1(self):
        """单 expert top-1: 输出应等于该 expert 的 FFN 输出"""
        cfg = MoEConfig(
            num_experts=1, top_k=1, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1], combiner_pllu=2,
        )
        weights = MoEWeights.random(cfg, seed=100)
        ref = MoEReference(cfg, weights)
        np.random.seed(101)
        hidden = (np.random.randn(cfg.hidden_dim) * 0.5).astype(np.float16)

        # router 必然选 expert 0, score 归一化后为 1.0
        ids, scores = ref.router(hidden)
        assert len(ids) == 1
        assert int(ids[0]) == 0

        # full_moe_layer == expert_ffn(0, hidden)
        moe_out = ref.full_moe_layer(hidden)
        ffn_out = ref.expert_ffn(0, hidden)
        np.testing.assert_allclose(
            moe_out.astype(np.float32), ffn_out.astype(np.float32),
            atol=1e-3, rtol=1e-2,
        )

    def test_ref_all_experts_equal_weights(self):
        """所有 expert 路由分数相等时，combine 结果 ≈ 各 expert 输出的均值"""
        cfg = MoEConfig(
            num_experts=4, top_k=4, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4], combiner_pllu=5,
        )
        weights = MoEWeights.random(cfg, seed=200)
        # 强制 router 权重全零 → softmax 输出均匀分布
        weights.w_router = np.zeros_like(weights.w_router)
        ref = MoEReference(cfg, weights)
        np.random.seed(201)
        hidden = (np.random.randn(cfg.hidden_dim) * 0.5).astype(np.float16)

        ids, scores = ref.router(hidden)
        # 所有 expert 被选中（top_k == num_experts）
        assert len(ids) == 4

        # 归一化后分数应近似相等 (1/4 = 0.25)
        for s in scores:
            assert abs(float(s) - 0.25) < 0.05

        # combine 结果 ≈ 所有 expert 输出的均值
        expert_outs = [ref.expert_ffn(int(eid), hidden) for eid in ids]
        avg = np.mean([o.astype(np.float32) for o in expert_outs], axis=0)
        moe_out = ref.full_moe_layer(hidden)
        cos = cosine_similarity(moe_out, avg.astype(np.float16))
        assert cos > 0.95, f"equal-weight combine 与均值 cos_sim={cos:.4f}"

    def test_ref_zero_hidden(self):
        """全零输入 → 所有 expert 产出零 → 输出零"""
        cfg = MoEConfig(
            num_experts=4, top_k=2, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4], combiner_pllu=5,
        )
        weights = MoEWeights.random(cfg, seed=300)
        ref = MoEReference(cfg, weights)
        hidden = np.zeros(cfg.hidden_dim, dtype=np.float16)

        # 每个 expert FFN 对零输入应产出零
        for eid in range(cfg.num_experts):
            out = ref.expert_ffn(eid, hidden)
            assert np.allclose(out.astype(np.float32), 0.0, atol=1e-6), \
                f"expert {eid} 对零输入应产出零"

        # 完整 MoE 层输出也应为零
        moe_out = ref.full_moe_layer(hidden)
        assert np.allclose(moe_out.astype(np.float32), 0.0, atol=1e-6)

    def test_ref_large_hidden(self):
        """大数值输入不产生 NaN/Inf"""
        cfg = MoEConfig(
            num_experts=4, top_k=2, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4], combiner_pllu=5,
        )
        weights = MoEWeights.random(cfg, seed=400)
        ref = MoEReference(cfg, weights)
        # FP16 最大约 65504, 使用较大但不溢出的值
        hidden = np.full(cfg.hidden_dim, 10.0, dtype=np.float16)

        moe_out = ref.full_moe_layer(hidden)
        assert not np.any(np.isnan(moe_out)), "输出包含 NaN"
        assert not np.any(np.isinf(moe_out)), "输出包含 Inf"

    def test_ref_random_10seeds(self):
        """10 个不同随机种子均产生有限输出，且与自身参考一致 (cos_sim > 0.9)"""
        cfg = MoEConfig(
            num_experts=4, top_k=2, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4], combiner_pllu=5,
        )
        for seed in range(500, 510):
            weights = MoEWeights.random(cfg, seed=seed)
            ref = MoEReference(cfg, weights)
            np.random.seed(seed + 1)
            hidden = (np.random.randn(cfg.hidden_dim) * 0.5).astype(np.float16)

            moe_out = ref.full_moe_layer(hidden)
            assert np.all(np.isfinite(moe_out)), f"seed={seed}: 输出非有限"

            # 手动走一遍 router+expert+combine 验证一致性
            ids, scores = ref.router(hidden)
            expert_outs = [ref.expert_ffn(int(eid), hidden) for eid in ids]
            combined = ref.combine(expert_outs, scores)
            cos = cosine_similarity(moe_out, combined)
            assert cos > 0.9, f"seed={seed}: full_moe vs 手动 cos_sim={cos:.4f}"


# ============================================================
# 仿真阶段测试（不同配置）
# ============================================================

class TestSimStages:

    def test_sim_2experts_top1(self):
        """2 experts top-1: 仿真 vs 参考一致"""
        cfg = MoEConfig(
            num_experts=2, top_k=1, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2], combiner_pllu=3,
        )
        _, _, _, ref, runner, _, hidden = _setup(cfg, seed=600)
        sim_out = runner.run_full(hidden)
        ref_out = ref.full_moe_layer(hidden)
        cos = cosine_similarity(sim_out, ref_out)
        assert cos > 0.95, f"2experts_top1 cos_sim={cos:.4f}"

    def test_sim_8experts_top4(self):
        """8 experts top-4: 仿真 vs 参考一致"""
        cfg = MoEConfig(
            num_experts=8, top_k=4, hidden_dim=16, ffn_dim=8,
            router_pllu=0,
            expert_pllus=[1, 2, 3, 4, 5, 6, 7, 8],
            combiner_pllu=9,
        )
        _, _, _, ref, runner, _, hidden = _setup(cfg, seed=700)
        sim_out = runner.run_full(hidden)
        ref_out = ref.full_moe_layer(hidden)
        cos = cosine_similarity(sim_out, ref_out)
        assert cos > 0.95, f"8experts_top4 cos_sim={cos:.4f}"

    def test_sim_router_deterministic(self):
        """相同输入执行两次 router 得到相同结果"""
        cfg = MoEConfig(
            num_experts=6, top_k=2, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4, 5, 6], combiner_pllu=7,
        )
        _, _, _, _, runner, _, hidden = _setup(cfg, seed=800)

        ids1, scores1 = runner.run_router(hidden)
        ids2, scores2 = runner.run_router(hidden)

        np.testing.assert_array_equal(ids1, ids2, err_msg="router ids 不一致")
        np.testing.assert_array_equal(scores1, scores2, err_msg="router scores 不一致")

    def test_sim_dispatch_isolation(self):
        """dispatch 后数据仅出现在选中 expert 的 L2 地址"""
        cfg = MoEConfig(
            num_experts=6, top_k=2, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4, 5, 6], combiner_pllu=7,
        )
        _, tile, _, ref, runner, layout, hidden = _setup(cfg, seed=900)

        ref_ids, _ = ref.router(hidden)
        runner.run_dispatch(hidden, ref_ids)

        selected = set(int(x) for x in ref_ids)
        for eid in range(cfg.num_experts):
            addr = layout.expert_input_addr(eid)
            stored = np.frombuffer(
                tile.l2.read_block(addr, cfg.hidden_dim * 2),
                dtype=np.float16,
            )[:cfg.hidden_dim]
            if eid in selected:
                # 选中的 expert 应包含 hidden 数据
                np.testing.assert_array_equal(
                    stored, hidden, err_msg=f"expert {eid} 输入不匹配")
            else:
                # 未选中的 expert 地址应为零
                assert np.all(stored == 0), \
                    f"未选中 expert {eid} 的 L2 区域非零"

    def test_sim_expert_output_independence(self):
        """每个 expert 的输出仅取决于自身权重，互不影响"""
        cfg = MoEConfig(
            num_experts=4, top_k=4, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4], combiner_pllu=5,
        )
        _, tile, _, ref, runner, layout, hidden = _setup(cfg, seed=1000)

        # 所有 expert 都选中（top_k=num_experts）
        ref_ids, _ = ref.router(hidden)
        runner.run_dispatch(hidden, ref_ids)
        runner.run_experts(ref_ids)

        # 读取仿真输出
        sim_outputs = {}
        for eid in ref_ids:
            eid = int(eid)
            addr = layout.expert_output_addr(eid)
            sim_outputs[eid] = np.frombuffer(
                tile.l2.read_block(addr, cfg.hidden_dim * 2),
                dtype=np.float16,
            )[:cfg.hidden_dim].copy()

        # 各 expert 输出应各不相同（权重不同）且与参考一致
        ids_list = [int(x) for x in ref_ids]
        for i, eid_i in enumerate(ids_list):
            ref_out_i = ref.expert_ffn(eid_i, hidden)
            cos = cosine_similarity(sim_outputs[eid_i], ref_out_i)
            assert cos > 0.95, f"expert {eid_i} 仿真 vs 参考 cos_sim={cos:.4f}"
            for eid_j in ids_list[i + 1:]:
                # 不同 expert 的输出应不同
                cos_ij = cosine_similarity(sim_outputs[eid_i], sim_outputs[eid_j])
                assert cos_ij < 0.99 or not np.allclose(
                    sim_outputs[eid_i].astype(np.float32),
                    sim_outputs[eid_j].astype(np.float32),
                    atol=1e-3,
                ), f"expert {eid_i} 和 {eid_j} 的输出过于相似"


# ============================================================
# L2 布局测试
# ============================================================

class TestL2Layout:

    @pytest.mark.parametrize("num_experts", [2, 4, 8, 16])
    def test_l2_layout_scaling(self, num_experts):
        """不同 expert 数量下 L2 布局各区域不重叠"""
        top_k = min(2, num_experts)
        cfg = MoEConfig(
            num_experts=num_experts, top_k=top_k, hidden_dim=16, ffn_dim=8,
            router_pllu=0,
            expert_pllus=list(range(1, num_experts + 1)),
            combiner_pllu=num_experts + 1,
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
                    f"num_experts={num_experts}: {n1}[{s1:#x}:{s1+sz1:#x}] " \
                    f"与 {n2}[{s2:#x}:{s2+sz2:#x}] 重叠"

    def test_l2_layout_large_hidden(self):
        """hidden_dim=64 时各区域不重叠"""
        cfg = MoEConfig(
            num_experts=4, top_k=2, hidden_dim=64, ffn_dim=32,
            router_pllu=0, expert_pllus=[1, 2, 3, 4], combiner_pllu=5,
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
                    f"large_hidden: {n1}[{s1:#x}:{s1+sz1:#x}] " \
                    f"与 {n2}[{s2:#x}:{s2+sz2:#x}] 重叠"


# ============================================================
# 端到端测试
# ============================================================

class TestE2EExtended:

    def test_e2e_3experts_top2(self):
        """3 experts top-2 端到端"""
        cfg = MoEConfig(
            num_experts=3, top_k=2, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3], combiner_pllu=4,
        )
        _, _, _, ref, runner, _, hidden = _setup(cfg, seed=1100)
        sim_out = runner.run_full(hidden)
        ref_out = ref.full_moe_layer(hidden)
        cos = cosine_similarity(sim_out, ref_out)
        assert cos > 0.95, f"3experts_top2 cos_sim={cos:.4f}"

    @pytest.mark.parametrize("hidden_dim,ffn_dim,seed", [
        (8, 8, 1200), (16, 8, 1201), (32, 8, 1202),
    ])
    def test_e2e_different_hidden_dims(self, hidden_dim, ffn_dim, seed):
        """不同 hidden_dim 下端到端正确性（ffn_dim=8 为已验证的基线）"""
        cfg = MoEConfig(
            num_experts=4, top_k=2, hidden_dim=hidden_dim, ffn_dim=ffn_dim,
            router_pllu=0, expert_pllus=[1, 2, 3, 4], combiner_pllu=5,
        )
        _, _, _, ref, runner, _, hidden = _setup(cfg, seed=seed)
        sim_out = runner.run_full(hidden)
        ref_out = ref.full_moe_layer(hidden)
        cos = cosine_similarity(sim_out, ref_out)
        assert cos > 0.95, \
            f"hidden_dim={hidden_dim} ffn_dim={ffn_dim} cos_sim={cos:.4f}"

    def test_e2e_multiple_tokens_same_weights(self):
        """3 个不同 hidden 向量使用相同权重，输出应各不相同"""
        cfg = MoEConfig(
            num_experts=4, top_k=2, hidden_dim=16, ffn_dim=8,
            router_pllu=0, expert_pllus=[1, 2, 3, 4], combiner_pllu=5,
        )
        outputs = []
        for token_idx in range(3):
            seed = 1300 + token_idx * 10
            # 共享权重（seed 固定），但不同的 hidden 输入
            _, _, _, ref, runner, _, hidden = _setup(cfg, seed=1300)
            # 生成不同的 hidden 向量
            np.random.seed(2000 + token_idx)
            hidden = (np.random.randn(cfg.hidden_dim) * 0.5).astype(np.float16)

            sim_out = runner.run_full(hidden)
            ref_out = ref.full_moe_layer(hidden)
            cos = cosine_similarity(sim_out, ref_out)
            assert cos > 0.95, f"token {token_idx} cos_sim={cos:.4f}"
            outputs.append(sim_out)

        # 三个输出应互不相同
        for i in range(len(outputs)):
            for j in range(i + 1, len(outputs)):
                assert not np.allclose(
                    outputs[i].astype(np.float32),
                    outputs[j].astype(np.float32),
                    atol=1e-3,
                ), f"token {i} 和 token {j} 输出不应相同"
