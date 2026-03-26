"""ISA 编码器测试 + 完整编译管线测试

覆盖：
  - 单条指令编码（halt, load_imm, mac_start 等）
  - 多条指令编码→解码往返一致性
  - 完整管线：PlluHigh IR → .pllu → sim 加载运行
"""
import sys
import os
import tempfile
import pytest
from pathlib import Path

# conftest.py 已将 sim 和 compiler/python 加入 sys.path


# ============================================================
# TestIsaEncoder — 单元测试
# ============================================================

class TestIsaEncoder:
    """encode_pllu_low_ir 的单元测试"""

    def test_encode_halt(self):
        """单条 HALT 指令编码"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import Opcode

        ir = 'func.func @t() { pllu_low.halt return }'
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 1
        # HALT opcode = 0x24，其余字段为 0 → (0x24 << 26) = 0x90000000
        assert (codes[0] >> 26) == Opcode.HALT

    def test_encode_nop(self):
        """单条 NOP 指令编码"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import Opcode

        ir = 'func.func @t() { pllu_low.nop return }'
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 1
        assert (codes[0] >> 26) == Opcode.NOP

    def test_encode_load_imm(self):
        """LOAD_IMM R3, 42 — 验证 dst 和 imm 字段"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode

        ir = 'func.func @t() { pllu_low.load_imm 3, 42 pllu_low.halt return }'
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 2
        inst = decode(codes[0])
        assert inst.dst == 3
        assert inst.imm == 42

    def test_encode_mac_start(self):
        """MAC_START src1=8, src2=9, imm=64 — 寄存器号 0-15，imm 为 K 维度"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        # src2 必须是合法寄存器号（0-15），imm 存 K 维度
        ir = 'func.func @t() { pllu_low.mac_start 8, 9, 64 pllu_low.halt return }'
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.MAC_START
        assert inst.src1 == 8
        assert inst.src2 == 9
        assert inst.imm == 64

    def test_encode_mac_config(self):
        """MAC_CONFIG imm=2（FP16 精度）"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
    pllu_low.mac_config 2
    return
}'''
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 1
        inst = decode(codes[0])
        assert inst.opcode == Opcode.MAC_CONFIG
        assert inst.imm == 2

    def test_encode_vec_op(self):
        """VEC_OP dst=5, src1=3, src2=4, imm=0（ADD）"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = 'func.func @t() { pllu_low.vec_op 5, 3, 4, 0 return }'
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.VEC_OP
        assert inst.dst == 5
        assert inst.src1 == 3
        assert inst.src2 == 4
        assert inst.imm == 0

    def test_encode_add_r(self):
        """ADD_R dst=5, src1=3, src2=4"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
    pllu_low.add_r 5, 3, 4
    return
}'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.ADD_R
        assert inst.dst == 5
        assert inst.src1 == 3
        assert inst.src2 == 4

    def test_encode_barrier(self):
        """BARRIER imm=0"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = 'func.func @t() { pllu_low.barrier 0 return }'
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.BARRIER
        assert inst.imm == 0

    def test_encode_swap_buffer(self):
        """SWAP_BUFFER 无操作数"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = 'func.func @t() { pllu_low.swap_buffer return }'
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 1
        inst = decode(codes[0])
        assert inst.opcode == Opcode.SWAP_BUFFER

    def test_encode_dma_req(self):
        """DMA_REQ src1=3, src2=4, imm=256"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
    pllu_low.dma_req 3, 4, 256
    return
}'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.DMA_REQ
        assert inst.src1 == 3
        assert inst.src2 == 4
        assert inst.imm == 256

    def test_encode_loop_start_end(self):
        """LOOP_START 32 + LOOP_END"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
            pllu_low.loop_start 32
            pllu_low.loop_end
            return
        }'''
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 2
        assert decode(codes[0]).opcode == Opcode.LOOP_START
        assert decode(codes[0]).imm == 32
        assert decode(codes[1]).opcode == Opcode.LOOP_END

    def test_encode_full_sequence(self):
        """完整指令序列编码→解码往返"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @gemm() {
            pllu_low.load_imm 1, 0
            pllu_low.mac_config 2
            pllu_low.load_imm 8, 0
            pllu_low.load_imm 9, 16
            pllu_low.mac_start 8, 9, 1
            pllu_low.swap_buffer
            pllu_low.halt
            return
        }'''
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 7
        opcodes = [decode(c).opcode for c in codes]
        assert opcodes == [
            Opcode.LOAD_IMM, Opcode.MAC_CONFIG,
            Opcode.LOAD_IMM, Opcode.LOAD_IMM,
            Opcode.MAC_START, Opcode.SWAP_BUFFER, Opcode.HALT,
        ]

    def test_encode_multiple_load_imm_distinct(self):
        """多条同名 op 各自参数正确（不相互混淆）"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode

        ir = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.load_imm 4, 20
            pllu_low.load_imm 5, 30
            pllu_low.halt
            return
        }'''
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 4

        inst0 = decode(codes[0])
        assert inst0.dst == 3 and inst0.imm == 10

        inst1 = decode(codes[1])
        assert inst1.dst == 4 and inst1.imm == 20

        inst2 = decode(codes[2])
        assert inst2.dst == 5 and inst2.imm == 30

    def test_encode_reduce_op(self):
        """REDUCE_OP dst=6, src1=5, imm=65 (sum, length=8)"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        # imm = 0 | (8 << 3) = 64，但 lowering.py 用的是 _encode_reduce_imm("sum", 8) = 0|(8<<3)=64
        ir = '''func.func @t() {
    pllu_low.reduce_op 6, 5, 64
    return
}'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.REDUCE_OP
        assert inst.dst == 6
        assert inst.src1 == 5
        assert inst.imm == 64

    def test_encode_lut_exec(self):
        """LUT_EXEC dst=10, src1=5, imm=8"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
    pllu_low.lut_exec 10, 5, 8
    return
}'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.LUT_EXEC
        assert inst.dst == 10
        assert inst.src1 == 5
        assert inst.imm == 8

    def test_encode_store_l1(self):
        """STORE_L1 src2=6, src1=3, imm=8（src2 是被存储的寄存器）"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
    pllu_low.store_l1 6, 3, 8
    return
}'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.STORE_L1
        assert inst.src2 == 6
        assert inst.src1 == 3
        assert inst.imm == 8

    def test_encode_empty_function(self):
        """空 func 体返回空列表"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ir = 'func.func @t() { return }'
        codes = encode_pllu_low_ir(ir)
        assert codes == []

    def test_encode_load_l1_r(self):
        """LOAD_L1_R dst=5, src1=3, src2=7"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
            pllu_low.load_l1_r 5, 3, 7
            return
        }'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.LOAD_L1_R
        assert inst.dst == 5 and inst.src1 == 3 and inst.src2 == 7

    def test_encode_store_l1_r(self):
        """STORE_L1_R dst=5, src1=3, src2=7"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
            pllu_low.store_l1_r 5, 3, 7
            return
        }'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.STORE_L1_R
        assert inst.dst == 5 and inst.src1 == 3 and inst.src2 == 7

    def test_encode_load_imm16(self):
        """LOAD_IMM16 dst=5, imm16=0xABCD — 验证 imm16 特殊编码"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
            pllu_low.load_imm16 5, 43981
            return
        }'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.LOAD_IMM16
        assert inst.dst == 5
        assert inst.imm16 == 0xABCD

    def test_encode_overlay_load(self):
        """OVERLAY_LOAD imm=3"""
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
        from sim.isa import decode, Opcode

        ir = '''func.func @t() {
            pllu_low.overlay_load 3
            return
        }'''
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.OVERLAY_LOAD
        assert inst.imm == 3

    def test_encode_load_imm16_module(self):
        """LOAD_IMM16 Module 编码 — imm16 属性正确处理"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode
        from mlir.ir import Context, Module

        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = Module.parse('''
            func.func @t() {
                "pllu_low.load_imm16"() {dst = 5 : i32, imm16 = 43981 : i32} : () -> ()
                return
            }
        ''', ctx)
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.LOAD_IMM16
        assert inst.dst == 5
        assert inst.imm16 == 0xABCD


# ============================================================
# TestCompilePipeline — 完整管线测试
# ============================================================

class TestCompilePipeline:
    """PlluHigh IR → .pllu 文件完整管线"""

    def test_high_to_pllu_file(self):
        """PlluHigh IR → .pllu 文件完整管线，文件可加载"""
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu
        from sim.loader import PlluModelLoader

        high_ir = '''func.func @test() {
            pllu_high.swap_buffer
            pllu_high.barrier 0
            return
        }'''
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            model = compile_high_ir_to_pllu(high_ir, path)
            # 编译结果含有指令
            assert len(model.programs[0].instructions) > 0
            # .pllu 文件可以被 loader 加载
            loaded = PlluModelLoader.load(path)
            assert len(loaded.programs) == 1
            assert len(loaded.programs[0].instructions) == len(model.programs[0].instructions)
        finally:
            path.unlink(missing_ok=True)

    def test_low_ir_to_pllu_file(self):
        """PlluLow IR 直接 → .pllu 文件（跳过 lowering）"""
        from pllu_compiler.passes.compile_pipeline import compile_low_ir_to_pllu
        from sim.loader import PlluModelLoader

        low_ir = '''func.func @test() {
            pllu_low.load_imm 3, 99
            pllu_low.halt
            return
        }'''
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            model = compile_low_ir_to_pllu(low_ir, path)
            assert len(model.programs[0].instructions) == 2
            loaded = PlluModelLoader.load(path)
            assert loaded.programs[0].instructions == model.programs[0].instructions
        finally:
            path.unlink(missing_ok=True)

    def test_model_name_in_header(self):
        """model_name 正确写入 .pllu header"""
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu
        from sim.loader import PlluModelLoader

        high_ir = 'func.func @t() { pllu_high.swap_buffer return }'
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            compile_high_ir_to_pllu(high_ir, path, model_name="my_model")
            loaded = PlluModelLoader.load(path)
            assert loaded.header.model_name == "my_model"
        finally:
            path.unlink(missing_ok=True)

    def test_high_to_sim_run(self):
        """PlluHigh IR → .pllu → sim Tile 运行正常终止"""
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu
        from sim.loader import PlluModelLoader
        from sim.tile import Tile

        # 含 halt 的简单程序（swap_buffer + halt）
        high_ir = '''func.func @test() {
            pllu_high.swap_buffer
            pllu_high.halt
            return
        }'''
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            compile_high_ir_to_pllu(high_ir, path)
            loaded = PlluModelLoader.load(path)
            tile = Tile(rows=2, cols=2, dram_size=1024)
            tile.load_program(loaded.programs[0].instructions)
            cycles = tile.run(max_cycles=1000)
            assert cycles < 1000, f"程序未在 max_cycles 内终止，实际: {cycles}"
        finally:
            path.unlink(missing_ok=True)

    def test_gemm_pipeline(self):
        """gemm PlluHigh → lowering → encode → 指令数正确"""
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        high_ir = '''func.func @gemm() {
            pllu_high.gemm 1, 64, 64, 2
            return
        }'''
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            model = compile_high_ir_to_pllu(high_ir, path)
            # gemm 展开为 mac_config + load_imm + load_imm + mac_start = 4条
            assert len(model.programs[0].instructions) == 4
        finally:
            path.unlink(missing_ok=True)

    def test_roundtrip_instruction_integrity(self):
        """指令经 .pllu 文件往返后完全一致"""
        from pllu_compiler.passes.compile_pipeline import compile_low_ir_to_pllu
        from sim.loader import PlluModelLoader
        from sim.isa import decode, Opcode

        low_ir = '''func.func @arith() {
            pllu_low.load_imm 3, 10
            pllu_low.load_imm 4, 20
            pllu_low.add_r 5, 3, 4
            pllu_low.halt
            return
        }'''
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            model = compile_low_ir_to_pllu(low_ir, path)
            loaded = PlluModelLoader.load(path)

            # 验证指令数一致
            assert len(loaded.programs[0].instructions) == 4

            # 验证每条指令 opcode 正确
            words = loaded.programs[0].instructions
            assert decode(words[0]).opcode == Opcode.LOAD_IMM
            assert decode(words[1]).opcode == Opcode.LOAD_IMM
            assert decode(words[2]).opcode == Opcode.ADD_R
            assert decode(words[3]).opcode == Opcode.HALT
        finally:
            path.unlink(missing_ok=True)

    def test_arith_sim_result(self):
        """编译后 sim 执行 ADD_R，寄存器值正确"""
        from pllu_compiler.passes.compile_pipeline import compile_low_ir_to_pllu
        from sim.tile import Tile

        low_ir = '''func.func @arith() {
            pllu_low.load_imm 3, 15
            pllu_low.load_imm 4, 27
            pllu_low.add_r 5, 3, 4
            pllu_low.halt
            return
        }'''
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            model = compile_low_ir_to_pllu(low_ir, path)
            tile = Tile(rows=1, cols=1, dram_size=1024)
            tile.load_program(model.programs[0].instructions)
            tile.run(max_cycles=100)
            # R5 = R3 + R4 = 15 + 27 = 42
            assert tile.pllus[0].sequencer.regs[5] == 42
        finally:
            path.unlink(missing_ok=True)


# ============================================================
# TestModuleEncoder — Module 对象编码测试
# ============================================================

class TestModuleEncoder:
    """encode_module 的单元测试（MLIR Module → 32-bit 机器码）"""

    def _parse(self, ir_text):
        """解析通用汇编格式 IR 为 Module"""
        from mlir.ir import Context, Module
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        return Module.parse(ir_text, ctx)

    def test_encode_halt_module(self):
        """单条 HALT → opcode 正确"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        assert len(codes) == 1
        assert (codes[0] >> 26) == Opcode.HALT

    def test_encode_load_imm_module(self):
        """LOAD_IMM — dst 和 imm 字段正确"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 42 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        assert len(codes) == 2
        inst = decode(codes[0])
        assert inst.dst == 3
        assert inst.imm == 42

    def test_encode_mac_start_module(self):
        """MAC_START — src1/src2/imm 三字段"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.mac_start"() {src1 = 8 : i32, src2 = 9 : i32, imm = 64 : i32} : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.MAC_START
        assert inst.src1 == 8
        assert inst.src2 == 9
        assert inst.imm == 64

    def test_encode_store_l1_module(self):
        """STORE_L1 — src2 在第一位（特殊字段顺序）"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.store_l1"() {src2 = 6 : i32, src1 = 3 : i32, imm = 8 : i32} : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.STORE_L1
        assert inst.src2 == 6
        assert inst.src1 == 3
        assert inst.imm == 8

    def test_encode_sequence_module(self):
        """多指令序列编码 → 解码往返一致"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @gemm() {
                "pllu_low.mac_config"() {imm = 2 : i32} : () -> ()
                "pllu_low.load_imm"() {dst = 8 : i32, imm = 0 : i32} : () -> ()
                "pllu_low.load_imm"() {dst = 9 : i32, imm = 16 : i32} : () -> ()
                "pllu_low.mac_start"() {src1 = 8 : i32, src2 = 9 : i32, imm = 1 : i32} : () -> ()
                "pllu_low.swap_buffer"() : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        assert len(codes) == 6
        opcodes = [decode(c).opcode for c in codes]
        assert opcodes == [
            Opcode.MAC_CONFIG, Opcode.LOAD_IMM, Opcode.LOAD_IMM,
            Opcode.MAC_START, Opcode.SWAP_BUFFER, Opcode.HALT,
        ]

    def test_encode_no_attr_ops_module(self):
        """无属性 op（nop/halt/swap_buffer/dma_wait/loop_end）编码正确"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.nop"() : () -> ()
                "pllu_low.swap_buffer"() : () -> ()
                "pllu_low.dma_wait"() : () -> ()
                "pllu_low.loop_end"() : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        assert len(codes) == 5
        opcodes = [decode(c).opcode for c in codes]
        assert opcodes == [
            Opcode.NOP, Opcode.SWAP_BUFFER, Opcode.DMA_WAIT,
            Opcode.LOOP_END, Opcode.HALT,
        ]

    def test_encode_vec_op_4_fields_module(self):
        """VEC_OP — 4 字段 op（dst/src1/src2/imm）"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.vec_op"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32, imm = 0 : i32} : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.VEC_OP
        assert inst.dst == 5
        assert inst.src1 == 3
        assert inst.src2 == 4
        assert inst.imm == 0

    def test_encode_load_l1_v_naming_fix(self):
        """LOAD_L1_V — 验证命名修复后编码正确"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_l1_v"() {dst = 3 : i32, src1 = 5 : i32} : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.LOAD_L1_V
        assert inst.dst == 3
        assert inst.src1 == 5

    def test_encode_module_matches_text_encoder(self):
        """Module 编码结果与文本编码结果一致"""
        from pllu_compiler.backend.isa_encoder import encode_module, encode_pllu_low_ir

        simple_ir = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.load_imm 4, 20
            pllu_low.add_r 5, 3, 4
            pllu_low.halt
            return
        }'''
        text_codes = encode_pllu_low_ir(simple_ir)

        generic_ir = '''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.load_imm"() {dst = 4 : i32, imm = 20 : i32} : () -> ()
                "pllu_low.add_r"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        '''
        mod = self._parse(generic_ir)
        module_codes = encode_module(mod)

        assert text_codes == module_codes
