"""GgufImporter 骨架测试

Phase 1 验证：架构名标准化 + 模板生成 + 无效文件报错
"""
import struct
import tempfile
from pathlib import Path

import pytest

from pllu_compiler.frontend.gguf_importer import GgufImporter


class TestNormalizeArch:
    """_normalize_arch: 架构名标准化"""

    def test_llama(self):
        assert GgufImporter._normalize_arch("LlamaForCausalLM") == "llama"

    def test_qwen(self):
        assert GgufImporter._normalize_arch("Qwen2ForCausalLM") == "qwen"

    def test_phi(self):
        assert GgufImporter._normalize_arch("PhiForCausalLM") == "phi"

    def test_mistral(self):
        assert GgufImporter._normalize_arch("MistralForCausalLM") == "mistral"

    def test_mixtral(self):
        assert GgufImporter._normalize_arch("MixtralForCausalLM") == "mixtral"

    def test_unknown_raises(self):
        """不认识的架构名应抛出 ValueError"""
        with pytest.raises(ValueError, match="不支持的架构"):
            GgufImporter._normalize_arch("UnknownForCausalLM")


class TestSelectTemplate:
    """_select_template: 微程序模板生成"""

    def test_template_nonempty(self):
        """模板至少有 1 条指令"""
        instrs = GgufImporter._select_template("llama", 32, 4096)
        assert len(instrs) >= 1

    def test_template_within_iram_limit(self):
        """模板不超过 IRAM 上限 256 条"""
        instrs = GgufImporter._select_template("llama", 32, 4096)
        assert len(instrs) <= 256

    def test_template_all_32bit(self):
        """每条指令是有效的 32-bit 无符号整数"""
        instrs = GgufImporter._select_template("qwen", 28, 2048)
        for instr in instrs:
            assert isinstance(instr, int)
            assert 0 <= instr <= 0xFFFF_FFFF

    def test_template_ends_with_halt(self):
        """模板最后一条指令应为 HALT（opcode=0x24，位于 [31:26]）"""
        instrs = GgufImporter._select_template("llama", 32, 4096)
        last_opcode = (instrs[-1] >> 26) & 0x3F
        assert last_opcode == 0x24, (
            f"最后一条指令 opcode=0x{last_opcode:02x}，期望 0x24 (HALT)"
        )

    def test_template_various_archs(self):
        """不同架构都能生成有效模板"""
        for arch in ("llama", "qwen", "phi", "mistral", "mixtral"):
            instrs = GgufImporter._select_template(arch, 32, 4096)
            assert 1 <= len(instrs) <= 256


class TestInvalidFile:
    """import_model: 非法文件应报错"""

    def test_file_not_exist(self, tmp_path):
        """文件不存在时抛出 ValueError"""
        with pytest.raises(ValueError, match="不存在"):
            GgufImporter.import_model(tmp_path / "nonexistent.gguf")

    def test_wrong_magic(self, tmp_path):
        """magic 不是 GGUF 时抛出 ValueError"""
        bad_file = tmp_path / "bad.gguf"
        # 写入错误 magic（PLLU 而非 GGUF）
        bad_file.write_bytes(b"PLLU" + b"\x00" * 100)
        with pytest.raises(ValueError, match="magic"):
            GgufImporter.import_model(bad_file)

    def test_empty_file(self, tmp_path):
        """空文件（magic 为空）也应报错"""
        empty_file = tmp_path / "empty.gguf"
        empty_file.write_bytes(b"")
        with pytest.raises(ValueError, match="magic"):
            GgufImporter.import_model(empty_file)

    def test_valid_magic_returns_model(self, tmp_path):
        """magic 正确时应返回 CompilerModel（不抛出异常）"""
        from pllu_compiler.common.model import CompilerModel

        gguf_file = tmp_path / "test.gguf"
        # 写入正确 magic + 足够长度的占位数据
        gguf_file.write_bytes(b"GGUF" + b"\x00" * 256)

        model = GgufImporter.import_model(gguf_file)
        assert isinstance(model, CompilerModel)
        # 应有至少 1 个微程序（占位模板）
        assert len(model.programs) >= 1
        # 模型名应来自文件名（不含扩展名）
        assert model.header.model_name == "test"
