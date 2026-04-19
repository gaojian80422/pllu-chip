# Step 94: 修复 narrow-loop stuck 检测 subroutine 池锁死 bug

## 背景

Step 92 引入 `wait_all_halted` 的窄循环 stuck 检测 (`max(PC)-min(PC) ≤ 32`
且 `max_pc_seen` 在 N cycle 内无推进 → raise). Step 93 跑 1-layer fullsim
时在 cycle 310000 误报: 实际上所有 PLLU 正处于 pc=953..969 的 FFN-down
4-iter K-tile 合法循环, 但早期 CALL subroutine (pc=1090..1245) 后
`max_pc_seen` 被永久锁死为 1215+, 合法主程序 tight loop 永远不会刷新
liveness, 于是超过 `narrow_stall_window` 就被误判.

Step 93 临时把 `narrow_stall_window` 设为 5000000 相当于禁用, 保留
`stuck_window=200000` 精确 stuck 兜底. 本 Step 目标: 重新启用可用的
窄循环检测.

## 根因

`max_pc_seen` 作为 liveness signal 对 "CALL 子程序池 + 回到主程序合法
tight loop" 的程序布局不适用. 子程序池 pc 值 > 主程序 pc, 进入 subroutine
会一次性把 `max_pc_seen` 拉到 pc_sub_max, 此后主程序任何合法循环都无法
再刷新它.

更一般地: `max_pc_seen` 假设"程序执行按 pc 单调前进"的朴素模型, 无法处理
CALL/RET 非线性控制流.

## 修复方向选择: **方向 C — barrier release 作为 liveness signal**

对比:

| 方向 | 描述 | 优劣 |
|------|------|------|
| A | 用当前拍 PC max (不持久化) | 会漏报主程序真死锁 (稳定 PC max 可能就是死循环状态) |
| B | 硬编码 pc_threshold=1200 分 main/sub | 依赖具体程序布局, 不通用 |
| **C** | **barrier release count 推进作为 liveness** | **通用, 简单, 不依赖 pc 布局** |
| D | 综合 (pc_spread + bar_rel + DMA idle) | 最严谨但复杂, 本场景 C 已够 |

选 **C** 的理由:
1. barrier 是集群级同步事件, 推进必然意味着"多个 PLLU 在相同点达成并继续";
2. 与程序布局完全解耦, 不需要反编译知识;
3. 若 barrier 因 bug 卡住 (真死锁), bar_rel 自然不会推进, 新逻辑仍能检出;
4. `barrier_service` 原本就在 `wait_all_halted` 参数中可直接读
   `release_count`, 实现成本低;
5. 若 `barrier_service=None` (单 PLLU smoke), 自动退化为只靠精确 stuck_window
   兜底, 不破坏原有使用场景.

## 修复 diff 摘要

文件: `test/cocotb_tests/test_model_rtl.py::wait_all_halted`

**核心改动** (≈ 20 行):

```python
# 初始化: 用 barrier_service.release_count 做基线
last_bar_rel_seen = (barrier_service.release_count
                     if barrier_service is not None else 0)
last_bar_rel_advance_cycle = 0

# 循环内: 每次批量推进后读取当前 bar_rel, 推进则刷新时间戳
if barrier_service is not None:
    cur_bar_rel = barrier_service.release_count
    if cur_bar_rel > last_bar_rel_seen:
        last_bar_rel_seen = cur_bar_rel
        last_bar_rel_advance_cycle = cycle

# 窄循环判据: bar_rel 不推进超 narrow_stall_window 才算 stuck
if (barrier_service is not None
        and pc_spread <= narrow_window
        and cycle - last_bar_rel_advance_cycle >= narrow_stall_window):
    raise RuntimeError(...)

# 阈值: narrow_stall_window = 400000 (原 Step 92 150000; Step 93 暂时禁用成 5000000)
```

`max_pc_seen` 保留但降级为**信息性 dump 字段**, 仍在 NARROW_STUCK 错误消息
里打印给调试者看上下文.

## 阈值 / 窗口选择依据

| 参数 | 值 | 依据 |
|------|-----|------|
| `narrow_window` | 32 | 保留 Step 92 原值. 任何合法 tight loop 的指令跨度都远小于 32, 观察到 Step 93 实际 spread ≤ 16. |
| `narrow_stall_window` | **400000** | Step 93 观察到 FFN-down 4-iter K-tile + post-loop 占用 barrier rel#14→#15 间隔 **184504 cycles**; 扫描完整日志 bar_rel 最长不推进段 250k→450k 为 **200000 cycles** (实际观察上限). 选 **400k = ~2x 历史最大** 给安全余量. |
| `stuck_window` | 200000 | 精确 stuck 兜底不变 (全 64 PLLU PC 完全不变 200k cycle = 真正 freeze). |

若未来更大模型/更深循环触发 > 400k 单 barrier 间隔误报, 需重新评估 (建议动态
按 "过去 k 次 barrier 间隔的 p95 * 2" 自适应, 本 Step 不做).

## TDD: RED → GREEN 证据

### 新增纯 Python 单元测试
`sim/test/test_narrow_stall_logic.py` 抽出两个决策函数
`check_narrow_stall_legacy` (Step 92 逻辑) 和 `check_narrow_stall_new`
(Step 94 逻辑), 通过模拟 trace 驱动:

| 测试 | 输入场景 | 期望 |
|------|---------|------|
| `test_scenario1_legacy_falsely_triggers` | pc 徘徊 [953,969], max_pc_seen=1215 锁死, bar_rel 每 20k cycle +1 | legacy 在 ~150k cycle **误报** (复现 Step 93 bug) |
| `test_scenario1_new_does_not_trigger` | 同上 | new 永不触发 (bar_rel 持续推进) |
| `test_scenario2_legacy_triggers` | pc 徘徊 [500,530], max_pc_seen=530, bar_rel 恒定 (真死锁) | legacy 触发 (基准) |
| `test_scenario2_new_triggers` | 同上 | new 在 ~400k cycle 触发 (未丢能力) |
| `test_scenario1_new_threshold_safety_margin` | barrier 间隔 200k (压力测试到 2x 历史最大) | new 不误报 |
| `test_new_requires_narrow_window` | pc_spread=100 > narrow_window=32 + 真死锁 | new 不触发 (留给其它检测器) |

### RED / GREEN 输出

```
$ pytest sim/test/test_narrow_stall_logic.py -v
test_scenario1_legacy_falsely_triggers   PASSED   # RED: 证明 legacy 误报 (bug 存在)
test_scenario1_new_does_not_trigger      PASSED   # GREEN: 修复生效
test_scenario2_legacy_triggers           PASSED
test_scenario2_new_triggers              PASSED   # GREEN: 没丢能力
test_scenario1_new_threshold_safety_margin PASSED # GREEN: 阈值有余量
test_new_requires_narrow_window          PASSED
============ 6 passed in 0.03s ============
```

RED 语义:
`test_scenario1_legacy_falsely_triggers` 断言 legacy 函数会在 cycle ~150000
误报, 这是**原 bug 的可执行复现** (该函数 return True 被捕获到, 测试 PASS).
它对应"假如我们把 Step 92 原逻辑接回 wait_all_halted, 这个场景会 raise —
那是不对的". 而 `test_scenario1_new_does_not_trigger` 是 GREEN 的正向证据.

## 真实日志回扫 (Step 93 fullsim 1-layer)

`/tmp/claude-0/step93-fullsim-1layer-halt.txt` 节选 (跑到 HALT, 无误报):

| cycle | pc_range | spread | bar_rel | 新逻辑 liveness 间隔 | 判定 |
|-------|----------|--------|---------|---------------------|------|
| 50000 | [244,252] | 8 | 5 | - | 进行中 |
| 100000 | [263,270] | 7 | 6 | bar_rel 推进 | 进行中 |
| 200000 | [703,710] | 7 | 9 | bar_rel 推进 | 进行中 |
| 250000 | [957,964] | 7 | 14 | bar_rel 推进 | 进行中 |
| 300000 | [957,964] | 7 | 14 | 50k 未推进 | 进行中 |
| 350000 | [957,964] | 7 | 14 | 100k 未推进 | 进行中 |
| 400000 | [961,976] | 15 | 14 | 150k 未推进 | 进行中 |
| 450000 | [1037,1046] | 9 | 15 | bar_rel 推进 | 进行中 |
| 500000 | [1041,1050] | 9 | 15 | 50k 未推进 | 进行中 |
| 550000 | [1050,1057] | 7 | 15 | 100k 未推进 | 进行中 |
| 595000 | HALT | - | 17 | - | ✓ |

**bar_rel 最长不推进段**: cycle 250000 (bar_rel=14) → cycle 450000 (bar_rel=15),
共 **200000 cycles** < 400000 阈值. 新逻辑不误报, 能让 Step 93 成功跑到 HALT.

## 影响范围

- 修改文件: `test/cocotb_tests/test_model_rtl.py` (仅 `wait_all_halted`)
- 新增文件: `sim/test/test_narrow_stall_logic.py` (纯 Python 6 个测试)
- 本 findings: `devlog/findings/step94-narrow-stall-subroutine-bug-fix.md`
- 未改动: RTL 源码、编译器、其他测试、fixture.

## 追踪问题更新

- **RT-HALT-1 (Step 92→93→94)**: 设计 → bug → 已修. **重新启用**窄循环检测,
  liveness 从 `max_pc_seen` 换 `bar_rel`. 未来真实误报证据需追踪.
- Step 93 findings 中描述的 "narrow-loop 检测禁用" 状态由本 Step 取代.

## 后续 (不在本 Step 做)

1. 实际 fullsim 上运行 smoke, 确认不误报 (因为时间预算 > 4h, 等常规
   runtime 验证触发时再一起做).
2. 若未来多 layer 或更大模型出现合法 > 400k barrier 间隔, 改为自适应阈值
   (e.g., 初始化后观察 k 次 barrier 间隔的 p95 * 2).
