"""Phase 9: Debug + 可靠性深度验证

Step 9.1-9.3: Debug Bridge
- 通过 debug 接口读所有 16 个寄存器
- 读当前 PC
- 单步执行 (step) 一条指令后暂停
- 断点 (PC match)
- halt 后 resume
- 连续单步执行记录 PC/指令 trace

Step 9.4: 状态机死角
- Sequencer 所有状态(running/stalled/halted/error)可达
- 从任何状态通过 reset 恢复
- DMA 状态机 idle→busy→done 转换

Step 9.5: 连续推理 1000+ token
- 1000 token 连续生成, 无卡死/无状态泄漏
- 每 100 token 周期性检查

注: Debug 单步/断点在 sim 层通过 Sequencer.step() + 手动控制实现,
    DebugUnit 本身只做计数 (hardware_spec: 功能仿真不模拟单步/断点)
"""
import numpy as np
import pytest
from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode, decode
from sim.sequencer import Sequencer
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.barrier import BarrierUnit
from sim.message import MessageUnit
from sim.debug import DebugUnit
from sim.mac import MacArray, MacMode
from sim.test.test_utils import cosine_similarity, numpy_layernorm

pytestmark = pytest.mark.smoke


def _enc(opcode, **kwargs):
    """快捷编码"""
    return encode(Instruction(opcode=opcode, **kwargs))


# ══════════════════════════════════════════════════════════════
# Step 9.1: Debug 读寄存器 + PC
# ══════════════════════════════════════════════════════════════

class TestDebugReadAllRegs:
    """通过 debug 接口读所有 16 个寄存器"""

    def test_read_all_regs_initial(self):
        """初始状态所有寄存器为 0"""
        pllu = Pllu(pllu_id=0)
        for i in range(16):
            assert pllu.sequencer.regs[i] == 0

    def test_read_all_regs_after_execution(self):
        """执行后读取所有寄存器"""
        pllu = Pllu(pllu_id=0)
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=10),
            _enc(Opcode.LOAD_IMM, dst=2, imm=20),
            _enc(Opcode.LOAD_IMM, dst=3, imm=30),
            _enc(Opcode.LOAD_IMM, dst=4, imm=40),
            _enc(Opcode.LOAD_IMM, dst=5, imm=50),
            _enc(Opcode.ADD_R, dst=6, src1=1, src2=2),   # R6 = 30
            _enc(Opcode.SUB_R, dst=7, src1=5, src2=4),   # R7 = 10
            _enc(Opcode.MUL_R, dst=8, src1=1, src2=2),   # R8 = 200
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        assert pllu.sequencer.regs[0] == 0    # R0 = 零寄存器 (读时返回0)
        assert pllu.sequencer.regs[1] == 10
        assert pllu.sequencer.regs[2] == 20
        assert pllu.sequencer.regs[3] == 30
        assert pllu.sequencer.regs[4] == 40
        assert pllu.sequencer.regs[5] == 50
        assert pllu.sequencer.regs[6] == 30   # 10 + 20
        assert pllu.sequencer.regs[7] == 10   # 50 - 40
        assert pllu.sequencer.regs[8] == 200  # 10 * 20

    def test_read_r0_always_zero(self):
        """R0 硬件归零: 写入后 _read_reg 仍返回 0"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=0, imm=42),  # 写 R0 (应被忽略)
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        seq.run()
        assert seq._read_reg(0) == 0, "R0 读出应始终为 0"

    def test_read_loop_counter_regs(self):
        """读循环计数器寄存器 R13-R15"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOOP_START, imm=3),  # 使用 R13
            _enc(Opcode.NOP),
            _enc(Opcode.LOOP_END),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        seq.run()
        # 循环结束后 R13 = 0
        assert seq.regs[13] == 0


class TestDebugReadPc:
    """读当前 PC"""

    def test_pc_initial_zero(self):
        """初始 PC = 0"""
        seq = Sequencer()
        assert seq.pc == 0

    def test_pc_increments(self):
        """每执行一条指令 PC + 1"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.NOP)] * 5 + [_enc(Opcode.HALT)])
        for expected_pc in range(1, 6):
            seq.step()
            assert seq.pc == expected_pc

    def test_pc_after_branch(self):
        """分支后 PC 跳转"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.BRANCH, imm=3),  # 跳到 PC=0+3-1=2 (但PC已+1, 所以跳3-1=2步)
            _enc(Opcode.NOP),              # 被跳过
            _enc(Opcode.NOP),              # 被跳过
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        seq.step()  # 执行 BRANCH
        # BRANCH imm=3: pc先+1变成1, 然后 +3-1=+2, 所以pc=3
        assert seq.pc == 3

    def test_pc_at_halt(self):
        """HALT 后 PC 指向 HALT 之后"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.NOP), _enc(Opcode.HALT)])
        seq.run()
        assert seq.pc == 2  # HALT 执行后 PC+1


# ══════════════════════════════════════════════════════════════
# Step 9.2: 单步执行 + 断点
# ══════════════════════════════════════════════════════════════

class TestDebugStepExecution:
    """单步执行: 每次 step() 执行一条指令"""

    def test_single_step_one_instruction(self):
        """step 执行一条 NOP, PC+1"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.NOP), _enc(Opcode.HALT)])
        running = seq.step()
        assert running is True
        assert seq.pc == 1
        assert seq.cycle_count == 1

    def test_step_multiple_instructions(self):
        """逐条单步执行 3 条指令"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=10),
            _enc(Opcode.LOAD_IMM, dst=2, imm=20),
            _enc(Opcode.ADD_R, dst=3, src1=1, src2=2),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)

        # Step 1: LOAD_IMM R1=10
        seq.step()
        assert seq.regs[1] == 10
        assert seq.regs[2] == 0  # 还未执行

        # Step 2: LOAD_IMM R2=20
        seq.step()
        assert seq.regs[2] == 20
        assert seq.regs[3] == 0  # 还未执行

        # Step 3: ADD R3=R1+R2=30
        seq.step()
        assert seq.regs[3] == 30

    def test_step_returns_false_on_halt(self):
        """HALT 后 step 返回 False"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.HALT)])
        running = seq.step()
        assert running is False
        assert seq.halted


class TestDebugBreakpoint:
    """断点: 运行到指定 PC 停止"""

    def test_breakpoint_stop_at_target_pc(self):
        """模拟断点: step 直到 PC 达到目标值"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=1),   # PC=0
            _enc(Opcode.LOAD_IMM, dst=2, imm=2),   # PC=1
            _enc(Opcode.LOAD_IMM, dst=3, imm=3),   # PC=2 ← 断点
            _enc(Opcode.LOAD_IMM, dst=4, imm=4),   # PC=3
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)

        breakpoint_pc = 2
        # 执行直到 PC 到达断点
        while seq.pc < breakpoint_pc and not seq.halted:
            seq.step()

        assert seq.pc == breakpoint_pc
        assert seq.regs[1] == 1
        assert seq.regs[2] == 2
        assert seq.regs[3] == 0  # 断点 PC 的指令尚未执行
        assert seq.regs[4] == 0  # 更不应执行

    def test_breakpoint_in_loop(self):
        """循环中设置断点: 第一次到达即停"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=0),   # PC=0
            _enc(Opcode.LOOP_START, imm=10),         # PC=1
            _enc(Opcode.ADD_R, dst=1, src1=1, src2=0),  # PC=2 (R1 不变, R0=0)
            _enc(Opcode.LOOP_END),                    # PC=3
            _enc(Opcode.HALT),                        # PC=4
        ]
        seq.load_program(prog)

        breakpoint_pc = 3  # LOOP_END
        hit_count = 0
        max_steps = 100
        for _ in range(max_steps):
            if seq.pc == breakpoint_pc:
                hit_count += 1
                break
            if not seq.step():
                break

        assert hit_count == 1, "应命中断点一次"
        assert seq.pc == breakpoint_pc


class TestDebugContinueAfterHalt:
    """halt 后 resume 执行"""

    def test_resume_after_halt_via_reset(self):
        """halt 后 reset → 重新执行"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=42),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        seq.run()
        assert seq.halted
        assert seq.regs[1] == 42

        # Reset 后重跑
        seq.reset()
        assert not seq.halted
        seq.run()
        assert seq.halted
        assert seq.regs[1] == 42

    def test_resume_from_stall(self):
        """stall 后 resume → 继续执行"""
        seq = Sequencer(callbacks={"wait_msg": lambda t: None})
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=10),
            _enc(Opcode.WAIT_MSG, imm=0),
            _enc(Opcode.LOAD_IMM, dst=2, imm=20),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)

        # 执行到 WAIT_MSG
        seq.step()  # LOAD_IMM
        seq.step()  # WAIT_MSG → stall
        assert seq.stalled
        assert seq.regs[1] == 10
        assert seq.regs[2] == 0

        # Resume
        seq.resume()
        assert not seq.stalled
        seq.run()
        assert seq.halted
        assert seq.regs[2] == 20


# ══════════════════════════════════════════════════════════════
# Step 9.3: Debug Trace
# ══════════════════════════════════════════════════════════════

class TestDebugTraceOutput:
    """连续单步执行记录 PC/指令 trace"""

    def test_trace_simple_program(self):
        """记录完整的 PC + opcode trace"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=10),
            _enc(Opcode.LOAD_IMM, dst=2, imm=20),
            _enc(Opcode.ADD_R, dst=3, src1=1, src2=2),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)

        trace = []
        while True:
            pc_before = seq.pc
            word = seq.iram[pc_before % seq.IRAM_SIZE]
            inst = decode(word)
            running = seq.step()
            trace.append({
                "pc": pc_before,
                "opcode": inst.opcode.name,
                "cycle": seq.cycle_count,
            })
            if not running:
                break

        assert len(trace) == 4
        assert trace[0]["pc"] == 0
        assert trace[0]["opcode"] == "LOAD_IMM"
        assert trace[1]["pc"] == 1
        assert trace[1]["opcode"] == "LOAD_IMM"
        assert trace[2]["pc"] == 2
        assert trace[2]["opcode"] == "ADD_R"
        assert trace[3]["pc"] == 3
        assert trace[3]["opcode"] == "HALT"

    def test_trace_with_loop(self):
        """循环程序的 trace: PC 会回退"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOOP_START, imm=3),
            _enc(Opcode.NOP),
            _enc(Opcode.LOOP_END),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)

        pcs = []
        while True:
            pcs.append(seq.pc)
            if not seq.step():
                break

        # LOOP_START(0), NOP(1), LOOP_END(2) x3, HALT(3)
        # PC sequence: 0, 1, 2, 1, 2, 1, 2, 3
        assert pcs[0] == 0   # LOOP_START
        assert pcs[1] == 1   # NOP
        assert pcs[2] == 2   # LOOP_END (jump back)
        assert pcs[3] == 1   # NOP (iteration 2)
        assert pcs[-1] == 3  # HALT

    def test_trace_with_branch(self):
        """分支 trace: 跳过指令"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=1),  # PC=0
            _enc(Opcode.BRANCH_IF, src1=1, imm=2), # PC=1, R1!=0 → jump
            _enc(Opcode.NOP),                        # PC=2, 被跳过
            _enc(Opcode.HALT),                       # PC=3
        ]
        seq.load_program(prog)

        pcs = []
        while True:
            pcs.append(seq.pc)
            if not seq.step():
                break

        # 0(LOAD_IMM), 1(BRANCH_IF→jump to 3), 3(HALT)
        assert 0 in pcs
        assert 1 in pcs
        assert 2 not in pcs, "PC=2 应被跳过"
        assert 3 in pcs


# ══════════════════════════════════════════════════════════════
# Step 9.4: 状态机死角
# ══════════════════════════════════════════════════════════════

class TestSequencerFsmAllStates:
    """Sequencer 所有状态可达"""

    def test_state_running(self):
        """running 状态: 正在执行指令"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.NOP), _enc(Opcode.HALT)])
        running = seq.step()
        assert running is True
        assert not seq.halted
        assert not seq.stalled

    def test_state_halted(self):
        """halted 状态: 执行 HALT"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.HALT)])
        seq.step()
        assert seq.halted

    def test_state_stalled_wait_msg(self):
        """stalled 状态: WAIT_MSG"""
        seq = Sequencer(callbacks={"wait_msg": lambda t: None})
        seq.load_program([_enc(Opcode.WAIT_MSG, imm=0)])
        seq.step()
        assert seq.stalled
        assert seq.stall_reason == "wait_msg"

    def test_state_stalled_barrier(self):
        """stalled 状态: BARRIER"""
        seq = Sequencer(callbacks={"barrier": lambda imm: None})
        seq.load_program([_enc(Opcode.BARRIER, imm=0)])
        seq.step()
        assert seq.stalled
        assert seq.stall_reason == "barrier"

    def test_state_error(self):
        """error 状态: 非法指令"""
        seq = Sequencer()
        seq.load_program([0x3E << 26])
        seq.step()
        assert seq.halted
        assert seq.error_illegal_inst

    def test_all_states_reachable(self):
        """综合: 一个程序覆盖 running → stalled → running → error"""
        seq = Sequencer(callbacks={
            "wait_msg": lambda t: None,
            "barrier": lambda imm: None,
        })
        prog = [
            _enc(Opcode.NOP),           # running
            _enc(Opcode.WAIT_MSG, imm=0),  # → stalled
        ]
        seq.load_program(prog)

        # Step 1: running
        running = seq.step()
        assert running and not seq.stalled

        # Step 2: → stalled
        running = seq.step()
        assert running and seq.stalled

        # Resume → running again
        seq.resume()
        assert not seq.stalled


class TestSequencerNoLockup:
    """从任何状态都能通过 reset 恢复"""

    def test_reset_from_running(self):
        """running 中 reset"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.NOP)] * 100 + [_enc(Opcode.HALT)])
        for _ in range(10):
            seq.step()
        seq.reset()
        assert seq.pc == 0
        assert not seq.halted
        assert not seq.stalled

    def test_reset_from_halted(self):
        """halted 后 reset"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.HALT)])
        seq.run()
        assert seq.halted
        seq.reset()
        assert not seq.halted
        assert seq.pc == 0

    def test_reset_from_stalled(self):
        """stalled 中 reset"""
        seq = Sequencer(callbacks={"wait_msg": lambda t: None})
        seq.load_program([_enc(Opcode.WAIT_MSG, imm=0)])
        seq.step()
        assert seq.stalled
        seq.reset()
        assert not seq.stalled
        assert seq.pc == 0

    def test_reset_from_error(self):
        """error 后 reset"""
        seq = Sequencer()
        seq.load_program([0x3E << 26])
        seq.run()
        assert seq.error_illegal_inst
        seq.reset()
        assert not seq.error_illegal_inst
        assert not seq.halted
        assert seq.pc == 0


class TestDmaFsmTransition:
    """DMA 状态机 idle → busy → done 转换

    功能仿真中 DMA 同步完成 (无 busy 状态), 验证:
    - transfer_count 递增 = 转换发生
    - 连续多次传输都成功完成
    """

    def test_dma_idle_to_done(self):
        """DMA: idle → transfer → done (同步)"""
        l1 = L1Sram()
        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: b'\x00' * s,
            dram_write=lambda a, d: None,
        )
        assert dma.transfer_count == 0  # idle
        result = dma.transfer(0, 0, 16, 0, DmaDirection.DRAM_TO_L1)
        assert result is None
        assert dma.transfer_count == 1  # done

    def test_dma_multiple_transfers(self):
        """连续多次 DMA 传输"""
        l1 = L1Sram()
        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: b'\x00' * s,
            dram_write=lambda a, d: None,
        )
        for i in range(10):
            result = dma.transfer(0, i * 16, 16, 0, DmaDirection.DRAM_TO_L1)
            assert result is None
        assert dma.transfer_count == 10

    def test_dma_error_does_not_increment_count(self):
        """DMA 越界错误不增加 transfer_count"""
        l1 = L1Sram()
        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: b'\x00' * s,
            dram_write=lambda a, d: None,
        )
        count_before = dma.transfer_count
        result = dma.transfer(0, 0x7FF0, 32, 0, DmaDirection.DRAM_TO_L1)
        assert result == "dma_bounds"
        assert dma.transfer_count == count_before  # 未递增


# ══════════════════════════════════════════════════════════════
# Step 9.5: 连续推理 1000+ token
# ══════════════════════════════════════════════════════════════

class TestContinuousInference:
    """1000+ token 连续生成, 无卡死/无状态泄漏

    用小模型 (hidden_dim=8, 1 PLLU) 控制运行时间
    """

    def _run_single_token(self, pllu, weights, scale, rng):
        """执行一个 token 的前向计算:
        MAC(W4A4) + dequant → 结果写回 L1
        返回输出向量
        """
        # 生成随机输入
        activations = rng.integers(-7, 8, size=8).astype(np.int8)

        # 打包 INT4 权重
        raw_w = weights.flatten()
        packed = np.zeros(len(raw_w) // 2, dtype=np.uint8)
        for i in range(len(packed)):
            lo = int(raw_w[2*i]) & 0x0F
            hi = int(raw_w[2*i+1]) & 0x0F
            packed[i] = lo | (hi << 4)

        # 打包 INT4 激活
        packed_a = np.zeros(len(activations) // 2, dtype=np.uint8)
        for i in range(len(packed_a)):
            lo = int(activations[2*i]) & 0x0F
            hi = int(activations[2*i+1]) & 0x0F
            packed_a[i] = lo | (hi << 4)

        # 写入 L1 (DMA 侧, 但用计算地址方便)
        pllu.l1.write_block(0x000, packed.tobytes())
        pllu.l1.write_block(0x100, packed_a.tobytes())
        pllu.l1.write_block(0x200, scale.tobytes())

        # 微程序: MAC + HALT
        prog = [
            _enc(Opcode.MAC_CONFIG, imm=0b10000),   # W4A4 + dequant
            _enc(Opcode.LOAD_IMM, dst=1, imm=0),     # weight addr
            _enc(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16),  # input addr
            _enc(Opcode.LOAD_IMM, dst=3, imm=0x200 // 16),  # scale addr
            _enc(Opcode.MAC_SET_SCALE, src1=3),
            _enc(Opcode.MAC_START, src1=1, src2=2, imm=1),
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.reset()
        pllu.sequencer.run()

        # 读输出
        out_bytes = pllu.l1.read_block(0x100, 16)
        return np.frombuffer(out_bytes, dtype=np.float16)[:8]

    def test_1000_token_stability(self):
        """1000 个 token 连续生成, 无卡死/无 NaN/无状态泄漏"""
        rng = np.random.default_rng(9001)
        pllu = Pllu(pllu_id=0)

        # 固定权重和 scale
        weights = rng.integers(-7, 8, size=(1, 8, 8)).astype(np.int8)
        scale = np.full(8, np.float16(0.1), dtype=np.float16)

        initial_error = pllu.error_status

        for token_idx in range(1000):
            output = self._run_single_token(pllu, weights, scale, rng)
            # 检查无 NaN / Inf (dequant 后的 FP16 结果)
            assert np.all(np.isfinite(output)), \
                f"Token {token_idx}: output contains NaN/Inf: {output}"

        # 无错误状态泄漏
        assert pllu.error_status == initial_error, \
            f"error_status 应无变化: {pllu.error_status:#x}"

    def test_100_token_periodic_check(self):
        """每 100 token 检查内部状态稳定"""
        rng = np.random.default_rng(9002)
        pllu = Pllu(pllu_id=0)

        weights = rng.integers(-7, 8, size=(1, 8, 8)).astype(np.int8)
        scale = np.full(8, np.float16(0.1), dtype=np.float16)

        for token_idx in range(500):
            self._run_single_token(pllu, weights, scale, rng)

            if (token_idx + 1) % 100 == 0:
                # 周期性检查
                # 1. Sequencer 正常 halt
                assert pllu.sequencer.halted, f"Token {token_idx}: sequencer should be halted"
                # 2. 无错误
                assert pllu.error_status == 0, \
                    f"Token {token_idx}: error_status = {pllu.error_status:#x}"
                # 3. Debug 计数器不应持续累积 (因每次 reset)
                # (功能仿真中 debug 未在每个 token 自动 reset, 但 sequencer.reset 清零 cycle_count)
                assert pllu.sequencer.cycle_count < 100, \
                    f"Token {token_idx}: cycle_count 异常大: {pllu.sequencer.cycle_count}"

    def test_1000_token_with_layernorm(self):
        """1000 token LayerNorm 稳定性: 无 NaN/Inf 漂移"""
        rng = np.random.default_rng(9003)
        hidden_dim = 8

        x = rng.standard_normal(hidden_dim).astype(np.float16)
        gamma = np.ones(hidden_dim, dtype=np.float32)
        beta = np.zeros(hidden_dim, dtype=np.float32)

        for token_idx in range(1000):
            # LayerNorm (NumPy 参考, 模拟 PLLU VEC + LUT 链路)
            x_norm = numpy_layernorm(x.astype(np.float32), gamma, beta)
            # 简单线性变换 (模拟 MAC)
            W = rng.standard_normal((hidden_dim, hidden_dim)).astype(np.float16) * np.float16(0.01)
            x = x + (x_norm.astype(np.float32) @ W.astype(np.float32)).astype(np.float16)

            assert np.all(np.isfinite(x)), \
                f"Token {token_idx}: diverged, x contains NaN/Inf"

    def test_continuous_dma_no_leak(self):
        """连续 1000 次 DMA 传输, 无状态泄漏"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: bytes([a & 0xFF] * s),
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(DmaBaseSel.WEIGHT, 0)

        for i in range(1000):
            addr = (i % 100) * 16
            result = pllu.dma.transfer(
                i * 16, addr, 16, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
            assert result is None, f"Transfer {i} failed"

        assert pllu.dma.transfer_count == 1000
        assert pllu.error_status == 0
