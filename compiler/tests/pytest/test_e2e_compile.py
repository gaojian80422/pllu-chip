"""M1 里程碑端到端集成测试

验证完整链路：编译器输出 → .pllu 文件 → sim/loader 加载 → sim/tile 运行 → 结果正确。
每个测试互相独立，使用 tmp_path fixture 避免文件系统污染。
"""
import subprocess
import sys
from pathlib import Path

import numpy as np
import pytest

from pllu_compiler.common.model import (
    CompilerHeader,
    CompilerModel,
    CompilerProgram,
    CompilerWeightBlock,
    CompilerLayerWeights,
)
from pllu_compiler.backend.pllu_writer import PlluWriter
from pllu_compiler.backend.rope_gen import generate_rope_tables
from pllu_compiler.backend.lut_gen import generate_lut_table
from sim.loader import PlluModelLoader
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode


# ============================================================
# Test 1: GEMM 微程序写入后指令序列完全一致
# ============================================================

class TestCompileSimpleGemm:
    """Test 1 — 编译含 GEMM 微程序的 CompilerModel，验证指令序列往返一致"""

    def _make_gemm_instructions(self) -> list[int]:
        """构建与 sim/test/test_gemm.py 相同的 GEMM 微程序指令序列"""
        prog = [
            # 计算 DRAM 偏移: R3 = R1 × 16
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=16)),
            encode(Instruction(Opcode.MUL_R, dst=3, src1=1, src2=4)),
            # DMA DRAM→L1(DMA半区): 权重 128B (8 slots × 16B)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=5, imm=8)),
            # DMA DRAM→L1(DMA半区): 输入 16B
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=8)),
            encode(Instruction(Opcode.ADD_R, dst=6, src1=3, src2=6)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=16)),
            encode(Instruction(Opcode.DMA_REQ, src1=6, src2=7, imm=1)),
            # SWAP_BUFFER: DMA 半区 → 计算半区
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # MAC FP16: weight@L1[0], input@L1[0x100], k=1
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=16)),
            encode(Instruction(Opcode.MAC_START, src1=8, src2=9, imm=1)),
            # SWAP_BUFFER: 计算半区(含 MAC 结果) → DMA 半区
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # DMA L1→DRAM: 结果 16B 写回
            encode(Instruction(Opcode.DMA_REQ, src1=7, src2=6,
                               imm=1 | (0 << 10) | (1 << 12))),
            encode(Instruction(Opcode.HALT)),
        ]
        return prog

    def test_compile_simple_gemm(self, tmp_path):
        """构建 GEMM 微程序 → 打包 CompilerModel → 写 .pllu → 加载 → 指令序列完全一致"""
        instructions = self._make_gemm_instructions()

        # 构建 CompilerModel，含 1 个 FP16 dense_decode 程序
        header = CompilerHeader(
            model_name="gemm_test",
            num_layers=0,          # 本测试不含权重层
            hidden_dim=64,
            num_heads=4,
            num_kv_heads=4,
            head_dim=16,
            ffn_dim=128,
            vocab_size=0,
            quant_type=2,          # FP16
            num_experts=0,
            top_k_experts=0,
            rope_dim=0,            # 无 RoPE
            max_seq_len=0,
        )
        program = CompilerProgram(prog_type=0, instructions=instructions)
        model = CompilerModel(
            header=header,
            programs=[program],
            layers=[],
        )

        # 写入 .pllu 文件
        pllu_path = tmp_path / "gemm_test.pllu"
        PlluWriter.write(model, pllu_path)
        assert pllu_path.exists(), ".pllu 文件应已写出"

        # 通过 sim/loader 加载并验证
        loaded = PlluModelLoader.load(pllu_path)

        assert loaded.header.model_name == "gemm_test"
        assert len(loaded.programs) == 1
        assert loaded.programs[0].prog_type == 0

        # 指令序列必须完全一致（bit-exact）
        assert loaded.programs[0].instructions == instructions, (
            f"指令序列不一致：期望 {len(instructions)} 条，"
            f"实际 {len(loaded.programs[0].instructions)} 条"
        )


# ============================================================
# Test 2: 最简微程序 → Tile 运行 → 在 <100 周期内 HALT
# ============================================================

class TestPlluWriterSimIntegration:
    """Test 2 — 最简 LOAD_IMM+HALT 微程序经 .pllu 往返后，Tile 能在 <100 周期完成"""

    def test_pllu_writer_sim_integration(self, tmp_path):
        """LOAD_IMM R3, 42 + HALT → .pllu → 加载 → Tile.run → 验证 <100 周期"""
        # 构建最简 2 条指令微程序
        instructions = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=42)),
            encode(Instruction(Opcode.HALT)),
        ]

        header = CompilerHeader(
            model_name="halt_test",
            num_layers=0,
            hidden_dim=0,
            num_heads=0,
            num_kv_heads=0,
            head_dim=0,
            ffn_dim=0,
            vocab_size=0,
            quant_type=2,
            num_experts=0,
            top_k_experts=0,
            rope_dim=0,
            max_seq_len=0,
        )
        program = CompilerProgram(prog_type=0, instructions=instructions)
        model = CompilerModel(
            header=header,
            programs=[program],
            layers=[],
        )

        # 写入并加载
        pllu_path = tmp_path / "halt_test.pllu"
        PlluWriter.write(model, pllu_path)
        loaded = PlluModelLoader.load(pllu_path)

        assert len(loaded.programs) == 1
        assert loaded.programs[0].instructions == instructions

        # 加载到 Tile 并运行
        tile = Tile(rows=8, cols=8, dram_size=64 * 1024)
        tile.load_program(loaded.programs[0].instructions)
        cycles = tile.run(max_cycles=1000)

        assert cycles < 100, (
            f"HALT 程序应在 100 周期内完成，实际用了 {cycles} 周期"
        )


# ============================================================
# Test 3: 含 RoPE 表和 LUT 表数据的完整 CompilerModel 往返验证
# ============================================================

class TestE2eWithRopeAndLut:
    """Test 3 — 包含 RoPE cos/sin 表的完整 CompilerModel 写入-加载验证"""

    def test_e2e_with_rope_and_lut(self, tmp_path):
        """生成 RoPE 表 + LUT 表 → 嵌入 CompilerModel → 写 .pllu → 加载验证完整性"""
        # 生成 RoPE 预计算表（小尺寸，加速测试）
        max_seq_len = 32
        head_dim = 16
        rope_dim = 8   # head_dim // 2
        cos_table, sin_table = generate_rope_tables(
            max_seq_len=max_seq_len,
            head_dim=head_dim,
            rope_dim=rope_dim,
        )

        assert cos_table.shape == (max_seq_len, rope_dim)
        assert sin_table.shape == (max_seq_len, rope_dim)
        assert cos_table.dtype == np.float16
        assert sin_table.dtype == np.float16

        # 生成 SiLU LUT 表（验证 lut_gen 可正常生成，不嵌入 .pllu 格式，仅验证可用）
        lut_table, xmin, xmax = generate_lut_table("silu", num_entries=256)
        assert lut_table.shape == (256,)
        assert lut_table.dtype == np.float16
        assert float(xmin) < float(xmax), "xmin 应小于 xmax"

        # 构建含 RoPE 的 CompilerModel（同时含 1 个简单程序）
        instructions = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=7)),
            encode(Instruction(Opcode.HALT)),
        ]
        header = CompilerHeader(
            model_name="rope_lut_test",
            num_layers=0,
            hidden_dim=64,
            num_heads=4,
            num_kv_heads=4,
            head_dim=head_dim,
            ffn_dim=128,
            vocab_size=1024,
            quant_type=2,
            num_experts=0,
            top_k_experts=0,
            rope_dim=rope_dim,
            max_seq_len=max_seq_len,
        )
        model = CompilerModel(
            header=header,
            programs=[CompilerProgram(prog_type=0, instructions=instructions)],
            cos_table=cos_table,
            sin_table=sin_table,
            layers=[],
        )

        # 写入 .pllu 文件
        pllu_path = tmp_path / "rope_lut_test.pllu"
        PlluWriter.write(model, pllu_path)
        assert pllu_path.exists()

        # 加载并验证
        loaded = PlluModelLoader.load(pllu_path)

        # 元数据完整
        assert loaded.header.model_name == "rope_lut_test"
        assert loaded.header.rope_dim == rope_dim
        assert loaded.header.max_seq_len == max_seq_len
        assert loaded.header.head_dim == head_dim
        assert loaded.header.vocab_size == 1024

        # RoPE 表存在且 shape 正确
        assert loaded.cos_table is not None, "cos_table 不应为 None"
        assert loaded.sin_table is not None, "sin_table 不应为 None"
        assert loaded.cos_table.shape == (max_seq_len, rope_dim)
        assert loaded.sin_table.shape == (max_seq_len, rope_dim)

        # RoPE 表数值 bit-exact（FP16 往返无损）
        np.testing.assert_array_equal(
            loaded.cos_table, cos_table,
            err_msg="cos_table 往返后数值不一致",
        )
        np.testing.assert_array_equal(
            loaded.sin_table, sin_table,
            err_msg="sin_table 往返后数值不一致",
        )

        # 微程序也正确加载
        assert len(loaded.programs) == 1
        assert loaded.programs[0].instructions == instructions


# ============================================================
# Test 4: 运行完整编译器测试套件作为验收检查
# ============================================================

class TestAllCompilerTestsPass:
    """Test 4 — 以 subprocess 调用完整编译器测试套件，验证返回码为 0"""

    def test_all_compiler_tests_pass(self):
        """运行 compiler/tests/pytest/ 下所有测试，确保编译器套件全部通过"""
        # 找到编译器测试目录（相对于项目根）
        project_root = Path(__file__).resolve().parents[3]
        compiler_test_dir = project_root / "compiler" / "tests" / "pytest"

        result = subprocess.run(
            [
                sys.executable, "-m", "pytest",
                str(compiler_test_dir),
                "-v", "--tb=short",
                # 排除自身，避免递归触发
                f"--ignore={__file__}",
                # 排除 E2E 模型回归测试（需要 HF 模型 + 长时间推理）
                "-m", "not e2e",
            ],
            capture_output=True,
            text=True,
            cwd=str(project_root),
        )

        # 打印输出，方便调试失败时定位
        if result.returncode != 0:
            print("===== 编译器测试 STDOUT =====")
            print(result.stdout[-3000:] if len(result.stdout) > 3000 else result.stdout)
            print("===== 编译器测试 STDERR =====")
            print(result.stderr[-1000:] if len(result.stderr) > 1000 else result.stderr)

        assert result.returncode == 0, (
            f"编译器测试套件返回码 {result.returncode}，期望 0。"
            f"\n最后输出:\n{result.stdout[-2000:]}"
        )


# ============================================================
# Test 5: sim 回归验证 — ISA encode/decode 往返正确
# ============================================================

class TestSimRegression:
    """Test 5 — 验证 sim.isa 可正常导入，encode/decode 往返正确，确保 sim 未被破坏"""

    def test_isa_import_and_encode_decode(self):
        """验证 sim.isa 可导入，Opcode/Instruction/encode 基本功能正常"""
        from sim.isa import Opcode, Instruction, encode, decode

        # 验证 Opcode 枚举可访问
        assert Opcode.HALT == 0x24
        assert Opcode.LOAD_IMM == 0x01
        assert Opcode.MAC_START == 0x08
        assert Opcode.DMA_REQ == 0x18
        assert Opcode.SWAP_BUFFER == 0x1A

    def test_encode_halt(self):
        """HALT 指令编码往返验证"""
        from sim.isa import Opcode, Instruction, encode, decode

        halt_enc = encode(Instruction(Opcode.HALT))
        assert isinstance(halt_enc, int)
        # HALT opcode 在最高 6 位
        opcode_bits = (halt_enc >> 26) & 0x3F
        assert opcode_bits == Opcode.HALT, (
            f"HALT 编码后 opcode 域应为 0x{Opcode.HALT:02X}，"
            f"实际为 0x{opcode_bits:02X}"
        )

        # decode 往返
        decoded = decode(halt_enc)
        assert decoded.opcode == Opcode.HALT

    def test_encode_load_imm(self):
        """LOAD_IMM 编码往返：dst 和 imm 域正确保存"""
        from sim.isa import Opcode, Instruction, encode, decode

        inst = Instruction(Opcode.LOAD_IMM, dst=5, imm=42)
        encoded = encode(inst)
        decoded = decode(encoded)

        assert decoded.opcode == Opcode.LOAD_IMM
        assert decoded.dst == 5
        assert decoded.imm == 42

    def test_encode_add_r(self):
        """ADD_R 编码往返：dst, src1, src2 域正确保存"""
        from sim.isa import Opcode, Instruction, encode, decode

        inst = Instruction(Opcode.ADD_R, dst=3, src1=1, src2=2)
        encoded = encode(inst)
        decoded = decode(encoded)

        assert decoded.opcode == Opcode.ADD_R
        assert decoded.dst == 3
        assert decoded.src1 == 1
        assert decoded.src2 == 2

    def test_all_opcodes_encode_without_exception(self):
        """42 条指令的所有 opcode 均可正常 encode，无异常"""
        from sim.isa import Opcode, Instruction, encode

        # 跳过哨兵值
        for op in Opcode:
            if op.name == "NUM_OPCODES":
                continue
            # 使用默认参数（全零）构造指令，仅验证不抛异常
            inst = Instruction(op)
            result = encode(inst)
            assert isinstance(result, int), f"{op.name} encode 结果应为 int"


# ============================================================
# Test 6: compile_high_module_to_pllu — Module 入口与文本入口等价
# ============================================================

class TestCompileHighModule:
    def test_module_entry_matches_text_entry(self):
        """Module 入口与文本入口产生完全相同的指令序列"""
        from pllu_compiler.passes.compile_pipeline import (
            compile_high_ir_to_pllu,
            compile_high_module_to_pllu,
        )
        from pllu_compiler.backend.ir_format import simple_high_ir_to_module
        from pllu import register_pllu_dialects
        from mlir.ir import Context
        import tempfile, pathlib

        high_ir = '''func.func @gemm() {
            pllu_high.gemm 1, 64, 64, 2
            pllu_high.halt
            return
        }'''

        with tempfile.TemporaryDirectory() as tmp:
            out_text = pathlib.Path(tmp) / "text.pllu"
            out_module = pathlib.Path(tmp) / "module.pllu"

            model_text = compile_high_ir_to_pllu(high_ir, out_text)

            with Context() as ctx:
                ctx.allow_unregistered_dialects = True
                register_pllu_dialects(ctx)
                high_module = simple_high_ir_to_module(ctx, high_ir)
            model_module = compile_high_module_to_pllu(high_module, out_module)

            assert model_text.programs[0].instructions == model_module.programs[0].instructions
            assert out_text.exists()
            assert out_module.exists()
