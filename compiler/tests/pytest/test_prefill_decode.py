"""Prefill/Decode 特化 Pass 测试

覆盖：
  - decode 模式：函数名加 _decode 后缀，body 不变
  - prefill 模式：函数名加 _prefill 后缀，插入 layer_loop 占位
  - both 模式：同时返回两个变体
  - 边界：函数名重命名、layer_loop 位置、lowering 兼容性
"""

import pytest

# conftest.py 已配置 sys.path


# ============================================================
# 共享测试 IR
# ============================================================

# 基础 Transformer 片段（含 attention 和 softmax）
_TRANSFORMER_IR = '''func.func @transformer() {
    pllu_high.rms_norm 4096, 1.000000e-05, 64, 7864320
    pllu_high.gemm 64, 4096, 1, 2
    pllu_high.attention 32, 8, 128, 2048, 0
    pllu_high.elementwise "add"
    pllu_high.gemm 64, 4096, 1, 2
    pllu_high.activation "silu"
    pllu_high.barrier 0
    return
}'''

# 含 softmax 但无 attention 的 IR
_SOFTMAX_ONLY_IR = '''func.func @compute() {
    pllu_high.gemm 64, 4096, 1, 2
    pllu_high.softmax
    pllu_high.barrier 0
    return
}'''

# 无 attention/softmax 的 IR
_NO_ATTENTION_IR = '''func.func @simple() {
    pllu_high.gemm 64, 4096, 1, 2
    pllu_high.activation "silu"
    pllu_high.barrier 0
    return
}'''


# ============================================================
# TestPrefillDecode
# ============================================================

class TestPrefillDecode:
    """specialize_prefill_decode() 单元测试"""

    # ------ 返回值结构 ------

    def test_decode_mode_returns_dict_with_decode_key(self):
        """decode 模式返回 dict 含 'decode' 键"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="decode")
        assert isinstance(result, dict)
        assert "decode" in result
        assert "prefill" not in result

    def test_prefill_mode_returns_dict_with_prefill_key(self):
        """prefill 模式返回 dict 含 'prefill' 键"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        assert isinstance(result, dict)
        assert "prefill" in result
        assert "decode" not in result

    def test_both_mode_returns_both_keys(self):
        """both 模式返回包含 decode 和 prefill 两个键"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="both")
        assert "decode" in result
        assert "prefill" in result
        assert len(result) == 2

    def test_invalid_mode_raises_value_error(self):
        """非法 mode 抛出 ValueError"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        with pytest.raises(ValueError):
            specialize_prefill_decode(_TRANSFORMER_IR, mode="invalid_mode")

    # ------ Decode 函数名 ------

    def test_decode_func_name_suffix(self):
        """decode IR 函数名包含 _decode 后缀"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="decode")
        decode_ir = result["decode"]
        assert "@transformer_decode" in decode_ir or "_decode" in decode_ir

    def test_decode_func_name_not_prefill(self):
        """decode IR 函数名不包含 _prefill"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="decode")
        decode_ir = result["decode"]
        assert "_prefill" not in decode_ir

    # ------ Prefill 函数名 ------

    def test_prefill_func_name_suffix(self):
        """prefill IR 函数名包含 _prefill 后缀"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        prefill_ir = result["prefill"]
        assert "@transformer_prefill" in prefill_ir or "_prefill" in prefill_ir

    def test_prefill_func_name_not_decode(self):
        """prefill IR 函数名不包含 _decode"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        prefill_ir = result["prefill"]
        assert "_decode" not in prefill_ir

    # ------ Decode body 不变 ------

    def test_decode_body_preserves_all_ops(self):
        """decode IR 保留所有原始 pllu_high ops"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="decode")
        decode_ir = result["decode"]

        # 所有原始 ops 应仍然存在
        assert "pllu_high.rms_norm" in decode_ir
        assert "pllu_high.gemm" in decode_ir
        assert "pllu_high.attention" in decode_ir
        assert "pllu_high.elementwise" in decode_ir
        assert "pllu_high.barrier" in decode_ir

    def test_decode_no_layer_loop(self):
        """decode IR 不插入 layer_loop（seq_len=1 不需要循环）"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="decode")
        decode_ir = result["decode"]
        # decode 变体不应包含 layer_loop
        assert "pllu_high.layer_loop" not in decode_ir

    # ------ Prefill 变换 ------

    def test_prefill_has_layer_loop(self):
        """prefill IR 在 attention/softmax 前插入 layer_loop 占位"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        prefill_ir = result["prefill"]
        assert "pllu_high.layer_loop" in prefill_ir

    def test_prefill_layer_loop_before_attention(self):
        """prefill IR 中 layer_loop 在 attention 之前"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        prefill_ir = result["prefill"]

        loop_pos = prefill_ir.find("pllu_high.layer_loop")
        att_pos = prefill_ir.find("pllu_high.attention")
        assert loop_pos < att_pos, "layer_loop 应在 attention 之前"

    def test_prefill_softmax_only_layer_loop(self):
        """含 softmax 但无 attention 时，layer_loop 在 softmax 前插入"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_SOFTMAX_ONLY_IR, mode="prefill")
        prefill_ir = result["prefill"]

        assert "pllu_high.layer_loop" in prefill_ir
        loop_pos = prefill_ir.find("pllu_high.layer_loop")
        soft_pos = prefill_ir.find("pllu_high.softmax")
        assert loop_pos < soft_pos, "layer_loop 应在 softmax 之前"

    def test_prefill_no_attention_no_loop(self):
        """无 attention/softmax 的 IR，prefill 不插入 layer_loop"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_NO_ATTENTION_IR, mode="prefill")
        prefill_ir = result["prefill"]
        # 无插入点时不添加 layer_loop
        assert "pllu_high.layer_loop" not in prefill_ir

    def test_prefill_has_seq_len_comment(self):
        """prefill IR 包含 seq_len 运行时配置注释"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        prefill_ir = result["prefill"]
        assert "seq_len" in prefill_ir

    def test_prefill_preserves_original_ops(self):
        """prefill IR 保留所有原始 pllu_high ops"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        prefill_ir = result["prefill"]

        assert "pllu_high.rms_norm" in prefill_ir
        assert "pllu_high.gemm" in prefill_ir
        assert "pllu_high.attention" in prefill_ir
        assert "pllu_high.barrier" in prefill_ir

    # ------ IR 有效性 ------

    def test_decode_ir_has_valid_structure(self):
        """decode IR 包含合法 func.func 结构"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="decode")
        decode_ir = result["decode"]

        assert "func.func @" in decode_ir
        assert "return" in decode_ir
        # 括号匹配（至少有一对 {}）
        assert decode_ir.count('{') == decode_ir.count('}')

    def test_prefill_ir_has_valid_structure(self):
        """prefill IR 包含合法 func.func 结构"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        prefill_ir = result["prefill"]

        assert "func.func @" in prefill_ir
        assert "return" in prefill_ir
        assert prefill_ir.count('{') == prefill_ir.count('}')

    def test_decode_ir_lowerable(self, tmp_path):
        """decode IR 能通过完整编译管线"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="decode")
        decode_ir = result["decode"]
        out_path = tmp_path / "decode.pllu"
        model = compile_high_ir_to_pllu(decode_ir, out_path)

        assert len(model.programs) > 0
        assert len(model.programs[0].instructions) > 0

    def test_prefill_ir_lowerable(self, tmp_path):
        """prefill IR 能通过完整编译管线"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode
        from pllu_compiler.passes.compile_pipeline import compile_high_ir_to_pllu

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="prefill")
        prefill_ir = result["prefill"]
        out_path = tmp_path / "prefill.pllu"
        model = compile_high_ir_to_pllu(prefill_ir, out_path)

        assert len(model.programs) > 0
        assert len(model.programs[0].instructions) > 0

    # ------ 幂等性 / 边界情况 ------

    def test_repeated_specialization_no_suffix_accumulation(self):
        """对已特化的 IR 再次特化，不累积 _decode_decode 后缀"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result1 = specialize_prefill_decode(_TRANSFORMER_IR, mode="decode")
        decode_ir = result1["decode"]

        result2 = specialize_prefill_decode(decode_ir, mode="decode")
        decode_ir2 = result2["decode"]

        # 函数名不应出现 _decode_decode
        assert "_decode_decode" not in decode_ir2

    def test_simple_ir_without_func_returns_something(self):
        """无 func.func 结构的 IR 不崩溃，返回包含原文本的结果"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        # 虽然格式不标准，但不应抛出异常
        raw = "pllu_high.barrier 0"
        result = specialize_prefill_decode(raw, mode="decode")
        assert "decode" in result
        assert result["decode"]  # 非空

    def test_both_decode_and_prefill_different(self):
        """both 模式的 decode 和 prefill 结果互不相同"""
        from pllu_compiler.passes.prefill_decode import specialize_prefill_decode

        result = specialize_prefill_decode(_TRANSFORMER_IR, mode="both")
        assert result["decode"] != result["prefill"]
