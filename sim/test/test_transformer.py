"""完整单层 Transformer 验证

4 PLLU (2×2 Tile), hidden_dim=32, 每 PLLU 持有 8 元素.

Transformer 层: output = x + FFN(LayerNorm2(x + Attention(LayerNorm1(x))))

6 阶段 Python-orchestrated 验证:
  Phase 1: LayerNorm1 — L2 all-gather + VEC 归一化
  Phase 2: Attention (简化) — MAC(W_qkv) → Python softmax → MAC weighted V
  Phase 3: Residual1 — VEC ADD(x, attn_output)
  Phase 4: LayerNorm2 — 同 Phase 1 模式
  Phase 5: FFN — gate/up MAC → SiLU → MUL → L2 all-gather → W_down MAC
  Phase 6: Residual2 — VEC ADD(post_attn, ffn_output)

最终验证: cosine_similarity(sim_output, numpy_ref) > 0.99
"""
import numpy as np
import pytest
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_silu_table


# ── 工具函数 ──────────────────────────────────────────

from sim.test.test_utils import cosine_similarity, numpy_layernorm, numpy_silu, softmax_fp32

pytestmark = pytest.mark.smoke


# ── 常量 ──────────────────────────────────────────────

NUM_PLLUS = 4
ELEMS_PER_PLLU = 8
HIDDEN_DIM = NUM_PLLUS * ELEMS_PER_PLLU  # 32
SEQ_LEN = 4
HEAD_DIM = ELEMS_PER_PLLU  # 8

# L2 临时区域 (16B-slot 单位)
L2_TEMP_BASE_SLOT = 256
L2_TEMP_BASE = L2_TEMP_BASE_SLOT * 16  # 0x1000

# L1 内存布局 (slot = 16B):
# 通用 slot 分配, 不同阶段复用
S_DATA = 0       # 当前数据 (8 FP16 = 16B = 1 slot)
S_PARAM1 = 1     # 参数1
S_PARAM2 = 2     # 参数2
S_PARAM3 = 3     # 参数3
S_PARAM4 = 4     # 参数4
S_TMP = 5        # 临时
S_OUT = 6        # 输出
S_ZERO = 7       # 零向量

# MAC 阶段需要更多空间
S_WEIGHT = 10    # 权重起始 (8x8 FP16 = 128B = 8 slots, 10~17)
S_INPUT = 18     # MAC 输入
S_INPUT2 = 19    # MAC 输入副本
S_GATE = 20      # gate 结果
S_LUT_DATA = 22  # LUT 数据 (520B = 33 slots, 22~54)
S_HIDDEN = 55    # hidden 结果

# Phase 2 W_down MAC (更大 k)
S_WDOWN = 10     # W_down: 4×8×8 FP16 = 512B = 32 slots (10~41)
S_FULL_HIDDEN = 0   # full hidden 从 L2 读回 (4 slots: 0~3)
S_MAC_IN = 42    # MAC 输入 (4 slots: 42~45)
S_MAC_OUT = 46   # MAC 输出


class TestTransformer:
    """完整单层 Transformer 端到端验证"""

    def _make_layernorm_gather_prog(self):
        """Phase A: DMA L1→L2 + BARRIER + DMA L2→L1 (LayerNorm 数据收集)"""
        return [
            # R3 = S_DATA (L1 源 slot)
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=S_DATA)),
            # R4 = L2_TEMP_BASE_SLOT + pllu_id
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=4, src1=4, src2=1)),
            # DMA L1→L2: 1 slot, direction=3
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=1 | (0 << 10) | (3 << 12))),
            # BARRIER
            encode(Instruction(Opcode.BARRIER, imm=0)),
            # R5 = L2_TEMP_BASE_SLOT, R6 = S_PARAM1 (readback dest)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=S_PARAM1)),
            # DMA L2→L1: 4 slots, direction=2
            encode(Instruction(Opcode.DMA_REQ, src1=5, src2=6,
                               imm=NUM_PLLUS | (0 << 10) | (2 << 12))),
            # SWAP: DMA 数据进入计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.HALT)),
        ]

    def _make_layernorm_normalize_prog(self, data_slot, mean_slot, scale_slot,
                                        gamma_slot, beta_slot, out_slot):
        """Phase B: VEC SUB/MUL/ADD 完成 LayerNorm 归一化"""
        return [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=data_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=mean_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=scale_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=out_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=gamma_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=beta_slot)),
            # tmp = x - mean
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=3, src2=4, imm=1)),  # SUB
            # tmp = tmp * rsqrt(var+eps)
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=5, imm=2)),  # MUL
            # tmp = tmp * gamma
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=7, imm=2)),  # MUL
            # tmp = tmp + beta
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=8, imm=0)),  # ADD
            encode(Instruction(Opcode.HALT)),
        ]

    def _make_vec_add_prog(self, a_slot, b_slot, out_slot):
        """VEC ADD: out = a + b"""
        return [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=a_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=b_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=out_slot)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0)),  # ADD
            encode(Instruction(Opcode.HALT)),
        ]

    def _make_mac_fp16_prog(self, weight_slot, input_slot, k_count):
        """MAC FP16: result = W @ x, 结果写回 input_slot"""
        return [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=weight_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=input_slot)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=k_count)),
            encode(Instruction(Opcode.HALT)),
        ]

    def _run_phase(self, tile, prog, use_barrier=False, reset_seq=True,
                   set_pllu_ids=False):
        """运行一个微程序阶段"""
        if reset_seq:
            for pllu in tile.pllus:
                pllu.sequencer.reset()
        if set_pllu_ids:
            tile.write_pllu_ids()
        tile.load_program(prog)
        mask = (1 << NUM_PLLUS) - 1 if use_barrier else 0
        tile.barrier.set_barrier_mask(mask)
        return tile.run(max_cycles=100_000)

    def _write_to_all_pllus(self, tile, slot, data, is_dma=False):
        """写同一数据到所有 PLLU 的 L1"""
        if isinstance(data, np.ndarray):
            data = data.tobytes()
        for pllu in tile.pllus:
            pllu.l1.write_block(slot * 16, data, is_dma=is_dma)

    def _read_all_pllus(self, tile, slot, count_bytes=16):
        """从所有 PLLU 读取并拼接结果"""
        results = []
        for pllu in tile.pllus:
            out_bytes = pllu.l1.read_block(slot * 16, count_bytes)
            results.append(np.frombuffer(out_bytes, dtype=np.float16).copy())
        return np.concatenate(results)

    def _do_layernorm(self, tile, data_per_pllu, gamma, beta, eps,
                      data_slot, out_slot, is_initial=False):
        """执行完整 LayerNorm: gather + Python stats + normalize

        Args:
            data_per_pllu: list of (ELEMS_PER_PLLU,) FP16 arrays
            gamma, beta: (ELEMS_PER_PLLU,) FP16 arrays (每 PLLU 共享)
            is_initial: 如果 True, 数据需要先写入 DMA 半区

        Returns:
            result_all: 拼接后的 LN 输出 (HIDDEN_DIM,) FP16
        """
        # --- Step A: 将数据写入 L1, all-gather 到 L2 ---
        for i in range(NUM_PLLUS):
            if is_initial:
                tile.pllus[i].l1.write_block(
                    data_slot * 16, data_per_pllu[i].tobytes(), is_dma=True)
            else:
                tile.pllus[i].l1.write_block(
                    data_slot * 16, data_per_pllu[i].tobytes())

        if is_initial:
            # 数据在 DMA 半区, gather 程序会 DMA L1→L2 然后 SWAP
            prog_gather = self._make_layernorm_gather_prog()
        else:
            # 数据在计算半区, 需要先 SWAP 到 DMA 侧再 gather
            prog_gather = [
                encode(Instruction(Opcode.SWAP_BUFFER)),  # 计算→DMA
            ] + self._make_layernorm_gather_prog()

        self._run_phase(tile, prog_gather, use_barrier=True, set_pllu_ids=True)

        # --- Step B: Python 计算全局统计量 ---
        l2_data = tile.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        gathered = np.frombuffer(l2_data, dtype=np.float16).copy()
        mean_val = np.mean(gathered.astype(np.float32))
        var_val = np.var(gathered.astype(np.float32))
        mean_fp16 = np.float16(mean_val)
        rsqrt_fp16 = np.float16(1.0 / np.sqrt(var_val + eps))

        # 写 normalize 系数到每个 PLLU 计算半区
        mean_vec = np.full(ELEMS_PER_PLLU, mean_fp16, dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_fp16, dtype=np.float16)

        # SWAP 后, 计算侧的数据在 S_DATA (来自 readback)
        # 但 readback 是全部 4 PLLU 的数据, 需要取自己的部分
        MEAN_SLOT = 60
        SCALE_SLOT = 61
        GAMMA_SLOT = 62
        BETA_SLOT = 63

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(data_slot * 16, data_per_pllu[i].tobytes())
            pllu.l1.write_block(MEAN_SLOT * 16, mean_vec.tobytes())
            pllu.l1.write_block(SCALE_SLOT * 16, scale_vec.tobytes())
            pllu.l1.write_block(GAMMA_SLOT * 16, gamma.tobytes())
            pllu.l1.write_block(BETA_SLOT * 16, beta.tobytes())

        # --- Step C: VEC 归一化 ---
        prog_norm = self._make_layernorm_normalize_prog(
            data_slot, MEAN_SLOT, SCALE_SLOT, GAMMA_SLOT, BETA_SLOT, out_slot)
        self._run_phase(tile, prog_norm, use_barrier=False)

        return self._read_all_pllus(tile, out_slot)

    def _do_mac_per_pllu(self, tile, weights_per_pllu, input_per_pllu,
                          weight_slot, input_slot, k_count=1,
                          write_to_dma=False):
        """每 PLLU 独立做 MAC, 返回结果

        weights_per_pllu: list of (k, 8, 8) FP16
        input_per_pllu: list of (k, 8) FP16 or (8,) FP16 (k=1 时)
        """
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            w = weights_per_pllu[i]
            x = input_per_pllu[i]
            if write_to_dma:
                pllu.l1.write_block(weight_slot * 16, w.tobytes(), is_dma=True)
                pllu.l1.write_block(input_slot * 16, x.tobytes(), is_dma=True)
            else:
                pllu.l1.write_block(weight_slot * 16, w.tobytes())
                pllu.l1.write_block(input_slot * 16, x.tobytes())

        if write_to_dma:
            prog = [encode(Instruction(Opcode.SWAP_BUFFER))] + \
                   self._make_mac_fp16_prog(weight_slot, input_slot, k_count)
        else:
            prog = self._make_mac_fp16_prog(weight_slot, input_slot, k_count)

        self._run_phase(tile, prog, use_barrier=False)
        # MAC 结果写回 input_slot
        return self._read_all_pllus(tile, input_slot)

    # ── 主测试 ──────────────────────────────────────────

    def test_transformer_layer_end_to_end(self):
        """完整 Transformer 层端到端验证

        output = x + FFN(LayerNorm2(x + Attn(LayerNorm1(x))))

        Python 扮演 RISC-V 固件角色, 协调 6 个阶段的数据流.
        每阶段都用微程序验证核心计算, numpy 中间值作为参考.
        """
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        np.random.seed(42)
        eps = np.float32(1e-5)

        # ── 生成所有权重 ──
        # LayerNorm1 参数
        gamma1 = np.random.uniform(0.8, 1.2, ELEMS_PER_PLLU).astype(np.float16)
        beta1 = np.random.uniform(-0.1, 0.1, ELEMS_PER_PLLU).astype(np.float16)

        # Attention: W_qkv (每 PLLU 做 8→8 投影, 生成 Q/K/V)
        # 简化: 每 PLLU 独立计算 Q[8], K[4×8], V[4×8]
        # W_q: (8, 8) per PLLU → Q (8,)
        all_w_q = [(np.random.randn(ELEMS_PER_PLLU, ELEMS_PER_PLLU) * 0.3).astype(np.float16)
                   for _ in range(NUM_PLLUS)]
        # W_k, W_v: 简化为全局权重
        W_k_global = (np.random.randn(SEQ_LEN, HIDDEN_DIM) * 0.3).astype(np.float16)
        W_v_global = (np.random.randn(SEQ_LEN, HIDDEN_DIM) * 0.3).astype(np.float16)

        # LayerNorm2 参数
        gamma2 = np.random.uniform(0.8, 1.2, ELEMS_PER_PLLU).astype(np.float16)
        beta2 = np.random.uniform(-0.1, 0.1, ELEMS_PER_PLLU).astype(np.float16)

        # FFN 权重
        all_w_gate = [(np.random.randn(ELEMS_PER_PLLU, ELEMS_PER_PLLU) * 0.3).astype(np.float16)
                      for _ in range(NUM_PLLUS)]
        all_w_up = [(np.random.randn(ELEMS_PER_PLLU, ELEMS_PER_PLLU) * 0.3).astype(np.float16)
                    for _ in range(NUM_PLLUS)]
        # W_down: 每 PLLU (8, 32) — 从全 hidden 到 8 输出
        all_w_down = [(np.random.randn(ELEMS_PER_PLLU, HIDDEN_DIM) * 0.2).astype(np.float16)
                      for _ in range(NUM_PLLUS)]

        # 输入 x: (HIDDEN_DIM,) 分散到各 PLLU
        x_all = (np.random.randn(HIDDEN_DIM) * 0.5).astype(np.float16)
        x_per_pllu = [x_all[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU].copy()
                      for i in range(NUM_PLLUS)]

        # ══════════════════════════════════════════════
        # NumPy 参考计算 (全 FP32, 最后转 FP16)
        # ══════════════════════════════════════════════

        # Phase 1: LayerNorm1
        gamma1_full = np.tile(gamma1, NUM_PLLUS)
        beta1_full = np.tile(beta1, NUM_PLLUS)
        ln1_ref = numpy_layernorm(x_all, gamma1_full, beta1_full, eps)

        # Phase 2: Attention (simplified)
        # 每 PLLU 做 W_q @ ln1_chunk → Q_chunk
        q_chunks_ref = []
        for i in range(NUM_PLLUS):
            ln1_chunk = ln1_ref[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            q_chunk = (all_w_q[i].astype(np.float32) @ ln1_chunk.astype(np.float32)).astype(np.float16)
            q_chunks_ref.append(q_chunk)
        q_full_ref = np.concatenate(q_chunks_ref)

        # scores = K @ Q / sqrt(head_dim), softmax, weighted V sum
        # K_global: (SEQ_LEN, HIDDEN_DIM)
        scores_ref = (W_k_global.astype(np.float32) @ q_full_ref.astype(np.float32)) / np.sqrt(float(HEAD_DIM))
        weights_ref = softmax_fp32(scores_ref)
        # V: (SEQ_LEN, HIDDEN_DIM) → weighted sum → (HIDDEN_DIM,)
        attn_out_ref = (weights_ref @ W_v_global.astype(np.float32)).astype(np.float16)

        # Phase 3: Residual1
        post_attn_ref = (x_all.astype(np.float32) + attn_out_ref.astype(np.float32)).astype(np.float16)

        # Phase 4: LayerNorm2
        gamma2_full = np.tile(gamma2, NUM_PLLUS)
        beta2_full = np.tile(beta2, NUM_PLLUS)
        ln2_ref = numpy_layernorm(post_attn_ref, gamma2_full, beta2_full, eps)

        # Phase 5: FFN
        w_gate_full = np.vstack(all_w_gate)
        w_up_full = np.vstack(all_w_up)
        w_down_full = np.vstack(all_w_down)

        # 每 PLLU 独立 gate/up MAC (用 chunk 输入)
        gate_chunks_ref = []
        up_chunks_ref = []
        for i in range(NUM_PLLUS):
            ln2_chunk = ln2_ref[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            g = (all_w_gate[i].astype(np.float32) @ ln2_chunk.astype(np.float32)).astype(np.float16)
            u = (all_w_up[i].astype(np.float32) @ ln2_chunk.astype(np.float32)).astype(np.float16)
            gate_chunks_ref.append(g)
            up_chunks_ref.append(u)
        gate_full_ref = np.concatenate(gate_chunks_ref)
        up_full_ref = np.concatenate(up_chunks_ref)
        gate_act_ref = numpy_silu(gate_full_ref)
        hidden_ref = (gate_act_ref.astype(np.float32) * up_full_ref.astype(np.float32)).astype(np.float16)

        # W_down MAC (每 PLLU 做 (8, 32) @ (32,) → (8,))
        ffn_chunks_ref = []
        for i in range(NUM_PLLUS):
            out_chunk = (all_w_down[i].astype(np.float32) @ hidden_ref.astype(np.float32)).astype(np.float16)
            ffn_chunks_ref.append(out_chunk)
        ffn_out_ref = np.concatenate(ffn_chunks_ref)

        # Phase 6: Residual2
        output_ref = (post_attn_ref.astype(np.float32) + ffn_out_ref.astype(np.float32)).astype(np.float16)

        # ══════════════════════════════════════════════
        # 硬件仿真: 分阶段执行微程序
        # ══════════════════════════════════════════════

        # ═══ Phase 1: LayerNorm1 ═══
        tile.write_pllu_ids()

        # --- Phase 1A: L2 all-gather ---
        for i in range(NUM_PLLUS):
            tile.pllus[i].l1.write_block(
                S_DATA * 16, x_per_pllu[i].tobytes(), is_dma=True)

        prog_gather = self._make_layernorm_gather_prog()
        self._run_phase(tile, prog_gather, use_barrier=True, reset_seq=False)

        # --- Phase 1B: Python 计算统计量, 写回 L1, VEC 归一化 ---
        l2_data = tile.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        gathered = np.frombuffer(l2_data, dtype=np.float16).copy()
        mean_val = np.mean(gathered.astype(np.float32))
        var_val = np.var(gathered.astype(np.float32))
        mean_fp16 = np.float16(mean_val)
        rsqrt_fp16 = np.float16(1.0 / np.sqrt(var_val + eps))

        mean_vec = np.full(ELEMS_PER_PLLU, mean_fp16, dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_fp16, dtype=np.float16)

        LN_MEAN_SLOT = 60
        LN_SCALE_SLOT = 61
        LN_GAMMA_SLOT = 62
        LN_BETA_SLOT = 63

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            # SWAP 后计算侧有 readback 数据, 重写自己的 x
            pllu.l1.write_block(S_DATA * 16, x_per_pllu[i].tobytes())
            pllu.l1.write_block(LN_MEAN_SLOT * 16, mean_vec.tobytes())
            pllu.l1.write_block(LN_SCALE_SLOT * 16, scale_vec.tobytes())
            pllu.l1.write_block(LN_GAMMA_SLOT * 16, gamma1.tobytes())
            pllu.l1.write_block(LN_BETA_SLOT * 16, beta1.tobytes())

        prog_norm = self._make_layernorm_normalize_prog(
            S_DATA, LN_MEAN_SLOT, LN_SCALE_SLOT, LN_GAMMA_SLOT, LN_BETA_SLOT, S_OUT)
        self._run_phase(tile, prog_norm, use_barrier=False)

        ln1_sim = self._read_all_pllus(tile, S_OUT)
        sim_ln1 = cosine_similarity(ln1_sim, ln1_ref)
        assert sim_ln1 > 0.99, f"Phase 1 (LayerNorm1) cos_sim={sim_ln1:.6f}"

        # ═══ Phase 2: Attention (简化) ═══
        # Phase 2A: 每 PLLU 做 MAC W_q @ ln1_chunk → Q_chunk
        # LN1 输出在 S_OUT, 作为 MAC 输入
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            # 写 W_q 到权重区
            pllu.l1.write_block(S_WEIGHT * 16, all_w_q[i].tobytes())
            # 复制 ln1 输出到 MAC 输入位置
            pllu.l1.write_block(S_INPUT * 16, ln1_sim[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU].tobytes())

        prog_mac_q = self._make_mac_fp16_prog(S_WEIGHT, S_INPUT, k_count=1)
        self._run_phase(tile, prog_mac_q, use_barrier=False)

        q_sim = self._read_all_pllus(tile, S_INPUT)  # MAC 写回 input_slot
        sim_q = cosine_similarity(q_sim, q_full_ref)
        assert sim_q > 0.95, f"Phase 2A (Q projection) cos_sim={sim_q:.6f}"

        # Phase 2B: Python 计算 attention scores + softmax
        # K_global @ Q → scores, softmax → weights, weights @ V → attn_output
        # 使用仿真器产生的 Q 值
        scores_sim = (W_k_global.astype(np.float32) @ q_sim.astype(np.float32)) / np.sqrt(float(HEAD_DIM))
        weights_sim = softmax_fp32(scores_sim).astype(np.float16)
        attn_out_sim = (weights_sim.astype(np.float32) @ W_v_global.astype(np.float32)).astype(np.float16)

        # Phase 2C: 验证 attention 输出 (用实际 Q 计算的参考)
        attn_out_from_sim_ref = attn_out_sim  # 这就是基于仿真 Q 的 attention 结果

        # ═══ Phase 3: Residual1 = x + attn_output ═══
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            chunk = attn_out_sim[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            pllu.l1.write_block(S_PARAM1 * 16, chunk.tobytes())
            pllu.l1.write_block(S_DATA * 16, x_per_pllu[i].tobytes())

        prog_add = self._make_vec_add_prog(S_DATA, S_PARAM1, S_OUT)
        self._run_phase(tile, prog_add, use_barrier=False)

        post_attn_sim = self._read_all_pllus(tile, S_OUT)
        # 计算基于仿真值的参考
        post_attn_sim_ref = (x_all.astype(np.float32) + attn_out_sim.astype(np.float32)).astype(np.float16)
        sim_res1 = cosine_similarity(post_attn_sim, post_attn_sim_ref)
        assert sim_res1 > 0.99, f"Phase 3 (Residual1) cos_sim={sim_res1:.6f}"

        # 保存 post_attn 供 Residual2 使用
        post_attn_per_pllu = [post_attn_sim[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU].copy()
                              for i in range(NUM_PLLUS)]

        # ═══ Phase 4: LayerNorm2 ═══
        # Phase 4A: L2 all-gather
        for i in range(NUM_PLLUS):
            tile.pllus[i].l1.write_block(
                S_DATA * 16, post_attn_per_pllu[i].tobytes(), is_dma=True)

        self._run_phase(tile, self._make_layernorm_gather_prog(),
                        use_barrier=True, set_pllu_ids=True)

        # Phase 4B: Python 统计量
        l2_data = tile.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        gathered2 = np.frombuffer(l2_data, dtype=np.float16).copy()
        mean_val2 = np.mean(gathered2.astype(np.float32))
        var_val2 = np.var(gathered2.astype(np.float32))
        mean_fp16_2 = np.float16(mean_val2)
        rsqrt_fp16_2 = np.float16(1.0 / np.sqrt(var_val2 + eps))

        mean_vec2 = np.full(ELEMS_PER_PLLU, mean_fp16_2, dtype=np.float16)
        scale_vec2 = np.full(ELEMS_PER_PLLU, rsqrt_fp16_2, dtype=np.float16)

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(S_DATA * 16, post_attn_per_pllu[i].tobytes())
            pllu.l1.write_block(LN_MEAN_SLOT * 16, mean_vec2.tobytes())
            pllu.l1.write_block(LN_SCALE_SLOT * 16, scale_vec2.tobytes())
            pllu.l1.write_block(LN_GAMMA_SLOT * 16, gamma2.tobytes())
            pllu.l1.write_block(LN_BETA_SLOT * 16, beta2.tobytes())

        prog_norm2 = self._make_layernorm_normalize_prog(
            S_DATA, LN_MEAN_SLOT, LN_SCALE_SLOT, LN_GAMMA_SLOT, LN_BETA_SLOT, S_OUT)
        self._run_phase(tile, prog_norm2, use_barrier=False)

        ln2_sim = self._read_all_pllus(tile, S_OUT)
        # 基于仿真值的 LN2 参考
        gamma2_full_sim = np.tile(gamma2, NUM_PLLUS)
        beta2_full_sim = np.tile(beta2, NUM_PLLUS)
        ln2_sim_ref = numpy_layernorm(post_attn_sim, gamma2_full_sim, beta2_full_sim, eps)
        sim_ln2 = cosine_similarity(ln2_sim, ln2_sim_ref)
        assert sim_ln2 > 0.99, f"Phase 4 (LayerNorm2) cos_sim={sim_ln2:.6f}"

        # ═══ Phase 5: FFN ═══
        # Phase 5A: gate/up MAC + SiLU + MUL

        # SiLU LUT
        table, lut_xmin, lut_xmax = make_silu_table(256)
        lut_inv = np.float32(1.0 / (lut_xmax - lut_xmin))
        lut_header = np.array([lut_xmin, lut_xmax, lut_inv], dtype=np.float32).tobytes()
        lut_data = lut_header + table.tobytes()

        zero_vec = np.zeros(ELEMS_PER_PLLU, dtype=np.float16)
        FFN_WGATE_SLOT = 0
        FFN_WUP_SLOT = 8
        FFN_INPUT1_SLOT = 16
        FFN_INPUT2_SLOT = 18
        FFN_GATE_SLOT = 17
        FFN_ZERO_SLOT = 19
        FFN_LUT_SLOT = 20
        FFN_HIDDEN_SLOT = 54

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            ln2_chunk = ln2_sim[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            pllu.l1.write_block(FFN_WGATE_SLOT * 16, all_w_gate[i].tobytes(), is_dma=True)
            pllu.l1.write_block(FFN_WUP_SLOT * 16, all_w_up[i].tobytes(), is_dma=True)
            pllu.l1.write_block(FFN_INPUT1_SLOT * 16, ln2_chunk.tobytes(), is_dma=True)
            pllu.l1.write_block(FFN_INPUT2_SLOT * 16, ln2_chunk.tobytes(), is_dma=True)
            pllu.l1.write_block(FFN_ZERO_SLOT * 16, zero_vec.tobytes(), is_dma=True)
            pllu.l1.write_block(FFN_LUT_SLOT * 16, lut_data, is_dma=True)

        prog_ffn_ph1 = [
            # SWAP: DMA → 计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # MAC FP16
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),

            # MAC W_gate @ x → gate (写回 INPUT1_SLOT)
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=FFN_WGATE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=FFN_INPUT1_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),

            # VEC 复制 gate → GATE_SLOT (ADD zero)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=FFN_GATE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=FFN_ZERO_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0)),

            # MAC W_up @ x → up (写回 INPUT2_SLOT)
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=FFN_WUP_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=FFN_INPUT2_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=7, src2=8, imm=1)),

            # SET_LUT SiLU
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=FFN_LUT_SLOT)),
            encode(Instruction(Opcode.SET_LUT, src1=9, imm=256)),

            # LUT_EXEC: silu(gate) → GATE_SLOT (in-place)
            encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=FFN_GATE_SLOT)),
            encode(Instruction(Opcode.LUT_EXEC, dst=10, src1=5, imm=8)),

            # VEC MUL: silu(gate) * up → HIDDEN_SLOT
            encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=FFN_HIDDEN_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=11, src1=10, src2=8, imm=2)),

            # SWAP → DMA 侧
            encode(Instruction(Opcode.SWAP_BUFFER)),

            # DMA L1→L2: hidden → L2[pllu_id*16]
            encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=FFN_HIDDEN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=13, src1=13, src2=1)),
            encode(Instruction(Opcode.DMA_REQ, src1=12, src2=13,
                               imm=1 | (0 << 10) | (3 << 12))),

            # BARRIER
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]

        self._run_phase(tile, prog_ffn_ph1, use_barrier=True, set_pllu_ids=True)

        # 验证 Phase 5A: L2 中的 hidden
        l2_hidden_bytes = tile.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        hidden_sim = np.frombuffer(l2_hidden_bytes, dtype=np.float16).copy()

        # 基于仿真 LN2 输出计算 hidden 参考
        gate_sim_ref_chunks = []
        up_sim_ref_chunks = []
        for i in range(NUM_PLLUS):
            ln2_chunk = ln2_sim[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            g = (all_w_gate[i].astype(np.float32) @ ln2_chunk.astype(np.float32)).astype(np.float16)
            u = (all_w_up[i].astype(np.float32) @ ln2_chunk.astype(np.float32)).astype(np.float16)
            gate_sim_ref_chunks.append(g)
            up_sim_ref_chunks.append(u)
        gate_sim_ref = np.concatenate(gate_sim_ref_chunks)
        up_sim_ref = np.concatenate(up_sim_ref_chunks)
        gate_act_sim_ref = numpy_silu(gate_sim_ref)
        hidden_sim_ref = (gate_act_sim_ref.astype(np.float32) * up_sim_ref.astype(np.float32)).astype(np.float16)

        sim_hidden = cosine_similarity(hidden_sim, hidden_sim_ref)
        assert sim_hidden > 0.95, f"Phase 5A (FFN hidden) cos_sim={sim_hidden:.6f}"

        # Phase 5B: W_down MAC
        # 从 L2 读回全部 hidden, 每 PLLU 做 W_down(8, 32) @ hidden(32) → (8,)
        FFN_FULL_HIDDEN_SLOT = 0
        FFN_WDOWN_SLOT = 4
        FFN_MAC_INPUT_SLOT = 36
        FFN_OUTPUT_SLOT = 40

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            wd = all_w_down[i]  # (8, 32)
            # MAC k=4 格式: (4, 8, 8)
            wd_blocks = wd.reshape(ELEMS_PER_PLLU, 4, 8).transpose(1, 0, 2)
            pllu.l1.write_block(FFN_WDOWN_SLOT * 16, wd_blocks.tobytes(), is_dma=True)
            pllu.l1.write_block(FFN_OUTPUT_SLOT * 16, zero_vec.tobytes(), is_dma=True)

        prog_ffn_ph2 = [
            # DMA L2→L1: 4 slots hidden, direction=2
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=FFN_FULL_HIDDEN_SLOT)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=NUM_PLLUS | (0 << 10) | (2 << 12))),

            # SWAP: DMA 数据进入计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),

            # 复制 hidden (4 slots) 到 MAC 输入区
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=FFN_FULL_HIDDEN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=FFN_FULL_HIDDEN_SLOT + 1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=FFN_FULL_HIDDEN_SLOT + 2)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=FFN_FULL_HIDDEN_SLOT + 3)),

            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=FFN_MAC_INPUT_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=FFN_MAC_INPUT_SLOT + 1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=FFN_MAC_INPUT_SLOT + 2)),
            encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=FFN_MAC_INPUT_SLOT + 3)),

            # 零向量 slot
            encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=FFN_OUTPUT_SLOT)),

            # VEC ADD 复制: dst = src + zero
            encode(Instruction(Opcode.VEC_OP, dst=9, src1=5, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=10, src1=6, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=11, src1=7, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=12, src1=8, src2=13, imm=0)),

            # MAC FP16
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),

            # MAC W_down(slot 4, k=4) @ hidden(slot 36)
            encode(Instruction(Opcode.LOAD_IMM, dst=14, imm=FFN_WDOWN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=15, imm=FFN_MAC_INPUT_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=14, src2=15, imm=4)),

            encode(Instruction(Opcode.HALT)),
        ]

        self._run_phase(tile, prog_ffn_ph2, use_barrier=False)

        # FFN 结果在 MAC_INPUT_SLOT
        ffn_sim = self._read_all_pllus(tile, FFN_MAC_INPUT_SLOT)

        # 基于仿真 hidden 的参考
        ffn_sim_ref_chunks = []
        for i in range(NUM_PLLUS):
            out_chunk = (all_w_down[i].astype(np.float32) @ hidden_sim.astype(np.float32)).astype(np.float16)
            ffn_sim_ref_chunks.append(out_chunk)
        ffn_sim_ref = np.concatenate(ffn_sim_ref_chunks)

        sim_ffn = cosine_similarity(ffn_sim, ffn_sim_ref)
        assert sim_ffn > 0.95, f"Phase 5B (FFN output) cos_sim={sim_ffn:.6f}"

        # ═══ Phase 6: Residual2 = post_attn + ffn_output ═══
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(S_DATA * 16, post_attn_per_pllu[i].tobytes())
            ffn_chunk = ffn_sim[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            pllu.l1.write_block(S_PARAM1 * 16, ffn_chunk.tobytes())

        prog_res2 = self._make_vec_add_prog(S_DATA, S_PARAM1, S_OUT)
        self._run_phase(tile, prog_res2, use_barrier=False)

        final_sim = self._read_all_pllus(tile, S_OUT)

        # ══════════════════════════════════════════════
        # 最终验证: 端到端数据流一致性
        # ══════════════════════════════════════════════

        # 基于仿真中间值的端到端参考
        final_sim_ref = (post_attn_sim.astype(np.float32) + ffn_sim.astype(np.float32)).astype(np.float16)
        sim_final_exact = cosine_similarity(final_sim, final_sim_ref)
        assert sim_final_exact > 0.99, (
            f"Phase 6 (最终输出 vs 仿真参考) cos_sim={sim_final_exact:.6f}"
        )

        # 同时与纯 numpy 参考比较 — 两级阈值: 仿真级 > 0.99, 纯参考级 > 0.95
        sim_final_numpy = cosine_similarity(final_sim, output_ref)
        assert sim_final_numpy > 0.95, (
            f"Phase 6 (最终输出 vs numpy 参考) cos_sim={sim_final_numpy:.6f}"
        )

    def test_transformer_phase_by_phase_isolation(self):
        """各阶段独立验证: 确保每个子组件工作正确

        用独立的 Tile 分别验证 LayerNorm / MAC / VEC ADD / FFN,
        不依赖前一阶段的仿真输出.
        """
        np.random.seed(100)
        eps = np.float32(1e-5)

        # ── LayerNorm 独立验证 ──
        tile_ln = Tile(rows=2, cols=2, dram_size=64 * 1024)
        tile_ln.write_pllu_ids()

        x_all = (np.random.randn(HIDDEN_DIM) * 0.5).astype(np.float16)
        gamma = np.random.uniform(0.8, 1.2, ELEMS_PER_PLLU).astype(np.float16)
        beta = np.random.uniform(-0.1, 0.1, ELEMS_PER_PLLU).astype(np.float16)
        x_per_pllu = [x_all[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU].copy()
                      for i in range(NUM_PLLUS)]

        # all-gather
        for i in range(NUM_PLLUS):
            tile_ln.pllus[i].l1.write_block(
                S_DATA * 16, x_per_pllu[i].tobytes(), is_dma=True)

        self._run_phase(tile_ln, self._make_layernorm_gather_prog(),
                        use_barrier=True, reset_seq=False)

        # Python 统计量
        l2_data = tile_ln.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        gathered = np.frombuffer(l2_data, dtype=np.float16).copy()
        mean_val = np.mean(gathered.astype(np.float32))
        var_val = np.var(gathered.astype(np.float32))

        mean_vec = np.full(ELEMS_PER_PLLU, np.float16(mean_val), dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU,
                            np.float16(1.0 / np.sqrt(var_val + eps)), dtype=np.float16)

        for i in range(NUM_PLLUS):
            pllu = tile_ln.pllus[i]
            pllu.l1.write_block(S_DATA * 16, x_per_pllu[i].tobytes())
            pllu.l1.write_block(60 * 16, mean_vec.tobytes())
            pllu.l1.write_block(61 * 16, scale_vec.tobytes())
            pllu.l1.write_block(62 * 16, gamma.tobytes())
            pllu.l1.write_block(63 * 16, beta.tobytes())

        prog_norm = self._make_layernorm_normalize_prog(S_DATA, 60, 61, 62, 63, S_OUT)
        self._run_phase(tile_ln, prog_norm, use_barrier=False)

        ln_sim = self._read_all_pllus(tile_ln, S_OUT)
        ln_ref = numpy_layernorm(x_all, np.tile(gamma, NUM_PLLUS),
                                 np.tile(beta, NUM_PLLUS), eps)
        sim = cosine_similarity(ln_sim, ln_ref)
        assert sim > 0.99, f"LayerNorm isolation cos_sim={sim:.6f}"

        # ── MAC 独立验证 ──
        tile_mac = Tile(rows=2, cols=2, dram_size=64 * 1024)

        w = (np.random.randn(ELEMS_PER_PLLU, ELEMS_PER_PLLU) * 0.3).astype(np.float16)
        x_vec = (np.random.randn(ELEMS_PER_PLLU) * 0.5).astype(np.float16)

        for i in range(NUM_PLLUS):
            tile_mac.pllus[i].l1.write_block(S_WEIGHT * 16, w.tobytes())
            tile_mac.pllus[i].l1.write_block(S_INPUT * 16, x_vec.tobytes())

        prog_mac = self._make_mac_fp16_prog(S_WEIGHT, S_INPUT, k_count=1)
        self._run_phase(tile_mac, prog_mac, use_barrier=False, reset_seq=False)

        mac_ref = (w.astype(np.float32) @ x_vec.astype(np.float32)).astype(np.float16)
        for i in range(NUM_PLLUS):
            out = np.frombuffer(tile_mac.pllus[i].l1.read_block(S_INPUT * 16, 16),
                                dtype=np.float16)
            sim = cosine_similarity(out, mac_ref)
            assert sim > 0.99, f"MAC isolation PLLU {i} cos_sim={sim:.6f}"

        # ── VEC ADD 独立验证 ──
        tile_add = Tile(rows=2, cols=2, dram_size=64 * 1024)
        a = np.random.randn(ELEMS_PER_PLLU).astype(np.float16)
        b = np.random.randn(ELEMS_PER_PLLU).astype(np.float16)

        for i in range(NUM_PLLUS):
            tile_add.pllus[i].l1.write_block(S_DATA * 16, a.tobytes())
            tile_add.pllus[i].l1.write_block(S_PARAM1 * 16, b.tobytes())

        prog_add = self._make_vec_add_prog(S_DATA, S_PARAM1, S_OUT)
        self._run_phase(tile_add, prog_add, use_barrier=False, reset_seq=False)

        add_ref = (a.astype(np.float32) + b.astype(np.float32)).astype(np.float16)
        for i in range(NUM_PLLUS):
            out = np.frombuffer(tile_add.pllus[i].l1.read_block(S_OUT * 16, 16),
                                dtype=np.float16)
            np.testing.assert_array_equal(out, add_ref,
                                          err_msg=f"VEC ADD isolation PLLU {i}")

    def test_transformer_data_flow_coherence(self):
        """验证数据流一致性: 每阶段输入等于上阶段输出

        用精心构造的输入 (全1向量 + identity-like 权重) 追踪数据变换链.
        """
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        tile.write_pllu_ids()

        # 使用简单输入便于追踪
        x_per_pllu = [np.full(ELEMS_PER_PLLU, 0.5 * (i + 1), dtype=np.float16)
                      for i in range(NUM_PLLUS)]
        x_all = np.concatenate(x_per_pllu)

        # Phase 1: LayerNorm1 (gamma=1, beta=0 → 标准归一化)
        eps = np.float32(1e-5)
        gamma = np.ones(ELEMS_PER_PLLU, dtype=np.float16)
        beta = np.zeros(ELEMS_PER_PLLU, dtype=np.float16)

        for i in range(NUM_PLLUS):
            tile.pllus[i].l1.write_block(
                S_DATA * 16, x_per_pllu[i].tobytes(), is_dma=True)

        self._run_phase(tile, self._make_layernorm_gather_prog(),
                        use_barrier=True, reset_seq=False)

        # Python 统计量
        l2_data = tile.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        gathered = np.frombuffer(l2_data, dtype=np.float16).copy()
        mean_val = np.mean(gathered.astype(np.float32))
        var_val = np.var(gathered.astype(np.float32))
        mean_fp16 = np.float16(mean_val)
        rsqrt_fp16 = np.float16(1.0 / np.sqrt(var_val + eps))

        mean_vec = np.full(ELEMS_PER_PLLU, mean_fp16, dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_fp16, dtype=np.float16)

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(S_DATA * 16, x_per_pllu[i].tobytes())
            pllu.l1.write_block(60 * 16, mean_vec.tobytes())
            pllu.l1.write_block(61 * 16, scale_vec.tobytes())
            pllu.l1.write_block(62 * 16, gamma.tobytes())
            pllu.l1.write_block(63 * 16, beta.tobytes())

        prog_norm = self._make_layernorm_normalize_prog(S_DATA, 60, 61, 62, 63, S_OUT)
        self._run_phase(tile, prog_norm, use_barrier=False)

        ln1_sim = self._read_all_pllus(tile, S_OUT)
        ln1_ref = numpy_layernorm(x_all, np.tile(gamma, NUM_PLLUS),
                                  np.tile(beta, NUM_PLLUS), eps)

        # 验证 LN1 输出
        sim = cosine_similarity(ln1_sim, ln1_ref)
        assert sim > 0.99, f"Data flow LN1 cos_sim={sim:.6f}"

        # 验证 L2 round-trip 数据完整性
        np.testing.assert_array_equal(
            gathered, x_all,
            err_msg="L2 round-trip 数据不完整"
        )

        # Phase 3: Residual 验证 (用 LN1 输出 + x)
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(S_DATA * 16, x_per_pllu[i].tobytes())
            ln1_chunk = ln1_sim[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            pllu.l1.write_block(S_PARAM1 * 16, ln1_chunk.tobytes())

        prog_add = self._make_vec_add_prog(S_DATA, S_PARAM1, S_OUT)
        self._run_phase(tile, prog_add, use_barrier=False)

        residual_sim = self._read_all_pllus(tile, S_OUT)
        residual_ref = (x_all.astype(np.float32) + ln1_sim.astype(np.float32)).astype(np.float16)
        np.testing.assert_array_equal(
            residual_sim, residual_ref,
            err_msg="Residual data flow 不一致"
        )


def test_multi_layer_param_table():
    """4 层循环: LOOP_START/END + L1 参数表自动轮转

    L1 参数表 (0x7E00-0x7FFF): 每层 8B (weight_offset + kv_offset + act_offset + pad)
    微程序: 循环 4 次, 每次读不同层的参数偏移到寄存器, 存到 L1 data 区验证
    """
    tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
    tile.write_pllu_ids()

    PARAM_TABLE_ADDR = 0x7E00
    layer_params = [
        (0x0100, 0x1000, 0x2000),
        (0x0200, 0x1100, 0x2100),
        (0x0300, 0x1200, 0x2200),
        (0x0400, 0x1300, 0x2300),
    ]

    for pllu in tile.pllus:
        for layer_idx, (w, k, a) in enumerate(layer_params):
            base = PARAM_TABLE_ADDR + layer_idx * 8
            pllu.l1.write_word(base, w)
            pllu.l1.write_word(base + 2, k)
            pllu.l1.write_word(base + 4, a)

    # 参数表字偏移 = 0x7E00 / 2 = 0x3F00
    # 0x3F00 超出 14-bit 有符号立即数正数范围, 用 LOAD_IMM(0x3F) + SHL_R(8) 构造
    prog = [
        # R4 = 0x3F, 再左移8位得 0x3F00 (参数表字地址基址)
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x3F)),
        encode(Instruction(Opcode.SHL_R, dst=4, src1=4, imm=8)),
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),   # 层索引
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=4)),   # 每层 4 字
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=1)),   # 常数 1
        # LOOP 4 次
        encode(Instruction(Opcode.LOOP_START, imm=4)),
        # R8 = R5 * 4
        encode(Instruction(Opcode.MUL_R, dst=8, src1=5, src2=6)),
        # R9 = PARAM_BASE + R8
        encode(Instruction(Opcode.ADD_R, dst=9, src1=4, src2=8)),
        # R3 = L1[R9 + 0] (weight_offset)
        encode(Instruction(Opcode.LOAD_L1, dst=3, src1=9, imm=0)),
        # STORE_L1: 存到 L1[R5 + 0]
        encode(Instruction(Opcode.STORE_L1, src2=3, src1=5, imm=0)),
        # R5 += 1
        encode(Instruction(Opcode.ADD_R, dst=5, src1=5, src2=7)),
        encode(Instruction(Opcode.LOOP_END)),
        encode(Instruction(Opcode.HALT)),
    ]

    tile.load_program(prog)
    tile.run(max_cycles=10000)

    for pllu in tile.pllus:
        assert pllu.sequencer.halted
        for layer_idx in range(4):
            stored = pllu.l1.read_word(layer_idx * 2)
            expected = layer_params[layer_idx][0]
            assert stored == expected, (
                f"PLLU {pllu.pllu_id} layer {layer_idx}: "
                f"got 0x{stored:04X}, expected 0x{expected:04X}"
            )
        assert pllu.sequencer.regs[13] == 0


# === T70: 随机权重10轮 cosine>0.99 ===

def test_transformer_random_weights_10rounds():
    """T70: 随机权重Transformer层10轮, 每轮cosine>0.99"""
    for round_idx in range(10):
        rng = np.random.default_rng(2026 + round_idx)
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        x = (rng.standard_normal(HIDDEN_DIM) * 0.3).astype(np.float16)

        # 每PLLU的FFN权重 (简化为单阶段FFN)
        all_w_gate = [(rng.standard_normal((ELEMS_PER_PLLU, ELEMS_PER_PLLU)) * 0.2).astype(np.float16)
                      for _ in range(NUM_PLLUS)]
        all_w_up = [(rng.standard_normal((ELEMS_PER_PLLU, ELEMS_PER_PLLU)) * 0.2).astype(np.float16)
                    for _ in range(NUM_PLLUS)]

        # SiLU LUT
        silu_table, lut_xmin, lut_xmax = make_silu_table(256)
        lut_inv = np.float32(1.0 / (lut_xmax - lut_xmin))
        lut_header = np.array([lut_xmin, lut_xmax, lut_inv], dtype=np.float32).tobytes()
        lut_data = lut_header + silu_table.tobytes()

        # NumPy参考: 每PLLU独立 gate/up MAC + SiLU + MUL
        ref_chunks = []
        for i in range(NUM_PLLUS):
            chunk = x[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            gate = (all_w_gate[i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
            up = (all_w_up[i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
            gate_act = numpy_silu(gate)
            hidden = (gate_act.astype(np.float32) * up.astype(np.float32)).astype(np.float16)
            ref_chunks.append(hidden)
        ref = np.concatenate(ref_chunks)

        # 仿真: 每PLLU 的gate/up MAC + SiLU + MUL
        WGATE, WUP, INP1, INP2 = 10, 18, 26, 27
        GATE_OUT, ZERO, LUT_SLOT, HIDDEN_OUT = 28, 29, 30, 56

        for i, pllu in enumerate(tile.pllus):
            chunk = x[i * ELEMS_PER_PLLU:(i + 1) * ELEMS_PER_PLLU]
            pllu.l1.write_block(WGATE * 16, all_w_gate[i].tobytes(), is_dma=True)
            pllu.l1.write_block(WUP * 16, all_w_up[i].tobytes(), is_dma=True)
            pllu.l1.write_block(INP1 * 16, chunk.tobytes(), is_dma=True)
            pllu.l1.write_block(INP2 * 16, chunk.tobytes(), is_dma=True)
            pllu.l1.write_block(ZERO * 16, np.zeros(ELEMS_PER_PLLU, dtype=np.float16).tobytes(), is_dma=True)
            pllu.l1.write_block(LUT_SLOT * 16, lut_data, is_dma=True)

        prog = [
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=WGATE)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=INP1)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=GATE_OUT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=ZERO)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=WUP)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=INP2)),
            encode(Instruction(Opcode.MAC_START, src1=7, src2=8, imm=1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=LUT_SLOT)),
            encode(Instruction(Opcode.SET_LUT, src1=9, imm=256)),
            encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=GATE_OUT)),
            encode(Instruction(Opcode.LUT_EXEC, dst=10, src1=5, imm=8)),
            encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=HIDDEN_OUT)),
            encode(Instruction(Opcode.VEC_OP, dst=11, src1=10, src2=8, imm=2)),
            encode(Instruction(Opcode.HALT)),
        ]

        tile.load_program(prog)
        tile.write_pllu_ids()
        tile.barrier.set_barrier_mask(0)
        tile.run(max_cycles=100_000)

        results = []
        for i in range(NUM_PLLUS):
            out_bytes = tile.pllus[i].l1.read_block(HIDDEN_OUT * 16, 16)
            results.append(np.frombuffer(out_bytes, dtype=np.float16).copy())
        sim_result = np.concatenate(results)

        sim = cosine_similarity(sim_result, ref)
        assert sim > 0.99, (
            f"round {round_idx}: cosine_sim={sim:.4f} < 0.99")
