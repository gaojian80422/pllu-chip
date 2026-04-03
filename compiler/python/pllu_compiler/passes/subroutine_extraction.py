"""Pass 5.5: SubroutineExtraction — 将标记的重复指令区域提取为 CALL/RET 子程序

输入: op_lowering 输出的 PlluLow Module，含 sub.id/sub.role 标记 NOP
输出: 相同 Module，重复区域替换为 CALL，子程序体追加到 HALT 之后

算法:
  1. 收集所有 sub.id 标记区域（支持嵌套）
  2. 按 sub.id 分组，验证指令序列一致性
  3. 内层优先（深度从深到浅）处理
  4. 相同 sub.id 出现 ≥2 次且指令一致 → 提取
  5. 所有实例替换为 CALL，子程序体追加到 HALT 之后 + RET

地址解析:
  CALL imm 使用 sentinel 值 (_CALL_SENTINEL_BASE + subroutine_index)。
  子程序体按 sentinel index 顺序排列在 HALT 之后，每个以 RET 结尾。
  call_resolution_pass 在 inst_scheduling 之后运行，将 sentinel 值替换为
  真实 IRAM 绝对地址。

约束:
  - RAS 深度 4（最多 4 级嵌套 CALL）
  - 提取后标记 NOP 全部移除
"""
import sys
from dataclasses import dataclass, field

from mlir.ir import (
    Module, InsertionPoint, IntegerAttr, IntegerType, StringAttr, Location,
    Operation,
)
from pllu.dialects import pllu_low as lo

# CALL sentinel 基地址：imm = _CALL_SENTINEL_BASE + subroutine_index
# 用 0x8000 起始确保与合法 IRAM 地址不重叠（IRAM 最大 ~4096 条）
_CALL_SENTINEL_BASE = 0x8000


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _get_str_attr(op, name, default=""):
    try:
        return StringAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


@dataclass
class MarkedRegion:
    """一个由 sub.id/sub.role 标记包围的指令区域"""
    sub_id: str
    begin_idx: int      # begin 标记在 ops list 中的索引
    end_idx: int        # end 标记在 ops list 中的索引
    depth: int          # 嵌套深度（0 = 最外层）


def _op_signature(op) -> tuple:
    """返回 op 的签名（用于判断两个 op 是否功能等价）。

    跳过 sub.* 标记属性，只看 op name 和功能属性。
    """
    name = str(op.name)
    attrs = {}
    for attr_name in op.attributes:
        if attr_name.startswith("sub."):
            continue
        attrs[attr_name] = str(op.attributes[attr_name])
    return (name, tuple(sorted(attrs.items())))


def _print_signature_diff(sub_id: str, ref_sigs: list, other_sigs: list):
    """打印两组签名的详细差异，用于诊断提取失败"""
    len_ref, len_other = len(ref_sigs), len(other_sigs)
    if len_ref != len_other:
        print(f"  [diff] sub.id={sub_id}: 指令数不同 ({len_ref} vs {len_other})",
              file=sys.stderr)
    n = min(len_ref, len_other)
    diffs_shown = 0
    for i in range(n):
        if ref_sigs[i] != other_sigs[i]:
            ref_name, ref_attrs = ref_sigs[i]
            oth_name, oth_attrs = other_sigs[i]
            if ref_name != oth_name:
                print(f"  [diff] sub.id={sub_id} 指令#{i}: op 不同 "
                      f"{ref_name} vs {oth_name}", file=sys.stderr)
            else:
                # 找到不同的属性
                ref_dict = dict(ref_attrs)
                oth_dict = dict(oth_attrs)
                all_keys = set(ref_dict) | set(oth_dict)
                for k in sorted(all_keys):
                    rv = ref_dict.get(k, "<missing>")
                    ov = oth_dict.get(k, "<missing>")
                    if rv != ov:
                        print(f"  [diff] sub.id={sub_id} 指令#{i} {ref_name}: "
                              f"attr '{k}' = {rv} vs {ov}", file=sys.stderr)
            diffs_shown += 1
            if diffs_shown >= 10:
                remaining = sum(1 for j in range(i+1, n) if ref_sigs[j] != other_sigs[j])
                if remaining:
                    print(f"  [diff] ... 还有 {remaining} 处差异", file=sys.stderr)
                break


def _is_marker_nop(op) -> bool:
    """检查 op 是否为子程序标记 NOP"""
    if str(op.name) != lo.NopOp.OPERATION_NAME:
        return False
    return _get_str_attr(op, "sub.role") in ("begin", "end")


def _collect_regions(ops: list) -> list[MarkedRegion]:
    """扫描 ops 列表，收集所有标记区域（支持嵌套）。

    使用栈处理嵌套 begin/end 对。
    """
    regions = []
    stack = []  # (sub_id, begin_idx, depth)

    for idx, op in enumerate(ops):
        if not _is_marker_nop(op):
            continue
        role = _get_str_attr(op, "sub.role")
        sub_id = _get_str_attr(op, "sub.id")
        if role == "begin":
            stack.append((sub_id, idx, len(stack)))
        elif role == "end":
            if not stack:
                print(f"[subroutine_extraction] 警告: 孤立的 end 标记 sub.id={sub_id}",
                      file=sys.stderr)
                continue
            begin_id, begin_idx, depth = stack.pop()
            if begin_id != sub_id:
                print(f"[subroutine_extraction] 警告: begin/end sub.id 不匹配 "
                      f"({begin_id} vs {sub_id})", file=sys.stderr)
                continue
            regions.append(MarkedRegion(
                sub_id=sub_id,
                begin_idx=begin_idx,
                end_idx=idx,
                depth=depth,
            ))

    if stack:
        for sub_id, begin_idx, depth in stack:
            print(f"[subroutine_extraction] 警告: 未关闭的 begin 标记 "
                  f"sub.id={sub_id} at idx={begin_idx}", file=sys.stderr)

    return regions


def _region_body_signatures(ops: list, region: MarkedRegion) -> list[tuple]:
    """提取区域内的非标记 op 签名序列"""
    sigs = []
    for idx in range(region.begin_idx + 1, region.end_idx):
        op = ops[idx]
        if _is_marker_nop(op):
            continue
        sigs.append(_op_signature(op))
    return sigs


def _group_regions_by_id(regions: list[MarkedRegion]) -> dict[str, list[MarkedRegion]]:
    """按 sub.id 分组"""
    groups = {}
    for r in regions:
        groups.setdefault(r.sub_id, []).append(r)
    return groups


def subroutine_extraction_pass(module: Module) -> Module:
    """将标记的重复指令区域提取为 CALL/RET 子程序。

    处理顺序：内层（depth 大）优先。这样外层子程序体内已经包含 CALL 而非展开代码。

    CALL imm 使用 sentinel 值，由后续 call_resolution_pass 解析为真实地址。

    Args:
        module: op_lowering 输出的 PlluLow MLIR Module

    Returns:
        同一 Module 实例，原地修改
    """
    with module.context, Location.unknown():
        # 找到 func.FuncOp 的 block
        func_op = None
        for top_op in module.body.operations:
            if hasattr(top_op, 'operation') and str(top_op.operation.name) == "func.func":
                func_op = top_op
                break

        if func_op is None:
            block = module.body
        else:
            block = func_op.regions[0].blocks[0]

        # 收集当前 ops 列表
        ops = list(block.operations)

        # 收集标记区域
        regions = _collect_regions(ops)
        if not regions:
            return module

        # 按 sub.id 分组
        groups = _group_regions_by_id(regions)

        # 收集可提取的 sub.id（出现 ≥2 次且签名一致）
        extractable_ids = []
        max_depth_by_id = {}
        for sub_id, group in groups.items():
            if len(group) < 2:
                continue
            ref_sigs = _region_body_signatures(ops, group[0])
            all_same = True
            for r in group[1:]:
                other_sigs = _region_body_signatures(ops, r)
                if other_sigs != ref_sigs:
                    all_same = False
                    print(f"[subroutine_extraction] 警告: sub.id={sub_id} "
                          f"的实例指令序列不一致，跳过", file=sys.stderr)
                    # 详细诊断: 打印签名差异
                    _print_signature_diff(sub_id, ref_sigs, other_sigs)
                    break
            if all_same and len(ref_sigs) > 0:
                extractable_ids.append(sub_id)
                max_depth_by_id[sub_id] = max(r.depth for r in group)

        if not extractable_ids:
            _remove_marker_nops(ops)
            return module

        # 按深度降序排序（内层优先提取）
        extractable_ids.sort(key=lambda sid: max_depth_by_id[sid], reverse=True)

        # 逐层提取
        subroutine_counter = 0
        for sub_id in extractable_ids:
            _extract_one_subroutine(block, sub_id, subroutine_counter)
            subroutine_counter += 1

        # 清除所有剩余标记 NOP
        _remove_marker_nops(list(block.operations))

    return module


def _extract_one_subroutine(block, sub_id: str, subroutine_index: int):
    """从 block 中提取一个 sub_id 的所有实例为子程序。

    CALL imm = _CALL_SENTINEL_BASE + subroutine_index
    子程序体追加到 HALT 之后（或 func.return 之前），以 RET 结尾。
    """
    ops = list(block.operations)
    regions = _collect_regions(ops)
    my_regions = [r for r in regions if r.sub_id == sub_id]

    if len(my_regions) < 2:
        return

    # 验证签名一致性
    ref_sigs = _region_body_signatures(ops, my_regions[0])
    for r in my_regions[1:]:
        if _region_body_signatures(ops, r) != ref_sigs:
            return

    # 收集第一个实例的 body ops（用于复制到子程序区域）
    first_region = my_regions[0]
    body_ops_data = []
    for idx in range(first_region.begin_idx + 1, first_region.end_idx):
        op = ops[idx]
        if _is_marker_nop(op):
            continue
        body_ops_data.append(_snapshot_op(op))

    if not body_ops_data:
        return

    sentinel = _CALL_SENTINEL_BASE + subroutine_index

    # 找到插入子程序体的位置：func.return 之前
    ops = list(block.operations)
    insert_before_op = None
    for op in ops:
        if str(op.name) == "func.return":
            insert_before_op = op
            break

    if insert_before_op is None:
        ip = InsertionPoint(block)
    else:
        ip = InsertionPoint(insert_before_op)

    # 插入子程序体 + RET
    with ip:
        for op_data in body_ops_data:
            _rebuild_op(op_data)
        lo.RetOp.build()

    # 从后往前删除所有实例的 body，替换为 CALL
    ops = list(block.operations)
    regions = _collect_regions(ops)
    my_regions = [r for r in regions if r.sub_id == sub_id]
    my_regions.sort(key=lambda r: r.begin_idx, reverse=True)

    for region in my_regions:
        begin_op = ops[region.begin_idx]
        call_ip = InsertionPoint(begin_op)
        with call_ip:
            lo.CallOp.build(sentinel)

        # 删除 begin ~ end 标记及中间所有 ops
        current_ops = list(block.operations)
        begin_found = False
        to_erase = []
        for cur_op in current_ops:
            if cur_op == begin_op:
                begin_found = True
            if begin_found:
                to_erase.append(cur_op)
                if _is_marker_nop(cur_op) and _get_str_attr(cur_op, "sub.role") == "end" \
                        and _get_str_attr(cur_op, "sub.id") == sub_id:
                    break
        for op_to_erase in to_erase:
            op_to_erase.erase()


def _remove_marker_nops(ops: list):
    """删除所有子程序标记 NOP（sub.role = begin/end）"""
    to_erase = [op for op in ops if _is_marker_nop(op)]
    for op in to_erase:
        op.erase()


def call_resolution_pass(module: Module) -> Module:
    """将 CALL sentinel 地址解析为真实 IRAM 绝对地址。

    此 pass 在 inst_scheduling 之后运行，因为 scheduling 可能插入 NOP
    改变指令位置。

    算法:
    1. 扫描所有 pllu_low ops，计算每条指令的 IRAM 地址
    2. 找到 HALT 之后的子程序区域
    3. 子程序按 sentinel index 排序（即出现顺序），每个以 RET 结尾
    4. 建立 sentinel → 子程序首条指令 IRAM 地址的映射
    5. 回填所有 CALL 的 imm 值
    """
    func_op = None
    for top_op in module.body.operations:
        if hasattr(top_op, 'operation') and str(top_op.operation.name) == "func.func":
            func_op = top_op
            break

    if func_op is None:
        return module

    block = func_op.regions[0].blocks[0]
    ops = list(block.operations)

    # 检查是否存在 sentinel CALL
    has_sentinel = False
    for op in ops:
        if str(op.name) == lo.CallOp.OPERATION_NAME:
            imm = _get_i32(op, "imm", 0)
            if imm >= _CALL_SENTINEL_BASE:
                has_sentinel = True
                break

    if not has_sentinel:
        return module

    # 计算每条 pllu_low op 的 IRAM 地址
    op_addrs = []  # (op, iram_addr)
    addr = 0
    for op in ops:
        if str(op.name).startswith("pllu_low."):
            op_addrs.append((op, addr))
            addr += 1

    # 找到 HALT 之后的子程序区域，按 RET 分割
    halt_addr = None
    halt_op_idx = None
    for i, (op, a) in enumerate(op_addrs):
        if str(op.name) == lo.HaltOp.OPERATION_NAME:
            halt_addr = a
            halt_op_idx = i
            break

    if halt_addr is None:
        return module

    # 收集子程序起始地址（HALT 之后，每个子程序以 RET 结尾）
    subroutine_start_addrs = []
    in_subroutine = False
    for i in range(halt_op_idx + 1, len(op_addrs)):
        op, a = op_addrs[i]
        if not in_subroutine:
            # 子程序开始
            subroutine_start_addrs.append(a)
            in_subroutine = True
        if str(op.name) == lo.RetOp.OPERATION_NAME:
            in_subroutine = False

    # 建立 sentinel → 真实地址映射
    sentinel_to_addr = {}
    for idx, start_addr in enumerate(subroutine_start_addrs):
        sentinel = _CALL_SENTINEL_BASE + idx
        sentinel_to_addr[sentinel] = start_addr

    # 回填 CALL 地址
    with module.context:
        for op in ops:
            if str(op.name) == lo.CallOp.OPERATION_NAME:
                imm = _get_i32(op, "imm", 0)
                if imm in sentinel_to_addr:
                    op.attributes["imm"] = _i32_attr(sentinel_to_addr[imm])

    return module


def _get_i32(op, name, default=0):
    try:
        return IntegerAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


def _snapshot_op(op) -> dict:
    """捕获 op 的所有信息，用于后续在新位置重建。"""
    data = {"name": str(op.name), "attrs": {}}
    for attr_name in op.attributes:
        if attr_name.startswith("sub."):
            continue
        data["attrs"][attr_name] = op.attributes[attr_name]
    return data


def _rebuild_op(op_data: dict):
    """根据快照数据在当前 InsertionPoint 重建 op。"""
    return Operation.create(op_data["name"], attributes=op_data["attrs"])
