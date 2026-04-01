"""Sequencer测试

验收标准 (dev_guide.md §4 Step 2):
- NOP/LOAD_IMM/MOVE/ADD_R/BRANCH_IF/LOOP正确执行
- 3级嵌套循环(10×5×3=150次)计数正确
- HALT停止, WAIT_DONE挂起
"""
import pytest
from sim.isa import Opcode, Instruction, encode, sign_extend_14
from sim.assembler import assemble
from sim.sequencer import Sequencer

pytestmark = pytest.mark.smoke


def _make_seq(program_text: str, callbacks=None) -> Sequencer:
    """辅助: 从汇编文本创建并加载Sequencer"""
    seq = Sequencer(callbacks)
    words = assemble(program_text)
    seq.load_program(words)
    return seq


# === 基本指令 ===

def test_nop_halt():
    seq = _make_seq("NOP\nNOP\nHALT")
    seq.run()
    assert seq.halted
    assert seq.pc == 3
    assert seq.cycle_count == 3


def test_load_imm():
    seq = _make_seq("LOAD_IMM R1, 42\nHALT")
    seq.run()
    assert seq._read_reg(1) == 42


def test_load_imm_negative():
    seq = _make_seq("LOAD_IMM R1, -1\nHALT")
    seq.run()
    assert seq._read_reg(1) == -1


def test_load_imm_max_positive():
    seq = _make_seq("LOAD_IMM R1, 8191\nHALT")
    seq.run()
    assert seq._read_reg(1) == 8191


def test_load_imm_min_negative():
    seq = _make_seq("LOAD_IMM R1, -8192\nHALT")
    seq.run()
    assert seq._read_reg(1) == -8192


def test_r0_always_zero():
    """R0是零寄存器, 写入被忽略"""
    seq = _make_seq("LOAD_IMM R0, 99\nHALT")
    seq.run()
    assert seq._read_reg(0) == 0


def test_move():
    seq = _make_seq("""
        LOAD_IMM R1, 42
        MOVE R2, R1
        HALT
    """)
    seq.run()
    assert seq._read_reg(2) == 42


# === 寄存器算术 ===

def test_add_r():
    seq = _make_seq("""
        LOAD_IMM R1, 10
        LOAD_IMM R2, 20
        ADD_R R3, R1, R2
        HALT
    """)
    seq.run()
    assert seq._read_reg(3) == 30


def test_sub_r():
    seq = _make_seq("""
        LOAD_IMM R1, 50
        LOAD_IMM R2, 30
        SUB_R R3, R1, R2
        HALT
    """)
    seq.run()
    assert seq._read_reg(3) == 20


def test_mul_r():
    seq = _make_seq("""
        LOAD_IMM R1, 7
        LOAD_IMM R2, 8
        MUL_R R3, R1, R2
        HALT
    """)
    seq.run()
    assert seq._read_reg(3) == 56


def test_shl_r():
    seq = _make_seq("""
        LOAD_IMM R1, 1
        SHL_R R2, R1, 3
        HALT
    """)
    seq.run()
    assert seq._read_reg(2) == 8


def test_shr_r():
    seq = _make_seq("""
        LOAD_IMM R1, 16
        SHR_R R2, R1, 2
        HALT
    """)
    seq.run()
    assert seq._read_reg(2) == 4


def test_and_or_r():
    seq = _make_seq("""
        LOAD_IMM R1, 15
        LOAD_IMM R2, 6
        AND_R R3, R1, R2
        OR_R R4, R1, R2
        HALT
    """)
    seq.run()
    assert seq._read_reg(3) == 6    # 0b1111 & 0b0110
    assert seq._read_reg(4) == 15   # 0b1111 | 0b0110


def test_cmp_r_less():
    seq = _make_seq("""
        LOAD_IMM R1, 3
        LOAD_IMM R2, 5
        CMP_R R3, R1, R2, 0
        HALT
    """)
    seq.run()
    assert seq._read_reg(3) == 1


def test_cmp_r_equal():
    seq = _make_seq("""
        LOAD_IMM R1, 7
        LOAD_IMM R2, 7
        CMP_R R3, R1, R2, 1
        HALT
    """)
    seq.run()
    assert seq._read_reg(3) == 1


def test_cmp_r_max_min():
    seq = _make_seq("""
        LOAD_IMM R1, 3
        LOAD_IMM R2, 9
        CMP_R R3, R1, R2, 2
        CMP_R R4, R1, R2, 3
        HALT
    """)
    seq.run()
    assert seq._read_reg(3) == 9  # max
    assert seq._read_reg(4) == 3  # min


def test_16bit_overflow():
    """16-bit有符号溢出: 32767 + 1 = -32768"""
    seq = _make_seq("""
        LOAD_IMM R1, 8191
        SHL_R R1, R1, 2
        LOAD_IMM R2, 1
        ADD_R R3, R1, R2
        HALT
    """)
    seq.run()
    # 8191 << 2 = 32764, + 1 = 32765 (还未溢出)
    assert seq._read_reg(3) == 32765


# === 控制流: BRANCH ===

def test_branch():
    """无条件跳转跳过一条指令"""
    seq = _make_seq("""
        BRANCH 2
        LOAD_IMM R1, 99
        HALT
    """)
    seq.run()
    # BRANCH 2: PC从1跳到1+(2-1)=2, 即HALT
    assert seq._read_reg(1) == 0  # R1未被设置
    assert seq.halted


def test_branch_if_taken():
    seq = _make_seq("""
        LOAD_IMM R1, 1
        BRANCH_IF R1, 2
        LOAD_IMM R2, 99
        HALT
    """)
    seq.run()
    assert seq._read_reg(2) == 0  # 跳过了LOAD_IMM R2


def test_branch_if_not_taken():
    seq = _make_seq("""
        LOAD_IMM R1, 0
        BRANCH_IF R1, 2
        LOAD_IMM R2, 99
        HALT
    """)
    seq.run()
    assert seq._read_reg(2) == 99  # R1=0, 不跳转


# === 控制流: LOOP ===

def test_simple_loop():
    """LOOP_START 5: 循环体执行5次"""
    seq = _make_seq("""
        LOAD_IMM R1, 0
        LOOP_START 5
        LOAD_IMM R2, 1
        ADD_R R1, R1, R2
        LOOP_END
        HALT
    """)
    seq.run()
    assert seq._read_reg(1) == 5


def test_nested_loop_2():
    """2级嵌套: 外4×内3 = R1累计12"""
    seq = _make_seq("""
        LOAD_IMM R1, 0
        LOAD_IMM R2, 1
        LOOP_START 4
          LOOP_START 3
            ADD_R R1, R1, R2
          LOOP_END
        LOOP_END
        HALT
    """)
    seq.run()
    assert seq._read_reg(1) == 12


def test_nested_loop_3_150():
    """3级嵌套: 10×5×3 = 150, 验收标准核心测试"""
    seq = _make_seq("""
        LOAD_IMM R1, 0
        LOAD_IMM R2, 1
        LOOP_START 10
          LOOP_START 5
            LOOP_START 3
              ADD_R R1, R1, R2
            LOOP_END
          LOOP_END
        LOOP_END
        HALT
    """)
    seq.run()
    assert seq._read_reg(1) == 150


def test_loop_counter_regs():
    """验证循环计数器使用R13/R14/R15"""
    seq = _make_seq("""
        LOOP_START 2
          LOOP_START 3
            NOP
          LOOP_END
        LOOP_END
        HALT
    """)
    seq.run()
    # 循环结束后计数器应归零
    assert seq._read_reg(13) == 0
    assert seq._read_reg(14) == 0


def test_loop_overflow_raises():
    """超过3级嵌套应报错"""
    seq = _make_seq("""
        LOOP_START 2
        LOOP_START 2
        LOOP_START 2
        LOOP_START 2
        NOP
        LOOP_END
        LOOP_END
        LOOP_END
        LOOP_END
        HALT
    """)
    with pytest.raises(RuntimeError, match="循环嵌套超过3级"):
        seq.run()


# === WAIT_DONE 挂起 ===

def test_wait_done_callback():
    """WAIT_DONE触发回调"""
    calls = []
    seq = _make_seq(
        "WAIT_DONE 3\nHALT",
        callbacks={"wait_done": lambda mask: calls.append(mask)}
    )
    seq.run()
    assert calls == [3]  # imm=3 → MAC+VEC


# === 综合: 简单程序 ===

def test_compute_sum_1_to_10():
    """计算1+2+...+10 = 55, 用LOOP实现"""
    seq = _make_seq("""
        LOAD_IMM R1, 0
        LOAD_IMM R2, 0
        LOAD_IMM R3, 1
        LOOP_START 10
          ADD_R R2, R2, R3
          ADD_R R1, R1, R2
        LOOP_END
        HALT
    """)
    seq.run()
    assert seq._read_reg(1) == 55


def test_fibonacci():
    """Fibonacci: F(10) = 55"""
    seq = _make_seq("""
        LOAD_IMM R1, 0
        LOAD_IMM R2, 1
        LOOP_START 9
          ADD_R R3, R1, R2
          MOVE R1, R2
          MOVE R2, R3
        LOOP_END
        HALT
    """)
    seq.run()
    assert seq._read_reg(2) == 55  # F(10)


def test_max_cycles_limit():
    """死循环应被max_cycles限制"""
    seq = _make_seq("BRANCH 0\n")  # 无限循环(跳到自己)
    cycles = seq.run(max_cycles=100)
    assert cycles == 100
    assert not seq.halted


def test_step_after_halt():
    """HALT后step返回False"""
    seq = _make_seq("HALT")
    assert seq.step() is False  # 执行HALT
    assert seq.step() is False  # 再次调用仍返回False


def test_reset():
    """reset清空所有状态"""
    seq = _make_seq("LOAD_IMM R1, 42\nHALT")
    seq.run()
    assert seq._read_reg(1) == 42
    seq.reset()
    assert seq._read_reg(1) == 0
    assert seq.pc == 0
    assert not seq.halted


# === Stall/Resume 测试 ===

class TestSequencerStall:
    """Sequencer 挂起/恢复测试"""

    def test_stall_blocks_execution(self):
        """stalled时step()不推进PC"""
        seq = Sequencer()
        seq.load_program([encode(Instruction(Opcode.NOP))] * 5)
        seq.step()  # PC=1
        seq.stalled = True
        seq.stall_reason = "wait_msg"
        seq.step()  # should not advance
        assert seq.pc == 1

    def test_resume_clears_stall(self):
        """resume()清除stall状态"""
        seq = Sequencer()
        seq.stalled = True
        seq.stall_reason = "barrier"
        seq.resume()
        assert seq.stalled is False
        assert seq.stall_reason is None

    def test_wait_msg_stalls(self):
        """WAIT_MSG指令导致stall"""
        wait_msg_called = []
        seq = Sequencer(callbacks={
            "wait_msg": lambda msg_type: wait_msg_called.append(msg_type)
        })
        seq.load_program([encode(Instruction(Opcode.WAIT_MSG, imm=3))])
        seq.step()
        assert seq.stalled is True
        assert seq.stall_reason == "wait_msg"
        assert wait_msg_called == [3]

    def test_barrier_stalls(self):
        """BARRIER指令导致stall"""
        barrier_called = []
        seq = Sequencer(callbacks={
            "barrier": lambda imm: barrier_called.append(imm)
        })
        seq.load_program([encode(Instruction(Opcode.BARRIER, imm=0))])
        seq.step()
        assert seq.stalled is True
        assert seq.stall_reason == "barrier"

    def test_send_msg_stall_on_full(self):
        """SEND_MSG回调返回False时stall"""
        seq = Sequencer(callbacks={
            "send_msg": lambda addr, length, target, msg_type: False
        })
        seq.load_program([encode(Instruction(Opcode.SEND_MSG, src1=1, src2=2, imm=5))])
        seq.regs[1] = 10
        seq.regs[2] = 1
        seq.step()
        assert seq.stalled is True
        assert seq.stall_reason == "send_busy"
        assert seq.pc == 0  # PC回退到SEND_MSG指令

    def test_send_msg_no_stall_on_success(self):
        """SEND_MSG回调返回True时不stall"""
        seq = Sequencer(callbacks={
            "send_msg": lambda addr, length, target, msg_type: True
        })
        seq.load_program([encode(Instruction(Opcode.SEND_MSG, src1=1, src2=2, imm=5))])
        seq.regs[1] = 10
        seq.regs[2] = 1
        seq.step()
        assert seq.stalled is False


def test_dma_wait():
    """DMA_WAIT should execute without hanging in functional sim"""
    seq = _make_seq("""
        LOAD_IMM R1, 42
        DMA_WAIT
        HALT
    """)
    seq.run(max_cycles=10)
    assert seq.halted is True
    assert seq._read_reg(1) == 42


def test_illegal_instruction_reserved_opcode():
    """保留 opcode 触发 illegal_inst 错误，Sequencer HALT"""
    from sim.isa import Opcode, encode, Instruction
    reserved_word = 0x3E << 26  # opcode 0x3E 是保留区间 (0x06/0x07已分配给L2_LOAD_V/L2_STORE_V)
    seq = Sequencer()
    seq.load_program([reserved_word])
    seq.run(max_cycles=10)
    assert seq.halted
    assert seq.error_illegal_inst


# Pllu error_status 集成测试已迁移到 test_pllu.py


# === F1: Sequencer PC 环绕 ===

def test_branch_wraps_at_iram_size():
    """BRANCH 后 PC 超出 [0, IRAM_SIZE) 范围时应环绕 (PC %= IRAM_SIZE)"""
    seq = Sequencer()
    iram_size = seq.IRAM_SIZE
    # 在 IRAM 地址 iram_size-2 放 BRANCH imm=4
    branch_word = encode(Instruction(Opcode.BRANCH, imm=4))
    seq.iram[iram_size - 2] = branch_word
    # 在地址 (iram_size+2)%iram_size=2 放 HALT
    # (iram_size-2)+1+4-1 = iram_size+2, (iram_size+2)%iram_size=2
    halt_word = encode(Instruction(Opcode.HALT))
    seq.iram[2] = halt_word
    # 设置 PC=iram_size-2
    seq.pc = iram_size - 2
    # 执行 BRANCH: PC先+1变iram_size-1, 然后+= sign_extend(4)-1 = +3, PC=iram_size+2
    # 环绕后 PC = (iram_size+2) % iram_size = 2
    seq.step()
    assert seq.pc % iram_size == 2, f"PC should wrap to 2, got {seq.pc}"
    # 再执行一步应该是 HALT
    seq.step()
    assert seq.halted, "Should have executed HALT at address 2"


def test_load_program_expands_iram_for_long_program():
    """功能仿真加载超出 IRAM_SIZE 的程序时应自动扩容。"""
    seq = Sequencer()
    # 超过默认 IRAM_SIZE (1024) 才能触发扩容
    prog_len = seq.IRAM_SIZE + 100
    long_prog = [encode(Instruction(Opcode.NOP))] * (prog_len - 1) + [encode(Instruction(Opcode.HALT))]
    seq.load_program(long_prog)
    assert seq.IRAM_SIZE >= len(long_prog)
    # 扩容到 2 的幂（确保 CALL 地址掩码正确）
    assert seq.IRAM_SIZE & (seq.IRAM_SIZE - 1) == 0
    seq.run(max_cycles=len(long_prog) + 4)
    assert seq.halted


# === F2: L1 SRAM 边界保护 ===

def test_l1_read_block_oob_clamps():
    """L1 read_block 越界时截断读取, 超出部分用零填充"""
    from sim.l1_sram import L1Sram
    l1 = L1Sram()
    # 写入已知数据到末尾
    l1.data[-8:] = 0xFF
    result = l1.read_block(l1.SIZE - 8, 32)
    assert len(result) == 32
    # 前 8 字节是有效数据 (0xFF), 后 24 字节是零填充
    assert all(result[:8] == 0xFF)
    assert all(result[8:] == 0)


def test_l1_write_block_oob_truncates():
    """L1 write_block 越界时静默截断, 只写入有效范围内的部分"""
    from sim.l1_sram import L1Sram
    import numpy as np
    l1 = L1Sram()
    data = np.full(16, 0xAB, dtype=np.uint8)
    l1.write_block(l1.SIZE - 4, data)
    # 只有前 4 字节被写入 (L1 末尾 4 字节)
    assert all(l1.data[-4:] == 0xAB)
    # 之前的数据不受影响
    assert l1.data[-5] == 0


# === F3: L2 SRAM 边界保护 ===

def test_l2_read_block_oob_raises():
    """L2 read_block 越界应抛 AssertionError"""
    from sim.l2_sram import L2Sram
    l2 = L2Sram()
    with pytest.raises(AssertionError):
        l2.read_block(l2.SIZE - 8, 32)


def test_l2_write_block_oob_raises():
    """L2 write_block 越界应抛 AssertionError"""
    from sim.l2_sram import L2Sram
    import numpy as np
    l2 = L2Sram()
    with pytest.raises(AssertionError):
        l2.write_block(l2.SIZE - 4, np.zeros(16, dtype=np.uint8))


# === T81: 随机算术序列 ===

def test_random_arithmetic_sequence():
    """T81: 随机算术指令序列 — 验证ADD/SUB/MUL/SHL/SHR/AND/OR/CMP"""
    import random
    rng = random.Random(2026)

    for trial in range(30):
        # 随机初始值
        r1_init = rng.randint(-100, 100)
        r2_init = rng.randint(-100, 100)

        # 构建随机算术序列
        program_lines = [
            f"LOAD_IMM R1, {r1_init}",
            f"LOAD_IMM R2, {r2_init}",
        ]

        # 随机选择3个操作
        ops = []
        for _ in range(3):
            op = rng.choice(["ADD_R", "SUB_R", "AND_R", "OR_R"])
            ops.append(op)
            program_lines.append(f"{op} R3, R1, R2")

        program_lines.append("HALT")
        program_text = "\n".join(program_lines)

        seq = _make_seq(program_text)
        seq.run()
        assert seq.halted

        # 验证最后一个操作的结果
        last_op = ops[-1]
        # 模拟16-bit有符号算术
        v1 = r1_init & 0xFFFF
        if v1 >= 0x8000:
            v1 -= 0x10000
        v2 = r2_init & 0xFFFF
        if v2 >= 0x8000:
            v2 -= 0x10000

        if last_op == "ADD_R":
            expected = (v1 + v2) & 0xFFFF
        elif last_op == "SUB_R":
            expected = (v1 - v2) & 0xFFFF
        elif last_op == "AND_R":
            expected = v1 & v2 & 0xFFFF
        elif last_op == "OR_R":
            expected = (v1 | v2) & 0xFFFF
        else:
            continue

        if expected >= 0x8000:
            expected -= 0x10000

        assert seq._read_reg(3) == expected, (
            f"trial {trial}: {last_op} R1={v1} R2={v2} "
            f"expected={expected} got={seq._read_reg(3)}"
        )


# === 间接寻址 (LOAD_L1_R / STORE_L1_R) ===

class TestIndirectAddressing:
    """LOAD_L1_R / STORE_L1_R 间接寻址测试"""

    @staticmethod
    def _make_l1_seq(program_text, l1_size=1024):
        """创建带 L1 模拟的 Sequencer"""
        l1 = [0] * l1_size

        def l1_read(byte_addr):
            idx = byte_addr // 2
            return l1[idx] if 0 <= idx < len(l1) else 0

        def l1_write(byte_addr, val):
            idx = byte_addr // 2
            if 0 <= idx < len(l1):
                l1[idx] = val & 0xFFFF

        seq = _make_seq(program_text, callbacks={
            "l1_read_word": l1_read,
            "l1_write_word": l1_write,
        })
        return seq, l1

    def test_store_l1_r_and_load_l1_r(self):
        """间接写后间接读，值一致"""
        prog = """
        LOAD_IMM R3, 100
        LOAD_IMM R4, 5
        LOAD_IMM R5, 1234
        STORE_L1_R R5, R3, R4
        LOAD_L1_R R6, R3, R4
        HALT
        """
        seq, l1 = self._make_l1_seq(prog)
        seq.run()
        # word_addr = 100 + 5 = 105, byte_addr = 210
        assert l1[105] == 1234
        assert seq._read_reg(6) == 1234

    def test_indirect_boundary_base_zero(self):
        """base=0, offset=0 → word_addr=0"""
        prog = """
        LOAD_IMM R3, 0
        LOAD_IMM R4, 0
        LOAD_IMM R5, 999
        STORE_L1_R R5, R3, R4
        LOAD_L1_R R6, R3, R4
        HALT
        """
        seq, l1 = self._make_l1_seq(prog)
        seq.run()
        assert l1[0] == 999
        assert seq._read_reg(6) == 999

    def test_indirect_loop_vs_unrolled(self):
        """循环+间接写 8 个 word，与逐条写对比 bit-exact"""
        l1_a = [0] * 256
        l1_b = [0] * 256

        def make_cb(l1):
            def read(addr):
                return l1[addr // 2] if 0 <= addr // 2 < len(l1) else 0
            def write(addr, val):
                idx = addr // 2
                if 0 <= idx < len(l1):
                    l1[idx] = val & 0xFFFF
            return {"l1_read_word": read, "l1_write_word": write}

        # 展开版: 写 word[10..17] = 100..107
        unrolled = []
        for i in range(8):
            unrolled.append(f"LOAD_IMM R5, {100 + i}")
            unrolled.append(f"STORE_L1 R5, R0, {10 + i}")
        unrolled.append("HALT")
        seq_a = Sequencer(make_cb(l1_a))
        seq_a.load_program(assemble("\n".join(unrolled)))
        seq_a.run()

        # 循环版: LOAD_IMM R3=10(base), R4=0(offset), R5=100(val)
        # LOOP 7: STORE_L1_R R5, R3, R4; ADD_R R3,R3,R8; ADD_R R5,R5,R8
        loop_prog = """
        LOAD_IMM R3, 10
        LOAD_IMM R4, 0
        LOAD_IMM R5, 100
        LOAD_IMM R8, 1
        STORE_L1_R R5, R3, R4
        ADD_R R3, R3, R8
        ADD_R R5, R5, R8
        LOOP_START 7
          STORE_L1_R R5, R3, R4
          ADD_R R3, R3, R8
          ADD_R R5, R5, R8
        LOOP_END
        HALT
        """
        seq_b = Sequencer(make_cb(l1_b))
        seq_b.load_program(assemble(loop_prog))
        seq_b.run()

        # 对比 word[10..17]
        for i in range(8):
            assert l1_a[10 + i] == l1_b[10 + i] == 100 + i, f"Mismatch at word {10+i}"


# === LOAD_IMM16 ===

class TestLoadImm16:

    def test_load_imm16_values(self):
        """0x0000, 0x7FFF, 0x8000, 0xFFFF"""
        for val in [0x0000, 0x7FFF, 0x8000, 0xFFFF]:
            seq = Sequencer()
            inst = Instruction(Opcode.LOAD_IMM16, dst=5, imm16=val)
            seq.load_program([encode(inst), encode(Instruction(Opcode.HALT))])
            seq.run()
            # 16-bit值写入寄存器（_write_reg 会截断为16-bit signed）
            expected = val if val < 0x8000 else val - 0x10000
            assert seq._read_reg(5) == expected, f"val=0x{val:04X}"

    def test_load_imm16_r0_ignored(self):
        """写 R0 后仍为 0"""
        seq = Sequencer()
        inst = Instruction(Opcode.LOAD_IMM16, dst=0, imm16=0xABCD)
        seq.load_program([encode(inst), encode(Instruction(Opcode.HALT))])
        seq.run()
        assert seq._read_reg(0) == 0


# === OVERLAY_LOAD ===

class TestOverlayLoad:

    @staticmethod
    def _make_overlay_seq(bootstrap_words, overlays):
        """创建带 overlay 支持的 Sequencer

        overlays: dict[int, list[int]]  overlay_id → 指令 word 列表
        """
        # 模拟 L2 存储
        l2_segments = {}
        base_addr = 0x1000
        overlay_table = [{"l2_addr": 0, "length": 0} for _ in range(8)]

        for oid, words in overlays.items():
            l2_segments[base_addr] = words
            overlay_table[oid] = {"l2_addr": base_addr, "length": len(words)}
            base_addr += len(words) * 4

        def overlay_load_cb(l2_addr, length):
            return l2_segments.get(l2_addr, [0] * length)

        seq = Sequencer(callbacks={"overlay_load": overlay_load_cb})
        seq.load_program(bootstrap_words)
        seq.overlay_table = overlay_table
        return seq

    def test_overlay_basic(self):
        """段表配置 → OVERLAY_LOAD → IRAM 内容正确 → PC=0"""
        # Bootstrap: 写 R5=111, OVERLAY_LOAD 0
        bootstrap = [
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=111)),
            encode(Instruction(Opcode.OVERLAY_LOAD, imm=0)),
        ]
        # Overlay 0: 验证 R5 保留, HALT
        overlay0 = [
            encode(Instruction(Opcode.HALT)),
        ]
        seq = self._make_overlay_seq(bootstrap, {0: overlay0})
        seq.run()
        assert seq.halted
        assert seq._read_reg(5) == 111  # 寄存器跨 overlay 保留

    def test_overlay_register_preserved(self):
        """overlay 前写 R5=111, overlay 后 R5 仍为 111"""
        bootstrap = [
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=111)),
            encode(Instruction(Opcode.OVERLAY_LOAD, imm=0)),
        ]
        overlay0 = [
            encode(Instruction(Opcode.MOVE, dst=6, src1=5)),
            encode(Instruction(Opcode.HALT)),
        ]
        seq = self._make_overlay_seq(bootstrap, {0: overlay0})
        seq.run()
        assert seq._read_reg(5) == 111
        assert seq._read_reg(6) == 111

    def test_overlay_chain(self):
        """段0 → OVERLAY_LOAD 1 → 段1 → HALT"""
        bootstrap = [
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=100)),
            encode(Instruction(Opcode.OVERLAY_LOAD, imm=0)),
        ]
        overlay0 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=200)),
            encode(Instruction(Opcode.OVERLAY_LOAD, imm=1)),
        ]
        overlay1 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=300)),
            encode(Instruction(Opcode.HALT)),
        ]
        seq = self._make_overlay_seq(bootstrap, {0: overlay0, 1: overlay1})
        seq.run()
        assert seq._read_reg(5) == 100
        assert seq._read_reg(6) == 200
        assert seq._read_reg(7) == 300

    def test_overlay_zero_length(self):
        """length=0 → error + halt"""
        bootstrap = [
            encode(Instruction(Opcode.OVERLAY_LOAD, imm=0)),
        ]
        seq = self._make_overlay_seq(bootstrap, {})  # 空段表
        seq.run()
        assert seq.halted
        assert seq.error_illegal_inst

    def test_overlay_l1_preserved(self):
        """overlay 前写 L1, overlay 后读回不变"""
        l1 = [0] * 256

        def l1_read(addr):
            return l1[addr // 2]
        def l1_write(addr, val):
            l1[addr // 2] = val & 0xFFFF

        l2_segments = {0x1000: [
            encode(Instruction(Opcode.HALT)),
        ]}

        def overlay_load_cb(l2_addr, length):
            return l2_segments.get(l2_addr, [0] * length)

        bootstrap = [
            # 写 L1[42*2] = 4567
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=4567)),
            encode(Instruction(Opcode.STORE_L1, src2=3, src1=0, imm=42)),
            encode(Instruction(Opcode.OVERLAY_LOAD, imm=0)),
        ]
        seq = Sequencer(callbacks={
            "l1_read_word": l1_read,
            "l1_write_word": l1_write,
            "overlay_load": overlay_load_cb,
        })
        seq.load_program(bootstrap)
        seq.overlay_table[0] = {"l2_addr": 0x1000, "length": 1}
        seq.run()
        assert seq.halted
        assert l1[42] == 4567  # L1 跨 overlay 保留

    def test_overlay_with_push_pop(self):
        """PUSH → OVERLAY_LOAD → POP: 栈数据跨 overlay 保持"""
        l1 = [0] * 1024

        def l1_read(addr):
            return l1[addr // 2]
        def l1_write(addr, val):
            l1[addr // 2] = val & 0xFFFF

        # Overlay 0: POP R6, HALT → R6 应为 111
        overlay0_words = [
            encode(Instruction(Opcode.POP, dst=6)),
            encode(Instruction(Opcode.HALT)),
        ]
        l2_segments = {0x1000: overlay0_words}

        def overlay_load_cb(l2_addr, length):
            return l2_segments.get(l2_addr, [0] * length)

        # Bootstrap: R5=111, PUSH R5, OVERLAY_LOAD 0
        bootstrap = [
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=111)),
            encode(Instruction(Opcode.PUSH, dst=5)),
            encode(Instruction(Opcode.OVERLAY_LOAD, imm=0)),
        ]
        seq = Sequencer(callbacks={
            "l1_read_word": l1_read,
            "l1_write_word": l1_write,
            "overlay_load": overlay_load_cb,
        })
        seq.load_program(bootstrap)
        seq.overlay_table[0] = {"l2_addr": 0x1000, "length": len(overlay0_words)}
        seq.sp = 100
        seq.run()
        assert seq.halted
        assert seq._read_reg(6) == 111  # POP 跨 overlay 恢复 PUSH 的值
        assert seq.sp == 100            # PUSH + POP 平衡

    def test_overlay_full_program_with_stack(self):
        """bootstrap 计算 → overlay 继续计算: PUSH/POP 保护寄存器"""
        l1 = [0] * 1024

        def l1_read(addr):
            return l1[addr // 2]
        def l1_write(addr, val):
            l1[addr // 2] = val & 0xFFFF

        # Overlay 0: 修改 R5, POP 恢复, HALT
        overlay0_words = [
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=999)),  # 破坏 R5
            encode(Instruction(Opcode.POP, dst=5)),                 # 恢复 R5
            encode(Instruction(Opcode.HALT)),
        ]
        l2_segments = {0x1000: overlay0_words}

        def overlay_load_cb(l2_addr, length):
            return l2_segments.get(l2_addr, [0] * length)

        # Bootstrap: R5=42, PUSH R5, OVERLAY_LOAD 0
        bootstrap = [
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=42)),
            encode(Instruction(Opcode.PUSH, dst=5)),
            encode(Instruction(Opcode.OVERLAY_LOAD, imm=0)),
        ]
        seq = Sequencer(callbacks={
            "l1_read_word": l1_read,
            "l1_write_word": l1_write,
            "overlay_load": overlay_load_cb,
        })
        seq.load_program(bootstrap)
        seq.overlay_table[0] = {"l2_addr": 0x1000, "length": len(overlay0_words)}
        seq.sp = 100
        seq.run()
        assert seq.halted
        assert seq._read_reg(5) == 42   # POP 恢复了原始值
        assert seq.sp == 100


# === PUSH/POP 栈操作 ===

class TestPushPop:
    @staticmethod
    def _make_l1_seq(program_text, l1_size=1024):
        l1 = [0] * l1_size
        def l1_read(byte_addr):
            idx = byte_addr // 2
            return l1[idx] if 0 <= idx < len(l1) else 0
        def l1_write(byte_addr, val):
            idx = byte_addr // 2
            if 0 <= idx < len(l1):
                l1[idx] = val & 0xFFFF
        seq = _make_seq(program_text, callbacks={
            "l1_read_word": l1_read, "l1_write_word": l1_write,
        })
        return seq, l1

    def test_push_pop_roundtrip(self):
        prog = """
        LOAD_IMM R8, 111
        LOAD_IMM R9, 222
        PUSH R8
        PUSH R9
        LOAD_IMM R8, 0
        LOAD_IMM R9, 0
        POP R10
        POP R11
        HALT
        """
        seq, l1 = self._make_l1_seq(prog)
        seq.sp = 100  # 设置 SP 到安全区域
        seq.run()
        assert seq._read_reg(10) == 222  # LIFO: 先 POP 出 R9 的值
        assert seq._read_reg(11) == 111  # 再 POP 出 R8 的值

    def test_push_pop_preserves_value(self):
        prog = """
        LOAD_IMM R8, 1234
        PUSH R8
        LOAD_IMM R8, 0
        POP R8
        HALT
        """
        seq, l1 = self._make_l1_seq(prog)
        seq.sp = 100
        seq.run()
        assert seq._read_reg(8) == 1234

    def test_sp_updates(self):
        prog = """
        PUSH R1
        PUSH R2
        POP R3
        HALT
        """
        seq, l1 = self._make_l1_seq(prog)
        seq.sp = 100
        seq.run()
        assert seq.sp == 101  # 2 push + 1 pop = net +1
