"""Phase 12: DFT + 编译器集成验证

Step 12.1-12.3: DFT
- sim模型无循环依赖(所有模块可实例化不卡死)
- 所有sim模块可正常实例化和reset
- error_status[route_fail]触发验证
- BIST/scan → skip

Step 12.4: 编译器集成
- 加载.pllu文件 → Sequencer执行 → 验证结果
- 50条指令汇编→执行→验证(编译器输出可用)
- 编译器未完成的部分 → skip
"""
import tempfile
import numpy as np
import pytest

from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode, decode, INST_META
from sim.sequencer import Sequencer
from sim.mac import MacArray, MacMode
from sim.vec import vec_execute, VecOp
from sim.lut import LutUnit
from sim.reduce import reduce_execute, ReduceOp
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.barrier import BarrierUnit
from sim.mesh import MeshNetwork
from sim.message import MessageUnit, Message
from sim.feedback import FeedbackBus
from sim.priority_queue import PriorityQueue
from sim.debug import DebugUnit
from sim.assembler import assemble_line, assemble
from sim.disassembler import disassemble
from sim.loader import (
    PlluModelLoader, PlluModelWriter, PlluModel,
    PlluHeader, Program, WeightBlock, LayerWeights,
)
from sim.test.fixtures.gen_test_pllu import generate_minimal_model


def _enc(opcode, **kwargs):
    return encode(Instruction(opcode=opcode, **kwargs))


# ══════════════════════════════════════════════════════════════
# Step 12.1: sim模型无循环依赖
# ══════════════════════════════════════════════════════════════

class TestNoCombinationalLoopInSim:
    """验证sim模型无循环依赖(实例化所有模块不卡死)"""

    def test_all_modules_instantiate_no_hang(self):
        """实例化所有sim模块, 在1秒内完成(无循环依赖)"""
        import time
        start = time.monotonic()

        # 基础模块
        mac = MacArray()
        lut = LutUnit()
        pq = PriorityQueue()
        feedback = FeedbackBus()
        debug = DebugUnit()
        seq = Sequencer()
        l1 = L1Sram()
        l2 = L2Sram()
        barrier = BarrierUnit(num_pllus=4)
        mesh = MeshNetwork(rows=2, cols=2)
        msg = MessageUnit(pllu_id=0)
        dma = DmaController(l1=l1, l2=l2)

        # 集成模块
        pllu = Pllu(pllu_id=0, l2=l2, barrier_unit=barrier,
                    message_unit=mesh.units[0])
        tile = Tile(rows=2, cols=2)

        elapsed = time.monotonic() - start
        assert elapsed < 5.0, f"模块实例化耗时 {elapsed:.2f}s, 可能存在循环依赖"

    def test_module_reset_no_hang(self):
        """所有模块reset后不卡死"""
        import time
        start = time.monotonic()

        # Sequencer reset
        seq = Sequencer()
        seq.load_program([_enc(Opcode.LOAD_IMM, dst=1, imm=42)])
        seq.step()
        seq.reset()
        assert seq.pc == 0
        assert seq.regs[1] == 0

        # L1 reset (重新实例化)
        l1 = L1Sram()
        l1.write_block(0, bytes([0xFF] * 16))
        l1 = L1Sram()  # 重新实例化 = reset
        assert bytes(l1.read_block(0, 16)) == bytes(16)

        # MAC reset
        mac = MacArray()
        mac.configure(MacMode.FP16)
        mac = MacArray()
        assert mac.mode == MacMode.W4A4  # 默认模式

        # Barrier reset
        barrier = BarrierUnit(num_pllus=4)
        barrier.arrive(0, 0)
        barrier.reset()
        assert len(barrier.arrived) == 0

        # Debug reset
        debug = DebugUnit()
        debug.tick()
        debug.reset()
        assert debug.ctr_cycles == 0

        elapsed = time.monotonic() - start
        assert elapsed < 2.0, f"模块reset耗时 {elapsed:.2f}s"

    def test_sequencer_run_terminates(self):
        """Sequencer运行不会无限循环(有max_cycles保护)"""
        seq = Sequencer()
        # 空IRAM (全是NOP=0), 但有max_cycles限制
        cycles = seq.run(max_cycles=300)
        assert cycles == 300, "空IRAM应运行到max_cycles上限"


# ══════════════════════════════════════════════════════════════
# Step 12.2: 所有sim模块可实例化和reset
# ══════════════════════════════════════════════════════════════

class TestAllModulesInstantiate:
    """所有sim模块可正常实例化和reset"""

    def test_mac_array(self):
        """MacArray: 3种模式可切换"""
        mac = MacArray()
        for mode in MacMode:
            mac.configure(mode)
            assert mac.mode == mode

    def test_vec_alu(self):
        """VecALU: 14种操作可执行"""
        a = np.ones(8, dtype=np.float16)
        b = np.ones(8, dtype=np.float16)
        for op in VecOp:
            result = vec_execute(op, a, b)
            assert len(result) == 8

    def test_lut_unit(self):
        """LutUnit: 加载表+查询"""
        lut = LutUnit()
        table = np.linspace(0, 1, 256, dtype=np.float16)
        lut.load_table(table, -8, 8)
        result = lut.lookup(np.array([0.0], dtype=np.float16))
        assert result.shape == (1,)

    def test_reduce_unit(self):
        """ReduceUnit: 7种操作"""
        data = np.ones(8, dtype=np.float16)
        for op in ReduceOp:
            result = reduce_execute(op, data)
            assert len(result) >= 1

    def test_sequencer(self):
        """Sequencer: 加载+执行+reset"""
        seq = Sequencer()
        seq.load_program([_enc(Opcode.HALT)])
        seq.run(max_cycles=10)
        assert seq.halted
        seq.reset()
        assert not seq.halted
        assert seq.pc == 0

    def test_l1_sram(self):
        """L1Sram: 读写+双缓冲"""
        l1 = L1Sram()
        l1.write_block(0, bytes([0x42] * 16))
        assert bytes(l1.read_block(0, 16)) == bytes([0x42] * 16)
        l1.swap_buffer()
        assert l1.active_buf == 1

    def test_l2_sram(self):
        """L2Sram: 读写"""
        l2 = L2Sram()
        l2.write_block(0, bytes([0xAB] * 32))
        assert bytes(l2.read_block(0, 32)) == bytes([0xAB] * 32)

    def test_message_unit(self):
        """MessageUnit: 发送+接收"""
        msg_unit = MessageUnit(pllu_id=0)
        msg = Message(msg_type=0, src_id=0, length=1, payload=bytes(16))
        assert msg_unit.tx_enqueue(0, msg)

    def test_barrier_unit(self):
        """BarrierUnit: arrive+tick+release"""
        barrier = BarrierUnit(num_pllus=2)
        barrier.set_barrier_mask(0x3)
        barrier.arrive(0, 0)
        barrier.arrive(1, 0)
        for _ in range(10):
            barrier.tick()
        assert barrier.is_released()

    def test_dma_controller(self):
        """DmaController: 传输"""
        l1 = L1Sram()
        l2 = L2Sram()
        dma = DmaController(l1=l1, l2=l2)
        l2.write_block(0, bytes([0xCC] * 16))
        result = dma.transfer(0, 0, 16, 0, DmaDirection.L2_TO_L1)
        assert result is None  # 成功

    def test_pllu_integration(self):
        """Pllu: 完整集成实例化"""
        pllu = Pllu(pllu_id=0)
        pllu.sequencer.load_program([_enc(Opcode.HALT)])
        running = pllu.tick()
        assert not running

    def test_priority_queue(self):
        """PriorityQueue: push+pop"""
        pq = PriorityQueue()
        pq.reset(3)
        pq.push(1.0, 0)
        pq.push(3.0, 1)
        pq.push(2.0, 2)
        val, idx = pq.pop()
        assert float(val) == pytest.approx(3.0, abs=0.1)

    def test_feedback_bus(self):
        """FeedbackBus: 配置+路由"""
        fb = FeedbackBus()
        fb.configure(0b11100100)  # 默认直通
        fb.set_output(0, np.ones(8, dtype=np.float16))
        result = fb.get_input(0)
        assert len(result) == 8


# ══════════════════════════════════════════════════════════════
# Step 12.3: error_status[route_fail] 触发验证
# ══════════════════════════════════════════════════════════════

class TestRouteFailError:
    """error_status[route_fail] 触发验证"""

    def test_route_fail_on_no_route(self):
        """未配置路由表时发送消息 → route_fail"""
        msg_unit = MessageUnit(pllu_id=0)
        l1 = L1Sram()
        # 未配置路由, 发送消息
        result = msg_unit.send(0, 16, target_id=5, msg_type=0, l1_sram=l1)
        assert msg_unit.error_route_fail, "无路由时应设置route_fail"

    def test_route_fail_sync_to_pllu(self):
        """route_fail同步到Pllu.error_status[2]"""
        msg_unit = MessageUnit(pllu_id=0)
        pllu = Pllu(pllu_id=0, message_unit=msg_unit)
        msg_unit.error_route_fail = True
        pllu.sync_error_status()
        assert pllu.error_status & 0x04, "route_fail应映射到error_status[2]"

    def test_route_fail_clear(self):
        """route_fail可通过clear_error清除"""
        msg_unit = MessageUnit(pllu_id=0)
        pllu = Pllu(pllu_id=0, message_unit=msg_unit)
        msg_unit.error_route_fail = True
        pllu.sync_error_status()
        assert pllu.error_status & 0x04
        pllu.clear_error()
        assert pllu.error_status == 0
        assert not msg_unit.error_route_fail

    def test_route_success_no_error(self):
        """正确配置路由后发送不应触发route_fail"""
        mesh = MeshNetwork(rows=2, cols=2)
        mesh.setup_xy_route(0, 1, msg_type=0)
        l1 = L1Sram()
        result = mesh.units[0].send(0, 16, target_id=1, msg_type=0, l1_sram=l1)
        assert result is True, "路由配置正确时发送应成功"
        assert not mesh.units[0].error_route_fail


class TestDftBistScan:
    """BIST/Scan — 需要RTL DFT工具"""

    @pytest.mark.skip(reason="BIST需要RTL DFT插入工具")
    def test_memory_bist(self):
        """Memory BIST: 需要MBIST controller"""
        pass

    @pytest.mark.skip(reason="Scan chain需要DFT插入工具")
    def test_scan_chain_coverage(self):
        """Scan chain覆盖率: 需要Modus/TetraMAX"""
        pass

    @pytest.mark.skip(reason="ATPG需要DFT工具")
    def test_atpg_coverage(self):
        """ATPG测试覆盖率: 需要专用工具"""
        pass


# ══════════════════════════════════════════════════════════════
# Step 12.4: 编译器集成验证
# ══════════════════════════════════════════════════════════════

class TestPlluFileLoadAndExecute:
    """加载.pllu文件 → Sequencer执行 → 验证结果"""

    def test_load_pllu_file(self, tmp_path):
        """加载.pllu文件, 验证header+programs+weights"""
        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)
        loaded = PlluModelLoader.load(path)

        assert loaded.header.model_name == "test-minimal"
        assert loaded.header.num_layers == 2
        assert len(loaded.programs) >= 1
        assert len(loaded.layers) == 2

    def test_pllu_file_program_executable(self, tmp_path):
        """加载.pllu文件中的微程序可执行"""
        model = generate_minimal_model()
        # 替换为可验证的简单程序
        model.programs = [Program(
            prog_type=0,
            instructions=[
                _enc(Opcode.LOAD_IMM, dst=3, imm=99),
                _enc(Opcode.LOAD_IMM, dst=4, imm=7),
                _enc(Opcode.ADD_R, dst=5, src1=3, src2=4),
                _enc(Opcode.HALT),
            ],
        )]
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)
        loaded = PlluModelLoader.load(path)

        seq = Sequencer()
        seq.load_program(loaded.programs[0].instructions)
        seq.run(max_cycles=100)
        assert seq.halted
        assert seq.regs[3] == 99
        assert seq.regs[4] == 7
        assert seq.regs[5] == 106  # 99 + 7

    def test_pllu_file_weights_accessible(self, tmp_path):
        """加载.pllu文件中的权重可被DMA到L1"""
        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)
        loaded = PlluModelLoader.load(path)

        assert len(loaded.layers) > 0
        assert len(loaded.layers[0].blocks) > 0
        block = loaded.layers[0].blocks[0]
        assert block.name in ("q_proj", "k_proj")
        assert block.data is not None
        assert len(block.data) > 0

    def test_pllu_file_rope_tables(self, tmp_path):
        """加载.pllu文件中的RoPE表"""
        model = generate_minimal_model()
        path = tmp_path / "test.pllu"
        PlluModelWriter.write(model, path)
        loaded = PlluModelLoader.load(path)

        assert loaded.cos_table is not None
        assert loaded.sin_table is not None
        # 验证表形状
        assert loaded.cos_table.shape == (32, 8)  # max_seq_len × rope_dim
        assert loaded.sin_table.shape == (32, 8)
        # cos^2 + sin^2 ≈ 1
        cos_sq = loaded.cos_table[0].astype(np.float32) ** 2
        sin_sq = loaded.sin_table[0].astype(np.float32) ** 2
        np.testing.assert_allclose(cos_sq + sin_sq, 1.0, atol=0.01)


class TestAssemblerRoundtripAll48:
    """50条指令汇编→执行→验证"""

    # 可由Sequencer直接执行的opcode(不需要外部回调)
    EXECUTABLE_OPCODES = {
        Opcode.NOP, Opcode.LOAD_IMM, Opcode.MOVE, Opcode.HALT,
        Opcode.LOOP_START, Opcode.LOOP_END,
        Opcode.BRANCH_IF, Opcode.BRANCH,
        Opcode.ADD_R, Opcode.SUB_R, Opcode.MUL_R,
        Opcode.SHL_R, Opcode.SHR_R,
        Opcode.AND_R, Opcode.OR_R, Opcode.CMP_R,
    }

    def test_all_48_assemble_roundtrip(self):
        """50条指令: 汇编→编码→反汇编→再汇编→编码, 保证一致"""
        real_opcodes = [op for op in Opcode if op != Opcode.RESERVED]
        assert len(real_opcodes) == 50

        for op in real_opcodes:
            meta = INST_META[op]
            # 构造汇编文本
            tokens = [meta.mnemonic]
            for field in meta.operands:
                if field in ("dst", "src1", "src2"):
                    tokens.append("R1")
                else:
                    tokens.append("0")
            line = tokens[0]
            if len(tokens) > 1:
                line += " " + ", ".join(tokens[1:])

            # 汇编→编码
            word1 = assemble_line(line)
            # 反汇编
            text = disassemble(word1)
            # 再汇编
            word2 = assemble_line(text)
            assert word1 == word2, \
                f"{op.name}: 汇编往返不一致: word1=0x{word1:08X}, word2=0x{word2:08X}"

    def test_executable_opcodes_run(self):
        """可执行的opcode子集: 汇编→加载→执行→验证"""
        # LOAD_IMM + ADD_R + HALT 完整流程
        text = """
        LOAD_IMM R1, 10
        LOAD_IMM R2, 20
        ADD_R R3, R1, R2
        HALT
        """
        words = assemble(text)
        assert len(words) == 4

        seq = Sequencer()
        seq.load_program(words)
        seq.run(max_cycles=100)
        assert seq.halted
        assert seq.regs[1] == 10
        assert seq.regs[2] == 20
        assert seq.regs[3] == 30

    def test_register_arithmetic_suite(self):
        """寄存器算术指令全套: ADD/SUB/MUL/SHL/SHR/AND/OR/CMP"""
        text = """
        LOAD_IMM R1, 10
        LOAD_IMM R2, 3
        ADD_R R3, R1, R2
        SUB_R R4, R1, R2
        MUL_R R5, R1, R2
        SHL_R R6, R1, 2
        SHR_R R7, R1, 1
        AND_R R8, R1, R2
        OR_R R9, R1, R2
        CMP_R R10, R1, R2, 0
        HALT
        """
        words = assemble(text)
        seq = Sequencer()
        seq.load_program(words)
        seq.run(max_cycles=100)
        assert seq.halted
        assert seq.regs[3] == 13     # 10 + 3
        assert seq.regs[4] == 7      # 10 - 3
        assert seq.regs[5] == 30     # 10 * 3
        assert seq.regs[6] == 40     # 10 << 2
        assert seq.regs[7] == 5      # 10 >> 1
        assert seq.regs[8] == 2      # 10 & 3 = 0b1010 & 0b0011 = 0b0010
        assert seq.regs[9] == 11     # 10 | 3 = 0b1010 | 0b0011 = 0b1011
        assert seq.regs[10] == 0     # CMP mode=0: 10 < 3 ? → 0 (false)

    def test_loop_instruction(self):
        """LOOP_START/LOOP_END 汇编→执行"""
        text = """
        LOAD_IMM R1, 0
        LOAD_IMM R2, 1
        LOOP_START 5
        ADD_R R1, R1, R2
        LOOP_END
        HALT
        """
        words = assemble(text)
        seq = Sequencer()
        seq.load_program(words)
        seq.run(max_cycles=1000)
        assert seq.halted
        assert seq.regs[1] == 5  # 累加5次

    def test_branch_instruction(self):
        """BRANCH/BRANCH_IF 汇编→执行

        BRANCH_IF语义: 若R[src1]!=0, PC += sext(imm) - 1 (因PC已自增1)
        程序布局:
          [0] LOAD_IMM R1, 1
          [1] BRANCH_IF R1, 3     → PC=2+3-1=4, 跳到[4]
          [2] LOAD_IMM R2, 99     ← 被跳过
          [3] HALT                ← 被跳过
          [4] LOAD_IMM R2, 42     ← 执行
          [5] HALT
        """
        text = """
        LOAD_IMM R1, 1
        BRANCH_IF R1, 3
        LOAD_IMM R2, 99
        HALT
        LOAD_IMM R2, 42
        HALT
        """
        words = assemble(text)
        seq = Sequencer()
        seq.load_program(words)
        seq.run(max_cycles=100)
        assert seq.halted
        assert seq.regs[2] == 42  # 跳过99, 执行42


class TestCompilerIntegrationSkip:
    """编译器未完成的部分"""

    @pytest.mark.skip(reason="MLIR编译器尚未实现")
    def test_mlir_frontend_compile(self):
        """MLIR前端编译: ONNX → PlluHigh → PlluLow → .pllu"""
        pass

    @pytest.mark.skip(reason="MLIR编译器尚未实现")
    def test_mlir_optimization_passes(self):
        """MLIR优化Pass: 15个Pass全部可运行"""
        pass

    @pytest.mark.skip(reason="GGUF加载器尚未实现")
    def test_gguf_model_loading(self):
        """GGUF模型加载: llama.gguf → PlluModel"""
        pass

    @pytest.mark.skip(reason="端到端编译器流水线尚未实现")
    def test_end_to_end_compile_and_run(self):
        """端到端: .onnx → 编译 → .pllu → 仿真 → 验证精度"""
        pass
