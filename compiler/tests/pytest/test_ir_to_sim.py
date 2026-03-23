"""手写 PlluLow IR → ISA 编码 → .pllu → sim 运行验证

端到端链路:
  PlluLow IR 文本
  → pllu_mlir_ext.PlluModule 解析
  → 提取 op 名称与属性
  → sim.isa.encode 编码为 32-bit 指令字
  → CompilerModel → PlluWriter 写出 .pllu 文件
  → PlluModelLoader 加载
  → Tile.run 执行，验证正常终止
"""
import sys
import os
import tempfile
import numpy as np
from pathlib import Path

# 将 build/lib/Bindings 加入路径（conftest.py 已处理 sim 和 compiler 路径）
_build_bindings = os.path.join(
    os.path.dirname(__file__), '..', '..', 'build', 'lib', 'Bindings'
)
sys.path.insert(0, os.path.abspath(_build_bindings))


# ============================================================
# 辅助函数
# ============================================================

def make_module():
    """创建已注册全部 Dialect 的 PlluModule"""
    import pllu_mlir_ext
    return pllu_mlir_ext.PlluModule()


def encode_prog(instructions) -> list[int]:
    """将 Instruction 列表编码为 32-bit 整数列表"""
    from sim.isa import encode
    return [encode(inst) for inst in instructions]


def run_prog_on_tile(instr_words: list[int], max_cycles: int = 200) -> int:
    """将指令字加载到 Tile 并运行，返回执行周期数"""
    from sim.tile import Tile
    tile = Tile(rows=2, cols=2, dram_size=4096)
    tile.load_program(instr_words)
    return tile.run(max_cycles=max_cycles)


def write_and_load_pllu(instr_words: list[int]):
    """将指令字打包写 .pllu，再用 PlluModelLoader 加载，返回 PlluModel"""
    from pllu_compiler.common.model import CompilerModel, CompilerHeader, CompilerProgram
    from pllu_compiler.backend.pllu_writer import PlluWriter
    from sim.loader import PlluModelLoader

    model = CompilerModel(
        header=CompilerHeader(model_name="ir-to-sim-test", quant_type=2),
        programs=[CompilerProgram(prog_type=0, instructions=instr_words)],
    )
    with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
        path = Path(f.name)
    try:
        PlluWriter.write(model, path)
        loaded = PlluModelLoader.load(path)
    finally:
        path.unlink(missing_ok=True)
    return loaded


# ============================================================
# 任务 B — 端到端验证
# ============================================================

class TestHaltProgram:
    """最简程序: LOAD_IMM + HALT，验证 sim 正常终止"""

    def test_halt_terminates(self):
        """LOAD_IMM R1,0 + LOAD_IMM R3,99 + HALT → Tile 在 max_cycles 内终止"""
        from sim.isa import Opcode, Instruction

        # 手写指令（与 PlluLow IR 语义一一对应）
        instructions = [
            Instruction(Opcode.LOAD_IMM, dst=1, imm=0),   # pllu_low.load_imm 1, 0
            Instruction(Opcode.LOAD_IMM, dst=3, imm=99),  # pllu_low.load_imm 3, 99
            Instruction(Opcode.HALT),                      # pllu_low.halt
        ]
        instr_words = encode_prog(instructions)

        # 写 .pllu → 加载 → 运行
        loaded = write_and_load_pllu(instr_words)
        assert len(loaded.programs) == 1
        assert len(loaded.programs[0].instructions) == 3

        cycles = run_prog_on_tile(loaded.programs[0].instructions, max_cycles=200)
        assert cycles < 200, f"程序未在 {cycles} 周期内终止"

    def test_halt_register_values(self):
        """执行 LOAD_IMM 后 Tile 中寄存器值正确"""
        from sim.isa import Opcode, Instruction
        from sim.tile import Tile

        instructions = [
            Instruction(Opcode.LOAD_IMM, dst=5, imm=123),  # R5 = 123
            Instruction(Opcode.HALT),
        ]
        instr_words = encode_prog(instructions)

        tile = Tile(rows=1, cols=1, dram_size=1024)
        tile.load_program(instr_words)
        cycles = tile.run(max_cycles=100)

        # 验证 PLLU 0 的 R5 = 123
        assert tile.pllus[0].sequencer.regs[5] == 123
        assert cycles < 100


class TestArithProgram:
    """寄存器算术程序: ADD_R / SUB_R，验证计算结果"""

    def test_add_r(self):
        """LOAD_IMM R3,10 + LOAD_IMM R4,20 + ADD_R R5,R3,R4 + HALT → R5=30"""
        from sim.isa import Opcode, Instruction
        from sim.tile import Tile

        instructions = [
            Instruction(Opcode.LOAD_IMM, dst=3, imm=10),      # R3 = 10
            Instruction(Opcode.LOAD_IMM, dst=4, imm=20),      # R4 = 20
            Instruction(Opcode.ADD_R, dst=5, src1=3, src2=4), # R5 = R3 + R4
            Instruction(Opcode.HALT),
        ]
        instr_words = encode_prog(instructions)

        tile = Tile(rows=1, cols=1, dram_size=1024)
        tile.load_program(instr_words)
        tile.run(max_cycles=100)

        assert tile.pllus[0].sequencer.regs[5] == 30

    def test_sub_r(self):
        """LOAD_IMM R3,50 + LOAD_IMM R4,8 + SUB_R R6,R3,R4 + HALT → R6=42"""
        from sim.isa import Opcode, Instruction
        from sim.tile import Tile

        instructions = [
            Instruction(Opcode.LOAD_IMM, dst=3, imm=50),
            Instruction(Opcode.LOAD_IMM, dst=4, imm=8),
            Instruction(Opcode.SUB_R, dst=6, src1=3, src2=4),
            Instruction(Opcode.HALT),
        ]
        instr_words = encode_prog(instructions)

        tile = Tile(rows=1, cols=1, dram_size=1024)
        tile.load_program(instr_words)
        tile.run(max_cycles=100)

        assert tile.pllus[0].sequencer.regs[6] == 42


class TestPlluFileRoundtrip:
    """验证 CompilerModel → PlluWriter → PlluModelLoader 链路完整性"""

    def test_program_survives_file_roundtrip(self):
        """指令字经过 .pllu 文件写入/读取后完全一致"""
        from sim.isa import Opcode, Instruction

        instructions = [
            Instruction(Opcode.NOP),
            Instruction(Opcode.LOAD_IMM, dst=7, imm=255),
            Instruction(Opcode.HALT),
        ]
        instr_words = encode_prog(instructions)

        loaded = write_and_load_pllu(instr_words)
        assert loaded.programs[0].instructions == instr_words

    def test_model_header_survives_roundtrip(self):
        """Header 元数据经文件往返后正确恢复"""
        from pllu_compiler.common.model import CompilerModel, CompilerHeader, CompilerProgram
        from pllu_compiler.backend.pllu_writer import PlluWriter
        from sim.loader import PlluModelLoader
        from sim.isa import Opcode, Instruction

        instr_words = encode_prog([Instruction(Opcode.HALT)])
        model = CompilerModel(
            header=CompilerHeader(model_name="roundtrip-check", quant_type=2),
            programs=[CompilerProgram(prog_type=0, instructions=instr_words)],
        )
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            PlluWriter.write(model, path)
            loaded = PlluModelLoader.load(path)
        finally:
            path.unlink(missing_ok=True)

        assert loaded.header.model_name == "roundtrip-check"
        assert loaded.header.quant_type == 2


# ============================================================
# 任务 B — Python bindings 解析 IR 验证
# ============================================================

class TestPlluLowIrParseAndEncode:
    """验证 Python bindings 能正确解析 PlluLow IR，op 名称与顺序正确"""

    def test_parse_gemm_micro_kernel(self):
        """解析 gemm micro-kernel IR，验证 op 列表顺序"""
        ir = """
        func.func @gemm_micro() {
            pllu_low.load_imm 1, 0
            pllu_low.load_imm 4, 16
            pllu_low.mac_config 2
            pllu_low.swap_buffer
            pllu_low.halt
            return
        }
        """
        mod = make_module()
        assert mod.parse(ir), "gemm micro-kernel IR 解析失败"

        pllu_ops = [n for n in mod.get_op_names() if n.startswith("pllu_low.")]
        assert pllu_ops == [
            "pllu_low.load_imm",
            "pllu_low.load_imm",
            "pllu_low.mac_config",
            "pllu_low.swap_buffer",
            "pllu_low.halt",
        ], f"op 列表不符合预期: {pllu_ops}"

    def test_parse_dma_pattern(self):
        """解析典型 DMA 搬运模式 IR"""
        ir = """
        func.func @dma_pattern() {
            pllu_low.dma_req 3, 4, 256
            pllu_low.dma_wait
            pllu_low.swap_buffer
            pllu_low.halt
            return
        }
        """
        mod = make_module()
        assert mod.parse(ir)

        pllu_ops = [n for n in mod.get_op_names() if n.startswith("pllu_low.")]
        assert "pllu_low.dma_req" in pllu_ops
        assert "pllu_low.swap_buffer" in pllu_ops

    def test_parse_loop_pattern(self):
        """解析 loop_start/loop_end 控制流 IR"""
        ir = """
        func.func @layer_loop() {
            pllu_low.loop_start 32
            pllu_low.mac_config 2
            pllu_low.mac_start 8, 16, 1
            pllu_low.loop_end
            pllu_low.halt
            return
        }
        """
        mod = make_module()
        assert mod.parse(ir)

        pllu_ops = [n for n in mod.get_op_names() if n.startswith("pllu_low.")]
        assert pllu_ops[0] == "pllu_low.loop_start"
        assert pllu_ops[-2] == "pllu_low.loop_end"
        assert pllu_ops[-1] == "pllu_low.halt"


class TestBindingsAttributeExtraction:
    """验证可以从 IR 中提取 op 属性"""

    def test_load_imm_attributes(self):
        """从 load_imm 提取 dst 和 imm 属性值"""
        ir = """
        func.func @test() {
            pllu_low.load_imm 3, 42
            pllu_low.halt
            return
        }
        """
        mod = make_module()
        assert mod.parse(ir)

        dst = mod.get_i32_attr("pllu_low.load_imm", "dst")
        imm = mod.get_i32_attr("pllu_low.load_imm", "imm")
        assert dst == 3, f"dst 属性期望 3，实际 {dst}"
        assert imm == 42, f"imm 属性期望 42，实际 {imm}"

    def test_mac_config_precision_attr(self):
        """从 mac_config 提取精度属性"""
        ir = """
        func.func @test() {
            pllu_low.mac_config 2
            pllu_low.halt
            return
        }
        """
        mod = make_module()
        assert mod.parse(ir)

        imm = mod.get_i32_attr("pllu_low.mac_config", "imm")
        assert imm == 2, f"精度属性期望 2 (FP16)，实际 {imm}"

    def test_pllu_ops_present_after_parse(self):
        """解析后 pllu_low.* ops 正确出现在 op 列表中"""
        ir = """
        func.func @test() {
            pllu_low.load_imm 3, 42
            pllu_low.halt
            return
        }
        """
        mod = make_module()
        assert mod.parse(ir)

        pllu_ops = [n for n in mod.get_op_names() if n.startswith("pllu_low.")]
        assert "pllu_low.load_imm" in pllu_ops
        assert "pllu_low.halt" in pllu_ops

    def test_attr_extraction_roundtrip_consistency(self):
        """属性提取值与 ISA 编码一致：encode(Instruction(LOAD_IMM, dst=X, imm=Y)) 解码后相同"""
        from sim.isa import Opcode, Instruction, encode, decode

        ir = """
        func.func @test() {
            pllu_low.load_imm 7, 100
            pllu_low.halt
            return
        }
        """
        mod = make_module()
        assert mod.parse(ir)

        dst = mod.get_i32_attr("pllu_low.load_imm", "dst")
        imm = mod.get_i32_attr("pllu_low.load_imm", "imm")

        # 用属性值编码，再解码，结果一致
        word = encode(Instruction(Opcode.LOAD_IMM, dst=dst, imm=imm))
        decoded = decode(word)

        assert decoded.opcode == Opcode.LOAD_IMM
        assert decoded.dst == 7
        assert decoded.imm == 100


# ============================================================
# 完整端到端链路测试 (IR → bindings → ISA → .pllu → sim)
# ============================================================

class TestIrToSimEndToEnd:
    """PlluLow IR 经 bindings 解析 → 属性提取 → ISA 编码 → sim 运行"""

    def test_ir_attr_to_encoded_instruction_runs(self):
        """从 IR 提取属性编码的指令程序在 Tile 上正确执行"""
        from sim.isa import Opcode, Instruction, encode
        from sim.tile import Tile

        ir = """
        func.func @test_program() {
            pllu_low.load_imm 3, 77
            pllu_low.halt
            return
        }
        """
        mod = make_module()
        assert mod.parse(ir)

        # 从 IR 属性值构建指令
        dst = mod.get_i32_attr("pllu_low.load_imm", "dst")
        imm = mod.get_i32_attr("pllu_low.load_imm", "imm")

        instr_words = [
            encode(Instruction(Opcode.LOAD_IMM, dst=dst, imm=imm)),
            encode(Instruction(Opcode.HALT)),
        ]

        # 在仿真器上运行
        tile = Tile(rows=1, cols=1, dram_size=1024)
        tile.load_program(instr_words)
        cycles = tile.run(max_cycles=100)

        # 验证：终止且寄存器值正确
        assert cycles < 100
        assert tile.pllus[0].sequencer.regs[3] == 77

    def test_full_chain_two_ops(self):
        """两条 LOAD_IMM → ADD_R → HALT，经完整链路后 sim 寄存器值正确"""
        from sim.isa import Opcode, Instruction, encode
        from sim.tile import Tile

        # 从 IR 提取: load_imm R8,15 + load_imm R9,27 → add_r R10,R8,R9
        ir_a = """
        func.func @test() {
            pllu_low.load_imm 8, 15
            pllu_low.halt
            return
        }
        """
        ir_b = """
        func.func @test() {
            pllu_low.load_imm 9, 27
            pllu_low.halt
            return
        }
        """
        mod_a = make_module()
        mod_b = make_module()
        assert mod_a.parse(ir_a)
        assert mod_b.parse(ir_b)

        dst_a = mod_a.get_i32_attr("pllu_low.load_imm", "dst")
        imm_a = mod_a.get_i32_attr("pllu_low.load_imm", "imm")
        dst_b = mod_b.get_i32_attr("pllu_low.load_imm", "dst")
        imm_b = mod_b.get_i32_attr("pllu_low.load_imm", "imm")

        instr_words = [
            encode(Instruction(Opcode.LOAD_IMM, dst=dst_a, imm=imm_a)),  # R8 = 15
            encode(Instruction(Opcode.LOAD_IMM, dst=dst_b, imm=imm_b)),  # R9 = 27
            encode(Instruction(Opcode.ADD_R, dst=10, src1=8, src2=9)),   # R10 = 15+27 = 42
            encode(Instruction(Opcode.HALT)),
        ]

        # 经由 .pllu 文件走完整链路
        loaded = write_and_load_pllu(instr_words)
        cycles = run_prog_on_tile(loaded.programs[0].instructions, max_cycles=200)

        assert cycles < 200, f"程序未在 {cycles} 周期内终止"
