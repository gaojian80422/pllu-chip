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

        def reduce_cb(dst_reg, src_addr, op, length):
            calls.append((dst_reg, src_addr, op, length))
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
        assert calls[0] == (3, 10 * 16, 3, 5)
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
