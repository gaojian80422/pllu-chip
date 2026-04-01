"""LayerNorm + L2 全局归约验证

4个 PLLU (2×2 Tile), 每个持有 8 个 FP16 元素 (总 dim=32).
验证 L2 共享存储 + Barrier 同步的多 PLLU 协作模式.

LayerNorm: y = (x - mean) / sqrt(var + eps) * gamma + beta

两阶段测试:
  Phase 1: 局部数据 → DMA L1→L2 → BARRIER → DMA L2→L1 (验证 L2+Barrier 协作)
  Phase 2: VEC SUB(mean) → VEC MUL(scale) → VEC ADD(bias)   (验证归一化计算)
"""
import numpy as np
import pytest
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode


# ── 工具函数 ──────────────────────────────────────────

from sim.test.test_utils import cosine_similarity, numpy_layernorm

pytestmark = pytest.mark.smoke


# ── L1 内存布局 (逻辑地址, 16B-slot 单位) ────────────
# slot  0 ~ 0:  x 数据           (8×FP16 = 16B = 1 slot)
# slot  1 ~ 4:  L2 读回区域       (4 PLLU × 16B = 64B = 4 slots)
# slot  8:      mean 广播常量      (8×FP16 = 16B, 全填 mean)
# slot  9:      scale 广播常量     (8×FP16 = 16B, 全填 1/sqrt(var+eps)*gamma)
# slot 10:      bias 广播常量      (8×FP16 = 16B, 全填 beta - mean*scale... 不, 分步)
# slot 11:      gamma 广播常量     (8×FP16 = 16B)
# slot 12:      beta 广播常量      (8×FP16 = 16B)
# slot 15:      临时/输出          (8×FP16 = 16B)

L1_X_SLOT = 0       # 输入数据
L1_READBACK_SLOT = 1  # L2 读回起始 (4 slots: 1,2,3,4)
L1_MEAN_SLOT = 8     # mean 向量
L1_SCALE_SLOT = 9    # rsqrt(var+eps) 向量
L1_GAMMA_SLOT = 11   # gamma 向量
L1_BETA_SLOT = 12    # beta 向量
L1_TMP_SLOT = 15     # 临时/输出

# L2 临时区域基地址
# spec 推荐 0x780000, 但微程序只有 14-bit 立即数 (max slot=16383)
# DMA 地址 = R[reg]*16, 所以用 slot=256 (字节地址=0x1000) 避免溢出
L2_TEMP_BASE_SLOT = 256   # L2 slot 编号 (16B 单位)
L2_TEMP_BASE = L2_TEMP_BASE_SLOT * 16  # 字节地址 = 0x1000

NUM_PLLUS = 4
ELEMS_PER_PLLU = 8
TOTAL_DIM = NUM_PLLUS * ELEMS_PER_PLLU  # 32


class TestLayerNorm:
    """LayerNorm: L2 全局归约 + VEC 归一化"""

    # ── Phase 1: L2 + Barrier 协作 ────────────────────

    def test_l2_barrier_cooperation(self):
        """Phase 1: 4 PLLU 各自 DMA 局部数据到 L2, BARRIER, 读回全部数据"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        rng = np.random.default_rng(123)

        # 准备每个 PLLU 的输入数据
        all_x = []
        for i in range(NUM_PLLUS):
            x = rng.standard_normal(ELEMS_PER_PLLU).astype(np.float16)
            all_x.append(x)
            # 写入 L1 DMA 半区 (is_dma=True), slot 0 = 地址 0
            tile.pllus[i].l1.write_block(
                L1_X_SLOT * 16, x.tobytes(), is_dma=True
            )

        # SWAP_BUFFER 使 DMA 写入的数据进入计算半区 (后续 DMA L1→L2 从 DMA 侧读)
        # 注意: DMA L1→L2 读取 is_dma=True 侧, 所以数据需在 DMA 侧
        # 初始 active_buf=0: DMA 侧 = 高半区 (addr ^ 0x8000)
        # 上面 write_block(is_dma=True) 已经写入 DMA 侧, 不需 SWAP

        # 微程序: 每 PLLU 把自己的 16B 写到 L2 不同偏移, 然后 BARRIER, 再读回全部 64B
        #
        # L2 布局: L2_TEMP_BASE + pllu_id * 16B
        # 每 PLLU 写 1 slot (16B) 到 L2
        # BARRIER 后每 PLLU 读回 4 slots (64B)
        #
        # 寄存器使用:
        #   R1 = pllu_id (由 write_pllu_ids 设置)
        #   R3 = L1 源地址 slot (= L1_X_SLOT = 0)
        #   R4 = L2 目标 slot = L2_TEMP_BASE/16 + pllu_id
        #   R5 = L2 读回起始 slot = L2_TEMP_BASE/16
        #   R6 = L1 读回目标 slot = L1_READBACK_SLOT
        #
        # DMA L1→L2: direction=3, src1=L1 addr slot, src2=L2 addr slot
        #   imm = length_in_16B | (base_sel << 10) | (direction << 12)
        #   L2 传输: base_sel 不影响 (L2 用 src_offset 直接寻址)
        #   direction=3: L1_TO_L2
        #
        # DMA L2→L1: direction=2, src1=L2 addr slot, src2=L1 addr slot
        #   direction=2: L2_TO_L1

        prog = [
            # R3 = 0 (L1 x 数据 slot)
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L1_X_SLOT)),
            # R4 = L2_TEMP_BASE_SLOT + pllu_id (L2 目标 slot)
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=4, src1=4, src2=1)),
            # DMA L1→L2: 1 slot = 16B, direction=3 (L1_TO_L2)
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=1 | (0 << 10) | (3 << 12))),
            # BARRIER: 等所有 PLLU 写完
            encode(Instruction(Opcode.BARRIER, imm=0)),
            # R5 = L2_TEMP_BASE_SLOT (L2 读回起始)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L2_TEMP_BASE_SLOT)),
            # R6 = L1_READBACK_SLOT (L1 读回目标)
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_READBACK_SLOT)),
            # DMA L2→L1: 4 slots = 64B, direction=2 (L2_TO_L1)
            # imm = 4 | (0 << 10) | (2 << 12) = 4 | 0x2000 = 0x2004
            encode(Instruction(Opcode.DMA_REQ, src1=5, src2=6,
                               imm=NUM_PLLUS | (0 << 10) | (2 << 12))),
            # SWAP_BUFFER: DMA 读回的数据进入计算侧 (为 Phase 2 准备)
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.HALT)),
        ]

        tile.load_program(prog)
        tile.write_pllu_ids()
        # 只有 4 个 PLLU 参与, 设置 barrier_mask
        tile.barrier.set_barrier_mask((1 << NUM_PLLUS) - 1)
        cycles = tile.run(max_cycles=100_000)

        # 验证: 每个 PLLU 都应该在 L1 readback 区域拿到所有 4 个 PLLU 的数据
        for i in range(NUM_PLLUS):
            # SWAP 后计算侧 = 原 DMA 侧, readback 数据在计算半区
            readback = tile.pllus[i].l1.read_block(
                L1_READBACK_SLOT * 16, NUM_PLLUS * 16
            )
            readback_fp16 = np.frombuffer(readback, dtype=np.float16)
            expected = np.concatenate(all_x)
            np.testing.assert_array_equal(
                readback_fp16, expected,
                err_msg=f"PLLU {i}: L2 round-trip 数据不匹配"
            )

    # ── Phase 2: VEC 归一化 ───────────────────────────

    def test_vec_normalization(self):
        """Phase 2: VEC SUB/MUL/ADD 完成 LayerNorm 归一化"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        rng = np.random.default_rng(456)

        eps = np.float32(1e-5)
        gamma = np.ones(ELEMS_PER_PLLU, dtype=np.float16)
        beta = np.zeros(ELEMS_PER_PLLU, dtype=np.float16)

        # 生成输入数据
        all_x = []
        for i in range(NUM_PLLUS):
            x = rng.standard_normal(ELEMS_PER_PLLU).astype(np.float16)
            all_x.append(x)
        x_all = np.concatenate(all_x)

        # Python 计算全局统计量 (模拟 Phase 1 收集后的状态)
        mean_val = np.mean(x_all.astype(np.float32))
        var_val = np.var(x_all.astype(np.float32))
        rsqrt_val = np.float16(1.0 / np.sqrt(var_val + eps))
        mean_fp16 = np.float16(mean_val)

        # NumPy 参考结果
        ref = numpy_layernorm(x_all, np.ones(TOTAL_DIM, dtype=np.float16),
                              np.zeros(TOTAL_DIM, dtype=np.float16), eps)

        # 预装载每个 PLLU 的 L1
        mean_vec = np.full(ELEMS_PER_PLLU, mean_fp16, dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_val, dtype=np.float16)
        gamma_vec = gamma.copy()
        beta_vec = beta.copy()

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            # 写入计算半区 (is_dma=False, active_buf=0 → 低半区)
            pllu.l1.write_block(L1_X_SLOT * 16, all_x[i].tobytes())
            pllu.l1.write_block(L1_MEAN_SLOT * 16, mean_vec.tobytes())
            pllu.l1.write_block(L1_SCALE_SLOT * 16, scale_vec.tobytes())
            pllu.l1.write_block(L1_GAMMA_SLOT * 16, gamma_vec.tobytes())
            pllu.l1.write_block(L1_BETA_SLOT * 16, beta_vec.tobytes())

        # 微程序: VEC SUB(mean), VEC MUL(rsqrt), VEC MUL(gamma), VEC ADD(beta)
        #
        # VEC_OP 编码: dst=out_addr_reg, src1=a_addr_reg, src2=b_addr_reg
        #   imm = opcode | (lane_mask << 4)
        #   VEC SUB = 1, VEC MUL = 2, VEC ADD = 0
        #
        # 步骤:
        #   1. tmp = x - mean       (VEC SUB, out=TMP, a=X, b=MEAN)
        #   2. tmp = tmp * rsqrt    (VEC MUL, out=TMP, a=TMP, b=SCALE)
        #   3. tmp = tmp * gamma    (VEC MUL, out=TMP, a=TMP, b=GAMMA)
        #   4. tmp = tmp + beta     (VEC ADD, out=TMP, a=TMP, b=BETA)
        prog = [
            # 加载 slot 地址到寄存器
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L1_X_SLOT)),     # R3 = x
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L1_MEAN_SLOT)),  # R4 = mean
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L1_SCALE_SLOT)), # R5 = rsqrt
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_TMP_SLOT)),   # R6 = tmp/out
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=L1_GAMMA_SLOT)), # R7 = gamma
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=L1_BETA_SLOT)),  # R8 = beta
            # tmp = x - mean
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=3, src2=4, imm=1)),  # SUB
            # tmp = tmp * rsqrt
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=5, imm=2)),  # MUL
            # tmp = tmp * gamma
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=7, imm=2)),  # MUL
            # tmp = tmp + beta
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=8, imm=0)),  # ADD
            encode(Instruction(Opcode.HALT)),
        ]

        tile.load_program(prog)
        # 不需要 barrier_mask, 4 PLLU 独立计算
        tile.barrier.set_barrier_mask(0)
        cycles = tile.run(max_cycles=10_000)

        # 读取结果
        results = []
        for i in range(NUM_PLLUS):
            out_bytes = tile.pllus[i].l1.read_block(L1_TMP_SLOT * 16, 16)
            results.append(np.frombuffer(out_bytes, dtype=np.float16))
        result_all = np.concatenate(results)

        sim = cosine_similarity(result_all, ref)
        assert sim > 0.99, f"余弦相似度 {sim:.6f} < 0.99"

        # 逐元素检查: FP16 精度下允许小误差
        np.testing.assert_allclose(
            result_all.astype(np.float32), ref.astype(np.float32),
            rtol=5e-2, atol=5e-3,
            err_msg="LayerNorm 结果偏差过大"
        )

    # ── 完整两阶段端到端测试 ──────────────────────────

    def test_layernorm_full_pipeline(self):
        """端到端: Phase 1 (L2 协作) + Phase 2 (VEC 归一化)"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        rng = np.random.default_rng(789)

        eps = np.float32(1e-5)
        gamma = rng.uniform(0.8, 1.2, ELEMS_PER_PLLU).astype(np.float16)
        beta = rng.uniform(-0.1, 0.1, ELEMS_PER_PLLU).astype(np.float16)

        # 生成输入
        all_x = []
        for i in range(NUM_PLLUS):
            x = rng.standard_normal(ELEMS_PER_PLLU).astype(np.float16)
            all_x.append(x)
            # 预写入 L1 DMA 半区
            tile.pllus[i].l1.write_block(
                L1_X_SLOT * 16, x.tobytes(), is_dma=True
            )

        # NumPy 参考
        x_all = np.concatenate(all_x)
        gamma_full = np.tile(gamma, NUM_PLLUS)
        beta_full = np.tile(beta, NUM_PLLUS)
        ref = numpy_layernorm(x_all, gamma_full, beta_full, eps)

        # ═══ Phase 1: DMA L1→L2 + BARRIER + DMA L2→L1 ═══
        prog_phase1 = [
            # R3 = L1_X_SLOT (L1 源)
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L1_X_SLOT)),
            # R4 = L2_TEMP_BASE_SLOT + pllu_id (L2 目标)
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.ADD_R, dst=4, src1=4, src2=1)),
            # DMA L1→L2: 1 slot, direction=3
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=1 | (0 << 10) | (3 << 12))),
            # BARRIER
            encode(Instruction(Opcode.BARRIER, imm=0)),
            # R5 = L2_TEMP_BASE_SLOT, R6 = L1_READBACK_SLOT
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L2_TEMP_BASE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_READBACK_SLOT)),
            # DMA L2→L1: 4 slots, direction=2
            encode(Instruction(Opcode.DMA_REQ, src1=5, src2=6,
                               imm=NUM_PLLUS | (0 << 10) | (2 << 12))),
            # SWAP: DMA 数据进入计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.HALT)),
        ]

        tile.load_program(prog_phase1)
        tile.write_pllu_ids()
        tile.barrier.set_barrier_mask((1 << NUM_PLLUS) - 1)
        tile.run(max_cycles=100_000)

        # 验证 Phase 1 round-trip
        for i in range(NUM_PLLUS):
            readback = tile.pllus[i].l1.read_block(
                L1_READBACK_SLOT * 16, NUM_PLLUS * 16
            )
            rb = np.frombuffer(readback, dtype=np.float16)
            expected = np.concatenate(all_x)
            np.testing.assert_array_equal(rb, expected,
                                          err_msg=f"PLLU {i}: Phase 1 round-trip 失败")

        # ═══ 中间: Python (RISC-V 角色) 计算全局统计量 ═══
        # 从 L2 读全部数据
        l2_data = tile.l2.read_block(L2_TEMP_BASE, NUM_PLLUS * 16)
        gathered = np.frombuffer(l2_data, dtype=np.float16).copy()
        mean_val = np.mean(gathered.astype(np.float32))
        var_val = np.var(gathered.astype(np.float32))
        mean_fp16 = np.float16(mean_val)
        rsqrt_fp16 = np.float16(1.0 / np.sqrt(var_val + eps))

        # 写归一化系数到每个 PLLU 的计算半区
        # SWAP 后: active_buf=1, 计算侧=高半区 (原 DMA 侧)
        mean_vec = np.full(ELEMS_PER_PLLU, mean_fp16, dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_fp16, dtype=np.float16)

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            # 此时 active_buf=1, 计算侧 = addr ^ (1<<15) = 高半区
            # 用 is_dma=False 写入计算半区 (Phase 2 从计算侧读)
            pllu.l1.write_block(L1_MEAN_SLOT * 16, mean_vec.tobytes())
            pllu.l1.write_block(L1_SCALE_SLOT * 16, scale_vec.tobytes())
            pllu.l1.write_block(L1_GAMMA_SLOT * 16, gamma.tobytes())
            pllu.l1.write_block(L1_BETA_SLOT * 16, beta.tobytes())
            # x 数据已经在计算半区 (Phase 1 SWAP 后读回的数据)
            # 但注意: Phase 1 SWAP 后 readback 在计算侧 slot 1-4
            # 我们需要用当前 PLLU 对应的 8 元素
            # 从 readback 区取出自己的部分写到 X slot
            my_data = all_x[i]
            pllu.l1.write_block(L1_X_SLOT * 16, my_data.tobytes())

        # ═══ Phase 2: VEC 归一化 ═══
        prog_phase2 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L1_X_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L1_MEAN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L1_SCALE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_TMP_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=L1_GAMMA_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=L1_BETA_SLOT)),
            # tmp = x - mean
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=3, src2=4, imm=1)),
            # tmp = tmp * rsqrt(var+eps)
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=5, imm=2)),
            # tmp = tmp * gamma
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=7, imm=2)),
            # tmp = tmp + beta
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=8, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]

        # 重置 sequencer 状态并加载 Phase 2 程序
        for pllu in tile.pllus:
            pllu.sequencer.reset()
        tile.load_program(prog_phase2)
        # Phase 2 不需要 barrier
        tile.barrier.set_barrier_mask(0)
        tile.run(max_cycles=10_000)

        # 验证结果
        results = []
        for i in range(NUM_PLLUS):
            out_bytes = tile.pllus[i].l1.read_block(L1_TMP_SLOT * 16, 16)
            results.append(np.frombuffer(out_bytes, dtype=np.float16))
        result_all = np.concatenate(results)

        sim = cosine_similarity(result_all, ref)
        assert sim > 0.99, f"余弦相似度 {sim:.6f} < 0.99"

        np.testing.assert_allclose(
            result_all.astype(np.float32), ref.astype(np.float32),
            rtol=5e-2, atol=5e-3,
            err_msg="LayerNorm 端到端结果偏差过大"
        )

    # ── 边界情况: 非对称 gamma/beta ──────────────────

    def test_layernorm_nontrivial_gamma_beta(self):
        """非平凡 gamma/beta, 验证逐元素缩放和偏移"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        rng = np.random.default_rng(999)

        eps = np.float32(1e-5)
        gamma = np.array([0.5, 1.0, 1.5, 2.0, 0.8, 1.2, 0.3, 1.7],
                         dtype=np.float16)
        beta = np.array([0.1, -0.2, 0.3, -0.1, 0.0, 0.5, -0.3, 0.2],
                        dtype=np.float16)

        all_x = []
        for i in range(NUM_PLLUS):
            x = (rng.standard_normal(ELEMS_PER_PLLU) * 2).astype(np.float16)
            all_x.append(x)

        x_all = np.concatenate(all_x)
        gamma_full = np.tile(gamma, NUM_PLLUS)
        beta_full = np.tile(beta, NUM_PLLUS)
        ref = numpy_layernorm(x_all, gamma_full, beta_full, eps)

        # 计算归一化系数
        mean_val = np.mean(x_all.astype(np.float32))
        var_val = np.var(x_all.astype(np.float32))
        mean_fp16 = np.float16(mean_val)
        rsqrt_fp16 = np.float16(1.0 / np.sqrt(var_val + eps))

        mean_vec = np.full(ELEMS_PER_PLLU, mean_fp16, dtype=np.float16)
        scale_vec = np.full(ELEMS_PER_PLLU, rsqrt_fp16, dtype=np.float16)

        for i in range(NUM_PLLUS):
            pllu = tile.pllus[i]
            pllu.l1.write_block(L1_X_SLOT * 16, all_x[i].tobytes())
            pllu.l1.write_block(L1_MEAN_SLOT * 16, mean_vec.tobytes())
            pllu.l1.write_block(L1_SCALE_SLOT * 16, scale_vec.tobytes())
            pllu.l1.write_block(L1_GAMMA_SLOT * 16, gamma.tobytes())
            pllu.l1.write_block(L1_BETA_SLOT * 16, beta.tobytes())

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=L1_X_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=L1_MEAN_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=L1_SCALE_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=L1_TMP_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=L1_GAMMA_SLOT)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=L1_BETA_SLOT)),
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=3, src2=4, imm=1)),
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=5, imm=2)),
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=7, imm=2)),
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=8, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]

        tile.load_program(prog)
        tile.barrier.set_barrier_mask(0)
        tile.run(max_cycles=10_000)

        results = []
        for i in range(NUM_PLLUS):
            out_bytes = tile.pllus[i].l1.read_block(L1_TMP_SLOT * 16, 16)
            results.append(np.frombuffer(out_bytes, dtype=np.float16))
        result_all = np.concatenate(results)

        sim = cosine_similarity(result_all, ref)
        assert sim > 0.99, f"余弦相似度 {sim:.6f} < 0.99"

        np.testing.assert_allclose(
            result_all.astype(np.float32), ref.astype(np.float32),
            rtol=5e-2, atol=5e-3,
            err_msg="非平凡 gamma/beta LayerNorm 偏差过大"
        )


# === T74: 常数输入 variance≈0 ===

def test_layernorm_constant_input():
    """T74: 常数输入 — variance≈0, LayerNorm不应产生NaN/Inf"""
    eps = np.float32(1e-5)

    # 全部元素相同 → mean = c, var = 0
    # (x - mean) = 0, 0 / sqrt(0 + eps) = 0 → output = beta
    constant_val = np.float16(3.14)
    x = np.full(TOTAL_DIM, constant_val, dtype=np.float16)
    gamma = np.ones(TOTAL_DIM, dtype=np.float16)
    beta = np.full(TOTAL_DIM, np.float16(0.5), dtype=np.float16)

    ref = numpy_layernorm(x, gamma, beta, eps)

    # 验证: 输出应全为beta值
    assert np.all(np.isfinite(ref)), f"常数输入LayerNorm输出含NaN/Inf: {ref}"
    np.testing.assert_allclose(ref.astype(float), beta.astype(float),
                               atol=0.01,
                               err_msg="常数输入: (x-mean)=0, 归一化后应=0, 输出应=beta")

    # 更极端: 全零输入
    x_zero = np.zeros(TOTAL_DIM, dtype=np.float16)
    ref_zero = numpy_layernorm(x_zero, gamma, beta, eps)
    assert np.all(np.isfinite(ref_zero)), "全零输入LayerNorm输出含NaN/Inf"
    np.testing.assert_allclose(ref_zero.astype(float), beta.astype(float),
                               atol=0.01)
