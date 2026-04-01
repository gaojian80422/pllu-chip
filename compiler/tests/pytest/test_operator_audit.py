"""Phase 3 Task 1: 算子覆盖审计

系统化验证：
  1. PlluHigh 中每个计算/归一化/激活/归约/数据移动/控制 Op 的 lowering 覆盖状态
  2. LUT 支持的激活函数是否可正常生成表格
  3. ElementwiseOp 支持的 op code 映射是否完整
  4. ActivationOp 与 LUT 激活函数的一致性

审计分类说明:
  - 有 lowering: 出现在 op_lowering._LOWERING_MAP 中，可直接编译
  - 无 lowering(高层 Op): 高层抽象 Op，由 lowering pass 之前的 pass 展开
    （GemmOp → TiledGemmOp, AttentionOp → fused attention 序列, 等）
  - 无 lowering(待实现): 声明了 Op 但 _LOWERING_MAP 中尚无对应项

运行方式:
  pytest compiler/tests/pytest/test_operator_audit.py -v
"""

import pytest
import numpy as np

# ------------------------------------------------------------------ #
# 导入被审计模块                                                        #
# ------------------------------------------------------------------ #

from pllu.dialects import pllu_high as hi
from pllu_compiler.passes.op_lowering import _LOWERING_MAP, _ELEM_OP_CODE
from pllu_compiler.backend.lut_gen import generate_lut_table, _FUNC_MAP


# ================================================================== #
# 1. PlluHigh Op 注册清单                                              #
# ================================================================== #

# 全部 PlluHigh Op 类，按原文件分类（共 28 个 OPERATION_NAME）
_ALL_HIGH_OPS = {
    # 计算密集类（4 个）— 高层抽象，lowering 前由 lowering_pipeline 展开为 Tiled* 系列
    "GemmOp":          hi.GemmOp.OPERATION_NAME,
    "AttentionOp":     hi.AttentionOp.OPERATION_NAME,
    "FfnOp":           hi.FfnOp.OPERATION_NAME,
    "MoeFfnOp":        hi.MoeFfnOp.OPERATION_NAME,
    # 归一化类（2 个）
    "LayerNormOp":     hi.LayerNormOp.OPERATION_NAME,
    "RmsNormOp":       hi.RmsNormOp.OPERATION_NAME,
    # 激活类（2 个）
    "SoftmaxOp":       hi.SoftmaxOp.OPERATION_NAME,
    "ActivationOp":    hi.ActivationOp.OPERATION_NAME,
    # 逐元素类（3 个）
    "ElementwiseOp":   hi.ElementwiseOp.OPERATION_NAME,
    "BiasAddOp":       hi.BiasAddOp.OPERATION_NAME,
    "RopeOp":          hi.RopeOp.OPERATION_NAME,
    # 归约类（2 个）
    "ReduceHighOp":    hi.ReduceHighOp.OPERATION_NAME,
    "TopkOp":          hi.TopkOp.OPERATION_NAME,
    # 数据移动类（4 个）
    "DmaLoadHighOp":   hi.DmaLoadHighOp.OPERATION_NAME,
    "DmaStoreHighOp":  hi.DmaStoreHighOp.OPERATION_NAME,
    "AllGatherOp":     hi.AllGatherOp.OPERATION_NAME,
    "SwapBufferHighOp": hi.SwapBufferHighOp.OPERATION_NAME,
    # 控制类（4 个）
    "BarrierHighOp":   hi.BarrierHighOp.OPERATION_NAME,
    "LayerLoopOp":     hi.LayerLoopOp.OPERATION_NAME,
    "CondBranchOp":    hi.CondBranchOp.OPERATION_NAME,
    "QuantizeOp":      hi.QuantizeOp.OPERATION_NAME,
    # 分块与 DMA 类（7 个）
    "TileLoopOp":         hi.TileLoopOp.OPERATION_NAME,
    "TileLoopEndOp":      hi.TileLoopEndOp.OPERATION_NAME,
    "TiledGemmOp":        hi.TiledGemmOp.OPERATION_NAME,
    "StoreTileResultOp":  hi.StoreTileResultOp.OPERATION_NAME,
    "DmaLoadWeightOp":    hi.DmaLoadWeightOp.OPERATION_NAME,
    "DmaPrefetchHighOp":  hi.DmaPrefetchHighOp.OPERATION_NAME,
    "DmaWaitHighOp":      hi.DmaWaitHighOp.OPERATION_NAME,
    "DmaStoreResultOp":   hi.DmaStoreResultOp.OPERATION_NAME,
    "InputLoadOp":        hi.InputLoadOp.OPERATION_NAME,
}

# 有 lowering 的 Op（在 _LOWERING_MAP 中）— 直接参与 PlluLow 代码生成
_OPS_WITH_LOWERING = {
    "TiledGemmOp",
    "TileLoopOp",
    "TileLoopEndOp",
    "DmaLoadWeightOp",
    "DmaPrefetchHighOp",
    "DmaWaitHighOp",
    "SwapBufferHighOp",
    "StoreTileResultOp",
    "DmaStoreResultOp",
    "InputLoadOp",
    "ElementwiseOp",
    "BiasAddOp",
    "ActivationOp",
    "BarrierHighOp",
    "ReduceHighOp",
    "LayerLoopOp",
    "SoftmaxOp",
    "RmsNormOp",
    "LayerNormOp",
    "RopeOp",
}

# 高层抽象 Op——在到达 op_lowering 之前就被前置 pass 展开，不需要 lowering
_OPS_HIGH_LEVEL_ABSTRACT = {
    # lowering_pipeline 将 GemmOp 展开为 TileLoopOp + TiledGemmOp 序列
    "GemmOp",
    # operator_fusion / lowering 将 AttentionOp 展开为多条 TiledGemmOp+SoftmaxOp 序列
    "AttentionOp",
    # lowering 将 FfnOp 展开为 GemmOp + ActivationOp + GemmOp 序列
    "FfnOp",
    # lowering 将 MoeFfnOp 展开为 TopK + MoE dispatch + 多个 FfnOp 序列
    "MoeFfnOp",
}

# 声明了 Op 但 _LOWERING_MAP 中暂无对应项（已知缺口，设计债务）
_OPS_MISSING_LOWERING = {
    # 逻辑上由 RISC-V 完成 top-k，PLLU 端无独立 lowering
    "TopkOp",
    # 高层 DMA，实际使用 DmaLoadWeightOp / InputLoadOp
    "DmaLoadHighOp",
    # 高层 DMA，实际使用 DmaStoreResultOp
    "DmaStoreHighOp",
    # 集合通信，由 barrier + L2 共享实现，无单独 lowering
    "AllGatherOp",
    # 条件分支，复杂控制流，尚未实现
    "CondBranchOp",
    # 量化，实际量化参数由权重打包器在编译期处理
    "QuantizeOp",
}


# ================================================================== #
# 2. 分类完整性自检（测试框架内部一致性）                                  #
# ================================================================== #

@pytest.mark.smoke
def test_audit_classification_complete():
    """所有声明的 Op 都应出现在某一分类中，无遗漏也无重复"""
    classified = (_OPS_WITH_LOWERING
                  | _OPS_HIGH_LEVEL_ABSTRACT
                  | _OPS_MISSING_LOWERING)

    all_names = set(_ALL_HIGH_OPS.keys())

    missing_from_classification = all_names - classified
    assert not missing_from_classification, (
        f"以下 Op 未被分类到任何审计分组，请更新本测试文件:\n"
        f"  {sorted(missing_from_classification)}"
    )

    extra_in_classification = classified - all_names
    assert not extra_in_classification, (
        f"以下 Op 在分类中出现，但 _ALL_HIGH_OPS 中无此条目:\n"
        f"  {sorted(extra_in_classification)}"
    )

    # 三个集合不应有交集
    overlap_1_2 = _OPS_WITH_LOWERING & _OPS_HIGH_LEVEL_ABSTRACT
    overlap_1_3 = _OPS_WITH_LOWERING & _OPS_MISSING_LOWERING
    overlap_2_3 = _OPS_HIGH_LEVEL_ABSTRACT & _OPS_MISSING_LOWERING

    assert not overlap_1_2, f"有 lowering 与高层抽象分类重叠: {overlap_1_2}"
    assert not overlap_1_3, f"有 lowering 与缺失 lowering 分类重叠: {overlap_1_3}"
    assert not overlap_2_3, f"高层抽象与缺失 lowering 分类重叠: {overlap_2_3}"


# ================================================================== #
# 3. Lowering Map 覆盖审计                                             #
# ================================================================== #

@pytest.mark.smoke
def test_lowering_map_contains_expected_ops():
    """_LOWERING_MAP 中应包含所有 _OPS_WITH_LOWERING 标注的 op"""
    for op_name in _OPS_WITH_LOWERING:
        operation_name = _ALL_HIGH_OPS[op_name]
        assert operation_name in _LOWERING_MAP, (
            f"Op '{op_name}' ({operation_name}) 应有 lowering 但不在 _LOWERING_MAP 中，"
            f"请在 op_lowering.py 中添加对应实现"
        )


@pytest.mark.smoke
def test_lowering_map_has_callable_handlers():
    """_LOWERING_MAP 中每个处理函数应可调用"""
    for op_name in _OPS_WITH_LOWERING:
        operation_name = _ALL_HIGH_OPS[op_name]
        if operation_name in _LOWERING_MAP:
            handler = _LOWERING_MAP[operation_name]
            assert callable(handler), (
                f"Op '{op_name}' 的 lowering handler 不可调用: {handler!r}"
            )


@pytest.mark.smoke
def test_high_level_abstract_ops_not_in_lowering_map():
    """高层抽象 Op 不应出现在 _LOWERING_MAP 中（它们在前置 pass 中展开）"""
    for op_name in _OPS_HIGH_LEVEL_ABSTRACT:
        operation_name = _ALL_HIGH_OPS[op_name]
        assert operation_name not in _LOWERING_MAP, (
            f"高层抽象 Op '{op_name}' 意外出现在 _LOWERING_MAP 中——"
            f"该 Op 应由前置 pass 展开，而非直接 lowering"
        )


@pytest.mark.smoke
def test_missing_lowering_ops_not_in_lowering_map():
    """已知缺失 lowering 的 Op 不应出现在 _LOWERING_MAP 中（作为参照基准）"""
    for op_name in _OPS_MISSING_LOWERING:
        operation_name = _ALL_HIGH_OPS[op_name]
        # 若某个 Op 已实现 lowering，此测试会失败——此时应将该 Op 移入 _OPS_WITH_LOWERING
        assert operation_name not in _LOWERING_MAP, (
            f"Op '{op_name}' 已实现 lowering，请将其从 _OPS_MISSING_LOWERING 移入 "
            f"_OPS_WITH_LOWERING 并更新本审计文件"
        )


@pytest.mark.smoke
def test_lowering_coverage_report():
    """打印完整覆盖报告（始终通过，用于 CI 可视化）"""
    total = len(_ALL_HIGH_OPS)
    with_lowering = len(_OPS_WITH_LOWERING)
    high_level = len(_OPS_HIGH_LEVEL_ABSTRACT)
    missing = len(_OPS_MISSING_LOWERING)

    print("\n" + "=" * 60)
    print("PlluHigh Op Lowering 覆盖审计报告")
    print("=" * 60)
    print(f"Op 总数:                    {total}")
    print(f"有 lowering (直接编译):     {with_lowering}")
    print(f"高层抽象 (前置 pass 展开):  {high_level}")
    print(f"缺失 lowering (已知缺口):   {missing}")
    print(f"覆盖率 (含高层展开):        {(with_lowering + high_level) / total:.0%}")
    print(f"直接 lowering 覆盖率:       {with_lowering / total:.0%}")
    print()

    print("[ 有 lowering 的 Op ]")
    for name in sorted(_OPS_WITH_LOWERING):
        print(f"  ✓ {name:30s}  {_ALL_HIGH_OPS[name]}")

    print()
    print("[ 高层抽象 Op（前置 pass 展开）]")
    for name in sorted(_OPS_HIGH_LEVEL_ABSTRACT):
        print(f"  ~ {name:30s}  {_ALL_HIGH_OPS[name]}")

    print()
    print("[ 缺失 lowering 的 Op（已知缺口）]")
    for name in sorted(_OPS_MISSING_LOWERING):
        print(f"  ✗ {name:30s}  {_ALL_HIGH_OPS[name]}")

    print("=" * 60)


# ================================================================== #
# 4. ElementwiseOp op code 完整性审计                                  #
# ================================================================== #

# 预期的 ElementwiseOp op code 映射（来自 hardware_spec.md §3.3）
_EXPECTED_ELEM_OP_CODES = {
    "add":         0,
    "sub":         1,
    "mul":         2,
    # 3 = DIV 保留（用 LUT reciprocal + MUL 替代）
    "max":         4,
    "min":         5,
    "abs":         6,
    "neg":         7,
    "select":      8,
    "gather":      9,
    "scatter":     10,
    "clamp":       11,
    "cast_i4_f16": 12,
    "cast_f16_i4": 13,
    "scale":       14,
}


@pytest.mark.smoke
@pytest.mark.parametrize("op_name,expected_code", _EXPECTED_ELEM_OP_CODES.items())
def test_elementwise_op_code_mapping(op_name, expected_code):
    """每个 elementwise op 应映射到正确的 op code"""
    assert op_name in _ELEM_OP_CODE, (
        f"ElementwiseOp '{op_name}' 未在 _ELEM_OP_CODE 中注册"
    )
    actual_code = _ELEM_OP_CODE[op_name]
    assert actual_code == expected_code, (
        f"ElementwiseOp '{op_name}' op code 错误: 期望={expected_code}, 实际={actual_code}"
    )


@pytest.mark.smoke
def test_elementwise_no_div_code():
    """op code 3 不应被 'div' 使用（硬件无除法器，用 LUT reciprocal+MUL 替代）"""
    assert "div" not in _ELEM_OP_CODE, (
        "'div' 不应在 _ELEM_OP_CODE 中，硬件无除法器，应通过 LUT reciprocal + MUL 实现"
    )
    # 确保 op code 3 未被任何 op 占用
    used_codes = set(_ELEM_OP_CODE.values())
    assert 3 not in used_codes, (
        "op code 3 被某个 op 占用，但硬件规格中该 slot 保留给 DIV（不应使用）"
    )


@pytest.mark.smoke
def test_elementwise_coverage_completeness():
    """_ELEM_OP_CODE 应包含所有预期 op，无多余项"""
    expected_keys = set(_EXPECTED_ELEM_OP_CODES.keys())
    actual_keys = set(_ELEM_OP_CODE.keys())

    missing = expected_keys - actual_keys
    extra = actual_keys - expected_keys

    assert not missing, f"_ELEM_OP_CODE 缺少以下 op: {sorted(missing)}"
    assert not extra, (
        f"_ELEM_OP_CODE 包含非预期 op（请更新本审计文件的 _EXPECTED_ELEM_OP_CODES）: "
        f"{sorted(extra)}"
    )


# ================================================================== #
# 5. LUT 激活函数完整性审计                                             #
# ================================================================== #

# lut_gen 中支持的激活函数（来自 _FUNC_MAP）
_EXPECTED_LUT_FUNCTIONS = {
    "gelu",
    "silu",
    "sigmoid",
    "exp",
    "tanh",
    "reciprocal",
}

# op_lowering._LUT_SLOT 中列出的激活函数（供 ActivationOp lowering 使用）
_ACTIVATION_OP_LUT_FUNCTIONS = {
    "gelu",
    "silu",
    "sigmoid",
    "tanh",
    "exp",
    "reciprocal",
}


@pytest.mark.smoke
@pytest.mark.parametrize("func_name", sorted(_EXPECTED_LUT_FUNCTIONS))
def test_lut_generate_table(func_name):
    """每个声明的激活函数都应能成功生成 LUT 表"""
    table, xmin, xmax = generate_lut_table(func_name)

    assert table.shape == (256,), (
        f"{func_name}: LUT 表 shape 应为 (256,), 实际={table.shape}"
    )
    assert table.dtype == np.float16, (
        f"{func_name}: LUT 表 dtype 应为 float16, 实际={table.dtype}"
    )
    assert float(xmin) < float(xmax), (
        f"{func_name}: xmin={xmin} 应小于 xmax={xmax}"
    )
    assert not np.all(np.isnan(table.astype(np.float32))), (
        f"{func_name}: LUT 表全为 NaN"
    )


@pytest.mark.smoke
def test_lut_func_map_matches_expected():
    """lut_gen._FUNC_MAP 应与预期函数集合一致"""
    actual = set(_FUNC_MAP.keys())
    expected = _EXPECTED_LUT_FUNCTIONS

    missing = expected - actual
    extra = actual - expected

    assert not missing, (
        f"lut_gen._FUNC_MAP 缺少以下函数（请在 lut_gen.py 中添加实现）: {sorted(missing)}"
    )
    assert not extra, (
        f"lut_gen._FUNC_MAP 包含非预期函数（请更新本审计文件的 _EXPECTED_LUT_FUNCTIONS）: "
        f"{sorted(extra)}"
    )


@pytest.mark.smoke
def test_activation_op_lut_functions_all_in_lut_gen():
    """ActivationOp 使用的所有激活函数都应在 lut_gen 中有实现"""
    for func_name in _ACTIVATION_OP_LUT_FUNCTIONS:
        assert func_name in _FUNC_MAP, (
            f"激活函数 '{func_name}' 在 ActivationOp lowering 中声明使用，"
            f"但 lut_gen._FUNC_MAP 中无对应实现"
        )
        # 进一步验证可以成功生成表
        try:
            table, xmin, xmax = generate_lut_table(func_name)
            assert table.shape == (256,)
        except Exception as e:
            pytest.fail(
                f"激活函数 '{func_name}' 在 lut_gen 中注册了但生成失败: {e}"
            )


@pytest.mark.smoke
def test_lut_unsupported_function_raises():
    """请求不支持的激活函数应抛出 ValueError（而非静默失败）"""
    with pytest.raises(ValueError, match="不支持的激活函数"):
        generate_lut_table("nonexistent_activation")


# ================================================================== #
# 6. OPERATION_NAME 命名规范审计                                        #
# ================================================================== #

@pytest.mark.smoke
def test_operation_names_use_pllu_high_prefix():
    """所有 PlluHigh Op 的 OPERATION_NAME 应以 'pllu_high.' 开头"""
    for op_class_name, op_name in _ALL_HIGH_OPS.items():
        assert op_name.startswith("pllu_high."), (
            f"Op '{op_class_name}' 的 OPERATION_NAME='{op_name}' "
            f"未以 'pllu_high.' 为前缀，违反命名规范"
        )


@pytest.mark.smoke
def test_operation_names_unique():
    """所有 PlluHigh Op 的 OPERATION_NAME 应唯一，无重复"""
    names = list(_ALL_HIGH_OPS.values())
    seen = set()
    duplicates = set()
    for name in names:
        if name in seen:
            duplicates.add(name)
        seen.add(name)
    assert not duplicates, (
        f"以下 OPERATION_NAME 重复出现（多个 Op 类使用同一名称）: {sorted(duplicates)}"
    )


@pytest.mark.smoke
def test_operation_names_no_algorithm_name():
    """Op 命名不应包含具体算法名（违反分层原则）"""
    # 根据 CLAUDE.md 编译器架构约束：禁止算法命名 Op
    forbidden_keywords = ["attention_score", "kv_cache", "ffn_gate", "swiglu"]
    for op_class_name, op_name in _ALL_HIGH_OPS.items():
        suffix = op_name.replace("pllu_high.", "")
        for kw in forbidden_keywords:
            assert kw not in suffix.lower(), (
                f"Op '{op_class_name}' 的 OPERATION_NAME='{op_name}' "
                f"包含算法名关键词 '{kw}'，违反编译器分层原则"
            )
