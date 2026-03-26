"""SubroutineExtraction pass 测试

测试子程序边界标记收集、指令序列比较、CALL/RET 提取、嵌套处理。
"""
import pytest
from mlir.ir import (
    Context, Location, InsertionPoint, Module, StringAttr,
    IntegerAttr, IntegerType, Operation, FunctionType, TypeAttr,
)
from pllu import register_pllu_dialects
from pllu.dialects.pllu_low import (
    NopOp, LoadImmOp, VecOpOp, ReduceOpOp, BarrierOp, HaltOp, CallOp, RetOp,
    StoreL1Op, L2StoreVOp, L2LoadVOp,
)
from pllu_compiler.passes.subroutine_extraction import (
    subroutine_extraction_pass,
    call_resolution_pass,
    _collect_regions,
    _region_body_signatures,
    _is_marker_nop,
    _op_signature,
    _CALL_SENTINEL_BASE,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _build_marker_nop(sub_id, role):
    """构建带 sub.id/sub.role 属性的标记 NOP"""
    marker = NopOp.build()
    marker.attributes["sub.id"] = StringAttr.get(sub_id)
    marker.attributes["sub.role"] = StringAttr.get(role)
    return marker


def _ops_list(module):
    """提取 module 中所有 ops（穿透 func.FuncOp）"""
    result = []
    for op in module.body.operations:
        if hasattr(op, 'operation') and str(op.operation.name) == "func.func":
            result.extend(list(op.regions[0].blocks[0].operations))
        else:
            result.append(op)
    return result


def _names(module):
    """返回 module 中所有 op 名称列表"""
    return [str(op.name) for op in _ops_list(module)]


def _make_func_module(ctx, build_fn):
    """创建包含 func.func 的 Module，在内部构建 ops"""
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


# ============================================================
# 基础设施测试
# ============================================================

class TestMarkerNopDetection:
    """标记 NOP 识别"""

    def test_marker_nop_begin(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                _build_marker_nop("test", "begin")
            ops = _ops_list(mod)
            assert _is_marker_nop(ops[0])

    def test_marker_nop_end(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                _build_marker_nop("test", "end")
            ops = _ops_list(mod)
            assert _is_marker_nop(ops[0])

    def test_regular_nop_not_marker(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                NopOp.build()
            ops = _ops_list(mod)
            assert not _is_marker_nop(ops[0])

    def test_non_nop_not_marker(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                LoadImmOp.build(5, 42)
            ops = _ops_list(mod)
            assert not _is_marker_nop(ops[0])


class TestOpSignature:
    """Op 签名比较"""

    def test_same_ops_same_signature(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                LoadImmOp.build(5, 42)
                LoadImmOp.build(5, 42)
            ops = _ops_list(mod)
            assert _op_signature(ops[0]) == _op_signature(ops[1])

    def test_different_imm_different_signature(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                LoadImmOp.build(5, 42)
                LoadImmOp.build(5, 99)
            ops = _ops_list(mod)
            assert _op_signature(ops[0]) != _op_signature(ops[1])

    def test_marker_attrs_ignored(self):
        """sub.* 属性不影响签名"""
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op1 = NopOp.build()
                op1.attributes["sub.id"] = StringAttr.get("test")
                op2 = NopOp.build()
            ops = _ops_list(mod)
            assert _op_signature(ops[0]) == _op_signature(ops[1])


class TestRegionCollection:
    """区域收集和嵌套"""

    def test_single_region(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                _build_marker_nop("foo", "begin")
                LoadImmOp.build(5, 1)
                _build_marker_nop("foo", "end")
            ops = _ops_list(mod)
            regions = _collect_regions(ops)
            assert len(regions) == 1
            assert regions[0].sub_id == "foo"
            assert regions[0].depth == 0

    def test_nested_regions(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                _build_marker_nop("outer", "begin")
                LoadImmOp.build(5, 1)
                _build_marker_nop("inner", "begin")
                LoadImmOp.build(6, 2)
                _build_marker_nop("inner", "end")
                LoadImmOp.build(7, 3)
                _build_marker_nop("outer", "end")
            ops = _ops_list(mod)
            regions = _collect_regions(ops)
            assert len(regions) == 2
            inner = [r for r in regions if r.sub_id == "inner"][0]
            outer = [r for r in regions if r.sub_id == "outer"][0]
            assert inner.depth == 1
            assert outer.depth == 0

    def test_two_same_id_regions(self):
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                _build_marker_nop("foo", "begin")
                LoadImmOp.build(5, 1)
                _build_marker_nop("foo", "end")
                _build_marker_nop("foo", "begin")
                LoadImmOp.build(5, 1)
                _build_marker_nop("foo", "end")
            ops = _ops_list(mod)
            regions = _collect_regions(ops)
            assert len(regions) == 2
            assert all(r.sub_id == "foo" for r in regions)


# ============================================================
# 提取逻辑测试
# ============================================================

class TestSingleSubroutineExtraction:
    """两个相同标记区域提取为 CALL + 子程序体"""

    def test_two_identical_regions_extracted(self):
        """两个相同 sub.id 区域 → 两个 CALL + 一个子程序体 + RET"""
        def build():
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            VecOpOp.build(5, 5, 5, 2)
            _build_marker_nop("foo", "end")
            LoadImmOp.build(6, 99)
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            VecOpOp.build(5, 5, 5, 2)
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        names = [str(op.name) for op in ops]

        # 2 个 CALL
        assert names.count(CallOp.OPERATION_NAME) == 2
        # 1 个 RET
        assert names.count(RetOp.OPERATION_NAME) == 1
        # 标记 NOP 已清除
        for op in ops:
            if str(op.name) == NopOp.OPERATION_NAME:
                assert not _is_marker_nop(op)
        # 中间的 load_imm R6=99 保留
        non_call_loads = [
            op for op in ops
            if LoadImmOp.isa(op) and LoadImmOp.dst(op) == 6 and LoadImmOp.imm(op) == 99
        ]
        assert len(non_call_loads) == 1

    def test_subroutine_body_after_halt(self):
        """子程序体位于 HALT 之后"""
        def build():
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        names = [str(op.name) for op in ops]

        halt_idx = names.index(HaltOp.OPERATION_NAME)
        ret_idx = names.index(RetOp.OPERATION_NAME)
        assert ret_idx > halt_idx

    def test_call_has_sentinel_imm(self):
        """CALL imm 使用 sentinel 值"""
        def build():
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)

        call_ops = [op for op in ops if CallOp.isa(op)]
        assert len(call_ops) == 2
        for c in call_ops:
            assert CallOp.imm(c) == _CALL_SENTINEL_BASE


class TestNoExtractionSingleOccurrence:
    """只出现一次不提取"""

    def test_single_occurrence_no_extraction(self):
        def build():
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        names = [str(op.name) for op in ops]

        assert CallOp.OPERATION_NAME not in names
        assert RetOp.OPERATION_NAME not in names
        assert LoadImmOp.OPERATION_NAME in names


class TestDifferentSequencesNoExtraction:
    """相同 sub.id 但指令不同不提取"""

    def test_mismatched_sequences_no_extraction(self):
        def build():
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 99)
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        names = [str(op.name) for op in ops]

        assert CallOp.OPERATION_NAME not in names
        assert RetOp.OPERATION_NAME not in names


class TestNestedSubroutines:
    """嵌套子程序：内层先提取"""

    def test_inner_extracted_first(self):
        """嵌套结构：outer 包含 inner，inner 先提取，outer 体内包含 CALL"""
        def build():
            _build_marker_nop("outer", "begin")
            LoadImmOp.build(5, 1)
            _build_marker_nop("inner", "begin")
            LoadImmOp.build(6, 2)
            LoadImmOp.build(7, 3)
            _build_marker_nop("inner", "end")
            LoadImmOp.build(8, 4)
            _build_marker_nop("outer", "end")
            BarrierOp.build(0x100)
            _build_marker_nop("outer", "begin")
            LoadImmOp.build(5, 1)
            _build_marker_nop("inner", "begin")
            LoadImmOp.build(6, 2)
            LoadImmOp.build(7, 3)
            _build_marker_nop("inner", "end")
            LoadImmOp.build(8, 4)
            _build_marker_nop("outer", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        names = [str(op.name) for op in ops]

        # inner 和 outer 都应被提取
        # inner: 2 CALL in main (inside outer bodies → now inside outer subroutine body)
        # outer: 2 CALL in main
        # inner subroutine: body(2 ops) + RET
        # outer subroutine: body(load_imm + CALL_inner + load_imm) + RET
        assert names.count(CallOp.OPERATION_NAME) >= 3
        assert names.count(RetOp.OPERATION_NAME) == 2


class TestCallResolution:
    """call_resolution_pass 解析 sentinel 为真实地址"""

    def test_call_resolved_to_real_address(self):
        """sentinel CALL 经 call_resolution_pass 后 imm = 真实 IRAM 地址"""
        def build():
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        mod = subroutine_extraction_pass(mod)
        mod = call_resolution_pass(mod)
        ops = _ops_list(mod)

        call_ops = [op for op in ops if CallOp.isa(op)]
        assert len(call_ops) == 2

        # 两个 CALL 指向相同地址
        addr0 = CallOp.imm(call_ops[0])
        addr1 = CallOp.imm(call_ops[1])
        assert addr0 == addr1

        # 地址不再是 sentinel
        assert addr0 < _CALL_SENTINEL_BASE

        # 地址在 HALT 之后
        halt_addr = None
        addr = 0
        for op in ops:
            if str(op.name) == HaltOp.OPERATION_NAME:
                halt_addr = addr
            if str(op.name).startswith("pllu_low."):
                addr += 1
        assert halt_addr is not None
        assert addr0 > halt_addr

    def test_call_target_is_first_subroutine_instruction(self):
        """CALL 跳转到子程序第一条实际指令"""
        def build():
            LoadImmOp.build(4, 10)
            _build_marker_nop("bar", "begin")
            VecOpOp.build(5, 5, 5, 0)
            BarrierOp.build(0x100)
            _build_marker_nop("bar", "end")
            LoadImmOp.build(4, 20)
            _build_marker_nop("bar", "begin")
            VecOpOp.build(5, 5, 5, 0)
            BarrierOp.build(0x100)
            _build_marker_nop("bar", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        mod = subroutine_extraction_pass(mod)
        mod = call_resolution_pass(mod)
        ops = _ops_list(mod)

        # 建立 IRAM 地址 → op 映射
        addr_to_op = {}
        addr = 0
        for op in ops:
            if str(op.name).startswith("pllu_low."):
                addr_to_op[addr] = op
                addr += 1

        call_ops = [op for op in ops if CallOp.isa(op)]
        target = CallOp.imm(call_ops[0])
        target_op = addr_to_op[target]
        # 目标应是 VecOpOp（子程序体第一条指令）
        assert str(target_op.name) == VecOpOp.OPERATION_NAME


class TestMarkerNopsRemoved:
    """标记 NOP 在提取后被移除"""

    def test_no_marker_nops_after_extraction(self):
        def build():
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)

        for op in ops:
            assert not _is_marker_nop(op)

    def test_marker_nops_removed_when_no_extraction(self):
        """只出现一次的标记也会被清除"""
        def build():
            _build_marker_nop("foo", "begin")
            LoadImmOp.build(5, 42)
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)

        for op in ops:
            assert not _is_marker_nop(op)


class TestEmptyBodyNoExtraction:
    """空 body 不提取"""

    def test_empty_body_no_extraction(self):
        def build():
            _build_marker_nop("foo", "begin")
            _build_marker_nop("foo", "end")
            _build_marker_nop("foo", "begin")
            _build_marker_nop("foo", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        names = [str(op.name) for op in ops]

        assert CallOp.OPERATION_NAME not in names
        assert RetOp.OPERATION_NAME not in names


class TestMultipleSubroutines:
    """多个不同 sub.id 提取"""

    def test_two_different_subroutines(self):
        """两种不同子程序都被提取，各有独立 sentinel"""
        def build():
            _build_marker_nop("alpha", "begin")
            LoadImmOp.build(5, 10)
            _build_marker_nop("alpha", "end")
            _build_marker_nop("beta", "begin")
            LoadImmOp.build(6, 20)
            _build_marker_nop("beta", "end")
            _build_marker_nop("alpha", "begin")
            LoadImmOp.build(5, 10)
            _build_marker_nop("alpha", "end")
            _build_marker_nop("beta", "begin")
            LoadImmOp.build(6, 20)
            _build_marker_nop("beta", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        names = [str(op.name) for op in ops]

        # 4 CALL (2 alpha + 2 beta), 2 RET
        assert names.count(CallOp.OPERATION_NAME) == 4
        assert names.count(RetOp.OPERATION_NAME) == 2

        # sentinel 值不同
        call_ops = [op for op in ops if CallOp.isa(op)]
        sentinels = set(CallOp.imm(c) for c in call_ops)
        assert len(sentinels) == 2

    def test_two_subroutines_resolved_independently(self):
        """两个子程序解析后有不同的 IRAM 地址"""
        def build():
            _build_marker_nop("alpha", "begin")
            LoadImmOp.build(5, 10)
            _build_marker_nop("alpha", "end")
            _build_marker_nop("beta", "begin")
            LoadImmOp.build(6, 20)
            _build_marker_nop("beta", "end")
            _build_marker_nop("alpha", "begin")
            LoadImmOp.build(5, 10)
            _build_marker_nop("alpha", "end")
            _build_marker_nop("beta", "begin")
            LoadImmOp.build(6, 20)
            _build_marker_nop("beta", "end")
            HaltOp.build()

        ctx = _make_ctx()
        mod = _make_func_module(ctx, build)
        mod = subroutine_extraction_pass(mod)
        mod = call_resolution_pass(mod)
        ops = _ops_list(mod)

        call_ops = [op for op in ops if CallOp.isa(op)]
        addrs = set(CallOp.imm(c) for c in call_ops)
        # 两个不同子程序有不同地址
        assert len(addrs) == 2
        # 所有地址在有效 IRAM 范围内
        for a in addrs:
            assert a < _CALL_SENTINEL_BASE


# ============================================================
# op_lowering 集成测试
# ============================================================

class TestRmsNormMarkers:
    """RmsNormOp lowering 包含子程序标记"""

    def test_rmsnorm_has_subroutine_markers(self):
        """RMSNorm lowering 产出的 IR 包含 rmsnorm 标记"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import RmsNormOp

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)

        rmsnorm_markers = [
            op for op in ops
            if _is_marker_nop(op) and
            StringAttr(op.attributes["sub.id"]).value == "rmsnorm"
        ]
        assert len(rmsnorm_markers) == 2
        roles = [StringAttr(m.attributes["sub.role"]).value for m in rmsnorm_markers]
        assert "begin" in roles
        assert "end" in roles

    def test_global_reduce_has_subroutine_markers(self):
        """RMSNorm lowering 产出的 IR 包含 l2_reduce_max 和 l2_reduce_sum 标记"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import RmsNormOp

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)

        max_markers = [
            op for op in ops
            if _is_marker_nop(op) and
            StringAttr(op.attributes["sub.id"]).value == "l2_reduce_max"
        ]
        sum_markers = [
            op for op in ops
            if _is_marker_nop(op) and
            StringAttr(op.attributes["sub.id"]).value == "l2_reduce_sum"
        ]
        assert len(max_markers) == 2
        assert len(sum_markers) == 2

    def test_two_rmsnorms_identical_markers(self):
        """两个相同参数的 RMSNorm 产出相同的标记区域签名"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import RmsNormOp

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)

        rmsnorm_markers = [
            op for op in ops
            if _is_marker_nop(op) and
            StringAttr(op.attributes["sub.id"]).value == "rmsnorm"
        ]
        assert len(rmsnorm_markers) == 4

        regions = _collect_regions(ops)
        rmsnorm_regions = [r for r in regions if r.sub_id == "rmsnorm"]
        assert len(rmsnorm_regions) == 2
        sigs_0 = _region_body_signatures(ops, rmsnorm_regions[0])
        sigs_1 = _region_body_signatures(ops, rmsnorm_regions[1])
        assert sigs_0 == sigs_1
        assert len(sigs_0) > 0

    def test_l2_reduce_nested_in_rmsnorm(self):
        """l2_reduce_* 标记嵌套在 rmsnorm 标记内"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        from pllu.dialects.pllu_high import RmsNormOp

        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
        result = op_lowering_pass(mod)
        ops = _ops_list(result)

        regions = _collect_regions(ops)
        rmsnorm_regions = [r for r in regions if r.sub_id == "rmsnorm"]
        reduce_regions = [r for r in regions if r.sub_id.startswith("l2_reduce_")]
        assert len(rmsnorm_regions) == 1
        assert len(reduce_regions) == 2

        rms = rmsnorm_regions[0]
        for red in reduce_regions:
            assert red.begin_idx > rms.begin_idx
            assert red.end_idx < rms.end_idx
            assert red.depth == 1
