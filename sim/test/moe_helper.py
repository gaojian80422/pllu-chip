"""MoE 端到端测试基础设施

参数化配置、L2 地址布局、numpy 参考模型、Tile 仿真驱动。
扩展点: batch_size / quant_type / num_layers 可后续添加。
"""
import math
from dataclasses import dataclass
import numpy as np
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_silu_table
from sim.tile import Tile


# ---------- numpy 参考工具函数 ----------

def cosine_similarity(a: np.ndarray, b: np.ndarray) -> float:
    a, b = a.flatten().astype(float), b.flatten().astype(float)
    return float(np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-10))


def _numpy_silu(x: np.ndarray) -> np.ndarray:
    x32 = x.astype(np.float32)
    return (x32 / (1.0 + np.exp(-x32))).astype(np.float16)


def _numpy_softmax(x: np.ndarray) -> np.ndarray:
    x32 = x.astype(np.float32)
    e = np.exp(x32 - np.max(x32))
    return (e / np.sum(e)).astype(np.float16)


# ---------- 配置 ----------

@dataclass
class MoEConfig:
    num_experts: int
    top_k: int
    hidden_dim: int
    ffn_dim: int
    router_pllu: int
    expert_pllus: list[int]
    combiner_pllu: int


# ---------- L2 地址布局 ----------

class MoEL2Layout:
    SLOT = 16

    def __init__(self, config: MoEConfig, base_slot: int = 256):
        self.cfg = config
        self.base = base_slot * self.SLOT
        h_slots = config.hidden_dim // 8
        self._expert_stride = h_slots * self.SLOT
        E = config.num_experts
        self._scores_off = 64 * self.SLOT
        self._topk_ids_off = 128 * self.SLOT
        self._topk_scores_off = 129 * self.SLOT
        self._expert_base_off = 256 * self.SLOT
        self._expert_out_base_off = self._expert_base_off + E * self._expert_stride
        self._combine_off = self._expert_out_base_off + E * self._expert_stride

    def hidden_addr(self) -> int:
        return self.base

    def scores_addr(self) -> int:
        return self.base + self._scores_off

    def topk_ids_addr(self) -> int:
        return self.base + self._topk_ids_off

    def topk_scores_addr(self) -> int:
        return self.base + self._topk_scores_off

    def expert_input_addr(self, expert_id: int) -> int:
        return self.base + self._expert_base_off + expert_id * self._expert_stride

    def expert_output_addr(self, expert_id: int) -> int:
        return self.base + self._expert_out_base_off + expert_id * self._expert_stride

    def combine_output_addr(self) -> int:
        return self.base + self._combine_off


# ---------- 权重 ----------

@dataclass
class MoEWeights:
    w_router: np.ndarray
    w_gate: list[np.ndarray]
    w_up: list[np.ndarray]
    w_down: list[np.ndarray]

    @staticmethod
    def random(config: MoEConfig, seed: int = 2026) -> 'MoEWeights':
        rng = np.random.RandomState(seed)
        E, H, F = config.num_experts, config.hidden_dim, config.ffn_dim
        return MoEWeights(
            w_router=(rng.randn(E, H) * 0.3).astype(np.float16),
            w_gate=[(rng.randn(F, H) * 0.3).astype(np.float16) for _ in range(E)],
            w_up=[(rng.randn(F, H) * 0.3).astype(np.float16) for _ in range(E)],
            w_down=[(rng.randn(H, F) * 0.3).astype(np.float16) for _ in range(E)],
        )


# ---------- numpy 参考模型 ----------

class MoEReference:
    def __init__(self, config: MoEConfig, weights: MoEWeights):
        self.cfg = config
        self.w = weights

    def router(self, hidden: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        h32 = hidden.astype(np.float32)
        scores = (self.w.w_router.astype(np.float32) @ h32).astype(np.float16)
        probs = _numpy_softmax(scores)
        k = self.cfg.top_k
        top_ids = np.argsort(-probs.astype(np.float32))[:k]
        top_scores = probs[top_ids]
        s = np.sum(top_scores.astype(np.float32))
        if s > 0:
            top_scores = (top_scores.astype(np.float32) / s).astype(np.float16)
        return top_ids.astype(np.int16), top_scores

    def expert_ffn(self, expert_id: int, hidden: np.ndarray) -> np.ndarray:
        h32 = hidden.astype(np.float32)
        gate = (self.w.w_gate[expert_id].astype(np.float32) @ h32).astype(np.float16)
        up = (self.w.w_up[expert_id].astype(np.float32) @ h32).astype(np.float16)
        act = _numpy_silu(gate)
        inter = (act.astype(np.float32) * up.astype(np.float32)).astype(np.float16)
        return (self.w.w_down[expert_id].astype(np.float32)
                @ inter.astype(np.float32)).astype(np.float16)

    def combine(self, expert_outputs: list[np.ndarray],
                scores: np.ndarray) -> np.ndarray:
        result = np.zeros(self.cfg.hidden_dim, dtype=np.float32)
        for out, s in zip(expert_outputs, scores):
            result += float(s) * out.astype(np.float32)
        return result.astype(np.float16)

    def full_moe_layer(self, hidden: np.ndarray) -> np.ndarray:
        ids, scores = self.router(hidden)
        outputs = [self.expert_ffn(int(eid), hidden) for eid in ids]
        return self.combine(outputs, scores)


# ---------- L1 Slot 动态分配 ----------

class _ExpertL1Layout:
    """根据 hidden_dim 和 ffn_dim 动态计算 Expert PLLU 的 L1 slot 分配"""
    def __init__(self, hidden_dim: int, ffn_dim: int):
        H, F = hidden_dim, ffn_dim
        h_slots = H // 8
        f_slots = F // 8
        # MAC 权重: (out, in) → ceil(out/8) * (in/8) * 8 slots
        wg_slots = math.ceil(F / 8) * (H // 8) * 8
        wu_slots = wg_slots
        wd_slots = math.ceil(H / 8) * (F // 8) * 8

        ptr = 0
        self.hidden1 = ptr; ptr += h_slots
        self.hidden2 = ptr; ptr += h_slots
        self.w_gate = ptr;  ptr += wg_slots
        self.w_up = ptr;    ptr += wu_slots
        self.w_down = ptr;  ptr += wd_slots
        self.gate_out = ptr; ptr += f_slots
        self.lut_data = ptr; ptr += 33  # 4B header + 512B = 516B = 33 slots
        self.silu_out = ptr; ptr += f_slots
        self.inter = ptr;   ptr += f_slots
        self.output = ptr;  ptr += h_slots
        self.zero = ptr;    ptr += 1
        self.total_slots = ptr


# ---------- 仿真驱动 ----------

class MoESimRunner:
    def __init__(self, config: MoEConfig, tile: Tile,
                 weights: MoEWeights, layout: MoEL2Layout):
        self.cfg = config
        self.tile = tile
        self.w = weights
        self.layout = layout
        self._silu_table, self._silu_xmin, self._silu_xmax = make_silu_table(256)

    def _reset_all(self):
        for pllu in self.tile.pllus:
            pllu.sequencer.reset()

    def _load_and_run(self, pllu_progs: dict[int, list[int]],
                      max_cycles: int = 200_000) -> int:
        """给指定 PLLU 加载不同程序，其余加载 HALT，执行到全部 HALT"""
        self._reset_all()
        halt_prog = [encode(Instruction(Opcode.HALT))]
        for pllu in self.tile.pllus:
            prog = pllu_progs.get(pllu.pllu_id, halt_prog)
            pllu.sequencer.load_program(prog)
        self.tile.write_pllu_ids()
        return self.tile.run(max_cycles=max_cycles)

    def run_router(self, hidden: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        """Phase 1: Python GEMM+softmax → 微程序 PQ top-k"""
        rp = self.cfg.router_pllu
        router = self.tile.pllus[rp]
        E = self.cfg.num_experts

        # Python 计算 softmax scores
        h32 = hidden.astype(np.float32)
        raw = (self.w.w_router.astype(np.float32) @ h32).astype(np.float16)
        probs = _numpy_softmax(raw)

        # 写各 expert score 到 L1 slot 0..E-1 (DMA侧)
        # PQ_PUSH: cb(R[src1]*16, R[src1]) → L1[slot*16], index=slot
        for i in range(E):
            score_vec = np.zeros(8, dtype=np.float16)
            score_vec[0] = probs[i]
            router.l1.write_block(i * 16, score_vec.tobytes(), is_dma=True)

        # 微程序: SWAP → PQ_RESET → PQ_PUSH × E → PQ_POP × k → HALT
        prog = [encode(Instruction(Opcode.SWAP_BUFFER))]
        prog.append(encode(Instruction(Opcode.PQ_RESET, imm=self.cfg.top_k)))
        for i in range(E):
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=i)))
            prog.append(encode(Instruction(Opcode.PQ_PUSH, src1=3)))
        for i in range(self.cfg.top_k):
            # PQ_POP: R[dst]=value(FP16 bits), R[dst+1]=index
            prog.append(encode(Instruction(Opcode.PQ_POP, dst=4)))
            # STORE_L1: addr=(R[src1]+imm)*2, value=R[src2]
            # 存 index (R5) 到 L1 word 地址 E*8+i
            prog.append(encode(Instruction(
                Opcode.STORE_L1, src1=0, src2=5, imm=E * 8 + i)))
        prog.append(encode(Instruction(Opcode.HALT)))

        self._load_and_run({rp: prog})

        # 从 L1 读回 expert ids (STORE_L1 写到计算侧)
        top_ids = np.zeros(self.cfg.top_k, dtype=np.int16)
        for i in range(self.cfg.top_k):
            addr = (E * 8 + i) * 2
            val = router.l1.read_word(addr)
            top_ids[i] = val

        # scores 用 Python 计算的 (已 softmax)
        top_scores = probs[top_ids]
        s = np.sum(top_scores.astype(np.float32))
        if s > 0:
            top_scores = (top_scores.astype(np.float32) / s).astype(np.float16)

        return top_ids, top_scores

    def run_dispatch(self, hidden: np.ndarray, expert_ids: np.ndarray) -> None:
        """Phase 2a: Python 写 hidden 到选中 expert 的 L2 区域"""
        for eid in expert_ids:
            addr = self.layout.expert_input_addr(int(eid))
            self.tile.l2.write_block(addr, hidden.tobytes())

    def run_experts(self, expert_ids: np.ndarray) -> None:
        """Phase 2b: 选中的 Expert PLLU 执行 FFN (完整微程序)"""
        H = self.cfg.hidden_dim
        F = self.cfg.ffn_dim
        k_h = H // 8   # MAC k_count for gate/up (F,H)@(H,)
        k_f = F // 8   # MAC k_count for down (H,F)@(F,)
        el = _ExpertL1Layout(H, F)

        silu_header = np.array([self._silu_xmin, self._silu_xmax],
                               dtype=np.float16).tobytes()
        silu_data = silu_header + self._silu_table.tobytes()

        def pack_weight(w_mat: np.ndarray) -> np.ndarray:
            """(out, in) → MAC 格式: pad out to 8倍, reshape (n_groups*k, 8, 8)"""
            out_dim, in_dim = w_mat.shape
            n_groups = math.ceil(out_dim / 8)
            padded = np.zeros((n_groups * 8, in_dim), dtype=np.float16)
            padded[:out_dim] = w_mat
            k = in_dim // 8
            return padded.reshape(n_groups, 8, k, 8).transpose(0, 2, 1, 3).reshape(-1)

        progs = {}
        for eid in expert_ids:
            eid = int(eid)
            pllu_id = self.cfg.expert_pllus[eid]
            pllu = self.tile.pllus[pllu_id]

            # L2 → L1: hidden 两份副本
            l2_addr = self.layout.expert_input_addr(eid)
            h_data = self.tile.l2.read_block(l2_addr, H * 2)
            pllu.l1.write_block(el.hidden1 * 16, h_data, is_dma=True)
            pllu.l1.write_block(el.hidden2 * 16, h_data, is_dma=True)

            # 权重
            pllu.l1.write_block(el.w_gate * 16,
                                pack_weight(self.w.w_gate[eid]).tobytes(), is_dma=True)
            pllu.l1.write_block(el.w_up * 16,
                                pack_weight(self.w.w_up[eid]).tobytes(), is_dma=True)
            pllu.l1.write_block(el.w_down * 16,
                                pack_weight(self.w.w_down[eid]).tobytes(), is_dma=True)

            # SiLU LUT + 零向量
            pllu.l1.write_block(el.lut_data * 16, silu_data, is_dma=True)
            pllu.l1.write_block(el.zero * 16,
                                np.zeros(8, dtype=np.float16).tobytes(), is_dma=True)

            # 构建微程序
            prog = []
            # SWAP: DMA → 计算侧
            prog.append(encode(Instruction(Opcode.SWAP_BUFFER)))
            prog.append(encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)))

            # MAC(W_gate, hidden1) → gate result at hidden1, copy to gate_out
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=el.w_gate)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=el.hidden1)))
            prog.append(encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=k_h)))
            # VEC ADD 复制: gate_out = hidden1(result) + zero
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=el.gate_out)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=el.hidden1)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=el.zero)))
            prog.append(encode(Instruction(Opcode.VEC_OP, dst=5, src1=6, src2=7, imm=0)))

            # MAC(W_up, hidden2) → up result at hidden2
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=el.w_up)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=el.hidden2)))
            prog.append(encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=k_h)))
            # up 结果留在 hidden2

            # SET_LUT SiLU
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=el.lut_data)))
            prog.append(encode(Instruction(Opcode.SET_LUT, src1=3, imm=256)))

            # LUT_EXEC(gate_out) → silu_out
            f_slots = F // 8
            for s in range(f_slots):
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=el.silu_out + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=el.gate_out + s)))
                count = min(8, F - s * 8)
                prog.append(encode(Instruction(Opcode.LUT_EXEC, dst=3, src1=4, imm=count)))

            # VEC MUL(silu_out, up@hidden2) → inter
            for s in range(f_slots):
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=el.inter + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=el.silu_out + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=el.hidden2 + s)))
                prog.append(encode(Instruction(Opcode.VEC_OP, dst=3, src1=4, src2=5, imm=2)))

            # 备份 inter 到 silu_out (已不再需要, 可复用)
            for s in range(f_slots):
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=el.silu_out + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=el.inter + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=el.zero)))
                prog.append(encode(Instruction(Opcode.VEC_OP, dst=3, src1=4, src2=5, imm=0)))

            # MAC(W_down, inter) → output, 多组: 每组恢复 inter 后 MAC
            n_down_groups = math.ceil(H / 8)
            h_slots = H // 8
            for g in range(n_down_groups):
                if g > 0:
                    # 从 silu_out 恢复 inter
                    for s in range(f_slots):
                        prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=el.inter + s)))
                        prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=el.silu_out + s)))
                        prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=el.zero)))
                        prog.append(encode(Instruction(Opcode.VEC_OP, dst=3, src1=4, src2=5, imm=0)))
                w_off = el.w_down + g * k_f * 8
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=w_off)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=el.inter)))
                prog.append(encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=k_f)))
                # 复制 MAC 结果到 output[g]
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=el.output + g)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=el.inter)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=el.zero)))
                prog.append(encode(Instruction(Opcode.VEC_OP, dst=5, src1=6, src2=7, imm=0)))

            # SWAP → DMA L1→L2
            prog.append(encode(Instruction(Opcode.SWAP_BUFFER)))
            l2_out_slot = self.layout.expert_output_addr(eid) // 16
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=el.output)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=l2_out_slot)))
            prog.append(encode(Instruction(
                Opcode.DMA_REQ, src1=3, src2=4,
                imm=h_slots | (0 << 10) | (3 << 12))))
            prog.append(encode(Instruction(Opcode.HALT)))

            progs[pllu_id] = prog

        self._load_and_run(progs)

    def run_combine(self, expert_ids: np.ndarray,
                    scores: np.ndarray) -> np.ndarray:
        """Phase 3: Combiner 加权求和, 每 expert 一轮 _load_and_run"""
        cp = self.cfg.combiner_pllu
        combiner = self.tile.pllus[cp]
        H = self.cfg.hidden_dim
        h_slots = H // 8

        # L2 combine 区域初始化为零
        self.tile.l2.write_block(self.layout.combine_output_addr(),
                                 np.zeros(H, dtype=np.float16).tobytes())

        for i, eid in enumerate(expert_ids):
            eid = int(eid)
            score = float(scores[i])

            # L1 布局 (每轮重新使用)
            s_in = 0
            s_score = h_slots
            s_scaled = h_slots + 1
            s_accum = h_slots + 1 + h_slots

            # 写 score 到 L1 DMA 侧
            score_vec = np.zeros(8, dtype=np.float16)
            score_vec[0] = np.float16(score)
            combiner.l1.write_block(s_score * 16, score_vec.tobytes(), is_dma=True)

            # 微程序
            prog = []
            # DMA L2→L1: expert output
            l2_expert_slot = self.layout.expert_output_addr(eid) // 16
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=l2_expert_slot)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=s_in)))
            prog.append(encode(Instruction(
                Opcode.DMA_REQ, src1=3, src2=4,
                imm=h_slots | (0 << 10) | (2 << 12))))
            # DMA L2→L1: 当前 accum
            l2_accum_slot = self.layout.combine_output_addr() // 16
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=l2_accum_slot)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=s_accum)))
            prog.append(encode(Instruction(
                Opcode.DMA_REQ, src1=3, src2=4,
                imm=h_slots | (0 << 10) | (2 << 12))))
            # SWAP: DMA → 计算
            prog.append(encode(Instruction(Opcode.SWAP_BUFFER)))
            # 逐 slot: scale + accumulate
            for s in range(h_slots):
                # VEC SCALE: scaled = expert_out * score[0]
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=s_scaled + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=s_in + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=s_score)))
                prog.append(encode(Instruction(Opcode.VEC_OP, dst=5, src1=6, src2=7, imm=14)))
                # VEC ADD: accum += scaled
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=s_accum + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=s_accum + s)))
                prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=s_scaled + s)))
                prog.append(encode(Instruction(Opcode.VEC_OP, dst=8, src1=9, src2=10, imm=0)))
            # SWAP → DMA L1→L2: 写回 accum
            prog.append(encode(Instruction(Opcode.SWAP_BUFFER)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=s_accum)))
            prog.append(encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=l2_accum_slot)))
            prog.append(encode(Instruction(
                Opcode.DMA_REQ, src1=3, src2=4,
                imm=h_slots | (0 << 10) | (3 << 12))))
            prog.append(encode(Instruction(Opcode.HALT)))

            self._load_and_run({cp: prog})

        # L2 读回最终结果
        data = self.tile.l2.read_block(self.layout.combine_output_addr(), H * 2)
        return np.frombuffer(data, dtype=np.float16)[:H].copy()

    def run_full(self, hidden: np.ndarray) -> np.ndarray:
        ids, scores = self.run_router(hidden)
        self.run_dispatch(hidden, ids)
        self.run_experts(ids)
        return self.run_combine(ids, scores)
