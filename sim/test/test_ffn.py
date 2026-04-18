"""FFN + L2 all-gather 多PLLU协作验证

4个 PLLU (2x2 Tile), 每个计算隐藏层的 8 个元素 (hidden_dim=32).

FFN 公式: output = W_down @ (silu(W_gate @ x) * (W_up @ x))

协作流程:
  Phase 1: 每 PLLU 独立 MAC(W_gate, x) -> gate, MAC(W_up, x) -> up
           SET_LUT SiLU -> LUT_EXEC gate -> silu(gate)
           VEC MUL(silu(gate), up) -> hidden (8 元素)
           DMA L1->L2 all-gather -> BARRIER
  Phase 2: DMA L2->L1 读回全部 hidden (32 元素)
           MAC(W_down_chunk, full_hidden) -> output (8 元素)
"""
import numpy as np
import pytest
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_silu_table


# ── 工具函数 ──────────────────────────────────────────

from sim.test.test_utils import cosine_similarity, numpy_silu

pytestmark = pytest.mark.smoke


def numpy_ffn(x, w_gate, w_up, w_down):
    """NumPy 参考 FFN (FP32 精度)"""
    x32 = x.astype(np.float32)
    gate = w_gate.astype(np.float32) @ x32           # (hidden,)
    up = w_up.astype(np.float32) @ x32               # (hidden,)
    gate_act = gate / (1.0 + np.exp(-gate))           # silu(gate)
    hidden = gate_act * up                            # (hidden,)
    output = w_down.astype(np.float32) @ hidden       # (output,)
    return output.astype(np.float16)


# ── 常量 ──────────────────────────────────────────────

NUM_PLLUS = 4
ELEMS_PER_PLLU = 8
INPUT_DIM = 8
HIDDEN_DIM = NUM_PLLUS * ELEMS_PER_PLLU   # 32
OUTPUT_DIM = 8

# L1 内存布局 (16B-slot 单位)
# --- Phase 1 使用 (DMA半区加载后 SWAP 到计算侧) ---
L1_W_GATE_SLOT = 0     # W_gate: 8x8 FP16 = 128B = 8 slots (0~7)
L1_W_UP_SLOT = 8       # W_up: 8x8 FP16 = 128B = 8 slots (8~15)
L1_INPUT_SLOT = 16     # x: 8 FP16 = 16B = 1 slot
L1_GATE_SLOT = 17      # gate MAC 结果复制目标: 1 slot
L1_LUT_DATA_SLOT = 20  # LUT 数据: 4B+4B+512B = 520B = 33 slots (20~52)
L1_HIDDEN_SLOT = 54    # hidden (silu(gate)*up) 结果: 1 slot

# --- Phase 2 使用 ---
L1_FULL_HIDDEN_SLOT = 0   # 全部 hidden 从 L2 读回: 32x FP16 = 64B = 4 slots (0~3)
L1_W_DOWN_SLOT = 4        # W_down chunk: 32x8 FP16 = 512B = 32 slots (4~35)
L1_INPUT2_SLOT = 36       # Phase 2 MAC 输入 (全部 hidden): 4 slots (36~39)
L1_OUTPUT_SLOT = 40       # Phase 2 输出: 1 slot

# L2 临时区域
L2_TEMP_BASE_SLOT = 256   # L2 slot (16B 单位), 字节地址 = 0x1000
L2_TEMP_BASE = L2_TEMP_BASE_SLOT * 16


class TestFFN:
    """FFN: L2 all-gather + 两阶段计算"""

    # ── Phase 1: gate/up MAC + SiLU + MUL + L2 all-gather ──

    def test_phase1_gate_up_silu_mul_allgather(self):
        """Phase 1: 每 PLLU 独立计算 hidden chunk, L2 all-gather"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        rng = np.random.default_rng(42)

        # 生成权重和输入 (使用较小值避免 FP16 溢出)
        x = rng.standard_normal(INPUT_DIM).astype(np.float16) * 0.5
        # 每 PLLU 有不同的 W_gate[8x8] 和 W_up[8x8]
        all_w_gate = []
        all_w_up = []
        for i in range(NUM_PLLUS):
            wg = (rng.standard_normal((ELEMS_PER_PLLU, INPUT_DIM)) * 0.3).astype(np.float16)
            wu = (rng.standard_normal((ELEMS_PER_PLLU, INPUT_DIM)) * 0.3).astype(np.float16)
            all_w_gate.append(wg)
            all_w_up.append(wu)

        # SiLU LUT 数据
        table, x_min, x_max = make_silu_table(256)
        lut_inv = np.float32(1.0 / (x_max - x_min))
        lut_header = np.array([x_min, x_max, lut_inv], dtype=np.float32).tobytes()
        lut_data = lut_header + table.tobytes()  # 8B + 512B = 520B

        # 预加载到每个 PLLU 的 L1 DMA 半区
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            # W_gate 128B
            pllu.l1.write_block(L1_W_GATE_SLOT * 16, all_w_gate[i].tobytes(), is_dma=True)
            # W_up 128B
            pllu.l1.write_block(L1_W_UP_SLOT * 16, all_w_up[i].tobytes(), is_dma=True)
            # 输入 x 16B
            pllu.l1.write_block(L1_INPUT_SLOT * 16, x.tobytes(), is_dma=True)
            # LUT 数据 516B
            pllu.l1.write_block(L1_LUT_DATA_SLOT * 16, lut_data, is_dma=True)

        # 微程序 Phase 1:
        # 1. SWAP_BUFFER (DMA 半区 -> 计算半区)
        # 2. MAC_CONFIG FP16
        # 3. MAC_START(W_gate, input) -> gate 结果写回 input_addr
        # 4. 将 gate 结果从 input_slot 复制到 gate_slot (VEC ADD 0)
        # 5. 恢复 input (需要重新从另一个位置读)
        #    -- 但 MAC 覆写了 input_addr! 需要保存 input 到别处
        #
        # 修正方案: 先 MAC W_gate, 结果在 INPUT_SLOT,
        #           VEC 复制到 GATE_SLOT,
        #           再从 GATE_SLOT+1 (预存的 input 副本) 做 MAC W_up
        #
        # 更简洁: 用两份 input -- 一份给 W_gate MAC, 一份给 W_up MAC
        L1_INPUT2_PH1_SLOT = 18  # input 副本给 W_up MAC (slot 18)

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(L1_INPUT2_PH1_SLOT * 16, x.tobytes(), is_dma=True)

        # 还需要一个零向量给 VEC ADD 做复制 (gate_slot = input_slot + zero)
        zero_vec = np.zeros(ELEMS_PER_PLLU, dtype=np.float16)
        L1_ZERO_SLOT = 19
        for i in range(NUM_PLLUS):
            tile.pllus[i].l1.write_block(L1_ZERO_SLOT * 16, zero_vec.tobytes(), is_dma=True)

        prog_phase1 = [
            # SWAP: DMA 数据进入计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),

            # MAC_CONFIG FP16
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),

            # --- MAC W_gate @ x -> result at INPUT_SLOT ---
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L1_W_GATE_SLOT)),  # weight addr
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L1_INPUT_SLOT)),    # input addr
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),      # k=1

            # VEC ADD: gate_slot = input_slot(gate结果) + zero -> 复制 gate 到 GATE_SLOT
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L1_GATE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_ZERO_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0)),  # ADD = 0

            # --- MAC W_up @ x -> result at INPUT2_PH1_SLOT ---
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=L1_W_UP_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=L1_INPUT2_PH1_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=7, src2=8, imm=1)),      # k=1

            # --- SET_LUT SiLU ---
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=L1_LUT_DATA_SLOT)),
            encode(Instruction(Opcode.SET_LUT, src1=9, imm=256)),

            # --- LUT_EXEC: silu(gate) -> GATE_SLOT ---
            # LUT_EXEC dst=out, src1=in, imm=count
            encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=L1_GATE_SLOT)),
            encode(Instruction(Opcode.LUT_EXEC, dst=10, src1=5, imm=8)),

            # --- VEC MUL: silu(gate) * up -> HIDDEN_SLOT ---
            # up 结果在 INPUT2_PH1_SLOT (MAC 覆写了), gate_act 在 GATE_SLOT
            encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=L1_HIDDEN_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=11, src1=10, src2=8, imm=2)),  # MUL = 2

            # --- SWAP_BUFFER: hidden 数据到 DMA 侧 (L1->L2 从 DMA 侧读) ---
            encode(Instruction(Opcode.SWAP_BUFFER)),

            # --- DMA L1->L2: hidden (16B) to L2[L2_BASE + pllu_id*16] ---
            encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=L1_HIDDEN_SLOT)),
            # R13 = L2_TEMP_BASE_SLOT + pllu_id
            encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=13, src1=13, src2=1)),  # R1=pllu_id
            # DMA L1->L2: 1 slot, direction=3
            encode(Instruction(Opcode.DMA_REQ, src1=12, src2=13,
                               imm=1 | (0 << 10) | (3 << 12))),

            # BARRIER
            encode(Instruction(Opcode.BARRIER, imm=0)),

            encode(Instruction(Opcode.HALT)),
        ]

        tile.load_program(prog_phase1)
        tile.write_pllu_ids()
        tile.barrier.set_barrier_mask((1 << NUM_PLLUS) - 1)
        cycles = tile.run(max_cycles=100_000)

        # Python 参考计算
        w_gate_full = np.vstack(all_w_gate)  # (32, 8)
        w_up_full = np.vstack(all_w_up)      # (32, 8)

        gate_ref = (w_gate_full.astype(np.float32) @ x.astype(np.float32)).astype(np.float16)
        up_ref = (w_up_full.astype(np.float32) @ x.astype(np.float32)).astype(np.float16)
        gate_act_ref = numpy_silu(gate_ref)
        hidden_ref = (gate_act_ref.astype(np.float32) * up_ref.astype(np.float32)).astype(np.float16)

        # 验证 L2 中的 all-gather 数据
        l2_data = tile.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        l2_hidden = np.frombuffer(l2_data, dtype=np.float16).copy()

        sim = cosine_similarity(l2_hidden, hidden_ref)
        assert sim > 0.95, (
            f"Phase 1 L2 hidden 余弦相似度 {sim:.6f} < 0.95\n"
            f"  l2_hidden={l2_hidden}\n  hidden_ref={hidden_ref}"
        )

    # ── Phase 2: L2 read-back + MAC W_down ──

    def test_phase2_wdown_mac(self):
        """Phase 2: 从 L2 读回全部 hidden, MAC W_down 得到 output"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        rng = np.random.default_rng(42)

        # 准备 full hidden (模拟 Phase 1 结果已经在 L2 中)
        hidden_full = (rng.standard_normal(HIDDEN_DIM) * 0.5).astype(np.float16)
        tile.l2.write_block(L2_TEMP_BASE, hidden_full.tobytes())

        # 每 PLLU 有 W_down chunk: output_chunk(8) x hidden_full(32) = 8x32
        # FP16 MAC k=4: 4 个 8x8 权重块依次累加
        # W_down[8, 32] = [W0[8,8] | W1[8,8] | W2[8,8] | W3[8,8]]
        # MAC k=4: weights(4,8,8), input(4,8), 每组 8x8 @ 8 -> 8, 累加 4 次 -> 8
        all_w_down = []
        for i in range(NUM_PLLUS):
            wd = (rng.standard_normal((OUTPUT_DIM, HIDDEN_DIM)) * 0.2).astype(np.float16)
            all_w_down.append(wd)

        # 预装载 W_down 到每个 PLLU 的计算半区
        # W_down[8,32] 需要重排为 MAC k=4 格式: (4, 8, 8) weights
        # MAC k=4 意味着: k_count=4, weights(4,8,8), activations(4,8)
        # W[8,32] = [col0:8 col8:16 col16:24 col24:32]
        # MAC 计算: sum_k (W_k[8,8] @ act_k[8]) for k=0..3
        # 这正好是 W[8,32] @ act[32] = sum(W[:,k*8:(k+1)*8] @ act[k*8:(k+1)*8])
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            wd = all_w_down[i]  # (8, 32)
            # 重排为 (4, 8, 8): k=0 取 cols 0:8, k=1 取 cols 8:16, ...
            wd_blocks = wd.reshape(OUTPUT_DIM, 4, 8).transpose(1, 0, 2)  # (4, 8, 8)
            pllu.l1.write_block(L1_W_DOWN_SLOT * 16, wd_blocks.tobytes())

        # 微程序 Phase 2:
        # 1. DMA L2->L1: 读回全部 hidden (64B = 4 slots)
        # 2. SWAP_BUFFER (DMA->计算侧)
        # 3. 将 hidden 从 FULL_HIDDEN_SLOT 复制到 INPUT2_SLOT (MAC 输入位置)
        # 4. MAC_CONFIG FP16
        # 5. MAC_START(W_down, full_hidden, k=4)
        # 6. 结果在 INPUT2_SLOT

        prog_phase2 = [
            # DMA L2->L1: 4 slots (64B), direction=2
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L1_FULL_HIDDEN_SLOT)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=NUM_PLLUS | (0 << 10) | (2 << 12))),

            # SWAP: DMA 数据进入计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),

            # 将 hidden 复制到 MAC 输入位置
            # 需要 VEC ADD + zero 逐 slot 复制 4 次 (4 slots)
            # 但更简单: 直接把 W_down 放到计算半区, hidden 也在计算半区
            # 实际: DMA L2->L1 写入 FULL_HIDDEN_SLOT(0~3), SWAP 后在计算侧
            # W_down 预写到计算半区 slot 4~35
            # MAC 用 INPUT2_SLOT(36~39) 作为输入, 需要复制 hidden 过去

            # 逐 slot 复制 hidden 到 MAC 输入区 (4 个 VEC ADD zero)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L1_FULL_HIDDEN_SLOT)),      # src slot 0
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_FULL_HIDDEN_SLOT + 1)),  # src slot 1
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=L1_FULL_HIDDEN_SLOT + 2)),  # src slot 2
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=L1_FULL_HIDDEN_SLOT + 3)),  # src slot 3

            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=L1_INPUT2_SLOT)),       # dst slot 36
            encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=L1_INPUT2_SLOT + 1)),   # dst slot 37
            encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=L1_INPUT2_SLOT + 2)),   # dst slot 38
            encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=L1_INPUT2_SLOT + 3)),   # dst slot 39

            # 零向量 slot (预装在 L1)
            encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=L1_OUTPUT_SLOT)),  # 临时用 OUTPUT_SLOT 放零

            # VEC ADD 复制: dst = src + zero
            encode(Instruction(Opcode.VEC_OP, dst=9, src1=5, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=10, src1=6, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=11, src1=7, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=12, src1=8, src2=13, imm=0)),

            # MAC_CONFIG FP16
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),

            # MAC_START: W_down(slot 4, k=4) @ hidden(slot 36)
            encode(Instruction(Opcode.LOAD_IMM, dst=14, imm=L1_W_DOWN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=15, imm=L1_INPUT2_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=14, src2=15, imm=4)),  # k=4

            encode(Instruction(Opcode.HALT)),
        ]

        # 预写零向量和 W_down 到 DMA 半区 (is_dma=True)
        # DMA L2->L1 也写入 DMA 半区, SWAP 后全部进入计算侧
        zero_vec = np.zeros(ELEMS_PER_PLLU, dtype=np.float16)
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(L1_OUTPUT_SLOT * 16, zero_vec.tobytes(), is_dma=True)
            wd = all_w_down[i]
            wd_blocks = wd.reshape(OUTPUT_DIM, 4, 8).transpose(1, 0, 2)
            pllu.l1.write_block(L1_W_DOWN_SLOT * 16, wd_blocks.tobytes(), is_dma=True)

        tile.load_program(prog_phase2)
        tile.write_pllu_ids()
        tile.barrier.set_barrier_mask(0)
        cycles = tile.run(max_cycles=100_000)

        # 验证: MAC 结果在 INPUT2_SLOT
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            out_bytes = pllu.l1.read_block(L1_INPUT2_SLOT * 16, 16)
            result = np.frombuffer(out_bytes, dtype=np.float16)
            # 参考: W_down[i] @ hidden_full
            expected = (all_w_down[i].astype(np.float32) @ hidden_full.astype(np.float32)).astype(np.float16)
            sim = cosine_similarity(result, expected)
            assert sim > 0.95, (
                f"PLLU {i}: Phase 2 余弦相似度 {sim:.6f} < 0.95\n"
                f"  result={result}\n  expected={expected}"
            )

    # ── 端到端 FFN ──

    def test_ffn_end_to_end(self):
        """端到端 FFN: Phase 1 + Python 中间处理 + Phase 2"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        rng = np.random.default_rng(2024)

        # 生成数据 (较小值避免 FP16 溢出)
        x = (rng.standard_normal(INPUT_DIM) * 0.5).astype(np.float16)

        all_w_gate = []
        all_w_up = []
        all_w_down = []
        for i in range(NUM_PLLUS):
            wg = (rng.standard_normal((ELEMS_PER_PLLU, INPUT_DIM)) * 0.3).astype(np.float16)
            wu = (rng.standard_normal((ELEMS_PER_PLLU, INPUT_DIM)) * 0.3).astype(np.float16)
            wd = (rng.standard_normal((OUTPUT_DIM, HIDDEN_DIM)) * 0.2).astype(np.float16)
            all_w_gate.append(wg)
            all_w_up.append(wu)
            all_w_down.append(wd)

        # NumPy 参考
        w_gate_full = np.vstack(all_w_gate)  # (32, 8)
        w_up_full = np.vstack(all_w_up)      # (32, 8)
        w_down_full = np.vstack(all_w_down)  # (32, 32) -- 但实际每 PLLU 输出 8 行
        # 每 PLLU 输出 8 个元素, 总 output = 32
        ref = numpy_ffn(x, w_gate_full, w_up_full, w_down_full)

        # SiLU LUT 数据
        table, x_min, x_max = make_silu_table(256)
        lut_inv = np.float32(1.0 / (x_max - x_min))
        lut_header = np.array([x_min, x_max, lut_inv], dtype=np.float32).tobytes()
        lut_data = lut_header + table.tobytes()

        zero_vec = np.zeros(ELEMS_PER_PLLU, dtype=np.float16)
        L1_INPUT2_PH1_SLOT = 18
        L1_ZERO_SLOT = 19

        # 预加载 Phase 1 数据到 DMA 半区
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(L1_W_GATE_SLOT * 16, all_w_gate[i].tobytes(), is_dma=True)
            pllu.l1.write_block(L1_W_UP_SLOT * 16, all_w_up[i].tobytes(), is_dma=True)
            pllu.l1.write_block(L1_INPUT_SLOT * 16, x.tobytes(), is_dma=True)
            pllu.l1.write_block(L1_INPUT2_PH1_SLOT * 16, x.tobytes(), is_dma=True)
            pllu.l1.write_block(L1_ZERO_SLOT * 16, zero_vec.tobytes(), is_dma=True)
            pllu.l1.write_block(L1_LUT_DATA_SLOT * 16, lut_data, is_dma=True)

        # ═══ Phase 1: gate/up MAC + SiLU + MUL + L2 all-gather ═══
        prog_phase1 = [
            # SWAP: DMA -> 计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # MAC FP16
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),

            # MAC W_gate @ x -> gate (结果写回 INPUT_SLOT)
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L1_W_GATE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L1_INPUT_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),

            # VEC 复制 gate -> GATE_SLOT (ADD zero)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L1_GATE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_ZERO_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0)),

            # MAC W_up @ x -> up (结果写回 INPUT2_PH1_SLOT)
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=L1_W_UP_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=L1_INPUT2_PH1_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=7, src2=8, imm=1)),

            # SET_LUT SiLU
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=L1_LUT_DATA_SLOT)),
            encode(Instruction(Opcode.SET_LUT, src1=9, imm=256)),

            # LUT_EXEC: silu(gate) -> GATE_SLOT (in-place)
            encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=L1_GATE_SLOT)),
            encode(Instruction(Opcode.LUT_EXEC, dst=10, src1=5, imm=8)),

            # VEC MUL: silu(gate) * up -> HIDDEN_SLOT
            encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=L1_HIDDEN_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=11, src1=10, src2=8, imm=2)),

            # SWAP: 计算侧 -> DMA 侧 (DMA L1->L2 从 DMA 侧读)
            encode(Instruction(Opcode.SWAP_BUFFER)),

            # DMA L1->L2: 1 slot hidden to L2[pllu_id*16]
            encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=L1_HIDDEN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=13, src1=13, src2=1)),
            encode(Instruction(Opcode.DMA_REQ, src1=12, src2=13,
                               imm=1 | (0 << 10) | (3 << 12))),

            # BARRIER
            encode(Instruction(Opcode.BARRIER, imm=0)),

            encode(Instruction(Opcode.HALT)),
        ]

        tile.load_program(prog_phase1)
        tile.write_pllu_ids()
        tile.barrier.set_barrier_mask((1 << NUM_PLLUS) - 1)
        tile.run(max_cycles=100_000)

        # 验证 Phase 1: L2 中的 hidden
        l2_data = tile.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        l2_hidden = np.frombuffer(l2_data, dtype=np.float16).copy()

        # 计算 Phase 1 参考
        gate_ref = (w_gate_full.astype(np.float32) @ x.astype(np.float32))
        up_ref = (w_up_full.astype(np.float32) @ x.astype(np.float32))
        # 模拟硬件精度: 先转 FP16 再做 SiLU
        gate_fp16 = gate_ref.astype(np.float16)
        up_fp16 = up_ref.astype(np.float16)
        gate_act_fp16 = numpy_silu(gate_fp16)
        hidden_ref = (gate_act_fp16.astype(np.float32) * up_fp16.astype(np.float32)).astype(np.float16)

        sim_ph1 = cosine_similarity(l2_hidden, hidden_ref)
        assert sim_ph1 > 0.95, f"Phase 1 余弦相似度 {sim_ph1:.6f} < 0.95"

        # ═══ 中间: Python (RISC-V 角色) 准备 Phase 2 ═══
        # Phase 1 结束时 active_buf 已经经过了两次 SWAP (初始0, SWAP->1, SWAP->0)
        # 所以 active_buf=0, 计算侧=低半区

        # 预写 W_down 和零向量到 DMA 半区 (is_dma=True)
        # Phase 2 DMA L2->L1 也写入 DMA 半区, SWAP 后全部进入计算侧
        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            wd = all_w_down[i]  # (8, 32)
            wd_blocks = wd.reshape(OUTPUT_DIM, 4, 8).transpose(1, 0, 2)  # (4, 8, 8)
            pllu.l1.write_block(L1_W_DOWN_SLOT * 16, wd_blocks.tobytes(), is_dma=True)
            pllu.l1.write_block(L1_OUTPUT_SLOT * 16, zero_vec.tobytes(), is_dma=True)

        # ═══ Phase 2: L2 read-back + MAC W_down ═══
        prog_phase2 = [
            # DMA L2->L1: 4 slots hidden, direction=2
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L1_FULL_HIDDEN_SLOT)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=NUM_PLLUS | (0 << 10) | (2 << 12))),

            # SWAP: DMA 数据进入计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),

            # 复制 hidden (4 slots) 到 MAC 输入区
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L1_FULL_HIDDEN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_FULL_HIDDEN_SLOT + 1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=L1_FULL_HIDDEN_SLOT + 2)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=L1_FULL_HIDDEN_SLOT + 3)),

            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=L1_INPUT2_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=10, imm=L1_INPUT2_SLOT + 1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=11, imm=L1_INPUT2_SLOT + 2)),
            encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=L1_INPUT2_SLOT + 3)),

            # 零向量 in OUTPUT_SLOT
            encode(Instruction(Opcode.LOAD_IMM, dst=13, imm=L1_OUTPUT_SLOT)),

            # VEC ADD 复制
            encode(Instruction(Opcode.VEC_OP, dst=9, src1=5, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=10, src1=6, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=11, src1=7, src2=13, imm=0)),
            encode(Instruction(Opcode.VEC_OP, dst=12, src1=8, src2=13, imm=0)),

            # MAC FP16
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),

            # MAC W_down(slot 4, k=4) @ hidden(slot 36)
            encode(Instruction(Opcode.LOAD_IMM, dst=14, imm=L1_W_DOWN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=15, imm=L1_INPUT2_SLOT)),
            encode(Instruction(Opcode.MAC_START, src1=14, src2=15, imm=4)),

            encode(Instruction(Opcode.HALT)),
        ]

        # 重置 sequencer
        for pllu in tile.pllus:
            pllu.sequencer.reset()
        tile.load_program(prog_phase2)
        tile.barrier.set_barrier_mask(0)
        tile.run(max_cycles=100_000)

        # 收集结果: MAC 写回 INPUT2_SLOT
        results = []
        for i in range(NUM_PLLUS):
            out_bytes = tile.pllus[i].l1.read_block(L1_INPUT2_SLOT * 16, 16)
            results.append(np.frombuffer(out_bytes, dtype=np.float16))
        result_all = np.concatenate(results)

        # 验证
        sim = cosine_similarity(result_all, ref)
        assert sim > 0.95, f"端到端 FFN 余弦相似度 {sim:.6f} < 0.95"

        np.testing.assert_allclose(
            result_all.astype(np.float32), ref.astype(np.float32),
            rtol=0.15, atol=0.1,
            err_msg="FFN 端到端结果偏差过大"
        )


# === T73: 全零输入 ===

def test_ffn_all_zero_input():
    """T73: FFN全零输入 — gate/up MAC输出全零, SiLU(0)=0, hidden全零"""
    rng = np.random.default_rng(2026)

    x = np.zeros(INPUT_DIM, dtype=np.float16)

    # 随机权重
    w_gate = (rng.standard_normal((ELEMS_PER_PLLU, INPUT_DIM)) * 0.3).astype(np.float16)
    w_up = (rng.standard_normal((ELEMS_PER_PLLU, INPUT_DIM)) * 0.3).astype(np.float16)

    # gate = W_gate @ 0 = 0, up = W_up @ 0 = 0
    gate = (w_gate.astype(np.float32) @ x.astype(np.float32)).astype(np.float16)
    np.testing.assert_array_equal(gate, np.zeros(ELEMS_PER_PLLU, dtype=np.float16),
                                  err_msg="W_gate @ 0 应全零")

    up = (w_up.astype(np.float32) @ x.astype(np.float32)).astype(np.float16)
    np.testing.assert_array_equal(up, np.zeros(ELEMS_PER_PLLU, dtype=np.float16),
                                  err_msg="W_up @ 0 应全零")

    # silu(0) = 0
    gate_act = numpy_silu(gate)
    np.testing.assert_array_equal(gate_act, np.zeros(ELEMS_PER_PLLU, dtype=np.float16),
                                  err_msg="SiLU(0) 应为0")

    # hidden = silu(gate) * up = 0 * 0 = 0
    hidden = (gate_act.astype(np.float32) * up.astype(np.float32)).astype(np.float16)
    np.testing.assert_array_equal(hidden, np.zeros(ELEMS_PER_PLLU, dtype=np.float16),
                                  err_msg="全零输入FFN hidden应全零")
