"""Step 94: narrow-loop stuck 检测逻辑的纯 Python 单元测试.

背景:
Step 92 引入的 `wait_all_halted` narrow-loop stuck 检测, 用 `max_pc_seen`
作为 liveness signal. Step 93 发现: 程序含 subroutine 池 (pc >= 1215),
早期主程序 CALL subroutine 后 `max_pc_seen` 锁死在 1215+, 主程序回到
pc < 1215 的合法 tight loop (FFN-down K-tile pc=953..969 等) 时永远
不会刷新 liveness, 导致超过 `narrow_stall_window` 就误报 stuck.

Step 94 修复方向 C: 改用 barrier release count (`bar_rel`) 作为 liveness
signal. 只要 barrier 推进, 说明集群整体在前进, 不是死锁; 配合已有的
精确 stuck_window=200000 作为兜底.

本测试用纯函数 `check_narrow_stall` 模拟决策逻辑 (从 wait_all_halted
抽出来), 构造:
  场景 1 (合法深层循环): pc 徘徊 [953,969] + max_pc_seen=1215 +
     bar_rel 每 ~20k cycle 推进 → 旧逻辑误报, 新逻辑不报.
  场景 2 (真实死锁): pc 徘徊 [500,530] + max_pc_seen=530 + bar_rel 恒定
     → 两版逻辑都报.

测试同时跑 legacy 逻辑(RED, 证明旧的在场景 1 误报) 和新逻辑 (GREEN).
"""
from __future__ import annotations

from dataclasses import dataclass


# -------- Legacy (Step 92) 逻辑: max_pc_seen 作为 liveness --------
def check_narrow_stall_legacy(pc_spread: int,
                              cycle: int,
                              last_max_pc_advance_cycle: int,
                              narrow_window: int = 32,
                              narrow_stall_window: int = 150000) -> bool:
    """Legacy Step 92 逻辑: pc_spread <= window 且 max_pc 在 N cycle 未推进 → stuck."""
    return (pc_spread <= narrow_window
            and cycle - last_max_pc_advance_cycle >= narrow_stall_window)


# -------- New (Step 94) 逻辑: bar_rel 作为 liveness --------
def check_narrow_stall_new(pc_spread: int,
                           cycle: int,
                           last_bar_rel_advance_cycle: int,
                           narrow_window: int = 32,
                           narrow_stall_window: int = 400000) -> bool:
    """Step 94 逻辑: pc_spread <= window 且 bar_rel 在 N cycle 未推进 → stuck.

    bar_rel 推进 = 集群里至少有一个 barrier 刚释放, 证明大家一起往前走了一步,
    不是死锁. 配合 stuck_window=200000 (精确 pc 不变) 兜底真正的死锁.
    """
    return (pc_spread <= narrow_window
            and cycle - last_bar_rel_advance_cycle >= narrow_stall_window)


# -------- 仿真 helper: 驱动 cycle 循环, 产生两个场景的时序轨迹 --------
@dataclass
class SimState:
    """模拟 wait_all_halted 循环里的内部状态."""
    cycle: int = 0
    max_pc_seen: int = 0
    last_max_pc_advance_cycle: int = 0
    last_bar_rel: int = 0
    last_bar_rel_advance_cycle: int = 0


def step_state(state: SimState, cur_max_pc: int, bar_rel: int, now_cycle: int):
    """更新 state 内 max_pc / bar_rel 的推进时间戳."""
    if cur_max_pc > state.max_pc_seen:
        state.max_pc_seen = cur_max_pc
        state.last_max_pc_advance_cycle = now_cycle
    if bar_rel > state.last_bar_rel:
        state.last_bar_rel = bar_rel
        state.last_bar_rel_advance_cycle = now_cycle
    state.cycle = now_cycle


# -------- 场景生成器 --------
def make_scenario_1_trace():
    """场景 1: 合法 FFN-down K-tile loop.

    - max_pc_seen=1215 (曾 CALL subroutine), 之后永不再触及 pc>=1215.
    - 当前 PCs 徘徊 [953, 969], spread=16 (<= 32).
    - bar_rel 每 ~20k cycle 递增 1 (正常 barrier 节奏).
    - cycle 0 时 bar_rel=10 (此前已有 10 次 barrier release).
    返回: [(cycle, cur_max_pc, bar_rel), ...] 每 5000 cycle 一个采样.
    """
    trace = []
    bar_rel = 10
    last_bar_cycle = 0
    for cycle in range(5000, 500000 + 1, 5000):
        if cycle - last_bar_cycle >= 20000:
            bar_rel += 1
            last_bar_cycle = cycle
        # 当前 PC 徘徊 953..969, pc_spread=16
        cur_max_pc = 969
        trace.append((cycle, cur_max_pc, bar_rel))
    return trace


def make_scenario_2_trace():
    """场景 2: 真实死锁.

    - max_pc_seen=530, PCs 徘徊 [500, 530], spread=30.
    - bar_rel 恒定不变 (死锁, barrier 永远不 release).
    - cycle 0 时 bar_rel=5.
    返回: 同上格式.
    """
    trace = []
    bar_rel = 5  # 恒定
    for cycle in range(5000, 500000 + 1, 5000):
        cur_max_pc = 530
        trace.append((cycle, cur_max_pc, bar_rel))
    return trace


# -------- 实际测试: 跑 trace + 调 check_* 观察 stuck 触发 cycle --------
def run_trace_with_detector(
        trace,
        initial_max_pc_seen: int,
        initial_bar_rel: int,
        detector: str,
        narrow_stall_window: int,
        pc_spread: int = 16):
    """遍历 trace 驱动 state 并调用 detector, 返回首次触发 stuck 的 cycle (-1 若无).

    detector: "legacy" | "new"
    """
    state = SimState(
        max_pc_seen=initial_max_pc_seen,
        last_max_pc_advance_cycle=0,
        last_bar_rel=initial_bar_rel,
        last_bar_rel_advance_cycle=0,
    )
    for (cycle, cur_max_pc, bar_rel) in trace:
        step_state(state, cur_max_pc, bar_rel, cycle)
        if detector == "legacy":
            triggered = check_narrow_stall_legacy(
                pc_spread=pc_spread,
                cycle=cycle,
                last_max_pc_advance_cycle=state.last_max_pc_advance_cycle,
                narrow_stall_window=narrow_stall_window,
            )
        elif detector == "new":
            triggered = check_narrow_stall_new(
                pc_spread=pc_spread,
                cycle=cycle,
                last_bar_rel_advance_cycle=state.last_bar_rel_advance_cycle,
                narrow_stall_window=narrow_stall_window,
            )
        else:
            raise ValueError(detector)
        if triggered:
            return cycle
    return -1


# ============ TESTS ============

def test_scenario1_legacy_falsely_triggers():
    """Legacy 逻辑在场景 1 (合法深层循环) 误报 stuck.

    这是 Step 93 报告的 bug 表现, 证明旧逻辑有问题.
    max_pc_seen 从 cycle 0 开始就是 1215, cur_max_pc=969 不会刷新,
    所以 last_max_pc_advance_cycle 永远停在 0, narrow_stall_window=150000
    后必然触发.
    """
    trace = make_scenario_1_trace()
    triggered_at = run_trace_with_detector(
        trace,
        initial_max_pc_seen=1215,  # 锁死态
        initial_bar_rel=10,
        detector="legacy",
        narrow_stall_window=150000,
    )
    # 应该在 cycle ~150000 首次触发 (误报)
    assert triggered_at >= 0, "legacy 应该触发"
    assert 145000 <= triggered_at <= 160000, (
        f"legacy 预期在 cycle ~150000 误报, 实际 {triggered_at}")


def test_scenario1_new_does_not_trigger():
    """新逻辑在场景 1 不应触发 (因为 bar_rel 每 20k cycle 推进).

    bar_rel 推进间隔 20k < narrow_stall_window=400k, 所以
    last_bar_rel_advance_cycle 持续刷新, 永远不达到 400k 阈值.
    """
    trace = make_scenario_1_trace()
    triggered_at = run_trace_with_detector(
        trace,
        initial_max_pc_seen=1215,
        initial_bar_rel=10,
        detector="new",
        narrow_stall_window=400000,
    )
    assert triggered_at == -1, (
        f"new 不应在合法深层循环中触发, 但在 cycle {triggered_at} 触发")


def test_scenario2_legacy_triggers():
    """Legacy 在真实死锁场景仍能触发 (基准)."""
    trace = make_scenario_2_trace()
    triggered_at = run_trace_with_detector(
        trace,
        initial_max_pc_seen=530,
        initial_bar_rel=5,
        detector="legacy",
        narrow_stall_window=150000,
        pc_spread=30,
    )
    assert triggered_at >= 0 and triggered_at <= 160000, (
        f"legacy 在死锁应触发, 实际 {triggered_at}")


def test_scenario2_new_triggers():
    """新逻辑在真实死锁场景必须触发 (没丢能力).

    bar_rel 恒定 → last_bar_rel_advance_cycle 停在 0 → cycle>=400k 时触发.
    """
    trace = make_scenario_2_trace()
    triggered_at = run_trace_with_detector(
        trace,
        initial_max_pc_seen=530,
        initial_bar_rel=5,
        detector="new",
        narrow_stall_window=400000,
        pc_spread=30,
    )
    assert triggered_at >= 0, "new 必须在真实死锁触发"
    assert 395000 <= triggered_at <= 410000, (
        f"new 预期在 cycle ~400000 触发, 实际 {triggered_at}")


def test_scenario1_new_threshold_safety_margin():
    """阈值选择: narrow_stall_window=400000 对 Step 93 观察的
    rel#14→rel#15 间隔 184504 cycles 有 ~2x 余量.

    模拟 barrier 间隔最长 200k (2x 安全余量内) 时, 新逻辑仍不触发.
    """
    # barrier 间隔 200k (压力测试接近阈值)
    trace = []
    bar_rel = 0
    last_bar_cycle = 0
    for cycle in range(5000, 700000 + 1, 5000):
        if cycle - last_bar_cycle >= 200000:
            bar_rel += 1
            last_bar_cycle = cycle
        trace.append((cycle, 969, bar_rel))
    triggered_at = run_trace_with_detector(
        trace,
        initial_max_pc_seen=1215,
        initial_bar_rel=0,
        detector="new",
        narrow_stall_window=400000,
    )
    assert triggered_at == -1, (
        f"200k barrier 间隔 (2x 历史最大) 新逻辑仍不应触发, 实际 {triggered_at}")


def test_new_requires_narrow_window():
    """新逻辑只在 pc_spread <= narrow_window 时才可能触发.

    如果 pc_spread=100 (全 PLLU 散开), 即使 bar_rel 卡住也不报 narrow stuck
    (留给其它检测器处理).
    """
    trace = make_scenario_2_trace()
    triggered_at = run_trace_with_detector(
        trace,
        initial_max_pc_seen=530,
        initial_bar_rel=5,
        detector="new",
        narrow_stall_window=400000,
        pc_spread=100,  # > narrow_window
    )
    assert triggered_at == -1, (
        f"pc_spread=100 > narrow_window=32 时不应触发, 实际 {triggered_at}")
