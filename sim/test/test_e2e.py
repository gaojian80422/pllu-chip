"""端到端多层推理验证

4 层 × 4 PLLU (2×2), hidden_dim=32, 每 PLLU 8 元素.
验证多层循环中 LayerNorm + FFN + 残差连接的数据流正确性.
"""
import numpy as np
import pytest
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_silu_table

NUM_PLLUS = 4
ELEMS = 8
HIDDEN = NUM_PLLUS * ELEMS
NUM_LAYERS = 4
L2_BASE_SLOT = 256
L2_BASE = L2_BASE_SLOT * 16
EPS = np.float32(1e-5)


from sim.test.test_utils import cosine_similarity, numpy_layernorm, numpy_silu

pytestmark = pytest.mark.nightly


class TestEndToEnd:

    def _run_phase(self, tile, prog, barrier=False):
        for pllu in tile.pllus:
            pllu.sequencer.reset()
        tile.write_pllu_ids()
        tile.load_program(prog)
        mask = (1 << NUM_PLLUS) - 1 if barrier else 0
        tile.barrier.set_barrier_mask(mask)
        return tile.run(max_cycles=200_000)

    def _read_all(self, tile, slot):
        results = []
        for pllu in tile.pllus:
            data = pllu.l1.read_block(slot * 16, 16)
            results.append(np.frombuffer(data, dtype=np.float16).copy())
        return np.concatenate(results)

    def _do_layernorm(self, tile, x_per_pllu, gamma, beta):
        """完整 LayerNorm (Python 协调): L2 gather → stats → VEC normalize"""
        S = 0
        for i, pllu in enumerate(tile.pllus):
            pllu.l1.write_block(S * 16, x_per_pllu[i].tobytes(), is_dma=True)

        gather_prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=S)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L2_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=4, src1=4, src2=1)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=1 | (0 << 10) | (3 << 12))),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L2_BASE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=S + 1)),
            encode(Instruction(Opcode.DMA_REQ, src1=5, src2=6,
                               imm=NUM_PLLUS | (0 << 10) | (2 << 12))),
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.HALT)),
        ]
        self._run_phase(tile, gather_prog, barrier=True)

        l2_data = tile.l2.read_block(L2_BASE, NUM_PLLUS * 16)
        gathered = np.frombuffer(l2_data, dtype=np.float16).copy()
        mean = np.mean(gathered.astype(np.float32))
        var = np.var(gathered.astype(np.float32))
        mean_vec = np.full(ELEMS, np.float16(mean), dtype=np.float16)
        scale_vec = np.full(ELEMS, np.float16(1.0 / np.sqrt(var + EPS)), dtype=np.float16)

        OUT_SLOT = 7
        for i, pllu in enumerate(tile.pllus):
            pllu.l1.write_block(0, x_per_pllu[i].tobytes())
            pllu.l1.write_block(60 * 16, mean_vec.tobytes())
            pllu.l1.write_block(61 * 16, scale_vec.tobytes())
            pllu.l1.write_block(62 * 16, gamma.tobytes())
            pllu.l1.write_block(63 * 16, beta.tobytes())

        norm_prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=60)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=61)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=OUT_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=62)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=63)),
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=3, src2=4, imm=1)),  # SUB
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=5, imm=2)),  # MUL
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=7, imm=2)),  # MUL
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=8, imm=0)),  # ADD
            encode(Instruction(Opcode.HALT)),
        ]
        self._run_phase(tile, norm_prog, barrier=False)
        return self._read_all(tile, OUT_SLOT)

    def test_e2e_4layer_ffn_residual(self):
        """4 层 FFN + 残差: LayerNorm → gate/up MAC → SiLU → MUL → 残差"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        rng = np.random.default_rng(2026)

        all_w_gate = [
            [(rng.standard_normal((ELEMS, ELEMS)) * 0.3).astype(np.float16)
             for _ in range(NUM_PLLUS)]
            for _ in range(NUM_LAYERS)
        ]
        all_w_up = [
            [(rng.standard_normal((ELEMS, ELEMS)) * 0.3).astype(np.float16)
             for _ in range(NUM_PLLUS)]
            for _ in range(NUM_LAYERS)
        ]
        all_gamma = [rng.uniform(0.8, 1.2, ELEMS).astype(np.float16)
                     for _ in range(NUM_LAYERS)]
        all_beta = [rng.uniform(-0.1, 0.1, ELEMS).astype(np.float16)
                    for _ in range(NUM_LAYERS)]

        silu_table, lut_xmin, lut_xmax = make_silu_table(256)

        x_all = (rng.standard_normal(HIDDEN) * 0.5).astype(np.float16)

        # NumPy 参考
        ref = x_all.copy()
        for layer in range(NUM_LAYERS):
            gamma_full = np.tile(all_gamma[layer], NUM_PLLUS)
            beta_full = np.tile(all_beta[layer], NUM_PLLUS)
            ln = numpy_layernorm(ref, gamma_full, beta_full, EPS)
            gate_chunks, up_chunks = [], []
            for i in range(NUM_PLLUS):
                chunk = ln[i * ELEMS:(i + 1) * ELEMS]
                g = (all_w_gate[layer][i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
                u = (all_w_up[layer][i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
                gate_chunks.append(g)
                up_chunks.append(u)
            gate_all = np.concatenate(gate_chunks)
            up_all = np.concatenate(up_chunks)
            act = numpy_silu(gate_all)
            ffn_out = (act.astype(np.float32) * up_all.astype(np.float32)).astype(np.float16)
            ref = (ref.astype(np.float32) + ffn_out.astype(np.float32)).astype(np.float16)

        # 仿真器执行
        x_per_pllu = [x_all[i * ELEMS:(i + 1) * ELEMS].copy() for i in range(NUM_PLLUS)]

        for layer in range(NUM_LAYERS):
            ln_sim = self._do_layernorm(tile, x_per_pllu, all_gamma[layer], all_beta[layer])
            ln_per_pllu = [ln_sim[i * ELEMS:(i + 1) * ELEMS].copy() for i in range(NUM_PLLUS)]

            # FFN
            WGATE, WUP, INP1, INP2 = 10, 18, 26, 27
            GATE_OUT, ZERO, LUT_SLOT, HIDDEN_OUT = 28, 29, 30, 56

            lut_inv = np.float32(1.0 / (lut_xmax - lut_xmin))
            lut_header = np.array([lut_xmin, lut_xmax, lut_inv], dtype=np.float32).tobytes()
            lut_data = lut_header + silu_table.tobytes()

            for i, pllu in enumerate(tile.pllus):
                pllu.l1.write_block(WGATE * 16, all_w_gate[layer][i].tobytes(), is_dma=True)
                pllu.l1.write_block(WUP * 16, all_w_up[layer][i].tobytes(), is_dma=True)
                pllu.l1.write_block(INP1 * 16, ln_per_pllu[i].tobytes(), is_dma=True)
                pllu.l1.write_block(INP2 * 16, ln_per_pllu[i].tobytes(), is_dma=True)
                pllu.l1.write_block(ZERO * 16, np.zeros(ELEMS, dtype=np.float16).tobytes(), is_dma=True)
                pllu.l1.write_block(LUT_SLOT * 16, lut_data, is_dma=True)

            ffn_prog = [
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
            self._run_phase(tile, ffn_prog, barrier=False)

            ffn_per_pllu = [
                np.frombuffer(tile.pllus[i].l1.read_block(HIDDEN_OUT * 16, 16),
                              dtype=np.float16).copy()
                for i in range(NUM_PLLUS)
            ]

            # 残差
            RES_A, RES_B, RES_OUT = 0, 1, 2
            for i, pllu in enumerate(tile.pllus):
                pllu.l1.write_block(RES_A * 16, x_per_pllu[i].tobytes())
                pllu.l1.write_block(RES_B * 16, ffn_per_pllu[i].tobytes())

            res_prog = [
                encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=RES_A)),
                encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=RES_B)),
                encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=RES_OUT)),
                encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0)),
                encode(Instruction(Opcode.HALT)),
            ]
            self._run_phase(tile, res_prog, barrier=False)

            for i in range(NUM_PLLUS):
                x_per_pllu[i] = np.frombuffer(
                    tile.pllus[i].l1.read_block(RES_OUT * 16, 16),
                    dtype=np.float16).copy()

        sim_final = np.concatenate(x_per_pllu)
        sim = cosine_similarity(sim_final, ref)
        assert sim > 0.95, f"4-layer E2E cos_sim={sim:.4f} (expected > 0.95)"

    def test_e2e_all_pllus_halt(self):
        """所有 PLLU 正常 HALT"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        prog = [encode(Instruction(Opcode.HALT))]
        tile.load_program(prog)
        cycles = tile.run(max_cycles=100)
        assert cycles == 1
        for pllu in tile.pllus:
            assert pllu.sequencer.halted


# === T91: 随机权重4层3轮 ===

def test_e2e_random_weights_4layer_3rounds():
    """T91: 随机权重4层Transformer, 3轮不同种子, cosine>0.95"""
    for round_idx in range(3):
        rng = np.random.default_rng(3000 + round_idx)
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        x_all = (rng.standard_normal(HIDDEN) * 0.3).astype(np.float16)

        all_w_gate = [
            [(rng.standard_normal((ELEMS, ELEMS)) * 0.2).astype(np.float16)
             for _ in range(NUM_PLLUS)]
            for _ in range(NUM_LAYERS)
        ]
        all_w_up = [
            [(rng.standard_normal((ELEMS, ELEMS)) * 0.2).astype(np.float16)
             for _ in range(NUM_PLLUS)]
            for _ in range(NUM_LAYERS)
        ]
        all_gamma = [rng.uniform(0.8, 1.2, ELEMS).astype(np.float16)
                     for _ in range(NUM_LAYERS)]
        all_beta = [rng.uniform(-0.1, 0.1, ELEMS).astype(np.float16)
                    for _ in range(NUM_LAYERS)]

        silu_table, lut_xmin, lut_xmax = make_silu_table(256)

        # NumPy参考
        ref = x_all.copy()
        for layer in range(NUM_LAYERS):
            gamma_full = np.tile(all_gamma[layer], NUM_PLLUS)
            beta_full = np.tile(all_beta[layer], NUM_PLLUS)
            ln = numpy_layernorm(ref, gamma_full, beta_full, EPS)
            gate_chunks, up_chunks = [], []
            for i in range(NUM_PLLUS):
                chunk = ln[i * ELEMS:(i + 1) * ELEMS]
                g = (all_w_gate[layer][i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
                u = (all_w_up[layer][i].astype(np.float32) @ chunk.astype(np.float32)).astype(np.float16)
                gate_chunks.append(g)
                up_chunks.append(u)
            gate_all = np.concatenate(gate_chunks)
            up_all = np.concatenate(up_chunks)
            act = numpy_silu(gate_all)
            ffn_out = (act.astype(np.float32) * up_all.astype(np.float32)).astype(np.float16)
            ref = (ref.astype(np.float32) + ffn_out.astype(np.float32)).astype(np.float16)

        # 仿真器执行
        e2e = TestEndToEnd()
        x_per_pllu = [x_all[i * ELEMS:(i + 1) * ELEMS].copy() for i in range(NUM_PLLUS)]

        for layer in range(NUM_LAYERS):
            ln_sim = e2e._do_layernorm(tile, x_per_pllu, all_gamma[layer], all_beta[layer])
            ln_per_pllu = [ln_sim[i * ELEMS:(i + 1) * ELEMS].copy() for i in range(NUM_PLLUS)]

            WGATE, WUP, INP1, INP2 = 10, 18, 26, 27
            GATE_OUT, ZERO, LUT_SLOT, HIDDEN_OUT = 28, 29, 30, 56

            lut_inv = np.float32(1.0 / (lut_xmax - lut_xmin))
            lut_header = np.array([lut_xmin, lut_xmax, lut_inv], dtype=np.float32).tobytes()
            lut_data = lut_header + silu_table.tobytes()

            for i, pllu in enumerate(tile.pllus):
                pllu.l1.write_block(WGATE * 16, all_w_gate[layer][i].tobytes(), is_dma=True)
                pllu.l1.write_block(WUP * 16, all_w_up[layer][i].tobytes(), is_dma=True)
                pllu.l1.write_block(INP1 * 16, ln_per_pllu[i].tobytes(), is_dma=True)
                pllu.l1.write_block(INP2 * 16, ln_per_pllu[i].tobytes(), is_dma=True)
                pllu.l1.write_block(ZERO * 16, np.zeros(ELEMS, dtype=np.float16).tobytes(), is_dma=True)
                pllu.l1.write_block(LUT_SLOT * 16, lut_data, is_dma=True)

            ffn_prog = [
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
            e2e._run_phase(tile, ffn_prog, barrier=False)

            ffn_per_pllu = [
                np.frombuffer(tile.pllus[i].l1.read_block(HIDDEN_OUT * 16, 16),
                              dtype=np.float16).copy()
                for i in range(NUM_PLLUS)
            ]

            # 残差
            RES_A, RES_B, RES_OUT = 0, 1, 2
            for i, pllu in enumerate(tile.pllus):
                pllu.l1.write_block(RES_A * 16, x_per_pllu[i].tobytes())
                pllu.l1.write_block(RES_B * 16, ffn_per_pllu[i].tobytes())

            res_prog = [
                encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=RES_A)),
                encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=RES_B)),
                encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=RES_OUT)),
                encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0)),
                encode(Instruction(Opcode.HALT)),
            ]
            e2e._run_phase(tile, res_prog, barrier=False)

            for i in range(NUM_PLLUS):
                x_per_pllu[i] = np.frombuffer(
                    tile.pllus[i].l1.read_block(RES_OUT * 16, 16),
                    dtype=np.float16).copy()

        sim_final = np.concatenate(x_per_pllu)
        sim = cosine_similarity(sim_final, ref)
        assert sim > 0.95, (
            f"round {round_idx}: 4-layer E2E cos_sim={sim:.4f} < 0.95")
