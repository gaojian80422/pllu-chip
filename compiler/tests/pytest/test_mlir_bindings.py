"""
测试 PLLU MLIR Python bindings (pllu_mlir_ext)
覆盖：导入、PlluLow 解析、PlluHigh 解析、op 名称遍历、属性读取、往返一致性
"""
import sys
import os
import pytest

# 将 build/lib/Bindings 加入 Python 路径，以找到编译好的 .so
_build_bindings = os.path.join(
    os.path.dirname(__file__), '..', '..', 'build', 'lib', 'Bindings'
)
sys.path.insert(0, os.path.abspath(_build_bindings))


# ============================================================
# 辅助函数
# ============================================================

def make_module():
    """创建一个 PlluModule 实例（会自动注册所有 Dialect）"""
    import pllu_mlir_ext
    return pllu_mlir_ext.PlluModule()


# ============================================================
# 基础功能测试
# ============================================================

class TestImportAndInit:
    def test_import(self):
        """模块可以正常导入"""
        import pllu_mlir_ext
        assert pllu_mlir_ext is not None

    def test_version(self):
        """模块包含版本信息"""
        import pllu_mlir_ext
        assert hasattr(pllu_mlir_ext, '__version__')
        assert pllu_mlir_ext.__version__ == "0.1.0"

    def test_dialects_attr(self):
        """模块声明了支持的 dialect 列表"""
        import pllu_mlir_ext
        dialects = pllu_mlir_ext.__dialects__
        assert "pllu_low" in dialects
        assert "pllu_high" in dialects

    def test_create_module(self):
        """可以创建 PlluModule 实例"""
        mod = make_module()
        assert mod is not None

    def test_empty_module_not_valid(self):
        """未解析时 Module 无效"""
        mod = make_module()
        assert not mod.is_valid()

    def test_empty_to_string(self):
        """未解析时 to_string 返回空字符串"""
        mod = make_module()
        assert mod.to_string() == ""

    def test_empty_op_count(self):
        """未解析时 op count 为 0"""
        mod = make_module()
        assert mod.get_op_count() == 0


# ============================================================
# PlluLow Dialect 解析测试
# ============================================================

class TestPlluLowParsing:
    def test_parse_basic_ops(self):
        """解析包含 nop/load_imm/halt 的 PlluLow IR"""
        mod = make_module()
        ok = mod.parse("""
            func.func @test() {
                pllu_low.nop
                pllu_low.load_imm 1, 42
                pllu_low.halt
                return
            }
        """)
        assert ok, "PlluLow 基础 IR 解析失败"
        assert mod.is_valid()

    def test_to_string_contains_ops(self):
        """序列化后的字符串包含正确的 op 名称"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_low.nop
                pllu_low.halt
                return
            }
        """)
        text = mod.to_string()
        assert "pllu_low.nop" in text
        assert "pllu_low.halt" in text

    def test_parse_data_move_ops(self):
        """解析数据移动类 op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @data_move() {
                pllu_low.load_imm 3, 100
                pllu_low.load_l1 5, 3, 4
                pllu_low.store_l1 6, 3, 8
                pllu_low.swap_buffer
                pllu_low.dma_wait
                pllu_low.halt
                return
            }
        """)
        assert ok, "数据移动 op 解析失败"

    def test_parse_arithmetic_ops(self):
        """解析寄存器算术 op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @arith() {
                pllu_low.load_imm 3, 10
                pllu_low.load_imm 4, 20
                pllu_low.add_r 5, 3, 4
                pllu_low.sub_r 6, 5, 3
                pllu_low.mul_r 7, 3, 4
                pllu_low.and_r 8, 3, 4
                pllu_low.or_r 9, 3, 4
                pllu_low.halt
                return
            }
        """)
        assert ok, "算术 op 解析失败"

    def test_parse_mac_ops(self):
        """解析 MAC 计算触发 op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @mac_test() {
                pllu_low.mac_config 2
                pllu_low.mac_start 8, 16, 1
                pllu_low.wait_done 1
                pllu_low.swap_buffer
                pllu_low.halt
                return
            }
        """)
        assert ok, "MAC op 解析失败"

    def test_parse_control_flow_ops(self):
        """解析控制流 op（loop/branch）"""
        mod = make_module()
        ok = mod.parse("""
            func.func @loop_test() {
                pllu_low.loop_start 32
                pllu_low.load_imm 3, 1
                pllu_low.loop_end
                pllu_low.halt
                return
            }
        """)
        assert ok, "控制流 op 解析失败"

    def test_parse_sync_ops(self):
        """解析同步 op（barrier/wait_msg）"""
        mod = make_module()
        ok = mod.parse("""
            func.func @sync_test() {
                pllu_low.barrier 0
                pllu_low.wait_msg 0
                pllu_low.wait_done 15
                pllu_low.halt
                return
            }
        """)
        assert ok, "同步 op 解析失败"

    def test_parse_dma_ops(self):
        """解析 DMA op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @dma_test() {
                pllu_low.dma_req 3, 4, 256
                pllu_low.dma_wait
                pllu_low.halt
                return
            }
        """)
        assert ok, "DMA op 解析失败"

    def test_parse_vec_op(self):
        """解析向量 ALU op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @vec_test() {
                pllu_low.vec_op 0, 1, 2, 3
                pllu_low.halt
                return
            }
        """)
        assert ok, "向量 ALU op 解析失败"

    def test_parse_invalid_ir_returns_false(self):
        """解析非法 IR 应返回 False"""
        mod = make_module()
        ok = mod.parse("this is not valid mlir")
        assert not ok, "非法 IR 应该解析失败"

    def test_parse_invalid_does_not_crash(self):
        """解析失败后对象仍然可以正常使用"""
        mod = make_module()
        mod.parse("invalid IR here")
        # 下面这些调用不应该 crash
        assert mod.to_string() == ""
        assert mod.get_op_count() == 0
        assert mod.get_op_names() == []


# ============================================================
# PlluHigh Dialect 解析测试
# ============================================================

class TestPlluHighParsing:
    def test_parse_softmax_swap_buffer(self):
        """解析 PlluHigh softmax 和 swap_buffer"""
        mod = make_module()
        ok = mod.parse("""
            func.func @high_test() {
                pllu_high.softmax
                pllu_high.swap_buffer
                return
            }
        """)
        assert ok, "PlluHigh softmax/swap_buffer 解析失败"

    def test_parse_activation(self):
        """解析 activation op（携带 StrAttr）"""
        mod = make_module()
        ok = mod.parse("""
            func.func @act_test() {
                pllu_high.activation "silu"
                return
            }
        """)
        assert ok, "activation op 解析失败"

    def test_parse_gemm(self):
        """解析 gemm op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @gemm_test() {
                pllu_high.gemm 1, 4096, 4096, 0
                return
            }
        """)
        assert ok, "gemm op 解析失败"

    def test_parse_attention(self):
        """解析 attention op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @attn_test() {
                pllu_high.attention 32, 8, 128, 2048, 0
                return
            }
        """)
        assert ok, "attention op 解析失败"

    def test_parse_ffn(self):
        """解析 ffn op（含 StrAttr activation）"""
        mod = make_module()
        ok = mod.parse("""
            func.func @ffn_test() {
                pllu_high.ffn 11008, "silu", 1
                return
            }
        """)
        assert ok, "ffn op 解析失败"

    def test_parse_layer_norm(self):
        """解析 layer_norm op（含 F32Attr）"""
        mod = make_module()
        ok = mod.parse("""
            func.func @ln_test() {
                pllu_high.layer_norm 4096, 1.0e-05, 64, 0
                return
            }
        """)
        assert ok, "layer_norm op 解析失败"

    def test_parse_rms_norm(self):
        """解析 rms_norm op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @rn_test() {
                pllu_high.rms_norm 4096, 1.0e-06, 64
                return
            }
        """)
        assert ok, "rms_norm op 解析失败"

    def test_parse_barrier(self):
        """解析 barrier op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @barrier_test() {
                pllu_high.barrier 0
                return
            }
        """)
        assert ok, "PlluHigh barrier op 解析失败"

    def test_parse_layer_loop(self):
        """解析 layer_loop op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @layer_test() {
                pllu_high.layer_loop 32
                return
            }
        """)
        assert ok, "layer_loop op 解析失败"

    def test_parse_dma_load_store(self):
        """解析 dma_load/dma_store op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @dma_test() {
                pllu_high.dma_load 0, 0
                pllu_high.dma_store 0, 0
                return
            }
        """)
        assert ok, "dma_load/dma_store op 解析失败"

    def test_parse_quantize(self):
        """解析 quantize op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @quant_test() {
                pllu_high.quantize "w4a4", "per_channel"
                return
            }
        """)
        assert ok, "quantize op 解析失败"

    def test_parse_reduce_topk(self):
        """解析 reduce 和 topk op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @reduce_test() {
                pllu_high.reduce "sum", 8
                pllu_high.topk 4
                return
            }
        """)
        assert ok, "reduce/topk op 解析失败"

    def test_parse_elementwise_rope(self):
        """解析 elementwise 和 rope op"""
        mod = make_module()
        ok = mod.parse("""
            func.func @elem_test() {
                pllu_high.elementwise "add"
                pllu_high.rope 128, 128
                return
            }
        """)
        assert ok, "elementwise/rope op 解析失败"


# ============================================================
# Op 名称遍历测试
# ============================================================

class TestGetOpNames:
    def test_get_op_names_basic(self):
        """get_op_names 返回正确的 op 名称"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_high.softmax
                pllu_high.activation "silu"
                pllu_high.swap_buffer
                return
            }
        """)
        names = mod.get_op_names()
        assert "pllu_high.softmax" in names
        assert "pllu_high.activation" in names
        assert "pllu_high.swap_buffer" in names

    def test_get_op_names_includes_builtin(self):
        """op 名称列表包含 builtin/func op"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_low.nop
                pllu_low.halt
                return
            }
        """)
        names = mod.get_op_names()
        # 应包含 func.func 和 func.return
        assert any("func" in n for n in names)

    def test_get_pllu_low_ops_count(self):
        """PlluLow 指令数量正确"""
        mod = make_module()
        mod.parse("""
            func.func @gemm_test() {
                pllu_low.mac_config 2
                pllu_low.mac_start 8, 16, 1
                pllu_low.swap_buffer
                pllu_low.halt
                return
            }
        """)
        names = mod.get_op_names()
        pllu_ops = [n for n in names if n.startswith("pllu_low.")]
        assert len(pllu_ops) == 4

    def test_get_op_count(self):
        """get_op_count 返回正确数量"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_low.nop
                pllu_low.halt
                return
            }
        """)
        # 包含 builtin.module + func.func + nop + halt + return = 5
        count = mod.get_op_count()
        assert count >= 4  # 至少有 nop + halt + return + func.func

    def test_get_dialect_op_names_pllu_low(self):
        """get_dialect_op_names 过滤出 pllu_low 下的 op（去重）"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_low.nop
                pllu_low.nop
                pllu_low.halt
                return
            }
        """)
        names = mod.get_dialect_op_names("pllu_low")
        # 两次 nop 只计一次（去重）
        assert names.count("pllu_low.nop") == 1
        assert "pllu_low.halt" in names

    def test_get_dialect_op_names_pllu_high(self):
        """get_dialect_op_names 过滤出 pllu_high 下的 op"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_high.softmax
                pllu_high.barrier 0
                return
            }
        """)
        names = mod.get_dialect_op_names("pllu_high")
        assert "pllu_high.softmax" in names
        assert "pllu_high.barrier" in names
        # func op 不应出现在 pllu_high 过滤结果中
        assert not any(n.startswith("func.") for n in names)


# ============================================================
# 属性读取测试
# ============================================================

class TestGetAttributes:
    def test_get_i32_attr_load_imm(self):
        """读取 load_imm 的 I32 属性"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_low.load_imm 3, 42
                pllu_low.halt
                return
            }
        """)
        dst = mod.get_i32_attr("pllu_low.load_imm", "dst")
        imm = mod.get_i32_attr("pllu_low.load_imm", "imm")
        assert dst == 3
        assert imm == 42

    def test_get_i32_attr_mac_config(self):
        """读取 mac_config 的精度配置属性"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_low.mac_config 2
                pllu_low.halt
                return
            }
        """)
        imm = mod.get_i32_attr("pllu_low.mac_config", "imm")
        assert imm == 2  # FP16 精度

    def test_get_i32_attr_not_found_returns_none(self):
        """不存在的属性返回 None"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_low.halt
                return
            }
        """)
        result = mod.get_i32_attr("pllu_low.halt", "nonexistent_attr")
        assert result is None

    def test_get_i32_attr_op_not_found_returns_none(self):
        """不存在的 op 返回 None"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_low.halt
                return
            }
        """)
        result = mod.get_i32_attr("pllu_low.load_imm", "dst")
        assert result is None

    def test_get_str_attr_activation(self):
        """读取 activation op 的字符串属性"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_high.activation "gelu"
                return
            }
        """)
        func_name = mod.get_str_attr("pllu_high.activation", "func_name")
        assert func_name == "gelu"

    def test_get_str_attr_ffn_activation(self):
        """读取 ffn op 的 activation 字符串属性"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_high.ffn 11008, "silu", 1
                return
            }
        """)
        act = mod.get_str_attr("pllu_high.ffn", "activation")
        assert act == "silu"

    def test_get_str_attr_quantize(self):
        """读取 quantize op 的字符串属性"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_high.quantize "w4a4", "per_channel"
                return
            }
        """)
        qtype = mod.get_str_attr("pllu_high.quantize", "quant_type")
        stype = mod.get_str_attr("pllu_high.quantize", "scale_type")
        assert qtype == "w4a4"
        assert stype == "per_channel"

    def test_get_str_attr_not_found_returns_none(self):
        """不存在的字符串属性返回 None"""
        mod = make_module()
        mod.parse("""
            func.func @test() {
                pllu_high.softmax
                return
            }
        """)
        result = mod.get_str_attr("pllu_high.softmax", "nonexistent")
        assert result is None


# ============================================================
# 往返一致性测试
# ============================================================

class TestRoundtrip:
    def test_roundtrip_pllu_low(self):
        """PlluLow IR 解析 → 打印 → 再解析，结果一致"""
        ir = """
            func.func @roundtrip() {
                pllu_low.load_imm 3, 100
                pllu_low.add_r 5, 3, 4
                pllu_low.halt
                return
            }
        """
        mod1 = make_module()
        assert mod1.parse(ir)
        text1 = mod1.to_string()

        mod2 = make_module()
        assert mod2.parse(text1)
        text2 = mod2.to_string()

        assert text1 == text2, f"往返不一致:\n--- 第一次 ---\n{text1}\n--- 第二次 ---\n{text2}"

    def test_roundtrip_pllu_high(self):
        """PlluHigh IR 往返一致"""
        ir = """
            func.func @high_roundtrip() {
                pllu_high.gemm 1, 4096, 4096, 0
                pllu_high.activation "silu"
                pllu_high.softmax
                return
            }
        """
        mod1 = make_module()
        assert mod1.parse(ir)
        text1 = mod1.to_string()

        mod2 = make_module()
        assert mod2.parse(text1)
        text2 = mod2.to_string()

        assert text1 == text2

    def test_roundtrip_mixed_dialects(self):
        """混合 PlluLow + PlluHigh 的 IR 往返一致"""
        ir = """
            func.func @mixed() {
                pllu_high.barrier 0
                pllu_low.swap_buffer
                pllu_low.halt
                return
            }
        """
        mod1 = make_module()
        assert mod1.parse(ir)
        text1 = mod1.to_string()

        mod2 = make_module()
        assert mod2.parse(text1)
        text2 = mod2.to_string()

        assert text1 == text2

    def test_roundtrip_complex_transformer_layer(self):
        """完整 Transformer 层模式的往返一致性"""
        ir = """
            func.func @transformer_decode() {
                pllu_high.rms_norm 4096, 1.0e-06, 64
                pllu_high.rope 128, 128
                pllu_high.attention 32, 8, 128, 2048, 0
                pllu_high.barrier 0
                pllu_high.ffn 11008, "silu", 1
                pllu_high.rms_norm 4096, 1.0e-06, 64
                pllu_high.swap_buffer
                return
            }
        """
        mod1 = make_module()
        assert mod1.parse(ir)
        text1 = mod1.to_string()

        mod2 = make_module()
        assert mod2.parse(text1)
        text2 = mod2.to_string()

        assert text1 == text2


# ============================================================
# 多 Module 独立性测试
# ============================================================

class TestModuleIsolation:
    def test_multiple_modules_independent(self):
        """不同 PlluModule 实例互相独立，不共享状态"""
        mod1 = make_module()
        mod2 = make_module()

        mod1.parse("""
            func.func @fn1() {
                pllu_low.nop
                pllu_low.halt
                return
            }
        """)
        mod2.parse("""
            func.func @fn2() {
                pllu_high.softmax
                return
            }
        """)

        names1 = mod1.get_op_names()
        names2 = mod2.get_op_names()

        assert "pllu_low.nop" in names1
        assert "pllu_low.nop" not in names2
        assert "pllu_high.softmax" in names2
        assert "pllu_high.softmax" not in names1

    def test_reparse_resets_state(self):
        """同一 Module 实例解析新 IR 后，旧状态被覆盖"""
        mod = make_module()
        mod.parse("""
            func.func @first() {
                pllu_low.nop
                pllu_low.halt
                return
            }
        """)
        assert "pllu_low.nop" in mod.get_op_names()

        mod.parse("""
            func.func @second() {
                pllu_high.softmax
                return
            }
        """)
        names = mod.get_op_names()
        assert "pllu_high.softmax" in names
        # nop 不应出现在新 IR 中
        assert "pllu_low.nop" not in names
