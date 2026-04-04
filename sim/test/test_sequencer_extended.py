"""Sequencer 扩展测试: DMA指令、L2传输、回调参数验证、寄存器边界

覆盖空白:
- P0: DMA_REQ 参数解码(base_sel/direction/length/地址倍数)
- P0: DMA_REQ_2D 回调参数传递
- P0: L2_LOAD_V / L2_STORE_V stall触发
- P1: 地址乘数(×16/×2)正确性
- P1: _write_reg float16→uint16 位模式转换
"""
import numpy as np
import pytest
from sim.isa import Opcode, Instruction, encode
from sim.sequencer import Sequencer

pytestmark = pytest.mark.smoke


def make_word(opcode, dst=0, src1=0, src2=0, imm=0):
    """编码一条指令"""
    return encode(Instruction(opcode=opcode, dst=dst, src1=src1, src2=src2, imm=imm))


class TestDmaReq:
    """DMA_REQ 指令参数解码"""

    def test_dma_req_basic(self):
        """DMA_REQ: base_sel/direction/length/地址参数正确传递"""
        calls = []

        def dma_req(dram_addr, l1_addr, length, base_sel, direction):
            calls.append({
                "dram_addr": dram_addr, "l1_addr": l1_addr,
                "length": length, "base_sel": base_sel,
                "direction": direction
            })

        seq = Sequencer(callbacks={"dma_req": dma_req})

        # R1=src1(DRAM offset), R2=src2(L1 offset)
        # imm: direction[13:12]=0, base_sel[11:10]=1(KV), length[9:0]=4(→4*16=64B)
        imm = (0 << 12) | (1 << 10) | 4
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=10),   # R1=10
            make_word(Opcode.LOAD_IMM, dst=2, imm=20),   # R2=20
            make_word(Opcode.DMA_REQ, src1=1, src2=2, imm=imm),
            make_word(Opcode.HALT),
        ])
        seq.run()

        assert len(calls) == 1
        c = calls[0]
        assert c["dram_addr"] == 10 * 16, f"DRAM addr应=R1*16=160, 实际{c['dram_addr']}"
        assert c["l1_addr"] == 20 * 16, f"L1 addr应=R2*16=320, 实际{c['l1_addr']}"
        assert c["length"] == 4 * 16, f"length应=4*16=64, 实际{c['length']}"
        assert c["base_sel"] == 1, f"base_sel应=1(KV), 实际{c['base_sel']}"
        assert c["direction"] == 0, f"direction应=0(DRAM→L1), 实际{c['direction']}"

    def test_dma_req_all_directions(self):
        """4个方向的DMA_REQ参数解码"""
        for direction in range(4):
            calls = []
            seq = Sequencer(callbacks={"dma_req": lambda *a: calls.append(a)})
            imm = (direction << 12) | (0 << 10) | 1
            seq.load_program([
                make_word(Opcode.LOAD_IMM, dst=1, imm=0),
                make_word(Opcode.LOAD_IMM, dst=2, imm=0),
                make_word(Opcode.DMA_REQ, src1=1, src2=2, imm=imm),
                make_word(Opcode.HALT),
            ])
            seq.run()
            assert calls[0][4] == direction, \
                f"direction={direction}: 回调参数不匹配 {calls[0][4]}"

    def test_dma_req_all_base_sels(self):
        """3个base_sel的DMA_REQ参数解码"""
        for base_sel in range(3):
            calls = []
            seq = Sequencer(callbacks={"dma_req": lambda *a: calls.append(a)})
            imm = (0 << 12) | (base_sel << 10) | 1
            seq.load_program([
                make_word(Opcode.LOAD_IMM, dst=1, imm=0),
                make_word(Opcode.LOAD_IMM, dst=2, imm=0),
                make_word(Opcode.DMA_REQ, src1=1, src2=2, imm=imm),
                make_word(Opcode.HALT),
            ])
            seq.run()
            assert calls[0][3] == base_sel

    def test_dma_req_max_length(self):
        """DMA_REQ length字段最大值 (10-bit: 1023 → 1023*16 = 16368B)"""
        calls = []
        seq = Sequencer(callbacks={"dma_req": lambda *a: calls.append(a)})
        imm = (0 << 12) | (0 << 10) | 0x3FF  # length=1023
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=0),
            make_word(Opcode.LOAD_IMM, dst=2, imm=0),
            make_word(Opcode.DMA_REQ, src1=1, src2=2, imm=imm),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert calls[0][2] == 1023 * 16

    def test_dma_req_uses_unsigned_reg_offsets(self):
        """DMA_REQ 地址形成应按无符号16-bit解释寄存器值。

        例如 KV head offset 57344 (0xE000) 在寄存器文件中会以
        signed16 形式表现为 -8192，但 DMA 取地址时必须恢复为 57344。
        """
        calls = []
        seq = Sequencer(callbacks={"dma_req": lambda *a: calls.append(a)})
        imm = (0 << 12) | (1 << 10) | 1
        seq.load_program([
            encode(Instruction(Opcode.LOAD_IMM16, dst=1, imm16=0xE000)),  # signed16 = -8192
            encode(Instruction(Opcode.LOAD_IMM16, dst=2, imm16=0xF000)),  # signed16 = -4096
            make_word(Opcode.DMA_REQ, src1=1, src2=2, imm=imm),
            make_word(Opcode.HALT),
        ])
        seq.run()

        assert len(calls) == 1
        dram_addr, l1_addr, length, base_sel, direction = calls[0]
        assert dram_addr == 0xE000 * 16
        assert l1_addr == 0xF000 * 16
        assert length == 16
        assert base_sel == 1
        assert direction == 0


class TestDmaReq2D:
    """DMA_REQ_2D 指令"""

    def test_dma_req_2d_basic(self):
        """DMA_REQ_2D: dst/src1/src2/imm正确传递"""
        calls = []
        seq = Sequencer(callbacks={"dma_req_2d": lambda *a: calls.append(a)})
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=3, imm=100),  # R3=100
            make_word(Opcode.LOAD_IMM, dst=4, imm=200),  # R4=200
            make_word(Opcode.LOAD_IMM, dst=5, imm=300),  # R5=300
            make_word(Opcode.DMA_REQ_2D, dst=3, src1=4, src2=5, imm=42),
            make_word(Opcode.HALT),
        ])
        seq.run()

        assert len(calls) == 1
        assert calls[0] == (100, 200, 300, 42)


class TestL2Transfer:
    """L2_LOAD_V / L2_STORE_V 指令"""

    def test_l2_load_v_stall(self):
        """L2_LOAD_V: 触发回调 + 设置stall"""
        calls = []
        seq = Sequencer(callbacks={
            "l2_load_v": lambda l1, l2: calls.append(("load", l1, l2))
        })
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=3, imm=10),   # R3=10 (L1 addr)
            make_word(Opcode.LOAD_IMM, dst=4, imm=20),   # R4=20 (L2 base)
            make_word(Opcode.L2_LOAD_V, dst=3, src1=4, imm=5),  # imm offset=5
            make_word(Opcode.HALT),
        ])
        seq.step()  # LOAD_IMM R3
        seq.step()  # LOAD_IMM R4
        seq.step()  # L2_LOAD_V

        assert seq.stalled is True
        assert seq.stall_reason == "l2_load_v"
        assert len(calls) == 1
        assert calls[0] == ("load", 10 * 16, (20 + 5) * 16)

    def test_l2_store_v_stall(self):
        """L2_STORE_V: 触发回调 + 设置stall"""
        calls = []
        seq = Sequencer(callbacks={
            "l2_store_v": lambda l1, l2: calls.append(("store", l1, l2))
        })
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=3, imm=30),   # R3
            make_word(Opcode.LOAD_IMM, dst=4, imm=40),   # R4
            make_word(Opcode.LOAD_IMM, dst=5, imm=50),   # R5
            make_word(Opcode.L2_STORE_V, src1=3, src2=5, imm=2),  # L2=R3+2, L1=R5
            make_word(Opcode.HALT),
        ])
        seq.step(); seq.step(); seq.step()
        seq.step()  # L2_STORE_V

        assert seq.stalled is True
        assert seq.stall_reason == "l2_store_v"
        assert len(calls) == 1
        assert calls[0] == ("store", 50 * 16, (30 + 2) * 16)

    def test_l2_load_v_resume_continues(self):
        """L2_LOAD_V stall后resume继续执行"""
        seq = Sequencer(callbacks={"l2_load_v": lambda l1, l2: None})
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=0),
            make_word(Opcode.LOAD_IMM, dst=2, imm=0),
            make_word(Opcode.L2_LOAD_V, dst=1, src1=2, imm=0),
            make_word(Opcode.LOAD_IMM, dst=3, imm=99),
            make_word(Opcode.HALT),
        ])
        seq.step(); seq.step()
        seq.step()  # L2_LOAD_V → stall
        assert seq.stalled

        seq.resume()
        seq.step()  # LOAD_IMM R3=99
        assert seq.regs[3] == 99


class TestAddressScaling:
    """地址乘数验证: ×16 和 ×2"""

    def test_mac_start_addr_x16(self):
        """MAC_START: weight和input地址 ×16"""
        calls = []
        seq = Sequencer(callbacks={"mac_start": lambda *a: calls.append(a)})
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=5),    # R1=5
            make_word(Opcode.LOAD_IMM, dst=2, imm=10),   # R2=10
            make_word(Opcode.MAC_START, src1=1, src2=2, imm=3),  # k=3
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert calls[0] == (5 * 16, 10 * 16, 3)

    def test_vec_op_addr_x16(self):
        """VEC_OP: out/a/b地址 ×16"""
        calls = []
        seq = Sequencer(callbacks={"vec_op": lambda *a: calls.append(a)})
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=2),
            make_word(Opcode.LOAD_IMM, dst=2, imm=4),
            make_word(Opcode.LOAD_IMM, dst=3, imm=6),
            make_word(Opcode.VEC_OP, dst=1, src1=2, src2=3, imm=0xFF05),  # op=5, mask=0xFF
            make_word(Opcode.HALT),
        ])
        seq.run()
        # VEC_OP imm: opcode=imm&0xF, lane_mask=(imm>>4)&0xFF
        # 但imm只有14位, 所以0xFF05 & 0x3FFF = 0x3F05
        # 实际: opcode=5, lane_mask=(0x3F05>>4)&0xFF = 0xF0 & 0xFF = 0xF0
        assert calls[0][0] == 2 * 16  # out_addr
        assert calls[0][1] == 4 * 16  # a_addr
        assert calls[0][2] == 6 * 16  # b_addr

    def test_load_l1_addr_x2(self):
        """LOAD_L1: 地址 ×2 (word寻址)"""
        reads = []

        def l1_read(addr):
            reads.append(addr)
            return 0x1234

        seq = Sequencer(callbacks={"l1_read_word": l1_read})
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=100),
            make_word(Opcode.LOAD_L1, dst=2, src1=1, imm=5),  # addr=(R1+5)*2
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert reads[0] == (100 + 5) * 2

    def test_store_l1_addr_x2(self):
        """STORE_L1: 地址 ×2"""
        writes = []

        def l1_write(addr, val):
            writes.append((addr, val))

        seq = Sequencer(callbacks={"l1_write_word": l1_write})
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=50),   # base
            make_word(Opcode.LOAD_IMM, dst=2, imm=0x55),  # value
            make_word(Opcode.STORE_L1, src1=1, src2=2, imm=3),  # addr=(R1+3)*2
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert writes[0][0] == (50 + 3) * 2
        assert writes[0][1] == 0x55


class TestWriteRegFloat:
    """_write_reg float16位模式转换"""

    def test_write_float16_to_reg(self):
        """numpy.float16 写入寄存器 → uint16位模式"""
        seq = Sequencer()
        seq._write_reg(1, np.float16(1.5))
        # FP16 1.5 = 0x3E00
        expected = int(np.float16(1.5).view(np.uint16))
        assert seq.regs[1] == (expected - 0x10000 if expected >= 0x8000 else expected)

    def test_write_float_negative(self):
        """负float写入寄存器"""
        seq = Sequencer()
        seq._write_reg(1, np.float16(-2.0))
        expected = int(np.float16(-2.0).view(np.uint16))
        # 截断为有符号16-bit
        expected = expected & 0xFFFF
        if expected >= 0x8000:
            expected -= 0x10000
        assert seq.regs[1] == expected

    def test_r0_always_zero(self):
        """R0写入被忽略, 始终返回0"""
        seq = Sequencer()
        seq._write_reg(0, 12345)
        assert seq._read_reg(0) == 0

    def test_16bit_overflow_wrap(self):
        """超过16位的值截断"""
        seq = Sequencer()
        seq._write_reg(1, 0x18000)  # 大于16-bit
        val = seq.regs[1]
        assert -0x8000 <= val <= 0x7FFF


class TestSwapBuffer:
    """SWAP_BUFFER 指令"""

    def test_swap_buffer_calls_callback(self):
        """SWAP_BUFFER 触发回调"""
        swaps = []
        seq = Sequencer(callbacks={"swap_buffer": lambda: swaps.append(1)})
        seq.load_program([
            make_word(Opcode.SWAP_BUFFER),
            make_word(Opcode.SWAP_BUFFER),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert len(swaps) == 2


class TestReduceOpParams:
    """REDUCE_OP 参数解码"""

    def test_reduce_op_encoding(self):
        """REDUCE_OP: op和length从imm正确提取"""
        calls = []

        def reduce_cb(dst_reg, src_addr, op, length, fp32_accum=False):
            calls.append((dst_reg, src_addr, op, length, fp32_accum))
            return (42,)  # 返回结果写回dst

        seq = Sequencer(callbacks={"reduce_op": reduce_cb})
        # imm: length[6:3]=5, op[2:0]=3(ARGMAX)
        imm = (5 << 3) | 3
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=4, imm=10),
            make_word(Opcode.REDUCE_OP, dst=3, src1=4, imm=imm),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert calls[0] == (3, 10 * 16, 3, 5, False)
        assert seq.regs[3] == 42  # 结果写回


class TestPqPopFloat:
    """PQ_POP float16值写入寄存器对"""

    def test_pq_pop_writes_value_and_index(self):
        """PQ_POP: value写入dst, index写入dst+1"""
        seq = Sequencer(callbacks={
            "pq_pop": lambda: (np.float16(3.14), 7)
        })
        seq.load_program([
            make_word(Opcode.PQ_POP, dst=5),
            make_word(Opcode.HALT),
        ])
        seq.run()
        # R5 = float16(3.14)的位模式
        expected_bits = int(np.float16(3.14).view(np.uint16))
        val = seq.regs[5] & 0xFFFF
        assert val == expected_bits
        # R6 = index = 7
        assert seq.regs[6] == 7


# ============================================================
# Step 1.7: 循环嵌套极限
# ============================================================

class TestLoopNesting:
    """循环嵌套极限测试"""

    def test_loop_3_level_nesting(self):
        """三级嵌套循环, 每级不同count, 验证总执行次数正确
        外7 × 中5 × 内3 = 105"""
        from sim.assembler import assemble
        seq = Sequencer()
        words = assemble("""
            LOAD_IMM R1, 0
            LOAD_IMM R2, 1
            LOOP_START 7
              LOOP_START 5
                LOOP_START 3
                  ADD_R R1, R1, R2
                LOOP_END
              LOOP_END
            LOOP_END
            HALT
        """)
        seq.load_program(words)
        seq.run()
        assert seq.regs[1] == 105, f"7×5×3=105, 实际{seq.regs[1]}"

    def test_loop_count_zero(self):
        """count=0的LOOP_START, 行为: imm=0写入计数器, LOOP_END中 0-1=-1 (非>0)
        循环体不执行(因为count从0减到-1, 不满足>0条件)"""
        from sim.assembler import assemble
        seq = Sequencer()
        words = assemble("""
            LOAD_IMM R1, 0
            LOOP_START 0
              LOAD_IMM R1, 99
            LOOP_END
            HALT
        """)
        seq.load_program(words)
        seq.run(max_cycles=100)

        # count=0时: LOOP_START写入R13=0, 循环体执行一次(R1=99),
        # LOOP_END: R13=0-1=-1, -1不>0 → 退出循环
        # 注意: 硬件循环的行为是循环体至少执行一次(do-while语义)
        # LOOP_START 只设置计数器, LOOP_END 检查 count-1>0
        assert seq.halted, "应正常halt"
        # do-while: 循环体执行了一次(count=0 → 0-1=-1 ≤ 0, 退出)
        assert seq.regs[1] == 99, "count=0时循环体执行1次(do-while语义)"

    def test_loop_count_one(self):
        """count=1, 循环体只执行一次"""
        from sim.assembler import assemble
        seq = Sequencer()
        words = assemble("""
            LOAD_IMM R1, 0
            LOAD_IMM R2, 1
            LOOP_START 1
              ADD_R R1, R1, R2
            LOOP_END
            HALT
        """)
        seq.load_program(words)
        seq.run()
        assert seq.regs[1] == 1, f"count=1, 循环体应执行1次, 实际R1={seq.regs[1]}"

    def test_loop_count_max(self):
        """count=0x3FFF(14-bit最大值=16383), 验证计数正确
        为性能考虑用较小值验证逻辑, 同时验证大count不溢出"""
        from sim.assembler import assemble

        # 先用较大但可管理的值验证: count=1000
        seq = Sequencer()
        words = assemble("""
            LOAD_IMM R1, 0
            LOAD_IMM R2, 1
            LOOP_START 1000
              ADD_R R1, R1, R2
            LOOP_END
            HALT
        """)
        seq.load_program(words)
        seq.run(max_cycles=200000)
        assert seq.regs[1] == 1000, f"count=1000, R1应=1000, 实际{seq.regs[1]}"

        # 验证最大值(0x3FFF=16383)能正确加载到计数器
        seq2 = Sequencer()
        words2 = assemble("LOOP_START 16383\nNOP\nLOOP_END\nHALT")
        seq2.load_program(words2)
        # 执行LOOP_START后检查R13
        seq2.step()  # LOOP_START
        assert seq2.regs[13] == 16383, f"R13应=16383, 实际{seq2.regs[13]}"

    def test_loop_counter_r13_r14_r15(self):
        """验证R13/R14/R15在各嵌套级别正确递减"""
        from sim.assembler import assemble
        seq = Sequencer()
        words = assemble("""
            LOOP_START 3
              LOOP_START 2
                NOP
              LOOP_END
            LOOP_END
            HALT
        """)
        seq.load_program(words)

        # 执行第一条LOOP_START 3 → R13=3
        seq.step()
        assert seq.regs[13] == 3, f"外层LOOP_START后R13应=3, 实际{seq.regs[13]}"

        # 执行第二条LOOP_START 2 → R14=2
        seq.step()
        assert seq.regs[14] == 2, f"内层LOOP_START后R14应=2, 实际{seq.regs[14]}"

        # 执行NOP
        seq.step()

        # 执行内层LOOP_END → R14从2减到1, 因为1>0所以回跳
        seq.step()
        assert seq.regs[14] == 1, f"内层LOOP_END后R14应=1, 实际{seq.regs[14]}"

        # 继续执行完整个程序
        seq.run(max_cycles=1000)
        assert seq.halted
        # 结束后计数器应归零
        assert seq.regs[13] == 0, f"结束后R13应=0, 实际{seq.regs[13]}"
        assert seq.regs[14] == 0, f"结束后R14应=0, 实际{seq.regs[14]}"


# ============================================================
# Step 1.8: 分支/跳转覆盖
# ============================================================

class TestBranchCoverage:
    """分支/跳转边界覆盖测试"""

    def test_branch_if_all_conditions(self):
        """BRANCH_IF在src1=0(not taken)和src1!=0(taken)两种情况"""
        # Case 1: src1=0, not taken
        seq = Sequencer()
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=0),       # R1=0
            make_word(Opcode.BRANCH_IF, src1=1, imm=2),     # 不跳: R1==0
            make_word(Opcode.LOAD_IMM, dst=2, imm=42),      # 应执行
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq.regs[2] == 42, "R1=0时BRANCH_IF不应跳转"

        # Case 2: src1!=0, taken
        seq2 = Sequencer()
        seq2.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=1),       # R1=1
            make_word(Opcode.BRANCH_IF, src1=1, imm=2),     # 跳: R1!=0
            make_word(Opcode.LOAD_IMM, dst=2, imm=42),      # 应跳过
            make_word(Opcode.HALT),
        ])
        seq2.run()
        assert seq2.regs[2] == 0, "R1!=0时BRANCH_IF应跳转, 跳过LOAD_IMM"

        # Case 3: src1为负数(!=0), taken
        seq3 = Sequencer()
        seq3.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=(-1) & 0x3FFF),  # R1=-1
            make_word(Opcode.BRANCH_IF, src1=1, imm=2),
            make_word(Opcode.LOAD_IMM, dst=2, imm=42),
            make_word(Opcode.HALT),
        ])
        seq3.run()
        assert seq3.regs[2] == 0, "R1=-1(!=0)时BRANCH_IF应跳转"

    def test_branch_target_boundaries(self):
        """PC=0跳转和PC=255(最大)跳转"""
        # Case 1: 从PC=0处执行BRANCH
        seq = Sequencer()
        seq.load_program([
            make_word(Opcode.BRANCH, imm=3),                # PC=0, 跳到PC=3
            make_word(Opcode.LOAD_IMM, dst=1, imm=11),      # PC=1, 跳过
            make_word(Opcode.LOAD_IMM, dst=2, imm=22),      # PC=2, 跳过
            make_word(Opcode.LOAD_IMM, dst=3, imm=33),      # PC=3, 执行
            make_word(Opcode.HALT),                          # PC=4
        ])
        seq.run()
        assert seq.regs[1] == 0, "PC=0跳转: R1不应被设置"
        assert seq.regs[2] == 0, "PC=0跳转: R2不应被设置"
        assert seq.regs[3] == 33, "PC=0跳转: R3应被设置"

        # Case 2: 从PC=IRAM_SIZE-2处执行BRANCH, 跳到wrap around后的位置
        seq2 = Sequencer()
        iram_size = seq2.IRAM_SIZE
        # PC=iram_size-2 → iram_size-2+1+3-1=iram_size+1 → wrap到1
        seq2.iram[iram_size - 2] = make_word(Opcode.BRANCH, imm=3)
        seq2.iram[1] = make_word(Opcode.LOAD_IMM, dst=1, imm=77)
        seq2.iram[2] = make_word(Opcode.HALT)
        seq2.pc = iram_size - 2
        seq2.run(max_cycles=10)
        assert seq2.regs[1] == 77, f"从PC={iram_size-2}跳转后应执行PC=1处指令, R1={seq2.regs[1]}"

    def test_branch_self_loop(self):
        """自跳转(偏移=0), PC不前进, 应被max_cycles检测到"""
        from sim.isa import sign_extend_14
        # BRANCH imm=0: PC += sign_extend(0) - 1 = -1, 即PC回退到自身
        seq = Sequencer()
        seq.load_program([
            make_word(Opcode.BRANCH, imm=0),  # 自跳转: PC=0+1+0-1=0
        ])
        cycles = seq.run(max_cycles=50)
        assert cycles == 50, "自跳转应被max_cycles限制"
        assert not seq.halted, "自跳转不应halt"
        assert seq.pc % 256 == 0, "自跳转PC应停在0"

    def test_branch_negative_offset(self):
        """负偏移回跳"""
        from sim.assembler import assemble
        seq = Sequencer()
        words = assemble("""
            LOAD_IMM R1, 0
            LOAD_IMM R2, 1
            ADD_R R1, R1, R2
            LOAD_IMM R3, 3
            CMP_R R4, R1, R3, 0
            BRANCH_IF R4, -4
            HALT
        """)
        # 流程: R1从0开始, 每次+1, 当R1<3时回跳(offset=-4)
        # R1=0: +1=1, 1<3=true, 回跳
        # R1=1: +1=2, 2<3=true, 回跳
        # R1=2: +1=3, 3<3=false, 不跳 → HALT
        seq.load_program(words)
        seq.run(max_cycles=1000)
        assert seq.halted
        assert seq.regs[1] == 3, f"R1应=3, 实际{seq.regs[1]}"

    def test_branch_wrap_around(self):
        """跳转目标超出IRAM范围时的wrap-around"""
        seq = Sequencer()
        iram_size = seq.IRAM_SIZE
        # 在PC=iram_size-4放BRANCH, 正偏移到超出iram_size
        branch_pc = iram_size - 4
        # PC=branch_pc+1+10-1 = iram_size+6 → wrap到6
        seq.iram[branch_pc] = make_word(Opcode.BRANCH, imm=10)
        seq.iram[6] = make_word(Opcode.LOAD_IMM, dst=1, imm=55)
        seq.iram[7] = make_word(Opcode.HALT)
        seq.pc = branch_pc
        seq.run(max_cycles=10)
        assert seq.regs[1] == 55, f"wrap-around后应执行PC=6, R1={seq.regs[1]}"
        assert seq.halted

        # 负offset wrap-around: 从PC=1跳到大地址
        seq2 = Sequencer()
        iram_size2 = seq2.IRAM_SIZE
        # PC=1, BRANCH imm=-5: PC=1+1+(-5)-1=-4 → -4%iram_size=iram_size-4
        target_pc = iram_size2 - 4
        seq2.iram[1] = make_word(Opcode.BRANCH, imm=(-5) & 0x3FFF)
        seq2.iram[target_pc] = make_word(Opcode.LOAD_IMM, dst=2, imm=88)
        seq2.iram[target_pc + 1] = make_word(Opcode.HALT)
        seq2.pc = 1
        seq2.run(max_cycles=10)
        assert seq2.regs[2] == 88, f"负offset wrap-around应到PC={target_pc}, R2={seq2.regs[2]}"


# ============================================================
# Step 1.9: 寄存器约定验证
# ============================================================

class TestRegisterConventions:
    """寄存器约定验证"""

    def test_r0_always_zero(self):
        """写入R0后读回仍为0 — 多种写入方式"""
        seq = Sequencer()
        # 通过LOAD_IMM写R0
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=0, imm=999),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq._read_reg(0) == 0, "LOAD_IMM写R0后仍应为0"

        # 通过ADD_R写R0
        seq.reset()
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=10),
            make_word(Opcode.LOAD_IMM, dst=2, imm=20),
            make_word(Opcode.ADD_R, dst=0, src1=1, src2=2),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq._read_reg(0) == 0, "ADD_R写R0后仍应为0"

        # 通过MOVE写R0
        seq.reset()
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=42),
            make_word(Opcode.MOVE, dst=0, src1=1),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq._read_reg(0) == 0, "MOVE写R0后仍应为0"

        # 通过_write_reg直接写R0
        seq._write_reg(0, 0xFFFF)
        assert seq._read_reg(0) == 0, "_write_reg写R0后仍应为0"

    def test_r0_as_source_gives_zero(self):
        """R0作为源操作数时提供0"""
        seq = Sequencer()
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=42),
            make_word(Opcode.ADD_R, dst=2, src1=1, src2=0),   # R2 = R1 + R0 = 42 + 0
            make_word(Opcode.SUB_R, dst=3, src1=0, src2=1),   # R3 = R0 - R1 = 0 - 42
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq.regs[2] == 42, f"R1+R0应=42, 实际{seq.regs[2]}"
        assert seq.regs[3] == -42, f"R0-R1应=-42, 实际{seq.regs[3]}"

    def test_r1_pllu_id(self):
        """R1加载pllu_id后在执行中保持不变"""
        seq = Sequencer()
        pllu_id = 37  # 任意PLLU ID
        # 模拟固件加载pllu_id到R1
        seq.regs[1] = pllu_id

        # 执行一系列不涉及R1的指令
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=2, imm=100),
            make_word(Opcode.LOAD_IMM, dst=3, imm=200),
            make_word(Opcode.ADD_R, dst=4, src1=2, src2=3),
            make_word(Opcode.SUB_R, dst=5, src1=3, src2=2),
            make_word(Opcode.NOP),
            make_word(Opcode.NOP),
            make_word(Opcode.HALT),
        ])
        seq.run()

        assert seq.regs[1] == pllu_id, f"R1(pllu_id)应保持{pllu_id}, 实际{seq.regs[1]}"

    def test_r1_pllu_id_survives_loop(self):
        """R1在循环执行中保持不变(循环使用R13-R15, 不影响R1)"""
        from sim.assembler import assemble
        seq = Sequencer()
        seq.regs[1] = 42  # pllu_id

        words = assemble("""
            LOAD_IMM R2, 0
            LOAD_IMM R3, 1
            LOOP_START 10
              ADD_R R2, R2, R3
            LOOP_END
            HALT
        """)
        seq.load_program(words)
        seq.run()

        assert seq.regs[1] == 42, f"R1应在循环后保持42, 实际{seq.regs[1]}"
        assert seq.regs[2] == 10, "循环应正确执行10次"

    def test_r2_position_update(self):
        """R2=current_position, 验证通过MMIO更新后PLLU可见
        在仿真器中, RISC-V通过直接写regs[2]来更新position"""
        seq = Sequencer()

        # 模拟RISC-V写入current_position
        seq.regs[2] = 0  # token 0
        seq.load_program([
            make_word(Opcode.MOVE, dst=3, src1=2),  # R3 = R2 (读取position)
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq.regs[3] == 0, "R2=0(position), R3应=0"

        # 模拟下一个token: RISC-V更新R2
        seq.reset()
        seq.regs[2] = 127  # token 127
        seq.load_program([
            make_word(Opcode.MOVE, dst=4, src1=2),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq.regs[4] == 127, f"R2=127(position), R4应=127, 实际{seq.regs[4]}"

    def test_r2_position_in_computation(self):
        """R2作为position参与地址计算"""
        seq = Sequencer()
        seq.regs[2] = 50  # current_position = 50

        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=3, imm=100),      # base offset
            make_word(Opcode.ADD_R, dst=4, src1=3, src2=2),   # R4 = base + position
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq.regs[4] == 150, f"base(100)+position(50)=150, 实际{seq.regs[4]}"

    def test_r13_r15_loop_counter_isolation(self):
        """R13-R15在循环中使用时与通用寄存器互斥 —
        循环期间R13-R15被占用, 手动写入会干扰循环计数"""
        from sim.assembler import assemble
        seq = Sequencer()

        # 单级循环使用R13
        words = assemble("""
            LOAD_IMM R1, 0
            LOAD_IMM R2, 1
            LOOP_START 5
              ADD_R R1, R1, R2
            LOOP_END
            HALT
        """)
        seq.load_program(words)

        # 执行LOOP_START
        seq.step()  # LOAD_IMM R1
        seq.step()  # LOAD_IMM R2
        seq.step()  # LOOP_START 5 → R13=5

        # 验证R13被设为循环计数
        assert seq.regs[13] == 5, f"LOOP_START后R13应=5, 实际{seq.regs[13]}"

        # 继续执行到完成
        seq.run(max_cycles=1000)
        assert seq.halted
        assert seq.regs[1] == 5, f"循环应执行5次, R1={seq.regs[1]}"

    def test_r13_r14_r15_nested_isolation(self):
        """三级嵌套中R13/R14/R15分别被不同级别占用"""
        from sim.assembler import assemble
        seq = Sequencer()
        words = assemble("""
            LOOP_START 2
              LOOP_START 3
                LOOP_START 4
                  NOP
                LOOP_END
              LOOP_END
            LOOP_END
            HALT
        """)
        seq.load_program(words)

        # 执行三层LOOP_START
        seq.step()  # 外层 LOOP_START 2 → R13=2
        assert seq.regs[13] == 2
        seq.step()  # 中层 LOOP_START 3 → R14=3
        assert seq.regs[14] == 3
        seq.step()  # 内层 LOOP_START 4 → R15=4
        assert seq.regs[15] == 4

        # 确认三个计数器互不干扰
        assert seq.regs[13] == 2, "R13不应被中/内层修改"
        assert seq.regs[14] == 3, "R14不应被内层修改"

        # 执行完整
        seq.run(max_cycles=10000)
        assert seq.halted
        # 全部归零
        assert seq.regs[13] == 0
        assert seq.regs[14] == 0
        assert seq.regs[15] == 0


# ============================================================
# Step 2.6: IRAM 加载路径验证
# ============================================================


class TestIramFullLoadReadback:
    """IRAM 满载加载与逐条读回"""

    def test_iram_full_load_1024(self):
        """加载满 IRAM(1024条) 后逐条读回对比"""
        seq = Sequencer()
        program = []
        for i in range(1024):
            word = make_word(Opcode.LOAD_IMM, dst=(i % 15) + 1, imm=i & 0x3FFF)
            program.append(word)

        seq.load_program(program)

        for i in range(1024):
            expected = make_word(Opcode.LOAD_IMM, dst=(i % 15) + 1, imm=i & 0x3FFF)
            assert seq.iram[i] == expected, \
                f"IRAM[{i}] 期望 {expected:#010x} 实际 {seq.iram[i]:#010x}"

    def test_iram_full_load_unique_patterns(self):
        """用不同指令类型填满 IRAM，确保全部正确保存"""
        seq = Sequencer()
        program = []

        # 前 44 条用不同 opcode (覆盖所有 44 条指令)
        all_opcodes = list(Opcode)
        for i, op in enumerate(all_opcodes):
            try:
                word = make_word(op, dst=1, src1=2, src2=3, imm=i)
                program.append(word)
            except Exception:
                program.append(make_word(Opcode.NOP))

        # 剩余填 NOP + 唯一标记 imm
        while len(program) < 256:
            idx = len(program)
            program.append(make_word(Opcode.LOAD_IMM, dst=1, imm=idx & 0x3FFF))

        seq.load_program(program)

        for i in range(256):
            assert seq.iram[i] == program[i], \
                f"IRAM[{i}] 不匹配"


class TestIramPartialLoad:
    """IRAM 部分加载验证"""

    def test_iram_partial_load_first_n(self):
        """只加载前 N 条，验证后续地址为 0 (NOP)"""
        for n in [1, 10, 50, 100, 200]:
            seq = Sequencer()
            program = [make_word(Opcode.LOAD_IMM, dst=1, imm=i) for i in range(n)]
            seq.load_program(program)

            # 前 N 条应有内容
            for i in range(n):
                assert seq.iram[i] == program[i], \
                    f"N={n}: IRAM[{i}] 应为已加载指令"

            # 后续地址应为 0 (初始值/NOP)
            for i in range(n, 256):
                assert seq.iram[i] == 0, \
                    f"N={n}: IRAM[{i}] 应为 0, 实际 {seq.iram[i]:#x}"

    def test_iram_partial_load_with_base(self):
        """从非零 base 加载，验证 base 前后的内容"""
        seq = Sequencer()
        base = 100
        n = 20
        program = [make_word(Opcode.LOAD_IMM, dst=1, imm=i + 1000) for i in range(n)]
        seq.load_program(program, base=base)

        # base 之前应为 0
        for i in range(base):
            assert seq.iram[i] == 0, \
                f"base={base}: IRAM[{i}] 应为 0"

        # 加载范围内应有内容
        for i in range(n):
            assert seq.iram[base + i] == program[i], \
                f"base={base}: IRAM[{base + i}] 不匹配"

        # 加载范围后应为 0
        for i in range(base + n, 256):
            assert seq.iram[i] == 0, \
                f"base={base}: IRAM[{i}] 应为 0"

    def test_iram_single_instruction_execution(self):
        """只加载 1 条 HALT，验证执行行为"""
        seq = Sequencer()
        seq.load_program([make_word(Opcode.HALT)])
        running = seq.step()
        assert not running
        assert seq.halted
        assert seq.pc == 1

    def test_iram_empty_is_nop(self):
        """空 IRAM (全 0) 执行为 NOP，不 halt"""
        seq = Sequencer()
        # 不加载任何程序, iram 全为 0
        # opcode=0 应为 NOP
        running = seq.step()
        assert running, "NOP (iram[0]=0) 不应导致 halt"
        assert seq.pc == 1


class TestIramFpgaDepth128:
    """IRAM 128 条深度 (FPGA 配置) 边界验证

    hardware_spec.md §14: IRAM_DEPTH ASIC=1024, FPGA=512
    通过子类化模拟 FPGA 配置来验证 512 深度行为。
    """

    def test_fpga_512_full_load(self):
        """FPGA 配置: 512 条满载并读回"""

        class FpgaSequencer(Sequencer):
            IRAM_SIZE = 512

            def __init__(self, **kw):
                super().__init__(**kw)
                self.iram = [0] * self.IRAM_SIZE

        seq = FpgaSequencer()
        assert len(seq.iram) == 512

        program = [make_word(Opcode.LOAD_IMM, dst=1, imm=i & 0x3FFF) for i in range(512)]
        seq.load_program(program)

        for i in range(512):
            assert seq.iram[i] == program[i]

    def test_fpga_512_boundary_instruction(self):
        """FPGA: 最后一条指令 (index=511) 正确执行"""

        class FpgaSequencer(Sequencer):
            IRAM_SIZE = 512

            def __init__(self, **kw):
                super().__init__(**kw)
                self.iram = [0] * self.IRAM_SIZE

        seq = FpgaSequencer()
        seq.iram[510] = make_word(Opcode.LOAD_IMM, dst=1, imm=999)
        seq.iram[511] = make_word(Opcode.HALT)
        seq.pc = 510

        seq.step()  # LOAD_IMM
        assert seq.regs[1] == 999
        seq.step()  # HALT
        assert seq.halted

    def test_fpga_512_overflow_index(self):
        """FPGA: 试图在 index>=512 加载应越界"""

        class FpgaSequencer(Sequencer):
            IRAM_SIZE = 512

            def __init__(self, **kw):
                super().__init__(**kw)
                self.iram = [0] * self.IRAM_SIZE

        seq = FpgaSequencer()
        program_ok = [make_word(Opcode.NOP)] * 512
        seq.load_program(program_ok)

        program_bad = [make_word(Opcode.NOP)] * 513
        with pytest.raises(IndexError):
            seq.load_program(program_bad)

    def test_fpga_512_pc_wrap(self):
        """FPGA: PC 在 512 处 wrap 回 0"""

        class FpgaSequencer(Sequencer):
            IRAM_SIZE = 512

            def __init__(self, **kw):
                super().__init__(**kw)
                self.iram = [0] * self.IRAM_SIZE

        seq = FpgaSequencer()
        seq.iram[0] = make_word(Opcode.LOAD_IMM, dst=1, imm=42)
        seq.iram[1] = make_word(Opcode.HALT)

        seq.pc = 511
        seq.step()  # NOP at 511, PC → 512 → 512 % 512 = 0
        assert seq.pc % seq.IRAM_SIZE == 0, \
            f"PC 应 wrap 到 0, 实际 PC={seq.pc}"

        seq.step()
        assert seq.regs[1] == 42, "wrap 后应执行 iram[0] 的 LOAD_IMM"


class TestIramOverwrite:
    """IRAM 重复加载/覆盖测试"""

    def test_iram_overwrite_full(self):
        """加载程序A后加载程序B，验证B完全覆盖A"""
        seq = Sequencer()

        # 程序 A: 全部 LOAD_IMM dst=1, imm=A_value
        prog_a = [make_word(Opcode.LOAD_IMM, dst=1, imm=100 + i) for i in range(256)]
        seq.load_program(prog_a)

        # 验证程序 A 已加载
        for i in range(256):
            assert seq.iram[i] == prog_a[i]

        # 程序 B: 全部不同的编码
        prog_b = [make_word(Opcode.LOAD_IMM, dst=2, imm=200 + i) for i in range(256)]
        seq.load_program(prog_b)

        # 验证程序 B 完全覆盖 A
        for i in range(256):
            assert seq.iram[i] == prog_b[i], \
                f"IRAM[{i}] 应被程序B覆盖"

    def test_iram_overwrite_partial(self):
        """加载长程序A后加载短程序B，A的尾部应保留"""
        seq = Sequencer()

        # 程序 A: 256 条
        prog_a = [make_word(Opcode.LOAD_IMM, dst=1, imm=i) for i in range(256)]
        seq.load_program(prog_a)

        # 程序 B: 只有 10 条，从 base=0 加载
        prog_b = [make_word(Opcode.LOAD_IMM, dst=2, imm=1000 + i) for i in range(10)]
        seq.load_program(prog_b)

        # 前 10 条被 B 覆盖
        for i in range(10):
            assert seq.iram[i] == prog_b[i], \
                f"IRAM[{i}] 应被程序B覆盖"

        # 后续 246 条仍为程序 A 的内容
        for i in range(10, 256):
            assert seq.iram[i] == prog_a[i], \
                f"IRAM[{i}] 应保留程序A的内容"

    def test_iram_overwrite_with_base_offset(self):
        """程序A base=0, 程序B base=50，验证部分覆盖"""
        seq = Sequencer()

        prog_a = [make_word(Opcode.NOP)] * 100
        for i in range(100):
            prog_a[i] = make_word(Opcode.LOAD_IMM, dst=1, imm=i)
        seq.load_program(prog_a)

        # 程序 B 从 base=50 覆盖 20 条
        prog_b = [make_word(Opcode.LOAD_IMM, dst=3, imm=500 + i) for i in range(20)]
        seq.load_program(prog_b, base=50)

        # 0-49: 仍为程序 A
        for i in range(50):
            assert seq.iram[i] == make_word(Opcode.LOAD_IMM, dst=1, imm=i)

        # 50-69: 被程序 B 覆盖
        for i in range(20):
            assert seq.iram[50 + i] == prog_b[i]

        # 70-99: 仍为程序 A
        for i in range(70, 100):
            assert seq.iram[i] == make_word(Opcode.LOAD_IMM, dst=1, imm=i)

    def test_iram_overwrite_execution(self):
        """覆盖后执行新程序，验证行为正确"""
        seq = Sequencer()

        # 程序 A: R1 = 111, HALT
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=1, imm=111),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq.regs[1] == 111

        # 重置并加载程序 B: R2 = 222, HALT
        seq.reset()
        seq.load_program([
            make_word(Opcode.LOAD_IMM, dst=2, imm=222),
            make_word(Opcode.HALT),
        ])
        seq.run()
        assert seq.regs[2] == 222
        # reset 清除了寄存器，R1 应为 0
        assert seq.regs[1] == 0, \
            "reset 后 R1 应为 0"


class TestIramBoundaryInstruction:
    """最后一条指令 (index=255/127) 正确执行"""

    def test_last_instruction_index_255(self):
        """ASIC: index=255 (最后一条) 放 LOAD_IMM，验证正确执行"""
        seq = Sequencer()
        seq.iram[254] = make_word(Opcode.LOAD_IMM, dst=1, imm=7777)
        seq.iram[255] = make_word(Opcode.HALT)

        seq.pc = 254
        seq.step()  # LOAD_IMM R1, 7777
        assert seq.regs[1] == 7777

        seq.step()  # HALT at index=255
        assert seq.halted
        # PC 在 step() 中先 +1 变为 256, wrap 发生在下一次 step() 入口
        assert seq.pc == 256

    def test_last_instruction_computation(self):
        """最后一条指令是计算指令(ADD_R)，结果正确"""
        seq = Sequencer()
        # 在 252-255 放一段小程序
        seq.iram[252] = make_word(Opcode.LOAD_IMM, dst=1, imm=100)
        seq.iram[253] = make_word(Opcode.LOAD_IMM, dst=2, imm=200)
        seq.iram[254] = make_word(Opcode.ADD_R, dst=3, src1=1, src2=2)
        seq.iram[255] = make_word(Opcode.HALT)

        seq.pc = 252
        seq.run(max_cycles=10)

        assert seq.halted
        assert seq.regs[3] == 300, f"R3 应为 100+200=300, 实际 {seq.regs[3]}"

    def test_last_instruction_is_loop(self):
        """LOOP_END 在 index=255, 循环正确执行"""
        seq = Sequencer()
        # 在高地址放循环: 252=LOAD_IMM R1,0; 253=LOOP_START 3;
        # 254=ADD_R R1,R1,R2; 255=LOOP_END; 然后 PC wrap 到 0 处 HALT
        seq.iram[0] = make_word(Opcode.HALT)
        seq.iram[250] = make_word(Opcode.LOAD_IMM, dst=1, imm=0)
        seq.iram[251] = make_word(Opcode.LOAD_IMM, dst=2, imm=1)
        seq.iram[252] = make_word(Opcode.LOOP_START, imm=3)
        seq.iram[253] = make_word(Opcode.ADD_R, dst=1, src1=1, src2=2)
        seq.iram[254] = make_word(Opcode.LOOP_END)
        seq.iram[255] = make_word(Opcode.HALT)

        seq.pc = 250
        seq.run(max_cycles=100)

        assert seq.halted
        assert seq.regs[1] == 3, f"循环3次, R1应=3, 实际{seq.regs[1]}"

    def test_branch_to_last_instruction(self):
        """从低地址跳转到高地址执行"""
        seq = Sequencer()
        seq.iram[1000] = make_word(Opcode.HALT)

        # 从 PC=0 跳转到 index=1000
        # BRANCH imm: PC = PC + 1 + imm - 1 = PC + imm
        seq.iram[0] = make_word(Opcode.BRANCH, imm=1000)

        seq.run(max_cycles=10)
        assert seq.halted
        # PC 应在执行 HALT 后指向 1001
        assert seq.pc == 1001

    def test_sequential_execution_through_boundary(self):
        """顺序执行穿过 IRAM_SIZE-1→0 边界(wrap)"""
        seq = Sequencer()
        last = seq.IRAM_SIZE - 1
        seq.iram[last] = make_word(Opcode.LOAD_IMM, dst=1, imm=7777)
        seq.iram[0] = make_word(Opcode.HALT)

        seq.pc = last
        seq.step()  # LOAD_IMM at last → PC=IRAM_SIZE→wrap=0
        assert seq.regs[1] == 7777

        seq.step()  # HALT at 0
        assert seq.halted
