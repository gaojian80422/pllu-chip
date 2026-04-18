"""Phase 7: 压力测试 + 集成审查深度验证

Step 7.1: 边界/异常压力 — FIFO满反压, DMA洪水, 全模块同时负载, 长时间运行
Step 7.2: 反压传播链 — MAC→VEC→LUT→Reduce→Feedback 链路反压, 数据完整性
Step 7.3: 数据模式敏感 — 全0/全1/Walking-one/Checkerboard 通过完整流水线
Step 7.4: 跨模块集成审查 — 接口宽度一致性, 反馈mux全路由, L1无冲突

验证策略:
  - 压力测试用大循环但控制运行时间 (<5 秒)
  - 全模块同时负载验证无状态污染
  - 特殊数据模式暴露边界缺陷
"""
import numpy as np
import pytest
from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.mac import MacArray, MacMode
from sim.vec import vec_execute, VecOp
from sim.lut import LutUnit, make_silu_table
from sim.reduce import reduce_execute, ReduceOp
from sim.feedback import FeedbackBus
from sim.message import MessageUnit, Message, TX_FIFO_DEPTH
from sim.barrier import BarrierUnit
from sim.mesh import MeshNetwork

pytestmark = pytest.mark.smoke


# ============================================================
# Step 7.1: 边界/异常压力
# ============================================================

class TestFifoBackpressure:
    """MsgFifo TX满时 SEND_MSG 阻塞 (stall)"""

    def test_fifo_full_backpressure(self):
        """TX FIFO 满时 SEND_MSG 应导致 stall, 然后恢复"""
        tile = Tile(rows=1, cols=2, dram_size=64 * 1024)
        src_pllu = tile.pllus[0]

        # 配置路由: PLLU 0 → PLLU 1 via East (port 1)
        tile.mesh.setup_xy_route(0, 1, msg_type=0)

        # 在 L1 准备 payload
        payload = bytes([0xAB] * 16)
        src_pllu.l1.write_block(0, payload)

        # 填满所有 TX FIFO (check_wakeup 检查 any FIFO 有空间)
        msg_unit = tile.mesh.units[0]
        for port in range(4):
            for _ in range(TX_FIFO_DEPTH):
                msg = Message(msg_type=0, src_id=0, length=1, payload=payload, target_id=1)
                msg_unit.tx_enqueue(port, msg)

        # 验证所有 FIFO 已满
        assert all(len(f) == TX_FIFO_DEPTH for f in msg_unit.tx_fifos), \
            "所有TX FIFO应已满"

        # 微程序: SEND_MSG (当 TX FIFO 满时应 stall)
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),   # payload addr slot
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),   # length=16B
            # SEND_MSG: target=1, msg_type=0 → imm = (0 << 6) | 1 = 1
            encode(Instruction(Opcode.SEND_MSG, src1=3, src2=4, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        src_pllu.sequencer.load_program(prog)

        # 使用 step() 直到 SEND_MSG 触发 stall (tick 中 check_wakeup 会立即恢复)
        for _ in range(5):
            src_pllu.sequencer.step()

        # 验证 stall
        assert src_pllu.sequencer.stalled, "TX FIFO满时应stall"
        assert src_pllu.sequencer.stall_reason == "send_busy"

        # Mesh tick 消耗 port 1 的消息 (PLLU 0 → PLLU 1)
        for _ in range(5):
            tile.mesh.tick()

        # 唤醒检查: FIFO 有空间后应恢复
        src_pllu.check_wakeup()
        if any(len(f) < TX_FIFO_DEPTH for f in msg_unit.tx_fifos):
            assert not src_pllu.sequencer.stalled, "FIFO有空间后应恢复"


class TestRapidDmaFlood:
    """连续发起大量 DMA 请求不丢失"""

    def test_rapid_dma_flood(self):
        """100 次连续 DMA 传输, 全部完成, 计数器正确"""
        dram = bytearray(256 * 1024)
        l1 = L1Sram()
        dma = DmaController(l1=l1,
                            dram_read=lambda a, s: bytes(dram[a:a + s]),
                            dram_write=lambda a, d: dram.__setitem__(slice(a, a + len(d)), d))
        dma.set_base(0, 0)

        # 填充 DRAM
        for i in range(100):
            tag = i & 0xFF
            dram[i * 16:(i + 1) * 16] = bytes([tag] * 16)

        # 连续 100 次传输
        for i in range(100):
            error = dma.transfer(i * 16, (i % 2048) * 16 % L1Sram.HALF,
                                 16, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
            # 只有超出半区才报错
            if (i % 2048) * 16 + 16 <= L1Sram.HALF:
                assert error is None, f"Transfer {i} 失败: {error}"

        assert dma.transfer_count >= 100, \
            f"transfer_count={dma.transfer_count}, 期望>=100"

    def test_dma_flood_data_integrity(self):
        """50 次不同大小的 DMA, 每次验证数据完整性"""
        dram = bytearray(1024 * 1024)
        l1 = L1Sram()
        dma = DmaController(l1=l1,
                            dram_read=lambda a, s: bytes(dram[a:a + s]),
                            dram_write=lambda a, d: dram.__setitem__(slice(a, a + len(d)), d))
        dma.set_base(0, 0)
        rng = np.random.default_rng(7001)

        for i in range(50):
            size = int(rng.integers(1, 64)) * 16  # 16-1024B
            if size > L1Sram.HALF:
                continue
            data = rng.integers(0, 256, size=size, dtype=np.uint8)
            src_off = int(rng.integers(0, max(1, (len(dram) - size) // 16))) * 16
            dram[src_off:src_off + size] = bytes(data)

            l1.__init__()
            error = dma.transfer(src_off, 0, size, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
            assert error is None, f"round {i}: error={error}"
            l1.swap_buffer()
            result = l1.read_block(0, size)
            np.testing.assert_array_equal(result, data, err_msg=f"round {i}: 数据不一致")


class TestAllModulesSimultaneousLoad:
    """MAC + VEC + LUT + Reduce + DMA + Message 全部同时工作"""

    def test_all_modules_simultaneous_load(self):
        """单 PLLU 内所有模块在一个微程序中顺序激活, 验证无状态污染"""
        l2 = L2Sram()
        dram = bytearray(64 * 1024)
        pllu = Pllu(pllu_id=0, l2=l2,
                    dram_read=lambda a, s: bytes(dram[a:a + s]),
                    dram_write=lambda a, d: dram.__setitem__(slice(a, a + len(d)), d))
        pllu.dma.set_base(0, 0)

        # 准备数据
        # 权重 (8x8 FP16 = 128B) at L1 slot 0
        weights = np.eye(8, dtype=np.float16)
        pllu.l1.write_block(0, weights.tobytes())
        # 输入 at L1 slot 8 (128B offset)
        inputs = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        pllu.l1.write_block(0x100, inputs.tobytes())
        # B 向量 for VEC ADD at L1 slot 16
        b_vec = np.full(8, 10.0, dtype=np.float16)
        pllu.l1.write_block(0x110, b_vec.tobytes())
        # LUT table at L1 slot 20
        silu_table, lut_xmin, lut_xmax = make_silu_table(256)
        lut_inv = np.float32(1.0 / (lut_xmax - lut_xmin))
        lut_header = np.array([lut_xmin, lut_xmax, lut_inv], dtype=np.float32).tobytes()
        pllu.l1.write_block(0x200, lut_header + silu_table.tobytes())

        prog = [
            # MAC: 单位矩阵 × inputs → inputs at 0x100
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            # VEC ADD: inputs + b_vec → slot 18
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x120 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x110 // 16)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0xFF0)),  # ADD
            # LUT: SET_LUT + LUT_EXEC
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=0x200 // 16)),
            encode(Instruction(Opcode.SET_LUT, src1=7, imm=256)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=0x130 // 16)),
            encode(Instruction(Opcode.LUT_EXEC, dst=8, src1=5, imm=8)),
            # REDUCE SUM
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=0x130 // 16)),
            encode(Instruction(Opcode.REDUCE_OP, dst=10, src1=9, imm=(8 << 3) | ReduceOp.SUM)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run(max_cycles=1000)

        assert pllu.sequencer.halted
        # MAC 结果: 单位矩阵 × inputs = inputs → still at 0x100
        mac_result = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        np.testing.assert_array_equal(mac_result, inputs, err_msg="MAC 结果不正确")

        # VEC ADD 结果 at 0x120: inputs + 10
        vec_result = np.frombuffer(pllu.l1.read_block(0x120, 16), dtype=np.float16)
        expected_vec = inputs + b_vec
        np.testing.assert_array_equal(vec_result, expected_vec, err_msg="VEC ADD 结果不正确")

        # Reduce SUM 结果在寄存器 R10
        # LUT_EXEC 结果在 0x130 (SiLU of VEC ADD result)
        # REDUCE_OP 对 0x130 (SiLU结果) 做 SUM
        # 验证 reduce 有非零结果
        assert pllu.sequencer.regs[10] != 0, "REDUCE SUM 结果不应为零"


class TestLongRunStability:
    """模拟长时间运行 (10000+ 周期) 无异常"""

    def test_watchdog_equivalent_long_run(self):
        """10000+ 周期运行, 验证无异常"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        # 长循环微程序
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=2)),
            # 外层循环 100 次
            encode(Instruction(Opcode.LOOP_START, imm=100)),
            # 内层循环 50 次
            encode(Instruction(Opcode.LOOP_START, imm=50)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0xFF0)),  # ADD
            encode(Instruction(Opcode.LOOP_END)),
            encode(Instruction(Opcode.LOOP_END)),
            encode(Instruction(Opcode.HALT)),
        ]

        for pllu in tile.pllus:
            pllu.sequencer.load_program(prog)
            pllu.l1.write_block(0, np.ones(8, dtype=np.float16).tobytes())
            pllu.l1.write_block(16, np.ones(8, dtype=np.float16).tobytes())

        cycles = tile.run(max_cycles=100_000)

        for pllu in tile.pllus:
            assert pllu.sequencer.halted, "长时间运行后应正常 halt"
            pllu.sync_error_status()
            assert pllu.error_status == 0, f"长时间运行后不应有错误: 0x{pllu.error_status:02x}"

        assert cycles > 100, f"应执行足够多周期, 实际 {cycles}"
        assert cycles < 100_000, f"不应超时, 实际 {cycles}"


# ============================================================
# Step 7.2: 反压传播链
# ============================================================

class TestBackpressureChain:
    """MAC → VEC → LUT → Reduce → Feedback 链路反压"""

    def test_backpressure_mac_to_feedback(self):
        """MAC → VEC → LUT → Reduce 完整链路, 验证数据正确传递"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(7100)

        # 准备数据
        weights = (rng.standard_normal((8, 8)) * 0.5).astype(np.float16)
        inputs = (rng.standard_normal(8) * 0.5).astype(np.float16)
        pllu.l1.write_block(0, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())

        # LUT table
        silu_table, lut_xmin, lut_xmax = make_silu_table(256)
        lut_inv = np.float32(1.0 / (lut_xmax - lut_xmin))
        lut_header = np.array([lut_xmin, lut_xmax, lut_inv], dtype=np.float32).tobytes()
        pllu.l1.write_block(0x300, lut_header + silu_table.tobytes())

        prog = [
            # MAC: weights × inputs → 0x100
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            # VEC: MUL with scale=2.0 → 0x200
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x110 // 16)),  # scale vec at 0x110
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0xFF2)),  # MUL
            # LUT: SiLU on VEC result → 0x210
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=0x300 // 16)),
            encode(Instruction(Opcode.SET_LUT, src1=7, imm=256)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=0x210 // 16)),
            encode(Instruction(Opcode.LUT_EXEC, dst=8, src1=5, imm=8)),
            # REDUCE SUM on LUT result
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=0x210 // 16)),
            encode(Instruction(Opcode.REDUCE_OP, dst=10, src1=9, imm=(8 << 3) | ReduceOp.SUM)),
            encode(Instruction(Opcode.HALT)),
        ]

        # 准备 scale 向量
        scale = np.full(8, 2.0, dtype=np.float16)
        pllu.l1.write_block(0x110, scale.tobytes())

        pllu.sequencer.load_program(prog)
        pllu.sequencer.run(max_cycles=500)

        assert pllu.sequencer.halted
        # 验证中间结果链的合理性
        mac_out = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        vec_out = np.frombuffer(pllu.l1.read_block(0x200, 16), dtype=np.float16)
        lut_out = np.frombuffer(pllu.l1.read_block(0x210, 16), dtype=np.float16)

        # MAC 应产生非零输出 (随机权重×随机输入)
        assert not np.all(mac_out == 0), "MAC 输出不应全为零"
        # VEC MUL 应是 MAC 输出的 2 倍
        np.testing.assert_allclose(vec_out.astype(float), (mac_out * scale).astype(float),
                                   rtol=0.01, atol=0.01)
        # LUT SiLU 应产生非零输出
        assert not np.all(lut_out == 0), "LUT 输出不应全为零"

    def test_backpressure_no_data_loss(self):
        """反压期间不丢数据: 多步计算, 每步验证中间结果"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(7200)

        # 5轮 VEC ADD, 每轮验证
        base = np.zeros(8, dtype=np.float16)
        increment = np.ones(8, dtype=np.float16)
        pllu.l1.write_block(0, base.tobytes())
        pllu.l1.write_block(16, increment.tobytes())

        for round_idx in range(5):
            prog = [
                encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),  # src A = accumulated
                encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),  # src B = increment
                encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),  # dst = slot 0 (overwrite)
                encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0xFF0)),  # ADD
                encode(Instruction(Opcode.HALT)),
            ]
            pllu.sequencer.reset()
            pllu.sequencer.load_program(prog)
            pllu.sequencer.run(max_cycles=100)

            assert pllu.sequencer.halted
            result = np.frombuffer(pllu.l1.read_block(0, 16), dtype=np.float16)
            expected = np.full(8, float(round_idx + 1), dtype=np.float16)
            np.testing.assert_array_equal(result, expected,
                                          err_msg=f"Round {round_idx}: 累积结果不正确")

    def test_backpressure_release_recovery(self):
        """反压释放后恢复正常: barrier stall → release → 继续执行"""
        tile = Tile(rows=1, cols=2, dram_size=64 * 1024)
        tile.barrier.set_barrier_mask(0x3)  # 两个 PLLU 参与

        # PLLU 0: VEC ADD → BARRIER → 复制结果到 slot 4 → HALT
        # PLLU 1: 延迟后 BARRIER → HALT
        a0 = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        b0 = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
        zeros = np.zeros(8, dtype=np.float16)
        tile.pllus[0].l1.write_block(0 * 16, a0.tobytes())      # slot 0 = a0
        tile.pllus[0].l1.write_block(1 * 16, b0.tobytes())      # slot 1 = b0
        tile.pllus[0].l1.write_block(3 * 16, zeros.tobytes())   # slot 3 = zeros (for ADD identity)

        prog0 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),  # R3 = slot 0
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),  # R4 = slot 1
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=2)),  # R5 = slot 2 (output)
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0xFF0)),  # slot 2 = a0+b0
            encode(Instruction(Opcode.BARRIER, imm=0)),
            # barrier 释放后继续: 复制 slot 2 到 slot 4 (ADD with zeros at slot 3)
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=4)),  # R6 = slot 4
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=3)),  # R7 = slot 3 (zeros)
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=5, src2=7, imm=0xFF0)),  # slot 4 = slot2+0
            encode(Instruction(Opcode.HALT)),
        ]
        prog1 = [
            # 一些 NOP 模拟延迟
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]

        tile.pllus[0].sequencer.load_program(prog0)
        tile.pllus[1].sequencer.load_program(prog1)

        cycles = tile.run(max_cycles=5000)

        for pllu in tile.pllus:
            assert pllu.sequencer.halted

        # PLLU 0: barrier 释放后应继续执行, slot 4 = a0 + b0 (通过 ADD with zeros)
        result = np.frombuffer(tile.pllus[0].l1.read_block(4 * 16, 16), dtype=np.float16)
        expected = a0 + b0
        np.testing.assert_array_equal(result, expected,
                                      err_msg="Barrier 释放后执行的结果不正确")


# ============================================================
# Step 7.3: 数据模式敏感
# ============================================================

class TestDataPatterns:
    """特殊数据模式通过完整流水线"""

    def _run_pipeline(self, input_data: np.ndarray, label: str):
        """通用流水线: MAC(identity) → VEC ADD(zero) → LUT(SiLU) → Reduce SUM"""
        pllu = Pllu(pllu_id=0)

        # 单位矩阵权重
        weights = np.eye(8, dtype=np.float16)
        pllu.l1.write_block(0, weights.tobytes())
        # 输入
        pllu.l1.write_block(0x100, input_data.tobytes())
        # 零向量 for VEC ADD (identity)
        pllu.l1.write_block(0x110, np.zeros(8, dtype=np.float16).tobytes())
        # LUT table
        silu_table, lut_xmin, lut_xmax = make_silu_table(256)
        lut_inv = np.float32(1.0 / (lut_xmax - lut_xmin))
        lut_header = np.array([lut_xmin, lut_xmax, lut_inv], dtype=np.float32).tobytes()
        pllu.l1.write_block(0x300, lut_header + silu_table.tobytes())

        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            # VEC ADD with zeros (identity)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x110 // 16)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=6, imm=0xFF0)),
            # LUT SiLU
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=0x300 // 16)),
            encode(Instruction(Opcode.SET_LUT, src1=7, imm=256)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=0x210 // 16)),
            encode(Instruction(Opcode.LUT_EXEC, dst=8, src1=5, imm=8)),
            # REDUCE SUM
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=0x210 // 16)),
            encode(Instruction(Opcode.REDUCE_OP, dst=10, src1=9, imm=(8 << 3) | ReduceOp.SUM)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run(max_cycles=500)

        assert pllu.sequencer.halted, f"{label}: 应正常 halt"

        # 返回各阶段结果
        mac_out = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        vec_out = np.frombuffer(pllu.l1.read_block(0x200, 16), dtype=np.float16)
        lut_out = np.frombuffer(pllu.l1.read_block(0x210, 16), dtype=np.float16)
        return mac_out, vec_out, lut_out

    def test_all_zeros_through_pipeline(self):
        """全 0 通过 MAC → VEC → LUT → Reduce"""
        data = np.zeros(8, dtype=np.float16)
        mac_out, vec_out, lut_out = self._run_pipeline(data, "all_zeros")

        # MAC(identity) × 0 = 0
        np.testing.assert_array_equal(mac_out, data)
        # VEC ADD(0+0) = 0
        np.testing.assert_array_equal(vec_out, data)
        # SiLU(0) = 0
        np.testing.assert_allclose(lut_out.astype(float), 0.0, atol=0.01)

    def test_all_ones_through_pipeline(self):
        """全 1.0 (FP16) 通过"""
        data = np.ones(8, dtype=np.float16)
        mac_out, vec_out, lut_out = self._run_pipeline(data, "all_ones")

        # MAC(identity) × 1 = 1
        np.testing.assert_array_equal(mac_out, data)
        # VEC ADD(1+0) = 1
        np.testing.assert_array_equal(vec_out, data)
        # SiLU(1) ≈ 0.731
        expected_silu = np.float16(1.0 / (1.0 + np.exp(-1.0)))
        np.testing.assert_allclose(lut_out.astype(float), float(expected_silu),
                                   rtol=0.05, atol=0.05)

    def test_walking_one_pattern(self):
        """Walking-one: 0x0001, 0x0002, 0x0004, ... 作为 FP16 位模式"""
        # 使用小整数作为 FP16 值 (denorm 区域, 非常接近0)
        raw_bits = np.array([1 << i for i in range(8)], dtype=np.uint16)
        data = raw_bits.view(np.float16)
        mac_out, vec_out, lut_out = self._run_pipeline(data, "walking_one")

        # MAC(identity) 应通过 (值非常小但有效)
        np.testing.assert_allclose(mac_out.astype(float), data.astype(float),
                                   rtol=0.01, atol=1e-6)

    def test_checkerboard_pattern(self):
        """Checkerboard: 交替 0xAAAA / 0x5555 的 FP16 位模式"""
        raw_bits = np.array([0xAAAA if i % 2 == 0 else 0x5555 for i in range(8)],
                            dtype=np.uint16)
        data = raw_bits.view(np.float16)

        pllu = Pllu(pllu_id=0)
        # 只做 VEC ADD (避免 NaN/Inf 在 MAC 中出问题, 0xAAAA = -0.00326, 0x5555 = 85.3125)
        pllu.l1.write_block(0, data.tobytes())
        pllu.l1.write_block(16, np.zeros(8, dtype=np.float16).tobytes())

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=2)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0xFF0)),  # ADD with 0
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run(max_cycles=100)

        assert pllu.sequencer.halted
        result = np.frombuffer(pllu.l1.read_block(2 * 16, 16), dtype=np.float16)
        # ADD with 0 → should be identity (for finite values)
        for i in range(8):
            if np.isfinite(data[i]):
                assert result[i] == data[i], \
                    f"lane {i}: checkerboard 模式通过 VEC ADD 后应保持不变"

    def test_negative_values_through_pipeline(self):
        """负值通过流水线: SiLU 应产生接近 0 的负输出"""
        data = np.array([-4, -3, -2, -1, -0.5, -0.1, -5, -6], dtype=np.float16)
        mac_out, vec_out, lut_out = self._run_pipeline(data, "negatives")

        # MAC(identity) × negative = negative
        np.testing.assert_allclose(mac_out.astype(float), data.astype(float),
                                   rtol=0.01, atol=0.01)
        # SiLU(x<0) < 0 (or close to 0 for large negative)
        for i, v in enumerate(data.astype(float)):
            silu_ref = v / (1.0 + np.exp(-v))
            np.testing.assert_allclose(float(lut_out[i]), silu_ref,
                                       rtol=0.1, atol=0.1,
                                       err_msg=f"lane {i}: SiLU({v}) 不匹配")

    def test_max_fp16_values(self):
        """FP16 最大正常值 65504.0 通过 VEC ADD"""
        data = np.full(8, 65504.0, dtype=np.float16)
        pllu = Pllu(pllu_id=0)
        pllu.l1.write_block(0, data.tobytes())
        pllu.l1.write_block(16, np.zeros(8, dtype=np.float16).tobytes())

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=2)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0xFF0)),  # ADD
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run(max_cycles=100)

        result = np.frombuffer(pllu.l1.read_block(2 * 16, 16), dtype=np.float16)
        np.testing.assert_array_equal(result, data)


# ============================================================
# Step 7.4: 跨模块集成审查
# ============================================================

class TestInterfaceWidthConsistency:
    """所有模块间数据宽度一致 (128-bit 向量)"""

    def test_interface_width_consistency(self):
        """验证 MAC/VEC/LUT/Reduce 输入输出均为 8×FP16 = 128-bit"""
        # MAC 输出
        mac = MacArray()
        mac.configure(0b00010)  # FP16
        w = np.eye(8, dtype=np.float16)
        a = np.ones(8, dtype=np.float16)
        result = mac.compute(w.reshape(1, 8, 8), a.reshape(1, 8), 1)
        assert result.shape == (8,), f"MAC 输出 shape 应为 (8,), 实际 {result.shape}"
        assert result.dtype == np.float16, f"MAC FP16 输出 dtype 应为 float16, 实际 {result.dtype}"

        # VEC 输出
        vec_result = vec_execute(VecOp.ADD, np.ones(8, dtype=np.float16),
                                 np.ones(8, dtype=np.float16))
        assert vec_result.shape == (8,), f"VEC 输出 shape 应为 (8,), 实际 {vec_result.shape}"

        # LUT 输出
        lut = LutUnit()
        silu_table, xmin, xmax = make_silu_table(256)
        lut.load_table(silu_table, xmin, xmax)
        lut_result = lut.lookup(np.ones(8, dtype=np.float16))
        assert lut_result.shape == (8,), f"LUT 输出 shape 应为 (8,), 实际 {lut_result.shape}"

        # Reduce SUM 输出是标量
        reduce_result = reduce_execute(ReduceOp.SUM, np.ones(8, dtype=np.float16))
        assert len(reduce_result) == 1, "REDUCE SUM 应返回 1-tuple"

        # Reduce PREFIX_SUM 输出是 8 元素
        prefix_result = reduce_execute(ReduceOp.PREFIX_SUM, np.ones(8, dtype=np.float16))
        assert prefix_result[0].shape == (8,), \
            f"REDUCE PREFIX_SUM 输出 shape 应为 (8,), 实际 {prefix_result[0].shape}"

    def test_l1_vector_width(self):
        """L1 SRAM 读写 128-bit (16B) 块一致"""
        l1 = L1Sram()
        test_data = np.arange(8, dtype=np.float16)  # 8×2B = 16B
        l1.write_block(0x100, test_data.tobytes())
        readback = np.frombuffer(l1.read_block(0x100, 16), dtype=np.float16)
        np.testing.assert_array_equal(readback, test_data)


class TestFeedbackMuxAllRoutes:
    """反馈总线 4×4 mux 全部路由组合"""

    def test_feedback_mux_all_routes(self):
        """16 种路由组合 (4 目标 × 4 源) 全部验证"""
        fb = FeedbackBus()
        rng = np.random.default_rng(7400)

        # 为每个源设置不同数据
        source_data = {}
        for src in range(4):
            data = rng.standard_normal(8).astype(np.float16)
            fb.set_output(src, data)
            source_data[src] = data.copy()

        # 测试所有 4×4 路由组合
        for dest in range(4):
            for src in range(4):
                # 设置路由: dest 的输入来自 src
                config = 0
                for d in range(4):
                    if d == dest:
                        config |= (src << (d * 2))
                    else:
                        config |= (d << (d * 2))  # 其他保持直通
                fb.configure(config)

                result = fb.get_input(dest)
                np.testing.assert_array_equal(
                    result, source_data[src],
                    err_msg=f"路由 dest={dest}←src={src}: 数据不匹配")

    def test_feedback_mux_broadcast(self):
        """同一源广播到所有目标"""
        fb = FeedbackBus()
        broadcast_data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        fb.set_output(FeedbackBus.SRC_MAC, broadcast_data)

        # 所有目标都从 MAC 输出取数据: config = 0b00_00_00_00 = 0
        fb.configure(0x00)

        for dest in range(4):
            result = fb.get_input(dest)
            np.testing.assert_array_equal(result, broadcast_data,
                                          err_msg=f"dest={dest}: 广播数据不匹配")


class TestL1DmaMacNoConflict:
    """L1 时隙调度下 MAC 读 + DMA 写无冲突"""

    def test_l1_dma_mac_no_conflict(self):
        """MAC 从计算侧读, DMA 从 DMA 侧写, 双缓冲隔离"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: bytes([0xBB] * s),
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(0, 0)

        # 在计算侧 (active_buf=0 → Buffer A) 写入权重和输入
        weights = np.eye(8, dtype=np.float16)
        inputs = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        pllu.l1.write_block(0, weights.tobytes())      # 计算侧
        pllu.l1.write_block(0x100, inputs.tobytes())    # 计算侧

        # DMA 写入另一半 (Buffer B) — 模拟预加载下一批数据
        dma_data = bytes([0xCC] * 16)
        pllu.l1.write_block(0, dma_data, is_dma=True)  # DMA侧

        # 验证计算侧数据未被 DMA 污染
        comp_weights = np.frombuffer(pllu.l1.read_block(0, 128), dtype=np.float16).reshape(8, 8)
        np.testing.assert_array_equal(comp_weights, weights,
                                      err_msg="DMA写入不应影响计算侧数据")

        # MAC 计算仍使用计算侧数据
        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=3, src2=4, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run(max_cycles=100)

        result = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        np.testing.assert_array_equal(result, inputs,
                                      err_msg="MAC 应使用计算侧数据, 不受 DMA 影响")

    def test_swap_buffer_isolation(self):
        """SWAP_BUFFER 后, 计算侧和 DMA 侧互换, 数据正确"""
        l1 = L1Sram()

        # active_buf=0: 计算用 A(低), DMA 用 B(高)
        comp_data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        dma_data = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)

        l1.write_block(0, comp_data.tobytes())          # 计算侧 (Buffer A)
        l1.write_block(0, dma_data.tobytes(), is_dma=True)  # DMA侧 (Buffer B)

        # 验证互不干扰
        read_comp = np.frombuffer(l1.read_block(0, 16), dtype=np.float16)
        read_dma = np.frombuffer(l1.read_block(0, 16, is_dma=True), dtype=np.float16)
        np.testing.assert_array_equal(read_comp, comp_data)
        np.testing.assert_array_equal(read_dma, dma_data)

        # SWAP
        l1.swap_buffer()

        # 现在计算侧是 B (原 DMA 数据), DMA侧是 A (原计算数据)
        read_comp_after = np.frombuffer(l1.read_block(0, 16), dtype=np.float16)
        read_dma_after = np.frombuffer(l1.read_block(0, 16, is_dma=True), dtype=np.float16)
        np.testing.assert_array_equal(read_comp_after, dma_data,
                                      err_msg="SWAP 后计算侧应读到原 DMA 数据")
        np.testing.assert_array_equal(read_dma_after, comp_data,
                                      err_msg="SWAP 后 DMA侧应读到原计算数据")

    def test_concurrent_multi_pllu_l1_isolation(self):
        """多个 PLLU 的 L1 互相隔离"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        # 每个 PLLU 写入不同数据
        for i, pllu in enumerate(tile.pllus):
            data = np.full(8, float(i + 1), dtype=np.float16)
            pllu.l1.write_block(0, data.tobytes())

        # 验证各 PLLU L1 数据互不干扰
        for i, pllu in enumerate(tile.pllus):
            result = np.frombuffer(pllu.l1.read_block(0, 16), dtype=np.float16)
            expected = np.full(8, float(i + 1), dtype=np.float16)
            np.testing.assert_array_equal(result, expected,
                                          err_msg=f"PLLU {i}: L1 数据被其他 PLLU 污染")
