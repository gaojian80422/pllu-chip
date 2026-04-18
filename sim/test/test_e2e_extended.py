"""Phase 5 Step 5.1-5.7: 端到端推理深度验证

Step 5.1: 单层精度验证 (Attention+FFN vs numpy, 多配置, W4A4/FP16)
Step 5.2: 多层连续执行 (4层/8层 cosine 阈值, 残差连接)
Step 5.3: 多token推理循环 (10token生成, position更新, prefill/decode, logits DMA)
Step 5.4: GQA KV Cache 选择性写入 (仅 pllu_id%4==0 写入)
Step 5.5: 32层自主循环机制 (LOOP_START/LOOP_END + 参数表)
Step 5.6: RoPE sin/cos 预计算表 (L2存储, R2偏移计算)
Step 5.7: 模型切换/热加载 (状态清理, 权重热替换)

验证策略:
  - Python 扮演 RISC-V 固件角色, 分阶段协调微程序执行
  - numpy FP32 参考实现作为 ground truth
  - cosine similarity 作为精度度量
  - 缩小 hidden_dim (32~64) 降低计算量, 聚焦精度链正确性
"""
import numpy as np
import pytest
from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_silu_table
from sim.mac import MacArray
from sim.l2_sram import L2Sram
from sim.test.test_utils import cosine_similarity, numpy_layernorm, numpy_silu, softmax_fp32

pytestmark = pytest.mark.nightly


# ============================================================
# 通用辅助函数
# ============================================================

def pack_int4(arr: np.ndarray) -> bytes:
    """将 INT4 数组 (-8~7) 打包为字节: 每字节 lo=偶, hi=奇"""
    flat = arr.flatten().astype(np.int8)
    assert len(flat) % 2 == 0, "INT4 数组长度必须为偶数"
    packed = bytearray()
    for i in range(0, len(flat), 2):
        lo = int(flat[i]) & 0x0F
        hi = int(flat[i + 1]) & 0x0F
        packed.append(lo | (hi << 4))
    return bytes(packed)


def numpy_transformer_layer(x, gamma1, beta1, gamma2, beta2,
                            w_q_list, w_k_global, w_v_global,
                            w_gate_list, w_up_list, w_down_list,
                            num_pllus, elems_per_pllu, seq_len, eps=1e-5):
    """纯 numpy FP32 单层 Transformer 参考实现

    Returns:
        output: (hidden_dim,) FP16
        intermediates: dict 包含各阶段中间值
    """
    hidden_dim = num_pllus * elems_per_pllu

    # Phase 1: LayerNorm1
    gamma1_full = np.tile(gamma1, num_pllus)
    beta1_full = np.tile(beta1, num_pllus)
    ln1 = numpy_layernorm(x, gamma1_full, beta1_full, eps)

    # Phase 2: Attention (简化)
    q_chunks = []
    for i in range(num_pllus):
        chunk = ln1[i * elems_per_pllu:(i + 1) * elems_per_pllu]
        q = (w_q_list[i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
        q_chunks.append(q)
    q_full = np.concatenate(q_chunks)

    scores = (w_k_global.astype(np.float32) @ q_full.astype(np.float32)) / np.sqrt(float(elems_per_pllu))
    weights = softmax_fp32(scores)
    attn_out = (weights @ w_v_global.astype(np.float32)).astype(np.float16)

    # Phase 3: Residual1
    post_attn = (x.astype(np.float32) + attn_out.astype(np.float32)).astype(np.float16)

    # Phase 4: LayerNorm2
    gamma2_full = np.tile(gamma2, num_pllus)
    beta2_full = np.tile(beta2, num_pllus)
    ln2 = numpy_layernorm(post_attn, gamma2_full, beta2_full, eps)

    # Phase 5: FFN
    gate_chunks, up_chunks = [], []
    for i in range(num_pllus):
        chunk = ln2[i * elems_per_pllu:(i + 1) * elems_per_pllu]
        g = (w_gate_list[i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
        u = (w_up_list[i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
        gate_chunks.append(g)
        up_chunks.append(u)
    gate_full = np.concatenate(gate_chunks)
    up_full = np.concatenate(up_chunks)
    gate_act = numpy_silu(gate_full)
    hidden = (gate_act.astype(np.float32) * up_full.astype(np.float32)).astype(np.float16)

    ffn_chunks = []
    for i in range(num_pllus):
        out = (w_down_list[i].astype(np.float32) @ hidden.astype(np.float32)).astype(np.float16)
        ffn_chunks.append(out)
    ffn_out = np.concatenate(ffn_chunks)

    # Phase 6: Residual2
    output = (post_attn.astype(np.float32) + ffn_out.astype(np.float32)).astype(np.float16)

    return output, {
        "ln1": ln1, "q_full": q_full, "attn_out": attn_out,
        "post_attn": post_attn, "ln2": ln2, "hidden": hidden,
        "ffn_out": ffn_out,
    }


class TransformerLayerExecutor:
    """在 Tile 仿真器上执行完整 Transformer 层的辅助类

    复用 test_transformer.py 中的微程序模式, 封装为可重入方法。
    """

    # L1 slot 分配
    S_DATA = 0
    S_PARAM1 = 1
    S_OUT = 6
    S_WEIGHT = 10
    S_INPUT = 18
    LN_MEAN_SLOT = 60
    LN_SCALE_SLOT = 61
    LN_GAMMA_SLOT = 62
    LN_BETA_SLOT = 63
    L2_TEMP_BASE_SLOT = 256
    L2_TEMP_BASE = 256 * 16  # 0x1000

    def __init__(self, tile, num_pllus, elems_per_pllu):
        self.tile = tile
        self.num_pllus = num_pllus
        self.elems = elems_per_pllu

    def _run_phase(self, prog, use_barrier=False, set_pllu_ids=False):
        # 只 reset 使用的 PLLU, 其余保持 halt
        for pllu in self.tile.pllus[:self.num_pllus]:
            pllu.sequencer.reset()
        # 确保未使用的 PLLU 处于 halt 状态不干扰
        for pllu in self.tile.pllus[self.num_pllus:]:
            pllu.sequencer.halted = True
        # pllu_ids 必须在 reset 之后设置 (reset 清零全部寄存器)
        if set_pllu_ids:
            self.tile.write_pllu_ids()
        # 只加载程序到使用的 PLLU
        for pllu in self.tile.pllus[:self.num_pllus]:
            pllu.sequencer.load_program(prog)
        mask = (1 << self.num_pllus) - 1 if use_barrier else 0
        self.tile.barrier.set_barrier_mask(mask)
        return self.tile.run(max_cycles=200_000)

    def _read_all(self, slot, count_bytes=16):
        """只从前 num_pllus 个 PLLU 读取"""
        results = []
        for pllu in self.tile.pllus[:self.num_pllus]:
            out = np.frombuffer(pllu.l1.read_block(slot * 16, count_bytes),
                                dtype=np.float16).copy()
            results.append(out)
        return np.concatenate(results)

    # --- 微程序工厂 ---

    @staticmethod
    def _prog_layernorm_gather(l2_base_slot, num_pllus):
        return [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),  # S_DATA
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=l2_base_slot)),
            encode(Instruction(Opcode.ADD_R, dst=4, src1=4, src2=1)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=1 | (0 << 10) | (3 << 12))),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=l2_base_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=1)),  # S_PARAM1
            encode(Instruction(Opcode.DMA_REQ, src1=5, src2=6,
                               imm=num_pllus | (0 << 10) | (2 << 12))),
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.HALT)),
        ]

    @staticmethod
    def _prog_layernorm_normalize(data_slot, mean_slot, scale_slot,
                                   gamma_slot, beta_slot, out_slot):
        return [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=data_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=mean_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=scale_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=out_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=gamma_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=beta_slot)),
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=3, src2=4, imm=1)),  # SUB
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=5, imm=2)),  # MUL
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=7, imm=2)),  # MUL
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=8, imm=0)),  # ADD
            encode(Instruction(Opcode.HALT)),
        ]

    @staticmethod
    def _prog_mac_fp16(weight_slot, input_slot, k_count):
        return [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=weight_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=input_slot)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=k_count)),
            encode(Instruction(Opcode.HALT)),
        ]

    @staticmethod
    def _prog_vec_add(a_slot, b_slot, out_slot):
        return [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=a_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=b_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=out_slot)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]

    def do_layernorm(self, data_per_pllu, gamma, beta, eps, data_slot=0, out_slot=6):
        """完整 LayerNorm: gather + Python stats + normalize"""
        # Step A: 写数据, all-gather
        for i in range(self.num_pllus):
            self.tile.pllus[i].l1.write_block(
                data_slot * 16, data_per_pllu[i].tobytes(), is_dma=True)

        prog_gather = self._prog_layernorm_gather(self.L2_TEMP_BASE_SLOT, self.num_pllus)
        self._run_phase(prog_gather, use_barrier=True, set_pllu_ids=True)

        # Step B: Python 统计量
        l2_data = self.tile.l2.read_block(self.L2_TEMP_BASE, self.num_pllus * 16)
        gathered = np.frombuffer(l2_data, dtype=np.float16).copy()
        mean_val = np.mean(gathered.astype(np.float32))
        var_val = np.var(gathered.astype(np.float32))
        mean_fp16 = np.float16(mean_val)
        rsqrt_fp16 = np.float16(1.0 / np.sqrt(var_val + eps))

        mean_vec = np.full(self.elems, mean_fp16, dtype=np.float16)
        scale_vec = np.full(self.elems, rsqrt_fp16, dtype=np.float16)

        for i in range(self.num_pllus):
            p = self.tile.pllus[i]
            p.l1.write_block(data_slot * 16, data_per_pllu[i].tobytes())
            p.l1.write_block(self.LN_MEAN_SLOT * 16, mean_vec.tobytes())
            p.l1.write_block(self.LN_SCALE_SLOT * 16, scale_vec.tobytes())
            p.l1.write_block(self.LN_GAMMA_SLOT * 16, gamma.tobytes())
            p.l1.write_block(self.LN_BETA_SLOT * 16, beta.tobytes())

        # Step C: VEC 归一化
        prog_norm = self._prog_layernorm_normalize(
            data_slot, self.LN_MEAN_SLOT, self.LN_SCALE_SLOT,
            self.LN_GAMMA_SLOT, self.LN_BETA_SLOT, out_slot)
        self._run_phase(prog_norm)
        return self._read_all(out_slot)

    def do_mac_per_pllu(self, weights_per_pllu, input_per_pllu,
                        weight_slot=10, input_slot=18, k_count=1):
        """每 PLLU 独立 MAC FP16"""
        for i in range(self.num_pllus):
            self.tile.pllus[i].l1.write_block(weight_slot * 16, weights_per_pllu[i].tobytes())
            self.tile.pllus[i].l1.write_block(input_slot * 16, input_per_pllu[i].tobytes())

        prog = self._prog_mac_fp16(weight_slot, input_slot, k_count)
        self._run_phase(prog)
        return self._read_all(input_slot)

    def do_vec_add(self, a_per_pllu, b_per_pllu, a_slot=0, b_slot=1, out_slot=6):
        """VEC ADD: out = a + b"""
        for i in range(self.num_pllus):
            self.tile.pllus[i].l1.write_block(a_slot * 16, a_per_pllu[i].tobytes())
            self.tile.pllus[i].l1.write_block(b_slot * 16, b_per_pllu[i].tobytes())

        prog = self._prog_vec_add(a_slot, b_slot, out_slot)
        self._run_phase(prog)
        return self._read_all(out_slot)

    def do_ffn(self, ln2_sim, w_gate_list, w_up_list, w_down_list):
        """完整 FFN: gate/up MAC + SiLU + MUL + L2 gather + W_down MAC"""
        hidden_dim = self.num_pllus * self.elems
        # Phase 5A: gate/up MAC + SiLU + MUL
        table, lut_xmin, lut_xmax = make_silu_table(256)
        lut_inv = np.float32(1.0 / (lut_xmax - lut_xmin))
        lut_header = np.array([lut_xmin, lut_xmax, lut_inv], dtype=np.float32).tobytes()
        lut_data = lut_header + table.tobytes()
        zero_vec = np.zeros(self.elems, dtype=np.float16)

        WGATE_SLOT = 0
        WUP_SLOT = 8
        INPUT1_SLOT = 16
        INPUT2_SLOT = 18
        GATE_SLOT = 17
        ZERO_SLOT = 19
        LUT_SLOT = 20
        HIDDEN_SLOT = 54

        for i in range(self.num_pllus):
            p = self.tile.pllus[i]
            chunk = ln2_sim[i * self.elems:(i + 1) * self.elems]
            p.l1.write_block(WGATE_SLOT * 16, w_gate_list[i].tobytes(), is_dma=True)
            p.l1.write_block(WUP_SLOT * 16, w_up_list[i].tobytes(), is_dma=True)
            p.l1.write_block(INPUT1_SLOT * 16, chunk.tobytes(), is_dma=True)
            p.l1.write_block(INPUT2_SLOT * 16, chunk.tobytes(), is_dma=True)
            p.l1.write_block(ZERO_SLOT * 16, zero_vec.tobytes(), is_dma=True)
            p.l1.write_block(LUT_SLOT * 16, lut_data, is_dma=True)

        prog_ph1 = [
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=WGATE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=INPUT1_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=GATE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=ZERO_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=WUP_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=INPUT2_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=7, src2=8, imm=1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=LUT_SLOT)),
            encode(Instruction(Opcode.SET_LUT, src1=9, imm=256)),
            encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=GATE_SLOT)),
            encode(Instruction(Opcode.LUT_EXEC, dst=10, src1=5, imm=8)),
            encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=HIDDEN_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=11, src1=10, src2=8, imm=2)),
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=HIDDEN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=self.L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=13, src1=13, src2=1)),
            encode(Instruction(Opcode.DMA_REQ, src1=12, src2=13,
                               imm=1 | (0 << 10) | (3 << 12))),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        self._run_phase(prog_ph1, use_barrier=True, set_pllu_ids=True)

        # 读取 L2 中的 hidden
        l2_bytes = self.tile.l2.read_block(self.L2_TEMP_BASE, self.num_pllus * 16)
        hidden_sim = np.frombuffer(l2_bytes, dtype=np.float16).copy()

        # Phase 5B: W_down MAC
        # L1 布局 (DMA 半区, 32KB = 2048 slots):
        # W_down 权重: k_down 块 × 128B = k_down*8 slots
        # hidden 输入: k_down slots
        # 需要避免重叠
        k_down = self.num_pllus
        FULL_HIDDEN_SLOT = 0  # hidden 从 L2 读回: k_down slots (0 ~ k_down-1)
        WDOWN_SLOT = k_down   # W_down 权重起始: k_down*8 slots
        wdown_end = WDOWN_SLOT + k_down * 8
        MAC_INPUT_SLOT = wdown_end  # MAC 输入: k_down slots
        ZERO_SLOT_PH2 = MAC_INPUT_SLOT + k_down  # 零向量

        for i in range(self.num_pllus):
            p = self.tile.pllus[i]
            wd = w_down_list[i]  # (elems, hidden_dim)
            # MAC k=k_down 格式: (k, 8, 8)
            wd_blocks = wd.reshape(self.elems, k_down, 8).transpose(1, 0, 2)
            p.l1.write_block(WDOWN_SLOT * 16, wd_blocks.tobytes(), is_dma=True)
            p.l1.write_block(ZERO_SLOT_PH2 * 16, zero_vec.tobytes(), is_dma=True)

        prog_ph2 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=self.L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=FULL_HIDDEN_SLOT)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=self.num_pllus | (0 << 10) | (2 << 12))),
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # 复制 hidden 到 MAC 输入
            encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=ZERO_SLOT_PH2)),  # 零向量
        ]
        # 逐 slot 复制 hidden → MAC_INPUT_SLOT (VEC ADD zero)
        for j in range(self.num_pllus):
            prog_ph2 += [
                encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=FULL_HIDDEN_SLOT + j)),
                encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=MAC_INPUT_SLOT + j)),
                encode(Instruction(Opcode.VEC_OP, dst=9, src1=5, src2=13, imm=0)),
            ]
        prog_ph2 += [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=14, imm=WDOWN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=15, imm=MAC_INPUT_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=14, src2=15, imm=k_down)),
            encode(Instruction(Opcode.HALT)),
        ]
        self._run_phase(prog_ph2)
        return self._read_all(MAC_INPUT_SLOT), hidden_sim

    def execute_full_layer(self, x_per_pllu, gamma1, beta1, gamma2, beta2,
                           w_q_list, w_k_global, w_v_global,
                           w_gate_list, w_up_list, w_down_list,
                           seq_len, eps=1e-5):
        """执行完整 Transformer 层, 返回最终输出"""
        hidden_dim = self.num_pllus * self.elems

        # Phase 1: LayerNorm1
        ln1_sim = self.do_layernorm(x_per_pllu, gamma1, beta1, eps)

        # Phase 2: Attention (MAC W_q)
        ln1_chunks = [ln1_sim[i * self.elems:(i + 1) * self.elems].copy()
                      for i in range(self.num_pllus)]
        q_sim = self.do_mac_per_pllu(w_q_list, ln1_chunks)

        # Attention: Python softmax + weighted V
        scores_sim = (w_k_global.astype(np.float32) @ q_sim.astype(np.float32)) / np.sqrt(float(self.elems))
        weights_sim = softmax_fp32(scores_sim).astype(np.float16)
        attn_out_sim = (weights_sim.astype(np.float32) @ w_v_global.astype(np.float32)).astype(np.float16)

        # Phase 3: Residual1
        attn_chunks = [attn_out_sim[i * self.elems:(i + 1) * self.elems].copy()
                       for i in range(self.num_pllus)]
        post_attn_sim = self.do_vec_add(x_per_pllu, attn_chunks)
        post_attn_per_pllu = [post_attn_sim[i * self.elems:(i + 1) * self.elems].copy()
                              for i in range(self.num_pllus)]

        # Phase 4: LayerNorm2
        ln2_sim = self.do_layernorm(post_attn_per_pllu, gamma2, beta2, eps)

        # Phase 5: FFN
        ffn_sim, _ = self.do_ffn(ln2_sim, w_gate_list, w_up_list, w_down_list)

        # Phase 6: Residual2
        ffn_chunks = [ffn_sim[i * self.elems:(i + 1) * self.elems].copy()
                      for i in range(self.num_pllus)]
        final = self.do_vec_add(post_attn_per_pllu, ffn_chunks)
        return final


def generate_layer_weights(rng, num_pllus, elems, seq_len, scale=0.3):
    """生成一层 Transformer 所需全部权重"""
    hidden_dim = num_pllus * elems
    gamma1 = rng.uniform(0.8, 1.2, elems).astype(np.float16)
    beta1 = rng.uniform(-0.1, 0.1, elems).astype(np.float16)
    gamma2 = rng.uniform(0.8, 1.2, elems).astype(np.float16)
    beta2 = rng.uniform(-0.1, 0.1, elems).astype(np.float16)

    w_q = [(rng.standard_normal((elems, elems)) * scale).astype(np.float16) for _ in range(num_pllus)]
    w_k = (rng.standard_normal((seq_len, hidden_dim)) * scale).astype(np.float16)
    w_v = (rng.standard_normal((seq_len, hidden_dim)) * scale).astype(np.float16)
    w_gate = [(rng.standard_normal((elems, elems)) * scale).astype(np.float16) for _ in range(num_pllus)]
    w_up = [(rng.standard_normal((elems, elems)) * scale).astype(np.float16) for _ in range(num_pllus)]
    w_down = [(rng.standard_normal((elems, hidden_dim)) * 0.2).astype(np.float16) for _ in range(num_pllus)]

    return {
        "gamma1": gamma1, "beta1": beta1,
        "gamma2": gamma2, "beta2": beta2,
        "w_q": w_q, "w_k": w_k, "w_v": w_v,
        "w_gate": w_gate, "w_up": w_up, "w_down": w_down,
    }


# ============================================================
# Step 5.1: 单层精度验证
# ============================================================

class TestSingleLayerPrecision:
    """Step 5.1: 单层 Attention+FFN 精度对比 numpy 参考"""

    NUM_PLLUS = 4
    ELEMS = 8
    SEQ_LEN = 4

    def _run_layer_and_compare(self, rng, num_pllus=None, elems=None, seq_len=None,
                               cosine_threshold=0.99):
        """执行单层 Transformer 并与 numpy 参考对比"""
        num_pllus = num_pllus or self.NUM_PLLUS
        elems = elems or self.ELEMS
        seq_len = seq_len or self.SEQ_LEN
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)

        tile = Tile(rows=2, cols=2, dram_size=1 << 20)
        exe = TransformerLayerExecutor(tile, num_pllus, elems)

        # 生成权重
        weights = generate_layer_weights(rng, num_pllus, elems, seq_len)

        # 生成输入
        x_all = (rng.standard_normal(hidden_dim) * 0.5).astype(np.float16)
        x_per_pllu = [x_all[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]

        # 仿真执行
        sim_out = exe.execute_full_layer(
            x_per_pllu,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            seq_len, eps,
        )

        # numpy 参考
        ref_out, _ = numpy_transformer_layer(
            x_all,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            num_pllus, elems, seq_len, eps,
        )

        # 验证
        sim = cosine_similarity(sim_out, ref_out)
        assert sim > cosine_threshold, (
            f"单层 cosine_sim={sim:.6f} < {cosine_threshold}\n"
            f"  hidden_dim={hidden_dim}, num_heads={num_pllus}, seq_len={seq_len}"
        )
        assert np.all(np.isfinite(sim_out)), "输出包含 NaN/Inf"
        return sim

    def test_single_layer_attention_ffn_cosine(self):
        """单层 Attention+FFN, cosine > 0.99 (基准配置 hidden_dim=32)"""
        rng = np.random.default_rng(8001)
        sim = self._run_layer_and_compare(rng, cosine_threshold=0.99)
        assert sim > 0.99

    def test_single_layer_different_hidden_dim_64(self):
        """hidden_dim=64 (8 PLLU x 8 elem) 配置"""
        rng = np.random.default_rng(8002)
        # 8 PLLU 需要更大 tile, 但实际只用前8个
        tile = Tile(rows=4, cols=4, dram_size=1 << 20)
        num_pllus = 8
        elems = 8
        seq_len = 4
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)

        exe = TransformerLayerExecutor(tile, num_pllus, elems)
        weights = generate_layer_weights(rng, num_pllus, elems, seq_len)
        x_all = (rng.standard_normal(hidden_dim) * 0.5).astype(np.float16)
        x_per_pllu = [x_all[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]

        sim_out = exe.execute_full_layer(
            x_per_pllu,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            seq_len, eps,
        )

        ref_out, _ = numpy_transformer_layer(
            x_all,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            num_pllus, elems, seq_len, eps,
        )

        sim = cosine_similarity(sim_out, ref_out)
        assert sim > 0.95, f"hidden_dim=64 cosine={sim:.6f}"

    def test_single_layer_different_hidden_dim_128(self):
        """hidden_dim=128 (16 PLLU x 8 elem) 配置 (缩减 seq_len 降低计算量)"""
        rng = np.random.default_rng(8003)
        tile = Tile(rows=4, cols=4, dram_size=1 << 20)
        num_pllus = 16
        elems = 8
        seq_len = 2  # 缩减以控制计算量
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)

        exe = TransformerLayerExecutor(tile, num_pllus, elems)
        weights = generate_layer_weights(rng, num_pllus, elems, seq_len)
        x_all = (rng.standard_normal(hidden_dim) * 0.3).astype(np.float16)
        x_per_pllu = [x_all[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]

        sim_out = exe.execute_full_layer(
            x_per_pllu,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            seq_len, eps,
        )

        ref_out, _ = numpy_transformer_layer(
            x_all,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            num_pllus, elems, seq_len, eps,
        )

        sim = cosine_similarity(sim_out, ref_out)
        assert sim > 0.85, f"hidden_dim=128 cosine={sim:.6f}"

    def test_single_layer_different_num_heads_2(self):
        """num_heads=2 (2 PLLU) 配置"""
        rng = np.random.default_rng(8010)
        tile = Tile(rows=2, cols=2, dram_size=1 << 20)
        num_pllus = 2
        elems = 8
        seq_len = 4
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)

        exe = TransformerLayerExecutor(tile, num_pllus, elems)
        weights = generate_layer_weights(rng, num_pllus, elems, seq_len)
        x_all = (rng.standard_normal(hidden_dim) * 0.5).astype(np.float16)
        x_per_pllu = [x_all[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]

        sim_out = exe.execute_full_layer(
            x_per_pllu,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            seq_len, eps,
        )

        ref_out, _ = numpy_transformer_layer(
            x_all,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            num_pllus, elems, seq_len, eps,
        )

        sim = cosine_similarity(sim_out, ref_out)
        assert sim > 0.99, f"num_heads=2 cosine={sim:.6f}"

    def test_single_layer_different_num_heads_8(self):
        """num_heads=8 (8 PLLU) 配置"""
        rng = np.random.default_rng(8011)
        tile = Tile(rows=4, cols=4, dram_size=1 << 20)
        num_pllus = 8
        elems = 8
        seq_len = 4
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)

        exe = TransformerLayerExecutor(tile, num_pllus, elems)
        weights = generate_layer_weights(rng, num_pllus, elems, seq_len)
        x_all = (rng.standard_normal(hidden_dim) * 0.5).astype(np.float16)
        x_per_pllu = [x_all[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]

        sim_out = exe.execute_full_layer(
            x_per_pllu,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            seq_len, eps,
        )

        ref_out, _ = numpy_transformer_layer(
            x_all,
            weights["gamma1"], weights["beta1"],
            weights["gamma2"], weights["beta2"],
            weights["w_q"], weights["w_k"], weights["w_v"],
            weights["w_gate"], weights["w_up"], weights["w_down"],
            num_pllus, elems, seq_len, eps,
        )

        sim = cosine_similarity(sim_out, ref_out)
        assert sim > 0.95, f"num_heads=8 cosine={sim:.6f}"

    def test_single_layer_w4a4_vs_numpy(self):
        """W4A4 模式单层精度验证: INT4 权重 + INT4 激活 + dequant → FP16

        使用单 PLLU 的 MAC W4A4 进行 attention Q 投影,
        对比 numpy 参考 (同精度 INT4 计算) 的 dequant 输出。
        """
        rng = np.random.default_rng(8020)
        pllu = Pllu(pllu_id=0)

        # W4A4 权重 (-8~7)
        w_int4 = rng.integers(-4, 5, size=(1, 8, 8)).astype(np.int8)
        # 激活量化到 INT4 范围
        a_int4 = rng.integers(-4, 5, size=(1, 8)).astype(np.int8)
        # dequant scale
        scale = rng.uniform(0.01, 0.1, 8).astype(np.float16)

        # numpy 参考: INT32 累加 → dequant
        accum_ref = (w_int4[0].astype(np.int32) @ a_int4[0].astype(np.int32))
        dequant_ref = (accum_ref.astype(np.float32) * scale.astype(np.float32)).astype(np.float16)

        # 写入 L1: W4A4 权重打包
        w_packed = pack_int4(w_int4)
        a_packed = pack_int4(a_int4)

        pllu.l1.write_block(0x000, w_packed)      # 32B
        pllu.l1.write_block(0x100, a_packed)       # 4B
        pllu.l1.write_block(0x200, scale.tobytes())  # 16B

        # MAC_CONFIG: W4A4 + dequant = 0b10000
        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b10000)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x200 // 16)),
            encode(Instruction(Opcode.MAC_SET_SCALE, src1=3)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x000 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=4, src2=5, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # 读取结果
        result = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)

        sim = cosine_similarity(result, dequant_ref)
        assert sim > 0.99, (
            f"W4A4 dequant cosine={sim:.6f}\n"
            f"  result={result}\n  ref={dequant_ref}"
        )
        np.testing.assert_allclose(
            result.astype(float), dequant_ref.astype(float),
            rtol=0.02, atol=0.02,
            err_msg="W4A4 dequant 精度超出容差"
        )

    def test_single_layer_fp16_vs_numpy(self):
        """FP16 模式单层精度验证: 完整 Attention+FFN 数据流

        使用 4 PLLU Tile 的完整 FP16 数据通路, 对比 numpy 参考。
        与 test_single_layer_attention_ffn_cosine 类似但使用不同随机种子,
        重点验证 FP16 精度链完整性。
        """
        rng = np.random.default_rng(8030)
        sim = self._run_layer_and_compare(rng, cosine_threshold=0.99)
        assert sim > 0.99, f"FP16 完整层 cosine={sim:.6f}"


# ============================================================
# Step 5.2: 多层连续执行
# ============================================================

class TestMultiLayerExecution:
    """Step 5.2: 多层连续 Transformer 执行, 验证精度衰减可控"""

    NUM_PLLUS = 4
    ELEMS = 8
    SEQ_LEN = 4

    def _run_n_layers(self, n_layers, rng, cosine_threshold,
                      num_pllus=None, elems=None, seq_len=None, scale=0.2):
        """执行 N 层连续 Transformer, 返回仿真输出和参考输出"""
        num_pllus = num_pllus or self.NUM_PLLUS
        elems = elems or self.ELEMS
        seq_len = seq_len or self.SEQ_LEN
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)

        rows = max(2, int(np.ceil(np.sqrt(num_pllus))))
        cols = max(2, int(np.ceil(num_pllus / rows)))
        tile = Tile(rows=rows, cols=cols, dram_size=1 << 20)
        exe = TransformerLayerExecutor(tile, num_pllus, elems)

        # 输入
        x_all = (rng.standard_normal(hidden_dim) * 0.5).astype(np.float16)
        x_sim = x_all.copy()
        x_ref = x_all.copy()

        for layer_idx in range(n_layers):
            layer_rng = np.random.default_rng(rng.integers(0, 2**31) + layer_idx)
            weights = generate_layer_weights(layer_rng, num_pllus, elems, seq_len, scale)

            # 仿真执行
            x_per_pllu = [x_sim[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]
            x_sim = exe.execute_full_layer(
                x_per_pllu,
                weights["gamma1"], weights["beta1"],
                weights["gamma2"], weights["beta2"],
                weights["w_q"], weights["w_k"], weights["w_v"],
                weights["w_gate"], weights["w_up"], weights["w_down"],
                seq_len, eps,
            )

            # numpy 参考
            x_ref, _ = numpy_transformer_layer(
                x_ref,
                weights["gamma1"], weights["beta1"],
                weights["gamma2"], weights["beta2"],
                weights["w_q"], weights["w_k"], weights["w_v"],
                weights["w_gate"], weights["w_up"], weights["w_down"],
                num_pllus, elems, seq_len, eps,
            )

            assert np.all(np.isfinite(x_sim)), f"Layer {layer_idx}: 仿真输出 NaN/Inf"
            assert np.all(np.isfinite(x_ref)), f"Layer {layer_idx}: 参考输出 NaN/Inf"

        sim = cosine_similarity(x_sim, x_ref)
        assert sim > cosine_threshold, (
            f"{n_layers}层 cosine={sim:.6f} < {cosine_threshold}"
        )
        return x_sim, x_ref, sim

    def test_4_layer_cosine(self):
        """4层连续 Attention+FFN, cosine > 0.97"""
        rng = np.random.default_rng(9001)
        _, _, sim = self._run_n_layers(4, rng, cosine_threshold=0.97)
        assert sim > 0.97, f"4层 cosine={sim:.6f}"

    def test_8_layer_cosine(self):
        """8层连续 Attention+FFN, cosine > 0.95"""
        rng = np.random.default_rng(9002)
        _, _, sim = self._run_n_layers(8, rng, cosine_threshold=0.95, scale=0.15)
        assert sim > 0.95, f"8层 cosine={sim:.6f}"

    def test_multilayer_residual_connection(self):
        """验证层间残差连接正确: 每层输出 = 前层输出 + Transformer变换

        如果残差连接断裂, 信号会发散或坍缩。
        验证方法: 比较每层输出的 L2-norm, 应在合理范围内波动而非指数爆炸/衰减。
        """
        rng = np.random.default_rng(9003)
        num_pllus = 4
        elems = 8
        seq_len = 4
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)
        n_layers = 4

        tile = Tile(rows=2, cols=2, dram_size=1 << 20)
        exe = TransformerLayerExecutor(tile, num_pllus, elems)

        x_all = (rng.standard_normal(hidden_dim) * 0.5).astype(np.float16)
        x_sim = x_all.copy()
        norms = [float(np.linalg.norm(x_sim.astype(np.float32)))]

        for layer_idx in range(n_layers):
            layer_rng = np.random.default_rng(9003 * 100 + layer_idx)
            weights = generate_layer_weights(layer_rng, num_pllus, elems, seq_len, scale=0.2)

            x_per_pllu = [x_sim[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]
            x_sim = exe.execute_full_layer(
                x_per_pllu,
                weights["gamma1"], weights["beta1"],
                weights["gamma2"], weights["beta2"],
                weights["w_q"], weights["w_k"], weights["w_v"],
                weights["w_gate"], weights["w_up"], weights["w_down"],
                seq_len, eps,
            )
            cur_norm = float(np.linalg.norm(x_sim.astype(np.float32)))
            norms.append(cur_norm)
            assert np.all(np.isfinite(x_sim)), f"Layer {layer_idx}: NaN/Inf"

        # 残差连接正确性验证:
        # 1. norm 不应指数爆炸 (ratio < 10x)
        # 2. norm 不应坍缩到零 (> 0.01 * initial)
        initial_norm = norms[0]
        for i, norm in enumerate(norms[1:], 1):
            ratio = norm / (initial_norm + 1e-10)
            assert ratio < 10.0, (
                f"Layer {i}: norm 爆炸 ratio={ratio:.2f}, "
                f"norm={norm:.4f}, initial={initial_norm:.4f}"
            )
            assert norm > 0.01 * initial_norm, (
                f"Layer {i}: norm 坍缩 norm={norm:.6f}, initial={initial_norm:.4f}"
            )

        # 额外: 最终输出与输入不应完全相同 (Transformer 确实在变换)
        final_sim = cosine_similarity(x_all, x_sim)
        assert final_sim < 0.999, f"4层后输出与输入过于相似 sim={final_sim:.6f}"


# ============================================================
# Step 5.3: 多token推理循环
# ============================================================

class TestMultiTokenInference:
    """Step 5.3: 多token连续推理, 验证稳定性和 position 管理"""

    NUM_PLLUS = 4
    ELEMS = 8
    SEQ_LEN = 4

    def test_multi_token_generation_10(self):
        """10个token连续生成, 验证每个token输出有限且不同

        模拟自回归生成: 每个token用上一个token的输出作为下一层输入。
        使用 numpy+sim 混合验证, 确保多次重用 Tile 不引入状态泄漏。
        """
        rng = np.random.default_rng(10001)
        num_pllus = self.NUM_PLLUS
        elems = self.ELEMS
        seq_len = self.SEQ_LEN
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)
        n_tokens = 10

        tile = Tile(rows=2, cols=2, dram_size=1 << 20)
        exe = TransformerLayerExecutor(tile, num_pllus, elems)

        # 固定权重 (所有 token 共享同一模型)
        weights = generate_layer_weights(rng, num_pllus, elems, seq_len)

        outputs = []
        # 初始输入 (模拟 embedding 输出)
        x = (rng.standard_normal(hidden_dim) * 0.5).astype(np.float16)

        for token_idx in range(n_tokens):
            x_per_pllu = [x[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]

            # 设置 position
            tile.write_position(token_idx)

            out = exe.execute_full_layer(
                x_per_pllu,
                weights["gamma1"], weights["beta1"],
                weights["gamma2"], weights["beta2"],
                weights["w_q"], weights["w_k"], weights["w_v"],
                weights["w_gate"], weights["w_up"], weights["w_down"],
                seq_len, eps,
            )

            # 验证
            assert np.all(np.isfinite(out)), f"Token {token_idx}: 输出 NaN/Inf"
            outputs.append(out.copy())

            # 下一个 token 用当前输出作为输入 (自回归)
            x = out

        # 验证连续 token 输出互不相同 (防止状态泄漏)
        for i in range(1, n_tokens):
            sim = cosine_similarity(outputs[i - 1], outputs[i])
            # 连续 token 应有显著差异 (残差连接使相似度较高但不应完全相同)
            assert sim < 0.9999, (
                f"Token {i-1}→{i}: 过于相似 sim={sim:.6f}, 可能状态泄漏"
            )

        # 验证第一个和最后一个 token 输出不同
        sim_first_last = cosine_similarity(outputs[0], outputs[-1])
        assert sim_first_last < 0.999, (
            f"首尾 token 过于相似 sim={sim_first_last:.6f}"
        )

    def test_position_update_per_token(self):
        """验证每 token R2=current_position 正确更新

        在微程序中读取 R2 值并写回 L1, 验证每次 tile.write_position()
        正确传播到所有 PLLU。
        """
        tile = Tile(rows=2, cols=2, dram_size=1 << 20)
        tile.write_pllu_ids()
        num_pllus = 4

        # 微程序: 将 R2 值作为 FP16 写到 L1 slot 0 的第一个元素
        prog = [
            # R3 = 0 (slot 地址)
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            # STORE_L1: L1[R3+0] = R2
            encode(Instruction(Opcode.STORE_L1, src2=2, src1=3, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]

        for token_idx in range(16):
            position = token_idx * 3 + 7  # 非线性 position 序列

            for pllu in tile.pllus:
                pllu.sequencer.reset()
            # write_position 必须在 reset 之后 (reset 清零所有寄存器)
            tile.write_pllu_ids()
            tile.write_position(position)
            tile.load_program(prog)
            tile.run(max_cycles=1000)

            # 验证每个 PLLU 的 R2 值
            for pllu in tile.pllus[:num_pllus]:
                assert pllu.sequencer.regs[2] == position, (
                    f"Token {token_idx}: PLLU {pllu.pllu_id} R2={pllu.sequencer.regs[2]}, "
                    f"expected {position}"
                )
                # 验证 L1 写回值 (STORE_L1 写回的是 16-bit 值)
                stored = pllu.l1.read_word(0)
                assert stored == (position & 0xFFFF), (
                    f"Token {token_idx}: PLLU {pllu.pllu_id} L1[0]={stored:#06x}, "
                    f"expected {position & 0xFFFF:#06x}"
                )

    def test_prefill_then_decode(self):
        """Prefill(多token并行)→Decode(逐token)切换

        Prefill 阶段: 多个 token 的输入一起送入 (模拟 batch 处理)
        Decode 阶段: 逐 token 处理 (自回归)
        验证切换不引入异常。
        """
        rng = np.random.default_rng(10010)
        num_pllus = self.NUM_PLLUS
        elems = self.ELEMS
        seq_len = self.SEQ_LEN
        hidden_dim = num_pllus * elems
        eps = np.float32(1e-5)

        tile = Tile(rows=2, cols=2, dram_size=1 << 20)
        exe = TransformerLayerExecutor(tile, num_pllus, elems)
        weights = generate_layer_weights(rng, num_pllus, elems, seq_len)

        # --- Prefill 阶段: 处理 4 个 prompt token ---
        prefill_tokens = 4
        prefill_outputs = []
        for t in range(prefill_tokens):
            x = (rng.standard_normal(hidden_dim) * 0.5).astype(np.float16)
            x_per_pllu = [x[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]
            tile.write_position(t)

            out = exe.execute_full_layer(
                x_per_pllu,
                weights["gamma1"], weights["beta1"],
                weights["gamma2"], weights["beta2"],
                weights["w_q"], weights["w_k"], weights["w_v"],
                weights["w_gate"], weights["w_up"], weights["w_down"],
                seq_len, eps,
            )
            assert np.all(np.isfinite(out)), f"Prefill token {t}: NaN/Inf"
            prefill_outputs.append(out.copy())

        # --- Decode 阶段: 自回归生成 6 个 token ---
        decode_tokens = 6
        x = prefill_outputs[-1]  # 用最后一个 prefill 输出作为 decode 起点
        decode_outputs = []

        for t in range(decode_tokens):
            position = prefill_tokens + t
            x_per_pllu = [x[i * elems:(i + 1) * elems].copy() for i in range(num_pllus)]
            tile.write_position(position)

            out = exe.execute_full_layer(
                x_per_pllu,
                weights["gamma1"], weights["beta1"],
                weights["gamma2"], weights["beta2"],
                weights["w_q"], weights["w_k"], weights["w_v"],
                weights["w_gate"], weights["w_up"], weights["w_down"],
                seq_len, eps,
            )
            assert np.all(np.isfinite(out)), f"Decode token {t}: NaN/Inf"
            decode_outputs.append(out.copy())
            x = out

        # 验证: prefill 和 decode 输出都有限
        all_outputs = prefill_outputs + decode_outputs
        for i, o in enumerate(all_outputs):
            assert np.all(np.isfinite(o)), f"Output {i}: NaN/Inf"

        # 验证: decode 阶段输出连续变化
        for i in range(1, len(decode_outputs)):
            sim = cosine_similarity(decode_outputs[i - 1], decode_outputs[i])
            assert sim < 0.9999, f"Decode {i-1}→{i}: 过于相似 sim={sim:.6f}"

        # 验证: prefill 最后一个 token 和 decode 第一个 token 不同
        # (切换点不应产生重复)
        sim_switch = cosine_similarity(prefill_outputs[-1], decode_outputs[0])
        assert sim_switch < 0.999, f"Prefill→Decode 切换点输出过于相似 sim={sim_switch:.6f}"

    def test_logits_dma_to_l2(self):
        """验证 logits 通过 DMA 正确传回 L2

        模拟最后一层输出 (logits) DMA 到 L2 的完整路径:
        1. 每 PLLU 计算出 8 个 FP16 logits
        2. DMA L1→L2: 每 PLLU 把自己的 logits 写到 L2 对应位置
        3. BARRIER 同步
        4. 验证 L2 中 logits 数据完整正确
        """
        rng = np.random.default_rng(10020)
        num_pllus = self.NUM_PLLUS
        elems = self.ELEMS
        hidden_dim = num_pllus * elems

        tile = Tile(rows=2, cols=2, dram_size=1 << 20)

        # 模拟每个 PLLU 的 logits 输出
        logits_per_pllu = []
        for i in range(num_pllus):
            logits = (rng.standard_normal(elems) * 2.0).astype(np.float16)
            logits_per_pllu.append(logits)
            # 写到 DMA 半区 slot 0
            tile.pllus[i].l1.write_block(0, logits.tobytes(), is_dma=True)

        L2_LOGITS_BASE_SLOT = 512  # L2 logits 起始地址 = 512*16 = 0x2000

        # 微程序: DMA L1[slot 0] → L2[base + pllu_id], BARRIER
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),  # L1 src slot
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L2_LOGITS_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=4, src1=4, src2=1)),  # + pllu_id
            # DMA L1→L2: 1 slot, direction=3 (L1→L2)
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=1 | (0 << 10) | (3 << 12))),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]

        for pllu in tile.pllus:
            pllu.sequencer.reset()
        # pllu_ids 必须在 reset 之后设置 (reset 清零 R1)
        tile.write_pllu_ids()
        tile.load_program(prog)
        tile.barrier.set_barrier_mask((1 << num_pllus) - 1)
        tile.run(max_cycles=100_000)

        # 验证 L2 中的 logits
        l2_logits_addr = L2_LOGITS_BASE_SLOT * 16
        for i in range(num_pllus):
            l2_data = tile.l2.read_block(l2_logits_addr + i * 16, 16)
            l2_logits = np.frombuffer(l2_data, dtype=np.float16).copy()
            np.testing.assert_array_equal(
                l2_logits, logits_per_pllu[i],
                err_msg=f"PLLU {i}: L2 logits 不匹配"
            )

        # 验证拼接后的完整 logits
        full_logits_bytes = tile.l2.read_block(l2_logits_addr, num_pllus * 16)
        full_logits = np.frombuffer(full_logits_bytes, dtype=np.float16).copy()
        expected_logits = np.concatenate(logits_per_pllu)
        np.testing.assert_array_equal(
            full_logits, expected_logits,
            err_msg="L2 完整 logits 不匹配"
        )

        # 模拟 RISC-V 从 L2 读取做 top-k (验证 L2 可读性)
        # 找 top-1 (argmax)
        argmax_idx = int(np.argmax(full_logits))
        assert 0 <= argmax_idx < hidden_dim
        assert full_logits[argmax_idx] == np.max(expected_logits)


# ============================================================
# Step 5.4: GQA KV Cache 选择性写入
# ============================================================

PARAM_TABLE_BASE = 0x7E00  # L1 参数表起始 (Buffer A 最高512B)
PARAM_ENTRY_SIZE = 8       # 每层: weight_offset(2B)+kv_offset(2B)+act_offset(2B)+pad(2B)


class TestGqaKvCache:
    """GQA 4:1 — 仅 pllu_id % 4 == 0 的 PLLU 写 KV Cache"""

    @staticmethod
    def _make_gqa_write_program():
        """微程序: 检查 pllu_id%4==0, 满足则 DMA L1->DRAM (KV base)

        寄存器约定: R0=0, R1=pllu_id
        逻辑:
          R3 = 3
          R4 = R1 AND R3      (pllu_id & 3)
          R5 = CMP_R(R4, R0, EQ)  (== 0 ? 1 : 0)
          if R5: DMA_REQ L1->DRAM, 1 slot, dst offset = R1 (pllu_id)
          HALT
        """
        return [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=3)),              # 0
            encode(Instruction(Opcode.AND_R, dst=4, src1=1, src2=3)),        # 1
            encode(Instruction(Opcode.CMP_R, dst=5, src1=4, src2=0, imm=1)),# 2: EQ
            encode(Instruction(Opcode.BRANCH_IF, src1=5, imm=2)),           # 3: taken->5
            encode(Instruction(Opcode.BRANCH, imm=4)),                      # 4: ->8 HALT
            # writer path: src=slot 0, dst offset=R1(pllu_id)
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0)),             # 5
            encode(Instruction(Opcode.DMA_REQ, src1=6, src2=1,
                               imm=1 | (1 << 10) | (1 << 12))),            # 6: KV base, L1->DRAM
            encode(Instruction(Opcode.HALT)),                                # 7
            encode(Instruction(Opcode.HALT)),                                # 8
        ]

    def test_gqa_only_mod4_writes(self):
        """创建 8 个 PLLU(id=0-7), 验证只有 id=0,4 写 KV Cache"""
        tile = Tile(rows=2, cols=4, dram_size=64 * 1024)
        tile.write_pllu_ids()

        kv_base = 0x1000
        tile.set_dma_bases(kv=kv_base)

        # 每个 PLLU 的 DMA 侧写入带有 pllu_id 标记的数据
        for i, pllu in enumerate(tile.pllus):
            data = np.full(8, float(i + 1), dtype=np.float16)
            pllu.l1.write_block(0, data.tobytes(), is_dma=True)

        # 清零 DRAM KV 区域 (8 PLLU * 16B each)
        tile.dram[kv_base:kv_base + 8 * 16] = b'\x00' * (8 * 16)

        tile.load_program(self._make_gqa_write_program())
        tile.run(max_cycles=10_000)

        # 验证 writer PLLUs (id=0, id=4) 写了 DRAM
        for pid in [0, 4]:
            region = np.frombuffer(
                tile.dram_read_block(kv_base + pid * 16, 16), dtype=np.float16)
            expected_val = np.float16(pid + 1)
            assert np.all(region == expected_val), (
                f"PLLU {pid} (writer) 应写入 {expected_val}, 实际 {region}")

        # 验证 non-writer PLLUs 的 DRAM 区域仍为零
        for pid in [1, 2, 3, 5, 6, 7]:
            region = np.frombuffer(
                tile.dram_read_block(kv_base + pid * 16, 16), dtype=np.float16)
            assert np.all(region == 0), (
                f"PLLU {pid} (non-writer) 不应写 DRAM, 实际 {region}")

    def test_gqa_non_writer_no_l2_write(self):
        """监控 non-writer 的 DMA 传输计数为零"""
        tile = Tile(rows=2, cols=4, dram_size=64 * 1024)
        tile.write_pllu_ids()

        kv_base = 0x2000
        tile.set_dma_bases(kv=kv_base)

        # 记录初始 DMA 传输计数
        initial_counts = [pllu.dma.transfer_count for pllu in tile.pllus]

        for i, pllu in enumerate(tile.pllus):
            data = np.full(8, float(i + 100), dtype=np.float16)
            pllu.l1.write_block(0, data.tobytes(), is_dma=True)

        tile.load_program(self._make_gqa_write_program())
        tile.run(max_cycles=10_000)

        for i, pllu in enumerate(tile.pllus):
            delta = pllu.dma.transfer_count - initial_counts[i]
            if pllu.pllu_id % 4 == 0:
                assert delta >= 1, (
                    f"PLLU {pllu.pllu_id} (writer) 应有 DMA 传输, delta={delta}")
            else:
                assert delta == 0, (
                    f"PLLU {pllu.pllu_id} (non-writer) 不应有 DMA 传输, delta={delta}")

    def test_kv_cache_address_increment(self):
        """KV 地址随 position 递增: position=p 时写入 offset=p"""
        tile = Tile(rows=1, cols=1, dram_size=64 * 1024)
        tile.write_pllu_ids()  # PLLU 0, 0%4==0 -> writer

        kv_base = 0x1000
        num_positions = 8
        tile.set_dma_bases(kv=kv_base)

        tile.dram[kv_base:kv_base + num_positions * 16] = (
            b'\x00' * (num_positions * 16))

        for pos in range(num_positions):
            data = np.full(8, float(pos + 1), dtype=np.float16)
            tile.pllus[0].l1.write_block(0, data.tobytes(), is_dma=True)

            tile.pllus[0].sequencer.reset()
            tile.pllus[0].sequencer.regs[1] = 0   # pllu_id=0
            tile.pllus[0].sequencer.regs[2] = pos  # current_position

            prog = [
                encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0)),
                encode(Instruction(Opcode.DMA_REQ, src1=6, src2=2,
                                   imm=1 | (1 << 10) | (1 << 12))),
                encode(Instruction(Opcode.HALT)),
            ]
            tile.pllus[0].sequencer.load_program(prog)
            tile.pllus[0].sequencer.run()

        for pos in range(num_positions):
            addr = kv_base + pos * 16
            kv_data = np.frombuffer(tile.dram_read_block(addr, 16), dtype=np.float16)
            expected = np.full(8, float(pos + 1), dtype=np.float16)
            np.testing.assert_array_equal(
                kv_data, expected,
                err_msg=f"Position {pos}: KV @{hex(addr)} 不匹配")


# ============================================================
# Step 5.5: 32层自主循环机制
# ============================================================

class TestLayerLoop:
    """32层自主循环: LOOP_START/LOOP_END + 参数表切换"""

    def test_32_layer_loop_mechanism(self):
        """LOOP_START 32...LOOP_END 执行 32 次, 用计数器验证"""
        pllu = Pllu(pllu_id=0)

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),     # R3=0 计数器
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),     # R4=1 步进
            encode(Instruction(Opcode.LOOP_START, imm=32)),         # 循环 32 次
            encode(Instruction(Opcode.ADD_R, dst=3, src1=3, src2=4)),
            encode(Instruction(Opcode.LOOP_END)),
            encode(Instruction(Opcode.HALT)),
        ]

        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        count = pllu.sequencer.regs[3]
        assert count == 32, f"应执行 32 次循环, 实际 R3={count}"

    def test_param_table_switch_per_layer(self):
        """L1 0x7E00 参数表: 每层正确读取不同参数"""
        pllu = Pllu(pllu_id=0)

        num_layers = 8
        param_base_word = PARAM_TABLE_BASE // 2  # 字地址

        for layer in range(num_layers):
            entry_addr = PARAM_TABLE_BASE + layer * PARAM_ENTRY_SIZE
            w_off = layer * 100
            kv_off = layer * 200
            act_off = layer * 300
            params = np.array([w_off, kv_off, act_off, 0], dtype=np.uint16)
            pllu.l1.write_block(entry_addr, params.tobytes())

        # 微程序: 循环读取每层 weight_offset 并累加到 R5
        # param_base_word = 0x3F00 超过 14-bit signed 范围, 需拆分构造:
        # R4 = 0xFC (252) << 6 = 0x3F00 = 16128
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),     # R3=层号
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=252)),   # R4=0xFC
            encode(Instruction(Opcode.SHL_R, dst=4, src1=4, imm=6)),# R4=0x3F00
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),     # R5=累加器
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=4)),     # R6=entry stride
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=1)),     # R9=1
            encode(Instruction(Opcode.LOOP_START, imm=num_layers)),
            encode(Instruction(Opcode.MUL_R, dst=7, src1=3, src2=6)),
            encode(Instruction(Opcode.ADD_R, dst=7, src1=4, src2=7)),
            encode(Instruction(Opcode.LOAD_L1, dst=8, src1=7, imm=0)),
            encode(Instruction(Opcode.ADD_R, dst=5, src1=5, src2=8)),
            encode(Instruction(Opcode.ADD_R, dst=3, src1=3, src2=9)),
            encode(Instruction(Opcode.LOOP_END)),
            encode(Instruction(Opcode.HALT)),
        ]

        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        expected_sum = sum(layer * 100 for layer in range(num_layers))
        actual = pllu.sequencer.regs[5]
        assert actual == expected_sum, (
            f"参数表 weight_offset 累加: R5={actual}, 期望 {expected_sum}")

    def test_layer_state_isolation(self):
        """上一层中间值不残留到下一层"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(42)

        num_layers = 4
        results = []
        for layer in range(num_layers):
            input_data = rng.standard_normal(8).astype(np.float16)
            weight_data = (rng.standard_normal((8, 8)) * 0.3).astype(np.float16)

            pllu.l1.write_block(9 * 16, np.zeros(8, dtype=np.float16).tobytes())
            pllu.l1.write_block(10 * 16, np.zeros(8, dtype=np.float16).tobytes())

            pllu.l1.write_block(0, weight_data.tobytes())
            pllu.l1.write_block(128, input_data.tobytes())

            pllu.sequencer.reset()
            pllu.mac = MacArray()

            prog = [
                encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
                encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
                encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=8)),
                encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
                encode(Instruction(Opcode.HALT)),
            ]
            pllu.sequencer.load_program(prog)
            pllu.sequencer.run()

            output = np.frombuffer(
                pllu.l1.read_block(128, 16), dtype=np.float16).copy()
            results.append(output)

            ref = (weight_data.astype(np.float32)
                   @ input_data.astype(np.float32)).astype(np.float16)
            sim = cosine_similarity(output, ref)
            assert sim > 0.95, f"Layer {layer}: cos_sim={sim:.4f}"

        for i in range(len(results)):
            for j in range(i + 1, len(results)):
                sim = cosine_similarity(results[i], results[j])
                assert sim < 0.99, (
                    f"Layer {i} vs {j} 过于相似 ({sim:.4f}), 疑似状态泄漏")

    def test_32_layer_vs_individual(self):
        """循环执行结果与逐层独立执行一致 (缩小至4层)"""
        rng = np.random.default_rng(2024)
        num_layers = 4

        x_init = (rng.standard_normal(8) * 0.3).astype(np.float16)
        weights = [(rng.standard_normal((8, 8)) * 0.2).astype(np.float16)
                    for _ in range(num_layers)]

        # --- 方法 A: Python 参考 ---
        ref = x_init.copy()
        for layer in range(num_layers):
            mac_out = (weights[layer].astype(np.float32)
                       @ ref.astype(np.float32)).astype(np.float16)
            ref = (ref.astype(np.float32)
                   + mac_out.astype(np.float32)).astype(np.float16)

        # --- 方法 B: 仿真器循环 ---
        INPUT_SLOT = 50
        RESIDUAL_SLOT = 51
        OUTPUT_SLOT = 52

        pllu = Pllu(pllu_id=0)
        for layer in range(num_layers):
            pllu.l1.write_block(layer * 8 * 16, weights[layer].tobytes())

        pllu.l1.write_block(INPUT_SLOT * 16, x_init.tobytes())
        pllu.l1.write_block(RESIDUAL_SLOT * 16, x_init.tobytes())

        for layer in range(num_layers):
            w_slot = layer * 8
            pllu.sequencer.reset()
            pllu.mac = MacArray()

            prog = [
                encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
                encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=w_slot)),
                encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=INPUT_SLOT)),
                encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
                encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=OUTPUT_SLOT)),
                encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=RESIDUAL_SLOT)),
                encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0)),
                encode(Instruction(Opcode.HALT)),
            ]
            pllu.sequencer.load_program(prog)
            pllu.sequencer.run()

            output = np.frombuffer(
                pllu.l1.read_block(OUTPUT_SLOT * 16, 16),
                dtype=np.float16).copy()
            pllu.l1.write_block(INPUT_SLOT * 16, output.tobytes())
            pllu.l1.write_block(RESIDUAL_SLOT * 16, output.tobytes())

        sim_result = np.frombuffer(
            pllu.l1.read_block(OUTPUT_SLOT * 16, 16), dtype=np.float16)

        sim = cosine_similarity(sim_result, ref)
        assert sim > 0.95, (
            f"循环 vs 逐层: cos_sim={sim:.4f} (expected > 0.95)")
        np.testing.assert_allclose(
            sim_result.astype(float), ref.astype(float),
            rtol=0.05, atol=0.05,
            err_msg="循环执行与逐层独立偏差过大")


# ============================================================
# Step 5.6: RoPE sin/cos 预计算表
# ============================================================

class TestRopeSinCos:
    """RoPE: sin/cos 预计算表在 L2, PLLU 用 R2 算偏移取值"""

    @staticmethod
    def _generate_rope_table(max_positions=64, head_dim=8):
        """生成 RoPE cos/sin 预计算表"""
        half_dim = head_dim // 2
        freqs = 1.0 / (10000.0 ** (np.arange(0, half_dim) * 2.0 / head_dim))
        positions = np.arange(max_positions)
        angles = np.outer(positions, freqs)
        cos_table = np.cos(angles).astype(np.float16)
        sin_table = np.sin(angles).astype(np.float16)
        return cos_table, sin_table, freqs

    def test_rope_table_load_to_l2(self):
        """RoPE 表加载到 L2 并读回验证"""
        max_pos = 64
        head_dim = 8
        half_dim = head_dim // 2

        cos_table, sin_table, _ = self._generate_rope_table(max_pos, head_dim)

        l2 = L2Sram()
        ROPE_BASE = 0x0000

        cos_bytes = cos_table.tobytes()
        l2.write_block(ROPE_BASE, cos_bytes)
        sin_offset = len(cos_bytes)
        sin_bytes = sin_table.tobytes()
        l2.write_block(ROPE_BASE + sin_offset, sin_bytes)

        cos_rb = np.frombuffer(
            l2.read_block(ROPE_BASE, len(cos_bytes)), dtype=np.float16
        ).reshape(max_pos, half_dim)
        sin_rb = np.frombuffer(
            l2.read_block(ROPE_BASE + sin_offset, len(sin_bytes)),
            dtype=np.float16
        ).reshape(max_pos, half_dim)

        np.testing.assert_array_equal(cos_rb, cos_table, err_msg="cos 表读回不一致")
        np.testing.assert_array_equal(sin_rb, sin_table, err_msg="sin 表读回不一致")

        total_size = len(cos_bytes) + len(sin_bytes)
        assert total_size == max_pos * half_dim * 2 * 2

    def test_rope_offset_calculation(self):
        """PLLU 用 R2(current_position) 算 L2 偏移, 多位置验证"""
        max_pos = 64
        head_dim = 8
        half_dim = head_dim // 2

        cos_table, sin_table, freqs = self._generate_rope_table(max_pos, head_dim)

        l2 = L2Sram()
        ROPE_BASE = 0x1000

        l2.write_block(ROPE_BASE, cos_table.tobytes())
        sin_offset = cos_table.nbytes
        l2.write_block(ROPE_BASE + sin_offset, sin_table.tobytes())

        test_positions = [0, 1, 7, 31, 42, 63]
        for pos in test_positions:
            cos_byte_offset = pos * half_dim * 2
            cos_addr = ROPE_BASE + cos_byte_offset
            sin_addr = ROPE_BASE + sin_offset + cos_byte_offset

            cos_data = np.frombuffer(
                l2.read_block(cos_addr, half_dim * 2), dtype=np.float16)
            sin_data = np.frombuffer(
                l2.read_block(sin_addr, half_dim * 2), dtype=np.float16)

            cos_ref = np.cos(pos * freqs).astype(np.float16)
            sin_ref = np.sin(pos * freqs).astype(np.float16)

            np.testing.assert_array_equal(
                cos_data, cos_ref,
                err_msg=f"Position {pos}: cos 偏移计算错误")
            np.testing.assert_array_equal(
                sin_data, sin_ref,
                err_msg=f"Position {pos}: sin 偏移计算错误")

    def test_rope_values_bitexact(self):
        """cos/sin 表 L2 -> DMA -> L1: bit-exact 验证"""
        head_dim = 8
        half_dim = head_dim // 2
        max_pos = 64
        position = 17

        cos_table, sin_table, _ = self._generate_rope_table(max_pos, head_dim)

        l2 = L2Sram()
        # pad 到 16B per entry (8 FP16), 每 position 占 2 slots (cos+sin)
        ROPE_BASE = 0x2000
        for p in range(max_pos):
            cos_padded = np.zeros(8, dtype=np.float16)
            cos_padded[:half_dim] = cos_table[p]
            sin_padded = np.zeros(8, dtype=np.float16)
            sin_padded[:half_dim] = sin_table[p]
            l2.write_block(ROPE_BASE + p * 32, cos_padded.tobytes())
            l2.write_block(ROPE_BASE + p * 32 + 16, sin_padded.tobytes())

        tile = Tile(rows=1, cols=1, dram_size=64 * 1024)
        tile.l2 = l2
        pllu = tile.pllus[0]
        pllu.l2 = l2
        pllu.dma.l2 = l2
        tile.write_pllu_ids()
        tile.write_position(position)

        ROPE_BASE_SLOT = ROPE_BASE // 16
        COS_L1_SLOT = 2
        SIN_L1_SLOT = 3

        prog = [
            # cos L2 slot = ROPE_BASE_SLOT + R2 * 2
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=2)),
            encode(Instruction(Opcode.MUL_R, dst=3, src1=2, src2=3)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4,
                               imm=ROPE_BASE_SLOT & 0x3FFF)),
            encode(Instruction(Opcode.ADD_R, dst=3, src1=3, src2=4)),
            # DMA L2->L1: cos
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=COS_L1_SLOT)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=5,
                               imm=1 | (0 << 10) | (2 << 12))),
            # sin L2 slot = cos_slot + 1
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=1)),
            encode(Instruction(Opcode.ADD_R, dst=3, src1=3, src2=6)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=SIN_L1_SLOT)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=7,
                               imm=1 | (0 << 10) | (2 << 12))),
            # SWAP
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.HALT)),
        ]

        tile.load_program(prog)
        tile.run(max_cycles=10_000)

        cos_l1 = np.frombuffer(
            pllu.l1.read_block(COS_L1_SLOT * 16, 16), dtype=np.float16)
        sin_l1 = np.frombuffer(
            pllu.l1.read_block(SIN_L1_SLOT * 16, 16), dtype=np.float16)

        cos_ref = np.zeros(8, dtype=np.float16)
        cos_ref[:half_dim] = cos_table[position]
        sin_ref = np.zeros(8, dtype=np.float16)
        sin_ref[:half_dim] = sin_table[position]

        np.testing.assert_array_equal(
            cos_l1, cos_ref,
            err_msg=f"cos bit-exact 失败: got {cos_l1}, expected {cos_ref}")
        np.testing.assert_array_equal(
            sin_l1, sin_ref,
            err_msg=f"sin bit-exact 失败: got {sin_l1}, expected {sin_ref}")


# ============================================================
# Step 5.7: 模型切换/热加载
# ============================================================

class TestModelSwitch:
    """模型切换/热加载: 清理状态 -> 加载新模型 -> 验证无残留"""

    @staticmethod
    def _run_simple_mac(pllu, weights, input_data):
        """辅助: 重置 + MAC 执行 + 返回输出"""
        pllu.sequencer.reset()
        pllu.mac = MacArray()

        pllu.l1.write_block(0, weights.tobytes())
        pllu.l1.write_block(128, input_data.tobytes())

        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=8)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        return np.frombuffer(pllu.l1.read_block(128, 16), dtype=np.float16).copy()

    @staticmethod
    def _full_reset_pllu(pllu):
        """完整状态清理: 模拟固件卸载模型流程"""
        pllu.sequencer.reset()
        pllu.l1.data[:] = 0
        pllu.l1.active_buf = 0
        pllu.mac = MacArray()
        from sim.lut import LutUnit
        pllu.lut = LutUnit()
        pllu.dma.transfer_count = 0
        pllu.dma.base_regs = [0, 0, 0]
        pllu.error_status = 0

    def test_model_switch_clean_state(self):
        """旧模型 -> 清理 -> 新模型, 无状态残留"""
        rng = np.random.default_rng(100)
        pllu = Pllu(pllu_id=0)

        # --- 旧模型 ---
        old_w = (rng.standard_normal((8, 8)) * 0.5).astype(np.float16)
        old_inp = rng.standard_normal(8).astype(np.float16)
        old_out = self._run_simple_mac(pllu, old_w, old_inp)
        assert np.any(old_out != 0), "旧模型应产生非零输出"

        # --- 清理 ---
        self._full_reset_pllu(pllu)
        assert np.all(pllu.l1.data == 0), "清理后 L1 应全零"
        assert pllu.sequencer.pc == 0
        assert all(r == 0 for r in pllu.sequencer.regs)

        # --- 新模型 ---
        new_w = (rng.standard_normal((8, 8)) * 0.5).astype(np.float16)
        new_inp = rng.standard_normal(8).astype(np.float16)
        new_out = self._run_simple_mac(pllu, new_w, new_inp)

        ref = (new_w.astype(np.float32) @ new_inp.astype(np.float32)).astype(np.float16)
        sim = cosine_similarity(new_out, ref)
        assert sim > 0.95, f"新模型 cos_sim={sim:.4f}, 疑似旧状态残留"

        assert cosine_similarity(old_out, new_out) < 0.99, "新旧结果过于相似"

    def test_partial_reload_weights_only(self):
        """只换权重不换微程序: 不同权重产生不同结果"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(200)

        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=8)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]

        input_data = rng.standard_normal(8).astype(np.float16)
        results = []

        for model_idx in range(3):
            weights = (rng.standard_normal((8, 8)) * 0.5).astype(np.float16)

            pllu.sequencer.reset()
            pllu.mac = MacArray()
            pllu.l1.write_block(0, weights.tobytes())
            pllu.l1.write_block(128, input_data.tobytes())
            pllu.sequencer.load_program(prog)
            pllu.sequencer.run()

            output = np.frombuffer(
                pllu.l1.read_block(128, 16), dtype=np.float16).copy()
            results.append(output)

            ref = (weights.astype(np.float32)
                   @ input_data.astype(np.float32)).astype(np.float16)
            sim = cosine_similarity(output, ref)
            assert sim > 0.95, f"Model {model_idx}: cos_sim={sim:.4f}"

        for i in range(len(results)):
            for j in range(i + 1, len(results)):
                sim = cosine_similarity(results[i], results[j])
                assert sim < 0.99, (
                    f"Model {i} vs {j} 过于相似 ({sim:.4f})")

    def test_switch_result_matches_cold_start(self):
        """切换后结果与冷启动 bit-exact 一致"""
        seed = 300

        # --- 冷启动 ---
        rng_cold = np.random.default_rng(seed)
        pllu_cold = Pllu(pllu_id=0)
        target_w = (rng_cold.standard_normal((8, 8)) * 0.5).astype(np.float16)
        target_inp = rng_cold.standard_normal(8).astype(np.float16)
        cold_out = self._run_simple_mac(pllu_cold, target_w, target_inp)

        # --- 热切换: 先跑旧模型 ---
        rng_hot = np.random.default_rng(seed)
        pllu_hot = Pllu(pllu_id=0)
        old_rng = np.random.default_rng(999)
        old_w = (old_rng.standard_normal((8, 8)) * 0.8).astype(np.float16)
        old_inp = old_rng.standard_normal(8).astype(np.float16)
        _ = self._run_simple_mac(pllu_hot, old_w, old_inp)

        self._full_reset_pllu(pllu_hot)

        hot_w = (rng_hot.standard_normal((8, 8)) * 0.5).astype(np.float16)
        hot_inp = rng_hot.standard_normal(8).astype(np.float16)
        hot_out = self._run_simple_mac(pllu_hot, hot_w, hot_inp)

        np.testing.assert_array_equal(
            cold_out, hot_out,
            err_msg="热切换结果与冷启动不一致, 存在状态残留")


# ============================================================
# 跨 Step 综合验证
# ============================================================

def test_gqa_rope_combined_workflow():
    """综合: GQA writer 选择 + RoPE cos DMA + KV 写入 DRAM"""
    head_dim = 8
    half_dim = head_dim // 2
    position = 5

    freqs = 1.0 / (10000.0 ** (np.arange(0, half_dim) * 2.0 / head_dim))
    cos_vals = np.cos(position * freqs).astype(np.float16)
    sin_vals = np.sin(position * freqs).astype(np.float16)
    cos_full = np.repeat(cos_vals, 2).astype(np.float16)
    sin_full = np.repeat(sin_vals, 2).astype(np.float16)

    tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
    tile.write_pllu_ids()
    tile.write_position(position)

    kv_base = 0x1000
    tile.set_dma_bases(kv=kv_base)

    ROPE_L2_BASE = 0x2000
    tile.l2.write_block(ROPE_L2_BASE, cos_full.tobytes())
    tile.l2.write_block(ROPE_L2_BASE + 16, sin_full.tobytes())

    rng = np.random.default_rng(55)
    Q_vecs = [(rng.standard_normal(head_dim) * 0.5).astype(np.float16)
              for _ in range(4)]

    for i, pllu in enumerate(tile.pllus):
        pllu.l1.write_block(0, Q_vecs[i].tobytes(), is_dma=True)

    tile.dram[kv_base:kv_base + 4 * 16] = b'\x00' * (4 * 16)

    L2_COS_SLOT = ROPE_L2_BASE // 16
    L2_SIN_SLOT = (ROPE_L2_BASE + 16) // 16

    prog = [
        # DMA L2->L1: cos -> slot 1
        encode(Instruction(Opcode.LOAD_IMM, dst=3,
                           imm=L2_COS_SLOT & 0x3FFF)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),
        encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                           imm=1 | (0 << 10) | (2 << 12))),
        # DMA L2->L1: sin -> slot 2
        encode(Instruction(Opcode.LOAD_IMM, dst=3,
                           imm=L2_SIN_SLOT & 0x3FFF)),
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=2)),
        encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                           imm=1 | (0 << 10) | (2 << 12))),
        # SWAP
        encode(Instruction(Opcode.SWAP_BUFFER)),
        # VEC MUL: Q * cos -> slot 3
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=1)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=3)),
        encode(Instruction(Opcode.VEC_OP, dst=7, src1=5, src2=6, imm=2)),
        # SWAP so DMA side can read compute results
        encode(Instruction(Opcode.SWAP_BUFFER)),
        # GQA check: id%4==0?
        encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=3)),
        encode(Instruction(Opcode.AND_R, dst=9, src1=1, src2=8)),
        encode(Instruction(Opcode.CMP_R, dst=10, src1=9, src2=0, imm=1)),
        encode(Instruction(Opcode.BRANCH_IF, src1=10, imm=2)),
        encode(Instruction(Opcode.BRANCH, imm=3)),
        # DMA L1->DRAM (now DMA side reads what was compute side)
        encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=3)),
        encode(Instruction(Opcode.DMA_REQ, src1=11, src2=1,
                           imm=1 | (1 << 10) | (1 << 12))),
        encode(Instruction(Opcode.HALT)),  # writer HALT
        encode(Instruction(Opcode.HALT)),  # non-writer HALT
    ]

    tile.load_program(prog)
    tile.run(max_cycles=50_000)

    # PLLU 0 写了 DRAM
    kv0 = np.frombuffer(tile.dram_read_block(kv_base, 16), dtype=np.float16)
    assert np.any(kv0 != 0), "PLLU 0 (writer) 应写入非零数据"

    for pid in [1, 2, 3]:
        kv = np.frombuffer(
            tile.dram_read_block(kv_base + pid * 16, 16), dtype=np.float16)
        assert np.all(kv == 0), f"PLLU {pid} (non-writer) 不应写 KV"

    # 验证 Q * cos
    Q0 = Q_vecs[0].astype(np.float32)
    cos_f = cos_full.astype(np.float32)
    expected = (Q0 * cos_f).astype(np.float16)
    sim = cosine_similarity(kv0, expected)
    assert sim > 0.95, f"KV vs Q*cos: cos_sim={sim:.4f}"


def test_loop_with_param_table_and_residual():
    """综合: 多层循环 + 参数表切换 + 残差累加"""
    rng = np.random.default_rng(777)
    num_layers = 4

    pllu = Pllu(pllu_id=0)

    weights = []
    for layer in range(num_layers):
        w = (rng.standard_normal((8, 8)) * 0.2).astype(np.float16)
        weights.append(w)
        pllu.l1.write_block(layer * 8 * 16, w.tobytes())

    for layer in range(num_layers):
        entry_addr = PARAM_TABLE_BASE + layer * PARAM_ENTRY_SIZE
        w_slot = layer * 8
        params = np.array([w_slot, 0, 0, 0], dtype=np.uint16)
        pllu.l1.write_block(entry_addr, params.tobytes())

    x = (rng.standard_normal(8) * 0.3).astype(np.float16)
    INPUT_SLOT = 50
    RESIDUAL_SLOT = 51
    OUTPUT_SLOT = 52
    pllu.l1.write_block(INPUT_SLOT * 16, x.tobytes())
    pllu.l1.write_block(RESIDUAL_SLOT * 16, x.tobytes())

    ref = x.copy()
    for layer in range(num_layers):
        mac_out = (weights[layer].astype(np.float32)
                   @ ref.astype(np.float32)).astype(np.float16)
        ref = (ref.astype(np.float32)
               + mac_out.astype(np.float32)).astype(np.float16)

    for layer in range(num_layers):
        entry_addr = PARAM_TABLE_BASE + layer * PARAM_ENTRY_SIZE
        raw = pllu.l1.read_block(entry_addr, 2)
        w_slot = int(np.frombuffer(raw, dtype=np.uint16)[0])

        pllu.sequencer.reset()
        pllu.mac = MacArray()

        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=w_slot)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=INPUT_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=OUTPUT_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=RESIDUAL_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        output = np.frombuffer(
            pllu.l1.read_block(OUTPUT_SLOT * 16, 16),
            dtype=np.float16).copy()
        pllu.l1.write_block(INPUT_SLOT * 16, output.tobytes())
        pllu.l1.write_block(RESIDUAL_SLOT * 16, output.tobytes())

    sim_result = np.frombuffer(
        pllu.l1.read_block(OUTPUT_SLOT * 16, 16), dtype=np.float16)
    sim = cosine_similarity(sim_result, ref)
    assert sim > 0.95, (
        f"多层+参数表+残差: cos_sim={sim:.4f} (expected > 0.95)")
