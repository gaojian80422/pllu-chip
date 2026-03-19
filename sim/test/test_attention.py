"""单头 scaled dot-product attention 测试

验证 output = softmax(Q @ K^T / sqrt(d)) @ V
- head_dim=8, seq_len=4, 单 PLLU
- Phase 1 (微程序): MAC 计算 Q·K^T → scores
- Phase 2 (Python):  读 scores, 除 sqrt(d), softmax, 写 weights 回 L1
- Phase 3 (微程序): VEC SCALE + VEC ADD 计算 weights @ V
"""
import numpy as np
import pytest
from sim.pllu import Pllu
from sim.isa import Opcode, Instruction, encode
from sim.tile import Tile


def cosine_similarity(a, b):
    a, b = a.flatten().astype(float), b.flatten().astype(float)
    return np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-10)


def softmax_fp32(x):
    """数值稳定 softmax (FP32 精度)"""
    x = x.astype(np.float32)
    x -= np.max(x)
    e = np.exp(x)
    return e / np.sum(e)


class TestAttention:
    """单头 scaled dot-product attention"""

    # --- 地址布局 (字节地址, 计算侧) ---
    # 0x000-0x07F  K_padded 权重矩阵 (8×8 FP16 = 128B, 前4行=K, 后4行=0)
    # 0x100-0x10F  Q 向量 (8 FP16 = 16B), MAC 后被 scores 覆盖
    # 0x200-0x23F  V 矩阵 (4×8 FP16 = 64B, 每行16B对齐)
    # 0x400-0x43F  attention weights (4 个标量, 每个占16B对齐, 仅[0]有效)
    # 0x500-0x50F  output 累加器 (8 FP16 = 16B)
    # 0x600-0x60F  临时 SCALE 结果 (8 FP16 = 16B)

    HEAD_DIM = 8
    SEQ_LEN = 4

    def _make_phase1_program(self):
        """Phase 1 微程序: MAC 计算 K_padded @ Q → scores

        K_padded (8×8) @ Q (8,) → (8,) 其中前4个元素 = Q·K[t]
        MAC_START 将结果写回 input_addr (0x100)
        """
        return [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),  # R1 = weight addr slot
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),  # R2 = input addr slot
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),  # k=1
            encode(Instruction(Opcode.HALT)),
        ]

    def _make_phase3_program(self):
        """Phase 3 微程序: weighted sum of V

        for t in 0..3:
            temp = V[t] * weight[t]     (VEC SCALE: 广播 weight 标量)
            output += temp              (VEC ADD)
        使用 LOOP_START/LOOP_END 硬件循环
        """
        # 寄存器分配:
        #   R1 = V 行地址 slot (初始 0x200/16=32, 每次+1)
        #   R2 = weight 地址 slot (初始 0x400/16=64, 每次+1)
        #   R3 = output 累加器 slot (0x500/16=80, 固定)
        #   R4 = temp SCALE 结果 slot (0x600/16=96, 固定)
        #   R5 = 1 (步进常数)
        return [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x200 // 16)),  # R1 = V base
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x400 // 16)),  # R2 = weights base
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x500 // 16)),  # R3 = output
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x600 // 16)),  # R4 = temp
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=1)),            # R5 = step

            # 循环4次
            encode(Instruction(Opcode.LOOP_START, imm=self.SEQ_LEN)),
            # VEC SCALE: temp = V[t] * weight[t][0]
            encode(Instruction(Opcode.VEC_OP, dst=4, src1=1, src2=2, imm=14)),  # SCALE=14
            # VEC ADD: output += temp
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=3, src2=4, imm=0)),   # ADD=0
            # 步进
            encode(Instruction(Opcode.ADD_R, dst=1, src1=1, src2=5)),  # R1 += 1
            encode(Instruction(Opcode.ADD_R, dst=2, src1=2, src2=5)),  # R2 += 1
            encode(Instruction(Opcode.LOOP_END)),

            encode(Instruction(Opcode.HALT)),
        ]

    def test_attention_sdpa(self):
        """完整 scaled dot-product attention 流程验证

        output = softmax(Q @ K^T / sqrt(d)) @ V
        """
        pllu = Pllu(pllu_id=0)
        np.random.seed(2024)

        # --- 生成测试数据 ---
        Q = np.random.randn(self.HEAD_DIM).astype(np.float16)
        K = np.random.randn(self.SEQ_LEN, self.HEAD_DIM).astype(np.float16)
        V = np.random.randn(self.SEQ_LEN, self.HEAD_DIM).astype(np.float16)

        # --- NumPy 参考计算 ---
        scores_ref = (Q.astype(np.float32) @ K.astype(np.float32).T) / np.sqrt(self.HEAD_DIM)
        weights_ref = softmax_fp32(scores_ref)
        output_ref = (weights_ref @ V.astype(np.float32)).astype(np.float16)

        # --- Phase 1: MAC 计算 Q·K^T ---
        # K_padded: 前4行=K, 后4行=0, 这样 K_padded @ Q 的前4个结果 = scores
        K_padded = np.zeros((8, 8), dtype=np.float16)
        K_padded[:self.SEQ_LEN, :] = K

        pllu.l1.write_block(0x000, K_padded.tobytes())   # 权重
        pllu.l1.write_block(0x100, Q.tobytes())           # 输入 (MAC后被覆盖)

        pllu.sequencer.load_program(self._make_phase1_program())
        pllu.sequencer.run()

        # 读取 MAC 输出 (scores, 未 scale)
        raw_scores = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        scores = raw_scores[:self.SEQ_LEN]

        # 验证 Phase 1: 点积正确性
        raw_scores_ref = (K_padded.astype(np.float32) @ Q.astype(np.float32)).astype(np.float16)
        np.testing.assert_allclose(
            raw_scores.astype(float), raw_scores_ref.astype(float),
            rtol=1e-2, atol=1e-2,
            err_msg="Phase 1 MAC scores 不匹配"
        )

        # --- Phase 2: Python 计算 softmax ---
        # scale by 1/sqrt(d)
        scores_scaled = scores.astype(np.float32) / np.sqrt(self.HEAD_DIM)
        weights = softmax_fp32(scores_scaled).astype(np.float16)

        # 写 V 矩阵到 L1 (每行16B对齐, 紧密排列)
        for t in range(self.SEQ_LEN):
            pllu.l1.write_block(0x200 + t * 16, V[t].tobytes())

        # 写 attention weights 到 L1, 每个标量占一个16B slot
        # VEC SCALE 使用 b[0] 广播, 所以只需 weight 在 slot 的第一个 FP16 位置
        for t in range(self.SEQ_LEN):
            weight_block = np.zeros(8, dtype=np.float16)
            weight_block[0] = weights[t]
            pllu.l1.write_block(0x400 + t * 16, weight_block.tobytes())

        # 初始化 output 累加器为零
        pllu.l1.write_block(0x500, np.zeros(8, dtype=np.float16).tobytes())
        # 初始化 temp 区域为零
        pllu.l1.write_block(0x600, np.zeros(8, dtype=np.float16).tobytes())

        # --- Phase 3: 微程序计算 weights @ V ---
        pllu.sequencer.reset()
        pllu.sequencer.load_program(self._make_phase3_program())
        pllu.sequencer.run()

        # 读取最终输出
        output = np.frombuffer(pllu.l1.read_block(0x500, 16), dtype=np.float16)

        # --- 验证 ---
        sim = cosine_similarity(output, output_ref)
        assert sim > 0.99, (
            f"Attention output cosine_sim={sim:.4f}\n"
            f"  output={output}\n"
            f"  expected={output_ref}"
        )
        np.testing.assert_allclose(
            output.astype(float), output_ref.astype(float),
            rtol=0.05, atol=0.05,
            err_msg="Attention output 超出容差"
        )

    def test_attention_identity_v(self):
        """V=单位子矩阵时, output ≈ attention weights (验证权重传播)"""
        pllu = Pllu(pllu_id=0)

        Q = np.ones(self.HEAD_DIM, dtype=np.float16) * 0.5
        # 所有 K 行相同 → uniform attention weights
        K = np.ones((self.SEQ_LEN, self.HEAD_DIM), dtype=np.float16) * 0.25
        # V = 每行是独特的单位向量方向 (前4个维度)
        V = np.zeros((self.SEQ_LEN, self.HEAD_DIM), dtype=np.float16)
        for t in range(self.SEQ_LEN):
            V[t, t] = 1.0

        # 参考: 因为 K 行全同, softmax 权重 = uniform = [0.25, 0.25, 0.25, 0.25]
        # output = 0.25 * V[0] + 0.25 * V[1] + 0.25 * V[2] + 0.25 * V[3]
        #        = [0.25, 0.25, 0.25, 0.25, 0, 0, 0, 0]
        scores_ref = Q.astype(np.float32) @ K.astype(np.float32).T / np.sqrt(self.HEAD_DIM)
        weights_ref = softmax_fp32(scores_ref)
        output_ref = (weights_ref @ V.astype(np.float32)).astype(np.float16)

        # Phase 1: MAC scores
        K_padded = np.zeros((8, 8), dtype=np.float16)
        K_padded[:self.SEQ_LEN, :] = K
        pllu.l1.write_block(0x000, K_padded.tobytes())
        pllu.l1.write_block(0x100, Q.tobytes())

        pllu.sequencer.load_program(self._make_phase1_program())
        pllu.sequencer.run()

        # Phase 2: Python softmax
        raw_scores = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        scores = raw_scores[:self.SEQ_LEN]
        scores_scaled = scores.astype(np.float32) / np.sqrt(self.HEAD_DIM)
        weights = softmax_fp32(scores_scaled).astype(np.float16)

        # 验证 uniform weights
        np.testing.assert_allclose(
            weights.astype(float),
            np.full(self.SEQ_LEN, 0.25, dtype=float),
            atol=0.01,
            err_msg="Uniform K 应产生 uniform attention weights"
        )

        # Phase 3: weighted V sum
        for t in range(self.SEQ_LEN):
            pllu.l1.write_block(0x200 + t * 16, V[t].tobytes())
        for t in range(self.SEQ_LEN):
            weight_block = np.zeros(8, dtype=np.float16)
            weight_block[0] = weights[t]
            pllu.l1.write_block(0x400 + t * 16, weight_block.tobytes())
        pllu.l1.write_block(0x500, np.zeros(8, dtype=np.float16).tobytes())
        pllu.l1.write_block(0x600, np.zeros(8, dtype=np.float16).tobytes())

        pllu.sequencer.reset()
        pllu.sequencer.load_program(self._make_phase3_program())
        pllu.sequencer.run()

        output = np.frombuffer(pllu.l1.read_block(0x500, 16), dtype=np.float16)

        np.testing.assert_allclose(
            output.astype(float), output_ref.astype(float),
            rtol=0.02, atol=0.02,
            err_msg="Identity-V attention output 不匹配"
        )

    def test_attention_causal_peek(self):
        """因果 attention (只看第一个位置): 验证单 K 行点积

        Q 只关注 K[0] (其他 K 行的 score 极小),
        output ≈ V[0]
        """
        pllu = Pllu(pllu_id=0)

        Q = np.array([1, 0, 0, 0, 0, 0, 0, 0], dtype=np.float16)
        K = np.zeros((self.SEQ_LEN, self.HEAD_DIM), dtype=np.float16)
        K[0, 0] = 12.0  # Q·K[0] = 12 → 除以 sqrt(8) ≈ 4.24 → weight[0] ≈ 0.96
        K[1, 1] = 0.01   # Q·K[1] ≈ 0   → score 小
        K[2, 2] = 0.01
        K[3, 3] = 0.01

        V = np.random.RandomState(99).randn(self.SEQ_LEN, self.HEAD_DIM).astype(np.float16)

        # 参考: score[0] >> others → weight[0] ≈ 1 → output ≈ V[0]
        scores_ref = Q.astype(np.float32) @ K.astype(np.float32).T / np.sqrt(self.HEAD_DIM)
        weights_ref = softmax_fp32(scores_ref)
        output_ref = (weights_ref @ V.astype(np.float32)).astype(np.float16)

        # Phase 1
        K_padded = np.zeros((8, 8), dtype=np.float16)
        K_padded[:self.SEQ_LEN, :] = K
        pllu.l1.write_block(0x000, K_padded.tobytes())
        pllu.l1.write_block(0x100, Q.tobytes())

        pllu.sequencer.load_program(self._make_phase1_program())
        pllu.sequencer.run()

        # Phase 2
        raw_scores = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        scores = raw_scores[:self.SEQ_LEN]
        scores_scaled = scores.astype(np.float32) / np.sqrt(self.HEAD_DIM)
        weights = softmax_fp32(scores_scaled).astype(np.float16)

        # 验证: weight[0] 应该远大于其他
        assert float(weights[0]) > 0.9, (
            f"Q·K[0] 应主导 attention, 但 weight[0]={weights[0]}"
        )

        # Phase 3
        for t in range(self.SEQ_LEN):
            pllu.l1.write_block(0x200 + t * 16, V[t].tobytes())
        for t in range(self.SEQ_LEN):
            weight_block = np.zeros(8, dtype=np.float16)
            weight_block[0] = weights[t]
            pllu.l1.write_block(0x400 + t * 16, weight_block.tobytes())
        pllu.l1.write_block(0x500, np.zeros(8, dtype=np.float16).tobytes())
        pllu.l1.write_block(0x600, np.zeros(8, dtype=np.float16).tobytes())

        pllu.sequencer.reset()
        pllu.sequencer.load_program(self._make_phase3_program())
        pllu.sequencer.run()

        output = np.frombuffer(pllu.l1.read_block(0x500, 16), dtype=np.float16)

        # output ≈ V[0] (因为 weight[0] ≈ 1)
        sim = cosine_similarity(output, V[0])
        assert sim > 0.98, (
            f"Causal attention output 应近似 V[0], cosine_sim={sim:.4f}"
        )
        np.testing.assert_allclose(
            output.astype(float), output_ref.astype(float),
            rtol=0.05, atol=0.05,
            err_msg="Causal attention output 不匹配参考"
        )


def test_gqa_conditional_kv_write():
    """GQA: 仅 pllu_id%4==0 的 PLLU 写 KV Cache 到 DRAM"""
    tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
    tile.write_pllu_ids()

    kv_base = 0x1000
    tile.set_dma_bases(kv=kv_base)

    # 数据写到 DMA 侧 (L1→DRAM 读 DMA 侧)
    for i, pllu in enumerate(tile.pllus):
        kv_data = np.full(8, i + 1, dtype=np.float16)
        pllu.l1.write_block(0, kv_data.tobytes(), is_dma=True)

    # 微程序 (9 条, 索引 0-8):
    #   0: LOAD_IMM R3, 3          # 掩码
    #   1: AND_R R4, R1, R3        # R4 = pllu_id & 3
    #   2: CMP_R R5, R4, R0, EQ   # R5 = (R4==0) ? 1 : 0
    #   3: BRANCH_IF R5, +2        # taken → PC=5 (LOAD_IMM R6)
    #   4: BRANCH +4               # → PC=8 (HALT)
    #   5: LOAD_IMM R6, 0          # src slot
    #   6: LOAD_IMM R7, 0          # dst offset
    #   7: DMA_REQ                  # L1→DRAM
    #   8: HALT
    prog = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=3)),          # 0
        encode(Instruction(Opcode.AND_R, dst=4, src1=1, src2=3)),    # 1
        encode(Instruction(Opcode.CMP_R, dst=5, src1=4, src2=0, imm=1)),  # 2
        encode(Instruction(Opcode.BRANCH_IF, src1=5, imm=2)),        # 3
        encode(Instruction(Opcode.BRANCH, imm=4)),                   # 4
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0)),          # 5
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=0)),          # 6
        encode(Instruction(Opcode.DMA_REQ, src1=6, src2=7,
                           imm=1 | (1 << 10) | (1 << 12))),         # 7
        encode(Instruction(Opcode.HALT)),                            # 8
    ]

    tile.load_program(prog)
    tile.run(max_cycles=10000)

    # 验证: 只有 PLLU 0 写了 DRAM
    kv_written = np.frombuffer(tile.dram_read_block(kv_base, 16), dtype=np.float16)
    assert all(v == np.float16(1.0) for v in kv_written), (
        f"KV 应为 PLLU 0 的值 (1.0), got {kv_written}")

    kv_rest = np.frombuffer(tile.dram_read_block(kv_base + 16, 48), dtype=np.float16)
    assert all(v == 0 for v in kv_rest), (
        f"PLLU 1-3 不应写 DRAM, got {kv_rest}")
