"""Overlay Split Pass: 将编码后的指令序列按容量阈值切分为多个 overlay 段。

当总指令数超过 IRAM 容量时，按 HALT 边界切分为多段，
每段尾部插入 OVERLAY_LOAD 指令。首段作为 bootstrap，后续段作为 overlay。
"""

from sim.isa import Opcode, Instruction, encode, decode


def overlay_split_pass(instructions: list[int],
                       max_phase_size: int = 1024,
                       ) -> dict:
    """将指令列表按容量切分为 overlay 段。

    Args:
        instructions:    32-bit 编码指令列表
        max_phase_size:  单段最大指令数（默认 1024）

    Returns:
        dict:
            "bootstrap": list[int]     — 首段指令
            "overlays": list[dict]     — overlay 段列表，每项:
                {"instructions": list[int], "overlay_id": int}
            "needs_overlay": bool      — 是否需要 overlay
    """
    total = len(instructions)

    # 不需要切分
    if total <= max_phase_size:
        return {
            "bootstrap": instructions,
            "overlays": [],
            "needs_overlay": False,
        }

    # 找所有 HALT 位置（含 index）作为切分候选
    halt_positions = []
    for i, word in enumerate(instructions):
        if decode(word).opcode == Opcode.HALT:
            halt_positions.append(i)

    # 贪心切分: 在 HALT 边界处切分，每段不超过 max_phase_size
    segments = []  # list of (start, end_inclusive)
    seg_start = 0

    for halt_pos in halt_positions:
        seg_len = halt_pos - seg_start + 1
        if seg_len > max_phase_size:
            # 需要在此之前切分 — 使用上一个 HALT 作为切分点
            # (如果 segments 非空，上一段已经处理过；这说明两个 HALT 间距太大)
            # 强制在 max_phase_size-1 处切分，留 1 条空间给 OVERLAY_LOAD
            segments.append((seg_start, seg_start + max_phase_size - 2))
            seg_start = seg_start + max_phase_size - 1
        # 把到 halt_pos 为止的部分作为一段
        if halt_pos >= seg_start:
            segments.append((seg_start, halt_pos))
            seg_start = halt_pos + 1

    # 处理最后 HALT 之后的剩余
    if seg_start < total:
        segments.append((seg_start, total - 1))

    # 合并: 尝试把小段合并到前一个段（不超过 max_phase_size）
    merged = [segments[0]]
    for seg in segments[1:]:
        prev_start, prev_end = merged[-1]
        new_end = seg[1]
        if new_end - prev_start + 1 <= max_phase_size:
            merged[-1] = (prev_start, new_end)
        else:
            merged.append(seg)
    segments = merged

    if len(segments) <= 1:
        return {
            "bootstrap": instructions,
            "overlays": [],
            "needs_overlay": False,
        }

    # 子程序保护: 扫描 CALL 目标, 确保所有子程序在 bootstrap 内
    # 子程序由 subroutine_extraction 放置在指令尾部,
    # 如果 CALL 目标超出首段范围, 扩展首段包含子程序
    call_targets = set()
    for word in instructions:
        inst = decode(word)
        if inst.opcode == Opcode.CALL:
            call_targets.add(inst.imm)
    if call_targets:
        max_call_target = max(call_targets)
        first_end = segments[0][1]
        if max_call_target > first_end:
            # 扩展首段到包含所有子程序
            segments[0] = (segments[0][0], max(first_end, total - 1))
            # 重新切分: 只保留首段 (子程序需要全在 bootstrap)
            segments = [segments[0]]

    if len(segments) <= 1:
        return {
            "bootstrap": instructions,
            "overlays": [],
            "needs_overlay": False,
        }

    # 构建结果
    overlay_load_inst = lambda oid: encode(Instruction(Opcode.OVERLAY_LOAD, imm=oid))

    bootstrap = list(instructions[segments[0][0]:segments[0][1] + 1])
    # bootstrap 尾部: 替换 HALT 为 OVERLAY_LOAD 0
    if bootstrap and decode(bootstrap[-1]).opcode == Opcode.HALT:
        bootstrap[-1] = overlay_load_inst(0)
    else:
        bootstrap.append(overlay_load_inst(0))

    overlays = []
    for idx in range(1, len(segments)):
        seg_start, seg_end = segments[idx]
        seg_insts = list(instructions[seg_start:seg_end + 1])
        overlay_id = idx - 1

        # 非最后段: 尾部替换 HALT 为 OVERLAY_LOAD next_id
        if idx < len(segments) - 1:
            next_id = idx
            if seg_insts and decode(seg_insts[-1]).opcode == Opcode.HALT:
                seg_insts[-1] = overlay_load_inst(next_id)
            else:
                seg_insts.append(overlay_load_inst(next_id))
        # 最后段保留 HALT

        overlays.append({
            "instructions": seg_insts,
            "overlay_id": overlay_id,
        })

    return {
        "bootstrap": bootstrap,
        "overlays": overlays,
        "needs_overlay": True,
    }
