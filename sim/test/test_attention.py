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


from sim.test.test_utils import cosine_similarity, softmax_fp32

pytestmark = pytest.mark.smoke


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
        rng = np.random.default_rng(2024)

        # --- 生成测试数据 ---
        Q = rng.standard_normal(self.HEAD_DIM).astype(np.float16)
        K = rng.standard_normal((self.SEQ_LEN, self.HEAD_DIM)).astype(np.float16)
        V = rng.standard_normal((self.SEQ_LEN, self.HEAD_DIM)).astype(np.float16)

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

        V = np.random.default_rng(99).standard_normal((self.SEQ_LEN, self.HEAD_DIM)).astype(np.float16)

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


def test_rope_workflow():
    """RoPE: R2=position → L2 DMA cos/sin → VEC GATHER+MUL+SUB/ADD 旋转"""
    tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
    tile.write_pllu_ids()

    rng = np.random.default_rng(77)
    position = 42
    head_dim = 8
    half_dim = head_dim // 2

    freqs = 1.0 / (10000.0 ** (np.arange(0, half_dim) * 2.0 / head_dim))
    cos_vals = np.cos(position * freqs).astype(np.float16)
    sin_vals = np.sin(position * freqs).astype(np.float16)
    cos_full = np.repeat(cos_vals, 2).astype(np.float16)
    sin_full = np.repeat(sin_vals, 2).astype(np.float16)

    Q_vecs = [(rng.standard_normal(head_dim) * 0.5).astype(np.float16) for _ in range(4)]

    # L2 用低地址 (slot 512, 513) 以适配 14-bit 立即数
    ROPE_L2_BASE = 0x2000
    tile.l2.write_block(ROPE_L2_BASE, cos_full.tobytes())
    tile.l2.write_block(ROPE_L2_BASE + 16, sin_full.tobytes())

    # 旋转辅助向量
    swap_idx  = np.array([1, 0, 3, 2, 5, 4, 7, 6], dtype=np.float16)  # 奇偶交换索引
    even_mask = np.array([1, 0, 1, 0, 1, 0, 1, 0], dtype=np.float16)  # 偶数位置掩码
    odd_mask  = np.array([0, 1, 0, 1, 0, 1, 0, 1], dtype=np.float16)  # 奇数位置掩码

    tile.write_position(position)

    L2_COS_SLOT = ROPE_L2_BASE // 16   # 512
    L2_SIN_SLOT = (ROPE_L2_BASE + 16) // 16  # 513

    # L1 slot 分配 (DMA 侧预写, active_buf=0 时映射到 Buffer B)
    #   0  = Q
    #   12 = swap_idx
    #   13 = even_mask
    #   14 = odd_mask
    # DMA 加载 (也写到 Buffer B):
    #   1  = cos_full
    #   2  = sin_full
    # 计算临时 slot:
    #   3  = Q_rot = GATHER(Q, swap_idx)
    #   4  = t1 = Q * cos
    #   5  = t2 = Q_rot * sin
    #   6  = even_res = t1 - t2
    #   7  = odd_res  = t1 + t2
    #   8  = p1 = SELECT(even_res, even_mask)
    #   9  = p2 = SELECT(odd_res,  odd_mask)
    #   11 = result = p1 + p2
    for i, pllu in enumerate(tile.pllus):
        pllu.l1.write_block(0 * 16, Q_vecs[i].tobytes(), is_dma=True)
        pllu.l1.write_block(12 * 16, swap_idx.tobytes(),  is_dma=True)
        pllu.l1.write_block(13 * 16, even_mask.tobytes(), is_dma=True)
        pllu.l1.write_block(14 * 16, odd_mask.tobytes(),  is_dma=True)

    prog = [
        # DMA L2→L1: cos/sin → Buffer B (DMA 侧, active_buf=0)
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L2_COS_SLOT & 0x3FFF)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),
        encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                           imm=1 | (0 << 10) | (2 << 12))),
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L2_SIN_SLOT & 0x3FFF)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=2)),
        encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                           imm=1 | (0 << 10) | (2 << 12))),
        # SWAP: Buffer B → 计算侧 (Q/cos/sin/swap_idx/mask 全在计算侧)
        encode(Instruction(Opcode.SWAP_BUFFER)),

        # 寄存器初始化 (slot 地址)
        encode(Instruction(Opcode.LOAD_IMM, dst=3,  imm=0)),   # R3  = Q
        encode(Instruction(Opcode.LOAD_IMM, dst=4,  imm=12)),  # R4  = swap_idx
        encode(Instruction(Opcode.LOAD_IMM, dst=5,  imm=1)),   # R5  = cos
        encode(Instruction(Opcode.LOAD_IMM, dst=6,  imm=2)),   # R6  = sin
        encode(Instruction(Opcode.LOAD_IMM, dst=7,  imm=13)),  # R7  = even_mask
        encode(Instruction(Opcode.LOAD_IMM, dst=8,  imm=14)),  # R8  = odd_mask
        encode(Instruction(Opcode.LOAD_IMM, dst=9,  imm=3)),   # R9  = Q_rot
        encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=4)),   # R10 = t1
        encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=5)),   # R11 = t2
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=6)),   # R12 = even_res
        encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=7)),   # R13 = odd_res
        encode(Instruction(Opcode.LOAD_IMM, dst=14, imm=8)),   # R14 = p1
        encode(Instruction(Opcode.LOAD_IMM, dst=15, imm=11)),  # R15 = result

        # Q_rot = GATHER(Q, swap_idx)   → slot 3
        encode(Instruction(Opcode.VEC_OP, dst=9, src1=3, src2=4, imm=9)),
        # t1 = Q * cos                  → slot 4
        encode(Instruction(Opcode.VEC_OP, dst=10, src1=3, src2=5, imm=2)),
        # t2 = Q_rot * sin              → slot 5
        encode(Instruction(Opcode.VEC_OP, dst=11, src1=9, src2=6, imm=2)),
        # even_res = t1 - t2            → slot 6
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=10, src2=11, imm=1)),
        # odd_res = t1 + t2             → slot 7
        encode(Instruction(Opcode.VEC_OP, dst=13, src1=10, src2=11, imm=0)),
        # p1 = SELECT(even_res, even_mask) → slot 8 (偶数位置保留)
        encode(Instruction(Opcode.VEC_OP, dst=14, src1=12, src2=7, imm=8)),
        # p2 = SELECT(odd_res, odd_mask)   → slot 9 (奇数位置保留, 复用 Q_rot slot)
        encode(Instruction(Opcode.VEC_OP, dst=9,  src1=13, src2=8, imm=8)),
        # result = p1 + p2              → slot 11
        encode(Instruction(Opcode.VEC_OP, dst=15, src1=14, src2=9, imm=0)),

        encode(Instruction(Opcode.HALT)),
    ]

    tile.load_program(prog)
    tile.run(max_cycles=100_000)

    for i, pllu in enumerate(tile.pllus):
        result = np.frombuffer(pllu.l1.read_block(11 * 16, 16), dtype=np.float16)
        Q = Q_vecs[i].astype(np.float32)
        cos_f = cos_full.astype(np.float32)
        sin_f = sin_full.astype(np.float32)

        Q_ref = np.zeros_like(Q)
        for j in range(half_dim):
            Q_ref[2*j]   = Q[2*j]*cos_f[2*j]   - Q[2*j+1]*sin_f[2*j]
            Q_ref[2*j+1] = Q[2*j]*sin_f[2*j+1] + Q[2*j+1]*cos_f[2*j+1]
        Q_ref_fp16 = Q_ref.astype(np.float16)

        cos_sim = np.dot(result.astype(float), Q_ref_fp16.astype(float)) / (
            np.linalg.norm(result.astype(float)) * np.linalg.norm(Q_ref_fp16.astype(float)) + 1e-10)
        assert cos_sim > 0.95, (
            f"PLLU {pllu.pllu_id} RoPE cos_sim={cos_sim:.4f}")


def test_online_softmax_precision_chain():
    """Online Softmax 五步级联精度: Reduce(MAX)→LUT(EXP)→Reduce(SUM)→LUT(Reciprocal)→VEC(MUL)

    验证从 logits 到 softmax 权重的完整精度链。

    注意: make_reciprocal_table 使用对数间距, 其 range 是 [log10(x_min), log10(x_max)],
    查表前需先对输入取 log10 转换到对数域。
    """
    from sim.pllu import Pllu
    from sim.lut import make_exp_table, make_reciprocal_table
    from sim.reduce import reduce_execute, ReduceOp
    from sim.vec import vec_execute, VecOp

    rng = np.random.default_rng(55)
    pllu = Pllu(pllu_id=0)

    # 8 个 FP16 logits (包含正负值)
    logits = np.array([2.0, 1.0, 0.1, -1.0, 3.0, -2.0, 0.5, 1.5], dtype=np.float16)

    # Step 1: Reduce MAX
    max_val = reduce_execute(ReduceOp.MAX, logits)
    max_scalar = np.float16(max_val[0])

    # Step 2: Subtract max + LUT EXP
    shifted = (logits.astype(np.float32) - float(max_scalar)).astype(np.float16)
    exp_table, exp_min, exp_max = make_exp_table(256)
    pllu.lut.load_table(exp_table, exp_min, exp_max)
    exp_vals = pllu.lut.lookup(shifted)

    # Step 3: Reduce SUM
    sum_val = reduce_execute(ReduceOp.SUM, exp_vals)
    sum_scalar = np.float16(sum_val[0])

    # Step 4: LUT Reciprocal
    # make_reciprocal_table 使用对数间距: range 是 [log10(x_min), log10(x_max)]
    # 查表前需将 sum_scalar 转为 log10 域
    recip_table, recip_min, recip_max = make_reciprocal_table(256)
    sum_log10 = np.float16(np.log10(float(sum_scalar)))
    pllu.lut.load_table(recip_table, recip_min, recip_max)
    inv_sum = pllu.lut.lookup(np.array([sum_log10], dtype=np.float16))

    # Step 5: VEC MUL (exp_vals * inv_sum)
    inv_sum_broadcast = np.full(8, inv_sum[0], dtype=np.float16)
    softmax_result = vec_execute(VecOp.MUL, exp_vals, inv_sum_broadcast)

    # NumPy 参考 (FP64)
    logits_f64 = logits.astype(np.float64)
    ref = np.exp(logits_f64 - np.max(logits_f64))
    ref = ref / np.sum(ref)
    ref_fp16 = ref.astype(np.float16)

    # 验证: 最大绝对误差 < 0.01
    max_abs_err = np.max(np.abs(softmax_result.astype(np.float32) - ref_fp16.astype(np.float32)))
    assert max_abs_err < 0.01, (
        f"Softmax max_abs_err={max_abs_err:.6f}\n"
        f"  result={softmax_result}\n  ref={ref_fp16}")

    # 验证: 和接近 1.0
    total = np.sum(softmax_result.astype(np.float32))
    assert abs(total - 1.0) < 0.05, f"Softmax sum={total:.4f}, expected ~1.0"


def test_online_softmax_extreme_values():
    """Online Softmax 极端值: 大正数和大负数

    注意: make_reciprocal_table 使用对数间距, 查表前需先对输入取 log10。
    """
    from sim.pllu import Pllu
    from sim.lut import make_exp_table, make_reciprocal_table
    from sim.reduce import reduce_execute, ReduceOp
    from sim.vec import vec_execute, VecOp

    pllu = Pllu(pllu_id=0)

    # 极端 logits: 一个很大，其余很小 → softmax 应接近 one-hot
    logits = np.array([100.0, -100.0, -100.0, -100.0, -100.0, -100.0, -100.0, -100.0],
                      dtype=np.float16)
    # 注意: FP16 max = 65504, 100 没问题

    max_val = reduce_execute(ReduceOp.MAX, logits)
    max_scalar = np.float16(max_val[0])

    shifted = (logits.astype(np.float32) - float(max_scalar)).astype(np.float16)
    exp_table, exp_min, exp_max = make_exp_table(256)
    pllu.lut.load_table(exp_table, exp_min, exp_max)
    exp_vals = pllu.lut.lookup(shifted)

    sum_val = reduce_execute(ReduceOp.SUM, exp_vals)
    sum_scalar = np.float16(sum_val[0])

    # make_reciprocal_table 使用对数间距, 查表前需将 sum_scalar 转为 log10 域
    recip_table, recip_min, recip_max = make_reciprocal_table(256)
    sum_log10 = np.float16(np.log10(float(sum_scalar)))
    pllu.lut.load_table(recip_table, recip_min, recip_max)
    inv_sum = pllu.lut.lookup(np.array([sum_log10], dtype=np.float16))

    inv_sum_broadcast = np.full(8, inv_sum[0], dtype=np.float16)
    softmax_result = vec_execute(VecOp.MUL, exp_vals, inv_sum_broadcast)

    # 第一个元素应接近 1.0，其余接近 0.0
    assert float(softmax_result[0]) > 0.9, f"Expected ~1.0, got {softmax_result[0]}"
    for i in range(1, 8):
        assert float(softmax_result[i]) < 0.01, f"Expected ~0.0, got {softmax_result[i]}"


# === T71, T72: Attention 边界测试 ===

def test_attention_all_zero_q():
    """T71: 全零Q向量→softmax应产生均匀分布的attention权重"""
    HEAD_DIM = 8
    SEQ_LEN = 4

    Q = np.zeros(HEAD_DIM, dtype=np.float16)
    K = np.random.default_rng(42).standard_normal((SEQ_LEN, HEAD_DIM)).astype(np.float16)

    # Q=0 → Q·K[t] = 0 对所有t → scores全为0
    scores = Q.astype(np.float32) @ K.astype(np.float32).T
    np.testing.assert_allclose(scores, np.zeros(SEQ_LEN), atol=1e-6,
                               err_msg="全零Q应产生全零scores")

    # scores全为0 → softmax = uniform
    weights = softmax_fp32(scores / np.sqrt(HEAD_DIM))
    expected_uniform = np.full(SEQ_LEN, 1.0 / SEQ_LEN)
    np.testing.assert_allclose(weights, expected_uniform, atol=0.01,
                               err_msg="全零scores的softmax应为均匀分布")


def test_attention_extreme_qkt():
    """T72: 极大QK^T值的数值稳定性, 验证softmax不产生NaN/Inf"""
    HEAD_DIM = 8
    SEQ_LEN = 4

    # 构造极端Q和K使得QK^T值很大
    Q = np.full(HEAD_DIM, 10.0, dtype=np.float16)
    K = np.zeros((SEQ_LEN, HEAD_DIM), dtype=np.float16)
    K[0] = np.full(HEAD_DIM, 10.0, dtype=np.float16)   # Q·K[0] = 800
    K[1] = np.full(HEAD_DIM, -10.0, dtype=np.float16)  # Q·K[1] = -800
    K[2] = np.full(HEAD_DIM, 5.0, dtype=np.float16)    # Q·K[2] = 400
    K[3] = np.zeros(HEAD_DIM, dtype=np.float16)         # Q·K[3] = 0

    scores = Q.astype(np.float32) @ K.astype(np.float32).T / np.sqrt(HEAD_DIM)
    # scores 非常大, 但 softmax_fp32 内部做了 max 减法, 应该稳定
    weights = softmax_fp32(scores)

    # 验证: 无NaN/Inf
    assert np.all(np.isfinite(weights)), f"softmax权重含NaN/Inf: {weights}"
    # 验证: 和为1
    assert abs(np.sum(weights) - 1.0) < 0.01, f"softmax和={np.sum(weights)}"
    # 验证: 最大score对应的权重最大
    assert np.argmax(weights) == 0, f"最大score(K[0])应有最大权重"
    # 由于score差距极大, weight[0] ≈ 1.0
    assert float(weights[0]) > 0.99, f"weight[0]应≈1.0, 实际 {weights[0]}"
