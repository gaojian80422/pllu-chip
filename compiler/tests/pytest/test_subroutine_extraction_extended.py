"""SubroutineExtraction pass 扩展测试

覆盖子程序提取的深层场景：
  - 标记收集和签名比较
  - 多个不同 sub.id 的提取
  - 无重复不提取
  - sentinel 地址编码
  - 空区域处理
"""
import pytest
from mlir.ir import (
    Context, Location, InsertionPoint, Module, StringAttr,
    IntegerAttr, IntegerType, Operation, FunctionType, TypeAttr,
)
from pllu import register_pllu_dialects
from pllu.dialects.pllu_low import (
    NopOp, LoadImmOp, VecOpOp, HaltOp, CallOp, RetOp,
)
from pllu_compiler.passes.subroutine_extraction import (
    _op_signature,
    _is_marker_nop,
    _CALL_SENTINEL_BASE,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _make_func_module(ctx, build_fn):
    """创建包含 func.func 的 Module"""
    with ctx, Location.unknown():
        mod = Module.create()
        func_type = FunctionType.get([], [])
        func_op = Operation.create(
            "func.func",
            attributes={
                "sym_name": StringAttr.get("main"),
                "function_type": TypeAttr.get(func_type),
            },
            regions=1,
        )
        mod.body.append(func_op)
        block = func_op.regions[0].blocks.append()
        ip = InsertionPoint(block)
        with ip:
            build_fn()
            Operation.create("func.return")
        return mod


def _build_marker_nop(sub_id, role):
    marker = NopOp.build()
    marker.attributes["sub.id"] = StringAttr.get(sub_id)
    marker.attributes["sub.role"] = StringAttr.get(role)
    return marker


def _ops_list(module):
    result = []
    for op in module.body.operations:
        if hasattr(op, 'operation') and str(op.operation.name) == "func.func":
            result.extend(list(op.regions[0].blocks[0].operations))
        else:
            result.append(op)
    return result


def _names(module):
    return [str(op.name) for op in _ops_list(module)]


# ============================================================
# TestOpSignature: 签名比较
# ============================================================

class TestOpSignature:

    def test_same_ops_same_signature(self):
        """相同 op 签名相同"""
        with _make_ctx(), Location.unknown():
            op1 = LoadImmOp.build(dst=3, imm=42)
            op2 = LoadImmOp.build(dst=3, imm=42)
            assert _op_signature(op1) == _op_signature(op2)

    def test_different_imm_different_signature(self):
        """不同 imm 值签名不同"""
        with _make_ctx(), Location.unknown():
            op1 = LoadImmOp.build(dst=3, imm=42)
            op2 = LoadImmOp.build(dst=3, imm=99)
            assert _op_signature(op1) != _op_signature(op2)

    def test_different_ops_different_signature(self):
        """不同 op 类型签名不同"""
        with _make_ctx(), Location.unknown():
            op1 = NopOp.build()
            op2 = HaltOp.build()
            assert _op_signature(op1) != _op_signature(op2)


# ============================================================
# TestMarkerNop: 标记 NOP 识别
# ============================================================

class TestMarkerNop:

    def test_plain_nop_not_marker(self):
        """普通 NOP 不是标记"""
        with _make_ctx(), Location.unknown():
            op = NopOp.build()
            assert not _is_marker_nop(op)

    def test_nop_with_sub_id_is_marker(self):
        """有 sub.id 属性的 NOP 是标记"""
        with _make_ctx(), Location.unknown():
            op = _build_marker_nop("gemm_body", "begin")
            assert _is_marker_nop(op)


# ============================================================
# TestSentinelAddress: Sentinel 地址
# ============================================================

class TestSentinelAddress:

    def test_sentinel_base_value(self):
        """CALL_SENTINEL_BASE = 0x8000"""
        assert _CALL_SENTINEL_BASE == 0x8000

    def test_sentinel_addresses_distinct(self):
        """不同子程序索引的 sentinel 地址不同"""
        for i in range(10):
            for j in range(i + 1, 10):
                assert _CALL_SENTINEL_BASE + i != _CALL_SENTINEL_BASE + j


# ============================================================
# TestNoExtraction: 无重复不提取
# ============================================================

class TestNoExtraction:

    def test_single_occurrence_no_extraction(self):
        """sub.id 只出现一次：不提取"""
        from pllu_compiler.passes.subroutine_extraction import subroutine_extraction_pass
        ctx = _make_ctx()
        mod = _make_func_module(ctx, lambda: (
            _build_marker_nop("test_sub", "begin"),
            LoadImmOp.build(dst=3, imm=42),
            _build_marker_nop("test_sub", "end"),
            HaltOp.build(),
        ))
        result = subroutine_extraction_pass(mod)
        names = _names(result)
        # 单次出现不提取，不应有 CALL
        assert CallOp.OPERATION_NAME not in names

    def test_no_markers_passthrough(self):
        """无标记的程序原样通过"""
        from pllu_compiler.passes.subroutine_extraction import subroutine_extraction_pass
        ctx = _make_ctx()
        mod = _make_func_module(ctx, lambda: (
            LoadImmOp.build(dst=3, imm=42),
            NopOp.build(),
            HaltOp.build(),
        ))
        result = subroutine_extraction_pass(mod)
        names = _names(result)
        assert LoadImmOp.OPERATION_NAME in names
        assert CallOp.OPERATION_NAME not in names


# ============================================================
# TestDuplicateExtraction: 重复提取
# ============================================================

class TestDuplicateExtraction:

    def test_two_identical_regions_extracted(self):
        """相同 sub.id 出现两次且指令一致：应提取为 CALL"""
        from pllu_compiler.passes.subroutine_extraction import subroutine_extraction_pass
        ctx = _make_ctx()
        mod = _make_func_module(ctx, lambda: (
            _build_marker_nop("gemm_body", "begin"),
            LoadImmOp.build(dst=3, imm=42),
            VecOpOp.build(dst=5, src1=3, src2=4, imm=0),
            _build_marker_nop("gemm_body", "end"),
            NopOp.build(),
            _build_marker_nop("gemm_body", "begin"),
            LoadImmOp.build(dst=3, imm=42),
            VecOpOp.build(dst=5, src1=3, src2=4, imm=0),
            _build_marker_nop("gemm_body", "end"),
            HaltOp.build(),
        ))
        result = subroutine_extraction_pass(mod)
        names = _names(result)
        # 两个实例替换为 CALL
        call_count = names.count(CallOp.OPERATION_NAME)
        assert call_count == 2
        # 子程序体在 HALT 之后
        ret_count = names.count(RetOp.OPERATION_NAME)
        assert ret_count >= 1
