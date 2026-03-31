"""Attention 扩展测试 — 15 个测试覆盖数值参考、硬件在环、Online Softmax、多 PLLU

纯数值/参考测试 (1-5):    softmax + attention 的边界行为, 不涉及微程序
硬件在环测试 (6-10):      通过 Pllu 微程序执行完整 SDPA 流程
Online Softmax 链测试 (11-14): 使用 sim 模块直接测试在线 softmax 5 步级联
多 PLLU 测试 (15):        4 个 PLLU 各自计算不同 Q·K^T
"""
import numpy as np
import pytest
from sim.pllu import Pllu
from sim.isa import Opcode, Instruction, encode
from sim.tile import Tile
from sim.vec import vec_execute, VecOp
from sim.reduce import reduce_execute, ReduceOp
from sim.lut import make_exp_table, make_reciprocal_table
from sim.test.test_utils import cosine_similarity, softmax_fp32

HEAD_DIM = 8
SEQ_LEN = 4


# =====================================================================
# 辅助函数: 构建 SDPA 微程序 + 执行完整 attention 流程
# =====================================================================

def _make_phase1_program():
    """Phase 1 微程序: MAC 计算 K_padded @ Q -> scores"""
    return [
        encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),          # FP16
        encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),  # 权重地址 slot
        encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),  # 输入地址 slot
        encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),  # k=1
        encode(Instruction(Opcode.HALT)),
    ]


def _make_phase3_program(seq_len):
    """Phase 3 微程序: weighted sum of V (LOOP SCALE+ADD)"""
    return [
        encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x200 // 16)),  # V base
        encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x400 // 16)),  # weights base
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x500 // 16)),  # output
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x600 // 16)),  # temp
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=1)),            # step
        encode(Instruction(Opcode.LOOP_START, imm=seq_len)),
        encode(Instruction(Opcode.VEC_OP, dst=4, src1=1, src2=2, imm=14)),  # SCALE
        encode(Instruction(Opcode.VEC_OP, dst=3, src1=3, src2=4, imm=0)),   # ADD
        encode(Instruction(Opcode.ADD_R, dst=1, src1=1, src2=5)),
        encode(Instruction(Opcode.ADD_R, dst=2, src1=2, src2=5)),
        encode(Instruction(Opcode.LOOP_END)),
        encode(Instruction(Opcode.HALT)),
    ]


def _run_sdpa(pllu, Q, K, V, seq_len):
    """在给定 Pllu 上执行完整三阶段 SDPA, 返回 (output, output_ref)

    Phase 1: MAC 算 Q·K^T
    Phase 2: Python softmax
    Phase 3: 微程序 weighted V sum
    """
    # 参考值
    scores_ref = (Q.astype(np.float32) @ K.astype(np.float32).T) / np.sqrt(HEAD_DIM)
    weights_ref = softmax_fp32(scores_ref)
    output_ref = (weights_ref @ V.astype(np.float32)).astype(np.float16)

    # Phase 1: MAC
    K_padded = np.zeros((8, 8), dtype=np.float16)
    K_padded[:seq_len, :] = K
    pllu.l1.write_block(0x000, K_padded.tobytes())
    pllu.l1.write_block(0x100, Q.tobytes())

    pllu.sequencer.load_program(_make_phase1_program())
    pllu.sequencer.run()

    raw_scores = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
    scores = raw_scores[:seq_len]

    # Phase 2: Python softmax
    scores_scaled = scores.astype(np.float32) / np.sqrt(HEAD_DIM)
    weights = softmax_fp32(scores_scaled).astype(np.float16)

    # 准备 Phase 3 数据
    for t in range(seq_len):
        pllu.l1.write_block(0x200 + t * 16, V[t].tobytes())
    for t in range(seq_len):
        weight_block = np.zeros(8, dtype=np.float16)
        weight_block[0] = weights[t]
        pllu.l1.write_block(0x400 + t * 16, weight_block.tobytes())
    pllu.l1.write_block(0x500, np.zeros(8, dtype=np.float16).tobytes())
    pllu.l1.write_block(0x600, np.zeros(8, dtype=np.float16).tobytes())

    # Phase 3: 微程序
    pllu.sequencer.reset()
    pllu.sequencer.load_program(_make_phase3_program(seq_len))
    pllu.sequencer.run()

    output = np.frombuffer(pllu.l1.read_block(0x500, 16), dtype=np.float16)
    return output, output_ref


def _run_online_softmax(pllu, logits):
    """使用 sim 模块执行 5 步 Online Softmax, 返回 softmax_result

    Step 1: Reduce MAX
    Step 2: Subtract + LUT EXP
    Step 3: Reduce SUM
    Step 4: LUT Reciprocal (log10 转换)
    Step 5: VEC MUL
    """
    # Step 1: Reduce MAX
    max_val = reduce_execute(ReduceOp.MAX, logits)
    max_scalar = np.float16(max_val[0])

    # Step 2: 减去最大值 + LUT EXP
    shifted = (logits.astype(np.float32) - float(max_scalar)).astype(np.float16)
    exp_table, exp_min, exp_max = make_exp_table(256)
    pllu.lut.load_table(exp_table, exp_min, exp_max)
    exp_vals = pllu.lut.lookup(shifted)

    # Step 3: Reduce SUM
    sum_val = reduce_execute(ReduceOp.SUM, exp_vals)
    sum_scalar = np.float16(sum_val[0])

    # Step 4: LUT Reciprocal (需要 log10 转换)
    recip_table, recip_min, recip_max = make_reciprocal_table(256)
    sum_log10 = np.float16(np.log10(float(sum_scalar)))
    pllu.lut.load_table(recip_table, recip_min, recip_max)
    inv_sum = pllu.lut.lookup(np.array([sum_log10], dtype=np.float16))

    # Step 5: VEC MUL
    inv_sum_broadcast = np.full(8, inv_sum[0], dtype=np.float16)
    result = vec_execute(VecOp.MUL, exp_vals, inv_sum_broadcast)
    return result


# =====================================================================
# 1-5: 纯数值/参考测试 (无微程序)
# =====================================================================

class TestSoftmaxNumerical:
    """softmax 数值行为测试"""

    def test_softmax_uniform_scores(self):
        """相等分数 -> 均匀权重分布"""
        scores = np.array([1.0, 1.0, 1.0, 1.0], dtype=np.float32)
        weights = softmax_fp32(scores)
        expected = np.full(4, 0.25, dtype=np.float32)
        np.testing.assert_allclose(weights, expected, atol=1e-6,
                                   err_msg="相等分数应产生均匀分布")

    def test_softmax_single_dominant(self):
        """一个极大分数 -> 近似 one-hot 分布"""
        scores = np.array([10.0, 0.0, 0.0, 0.0], dtype=np.float32)
        weights = softmax_fp32(scores)
        # exp(10) >> exp(0), 所以 weight[0] 接近 1
        assert float(weights[0]) > 0.999, (
            f"极大分数应主导 softmax, 实际 weight[0]={weights[0]}")
        for i in range(1, 4):
            assert float(weights[i]) < 0.001, (
                f"非主导分数的权重应接近 0, 实际 weight[{i}]={weights[i]}")

    def test_softmax_negative_scores(self):
        """全负分数 -> 仍然是有效概率分布"""
        scores = np.array([-3.0, -5.0, -1.0, -7.0], dtype=np.float32)
        weights = softmax_fp32(scores)
        # 基本性质: 和为 1, 全部非负
        assert abs(np.sum(weights) - 1.0) < 1e-5, (
            f"softmax 权重之和应为 1, 实际 {np.sum(weights)}")
        assert np.all(weights >= 0), "softmax 权重应全部非负"
        # 最大分数(-1)应有最大权重
        assert np.argmax(weights) == 2, (
            f"分数 -1 (index 2) 应有最大权重, 实际 argmax={np.argmax(weights)}")

    def test_softmax_all_same_large(self):
        """所有分数相同且很大 -> 均匀分布 (数值稳定性)"""
        large_val = 100.0
        scores = np.full(8, large_val, dtype=np.float32)
        weights = softmax_fp32(scores)
        expected = np.full(8, 1.0 / 8, dtype=np.float32)
        np.testing.assert_allclose(weights, expected, atol=1e-5,
                                   err_msg="相同大值分数应产生均匀分布")
        # 确保无 NaN/Inf
        assert np.all(np.isfinite(weights)), "大值 softmax 不应产生 NaN/Inf"

    def test_attention_orthogonal_qk(self):
        """Q 与所有 K 正交 -> 所有点积为 0 -> 均匀 attention"""
        # Q 仅在第 0 维非零, K 各行仅在第 1-4 维非零 -> 正交
        Q = np.zeros(HEAD_DIM, dtype=np.float16)
        Q[0] = 1.0
        K = np.zeros((SEQ_LEN, HEAD_DIM), dtype=np.float16)
        for t in range(SEQ_LEN):
            K[t, t + 1] = 1.0  # K[0]在dim1, K[1]在dim2, ...

        scores = Q.astype(np.float32) @ K.astype(np.float32).T
        np.testing.assert_allclose(scores, np.zeros(SEQ_LEN), atol=1e-6,
                                   err_msg="正交 Q 和 K 应产生全零 scores")

        weights = softmax_fp32(scores / np.sqrt(HEAD_DIM))
        expected = np.full(SEQ_LEN, 1.0 / SEQ_LEN, dtype=np.float32)
        np.testing.assert_allclose(weights, expected, atol=1e-5,
                                   err_msg="正交 Q/K 应产生均匀 attention 权重")

        # 进一步验证: output = 均匀加权的 V
        rng = np.random.default_rng(100)
        V = rng.standard_normal((SEQ_LEN, HEAD_DIM)).astype(np.float16)
        output = (weights @ V.astype(np.float32)).astype(np.float16)
        expected_output = np.mean(V.astype(np.float32), axis=0).astype(np.float16)
        np.testing.assert_allclose(output.astype(float), expected_output.astype(float),
                                   atol=0.01, err_msg="正交 attention 输出应为 V 均值")


# =====================================================================
# 6-10: 硬件在环测试 (使用 Pllu + 微程序)
# =====================================================================

class TestAttentionHardware:
    """使用 Pllu 微程序的硬件在环 attention 测试"""

    def test_attention_seq_len_1(self):
        """seq_len=1: 单行 K/V, attention 输出应等于 V[0]"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(301)

        Q = rng.standard_normal(HEAD_DIM).astype(np.float16)
        K = rng.standard_normal((1, HEAD_DIM)).astype(np.float16)
        V = rng.standard_normal((1, HEAD_DIM)).astype(np.float16)

        output, output_ref = _run_sdpa(pllu, Q, K, V, seq_len=1)

        # seq_len=1 时 softmax([x]) = [1.0], 所以 output = 1.0 * V[0] = V[0]
        np.testing.assert_allclose(
            output_ref.astype(float), V[0].astype(float), atol=1e-3,
            err_msg="seq_len=1 参考输出应等于 V[0]")
        sim = cosine_similarity(output, V[0])
        assert sim > 0.98, (
            f"seq_len=1 输出应近似 V[0], cosine_sim={sim:.4f}")
        np.testing.assert_allclose(
            output.astype(float), output_ref.astype(float),
            rtol=0.05, atol=0.05,
            err_msg="seq_len=1 attention 输出不匹配参考")

    def test_attention_seq_len_2(self):
        """seq_len=2: 两位置 attention"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(302)

        Q = rng.standard_normal(HEAD_DIM).astype(np.float16)
        K = rng.standard_normal((2, HEAD_DIM)).astype(np.float16)
        V = rng.standard_normal((2, HEAD_DIM)).astype(np.float16)

        output, output_ref = _run_sdpa(pllu, Q, K, V, seq_len=2)

        sim = cosine_similarity(output, output_ref)
        assert sim > 0.99, (
            f"seq_len=2 attention cosine_sim={sim:.4f}")
        np.testing.assert_allclose(
            output.astype(float), output_ref.astype(float),
            rtol=0.05, atol=0.05,
            err_msg="seq_len=2 attention 输出不匹配参考")

    @pytest.mark.parametrize("seed", [1001, 2002, 3003, 4004, 5005])
    def test_attention_random_seeds_5rounds(self, seed):
        """随机种子压力测试: 5 轮不同随机数据, 全部通过 cos_sim > 0.99"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(seed)

        Q = rng.standard_normal(HEAD_DIM).astype(np.float16)
        K = rng.standard_normal((SEQ_LEN, HEAD_DIM)).astype(np.float16)
        V = rng.standard_normal((SEQ_LEN, HEAD_DIM)).astype(np.float16)

        output, output_ref = _run_sdpa(pllu, Q, K, V, seq_len=SEQ_LEN)

        sim = cosine_similarity(output, output_ref)
        assert sim > 0.99, (
            f"seed={seed} attention cosine_sim={sim:.4f}")

    def test_attention_large_head_values(self):
        """大值 Q/K (接近 +/-10): 验证 MAC 和 softmax 无溢出"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(601)

        # Q/K 值在 [-10, 10] 范围
        Q = (rng.uniform(-10, 10, HEAD_DIM)).astype(np.float16)
        K = (rng.uniform(-10, 10, (SEQ_LEN, HEAD_DIM))).astype(np.float16)
        V = (rng.uniform(-1, 1, (SEQ_LEN, HEAD_DIM))).astype(np.float16)

        output, output_ref = _run_sdpa(pllu, Q, K, V, seq_len=SEQ_LEN)

        # 验证: 无 NaN/Inf
        assert np.all(np.isfinite(output)), (
            f"大值输入产生了 NaN/Inf: {output}")
        sim = cosine_similarity(output, output_ref)
        assert sim > 0.95, (
            f"大值 attention cosine_sim={sim:.4f}")

    def test_attention_small_head_values(self):
        """小值 Q/K (接近 +/-0.01): 验证低精度下仍有合理输出"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(602)

        # Q/K 值在 [-0.01, 0.01] 范围 — 点积非常小, 接近 0
        Q = (rng.uniform(-0.01, 0.01, HEAD_DIM)).astype(np.float16)
        K = (rng.uniform(-0.01, 0.01, (SEQ_LEN, HEAD_DIM))).astype(np.float16)
        V = (rng.standard_normal((SEQ_LEN, HEAD_DIM)) * 0.5).astype(np.float16)

        output, output_ref = _run_sdpa(pllu, Q, K, V, seq_len=SEQ_LEN)

        # 小值点积 -> scores 全接近 0 -> softmax 接近均匀 -> output 接近 V 均值
        assert np.all(np.isfinite(output)), (
            f"小值输入产生了 NaN/Inf: {output}")
        # 允许更宽松的容差, 因为 FP16 在极小值时精度有限
        sim = cosine_similarity(output, output_ref)
        assert sim > 0.90, (
            f"小值 attention cosine_sim={sim:.4f}")


# =====================================================================
# 11-14: Online Softmax 链测试
# =====================================================================

class TestOnlineSoftmax:
    """使用 sim 模块直接测试 Online Softmax 5 步级联"""

    def test_online_softmax_uniform_logits(self):
        """全相同 logits -> 均匀权重"""
        pllu = Pllu(pllu_id=0)
        logits = np.full(8, 2.0, dtype=np.float16)

        result = _run_online_softmax(pllu, logits)

        # 期望均匀分布: 每个 = 1/8 = 0.125
        expected = np.full(8, 0.125, dtype=np.float16)
        np.testing.assert_allclose(
            result.astype(float), expected.astype(float), atol=0.02,
            err_msg="相同 logits 应产生均匀 softmax 分布")
        # 和接近 1.0
        total = np.sum(result.astype(np.float32))
        assert abs(total - 1.0) < 0.05, (
            f"softmax 权重之和={total:.4f}, 应接近 1.0")

    def test_online_softmax_two_peaks(self):
        """两个主导 logits, 其余很小"""
        pllu = Pllu(pllu_id=0)
        # logits[0] 和 logits[4] 很大, 其余很小
        logits = np.array([-10, -10, -10, -10, -10, -10, -10, -10],
                          dtype=np.float16)
        logits[0] = np.float16(5.0)
        logits[4] = np.float16(5.0)

        result = _run_online_softmax(pllu, logits)

        # 两个峰值应各占约 0.5, 其余接近 0
        assert float(result[0]) > 0.4, (
            f"peak[0] 应 > 0.4, 实际 {result[0]}")
        assert float(result[4]) > 0.4, (
            f"peak[4] 应 > 0.4, 实际 {result[4]}")
        # 两个峰值应近似相等
        np.testing.assert_allclose(
            float(result[0]), float(result[4]), atol=0.05,
            err_msg="两个相同峰值的权重应近似相等")
        # 非峰值元素应接近 0
        for i in [1, 2, 3, 5, 6, 7]:
            assert float(result[i]) < 0.01, (
                f"非峰值 result[{i}]={result[i]}, 应接近 0")

    def test_online_softmax_all_negative(self):
        """全负 logits -> 仍是有效概率分布"""
        pllu = Pllu(pllu_id=0)
        logits = np.array([-1.0, -2.0, -3.0, -4.0, -5.0, -6.0, -7.0, -8.0],
                          dtype=np.float16)

        result = _run_online_softmax(pllu, logits)

        # 基本性质
        assert np.all(result >= 0), f"权重应非负: {result}"
        total = np.sum(result.astype(np.float32))
        assert abs(total - 1.0) < 0.05, (
            f"softmax 权重之和={total:.4f}, 应接近 1.0")
        # 最大 logit (-1, index 0) 应有最大权重
        assert np.argmax(result) == 0, (
            f"logit -1 (index 0) 应有最大权重, 实际 argmax={np.argmax(result)}")

        # 与参考值比较
        ref = softmax_fp32(logits.astype(np.float32))
        max_err = np.max(np.abs(result.astype(np.float32) - ref.astype(np.float32)))
        assert max_err < 0.02, (
            f"与参考 softmax 最大误差={max_err:.4f}")

    def test_online_softmax_single_element(self):
        """单元素 softmax: 结果应为 1.0"""
        pllu = Pllu(pllu_id=0)
        # 用 8 元素数组但只关注第一个 (模拟 seq_len=1 场景)
        # 一个很大, 其余极小 -> 第一个几乎为 1.0
        logits = np.array([3.0, -100, -100, -100, -100, -100, -100, -100],
                          dtype=np.float16)

        result = _run_online_softmax(pllu, logits)

        # 第一个元素应接近 1.0
        assert float(result[0]) > 0.99, (
            f"主导元素应接近 1.0, 实际 {result[0]}")
        # 其余接近 0
        for i in range(1, 8):
            assert float(result[i]) < 0.001, (
                f"result[{i}]={result[i]}, 应接近 0")


# =====================================================================
# 15: 多 PLLU 测试
# =====================================================================

def test_multi_pllu_qk_dot_product():
    """4 个 PLLU (Tile 2x2) 各自计算不同 Q·K^T, 验证独立性和正确性"""
    tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
    tile.write_pllu_ids()

    rng = np.random.default_rng(999)
    num_pllus = 4

    # 为每个 PLLU 生成不同的 Q 和 K
    Q_list = [rng.standard_normal(HEAD_DIM).astype(np.float16) for _ in range(num_pllus)]
    K_list = [rng.standard_normal((SEQ_LEN, HEAD_DIM)).astype(np.float16)
              for _ in range(num_pllus)]

    # 计算参考 scores
    ref_scores_list = []
    for i in range(num_pllus):
        ref = (K_list[i].astype(np.float32) @ Q_list[i].astype(np.float32)).astype(np.float16)
        # K_padded (8x8) @ Q -> (8,), 前 SEQ_LEN 个有效
        K_padded = np.zeros((8, 8), dtype=np.float32)
        K_padded[:SEQ_LEN, :] = K_list[i].astype(np.float32)
        ref_full = (K_padded @ Q_list[i].astype(np.float32)).astype(np.float16)
        ref_scores_list.append(ref_full)

    # 写入各 PLLU 的 L1 并加载程序
    prog = [
        encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),          # FP16
        encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),
        encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
        encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),
        encode(Instruction(Opcode.HALT)),
    ]

    for i, pllu in enumerate(tile.pllus):
        K_padded = np.zeros((8, 8), dtype=np.float16)
        K_padded[:SEQ_LEN, :] = K_list[i]
        pllu.l1.write_block(0x000, K_padded.tobytes())
        pllu.l1.write_block(0x100, Q_list[i].tobytes())

    tile.load_program(prog)
    tile.run(max_cycles=10000)

    # 验证每个 PLLU 的输出 scores
    for i, pllu in enumerate(tile.pllus):
        raw_scores = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)

        # 与参考比较 (前 SEQ_LEN 个元素)
        np.testing.assert_allclose(
            raw_scores[:SEQ_LEN].astype(float),
            ref_scores_list[i][:SEQ_LEN].astype(float),
            rtol=0.02, atol=0.02,
            err_msg=f"PLLU {i} 的 Q·K^T scores 不匹配参考")

    # 验证独立性: 不同 PLLU 的 scores 应不同
    scores_all = [np.frombuffer(p.l1.read_block(0x100, 16), dtype=np.float16)[:SEQ_LEN]
                  for p in tile.pllus]
    for i in range(num_pllus):
        for j in range(i + 1, num_pllus):
            # 随机数据下 scores 几乎不可能完全相同
            assert not np.allclose(
                scores_all[i].astype(float), scores_all[j].astype(float), atol=1e-3), (
                f"PLLU {i} 和 PLLU {j} 的 scores 不应相同 (独立性检查)")
