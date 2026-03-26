# 子程序提取 + 指令压缩 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将 Qwen 2.5-0.5B 单层 3025 条指令通过 CALL/RET 子程序提取 + 分支压缩降至 ≤1024，适配 ASIC IRAM 硬件上限。

**Architecture:** op_lowering 生成指令时用 attribute 标记子程序边界；新增 subroutine_extraction_pass 在 op_lowering 之后将重复标记区域提取为子程序（以 RET 结尾），原位替换为参数设置 + CALL；同时将 RMSNorm prescale 多分支展开重构为循环查表以压缩指令数。

**Tech Stack:** Python 3.11, MLIR Python Bindings, pytest

**Spec:** `docs/superpowers/specs/2026-03-26-subroutine-extraction-design.md`

---

## Chunk 1: 基础设施 — PlluLow CALL/RET + skip_scheduling 修复

### Task 1: PlluLow CallOp / RetOp 定义

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_low.py:1144-1200` (新增 Op 类 + 注册到 ALL_OPS)
- Test: `compiler/tests/pytest/test_dialect_bindings.py`

- [ ] **Step 1: 写 CallOp/RetOp 测试**

```python
# test_dialect_bindings.py — 在现有测试类中新增
def test_call_op_roundtrip(self):
    """CallOp 应携带 target_addr 立即数。"""
    with self.ctx, Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            lo.CallOp.build(0x100)
    op = list(mod.body.operations)[0]
    assert lo.CallOp.isa(op)
    assert lo.CallOp.imm(op) == 0x100

def test_ret_op_roundtrip(self):
    """RetOp 无操作数。"""
    with self.ctx, Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            lo.RetOp.build()
    op = list(mod.body.operations)[0]
    assert lo.RetOp.isa(op)
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_dialect_bindings.py -k "call_op or ret_op" -v`
Expected: FAIL — `AttributeError: module 'pllu.dialects.pllu_low' has no attribute 'CallOp'`

- [ ] **Step 3: 实现 CallOp 和 RetOp**

在 `pllu_low.py` 的 CmpROp 类之后（~line 1144）新增：

```python
class CallOp:
    """CALL imm — 压入 PC+1 到 RAS，跳转到 imm 地址"""
    OPERATION_NAME = "pllu_low.call"

    @staticmethod
    def build(target_addr):
        return Operation.create(
            CallOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(target_addr)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == CallOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class RetOp:
    """RET — 弹出 RAS 栈顶恢复 PC"""
    OPERATION_NAME = "pllu_low.ret"

    @staticmethod
    def build():
        return Operation.create(RetOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == RetOp.OPERATION_NAME
```

在 `ALL_OPS` dict 的控制流区域（`LoopStartOp, LoopEndOp, BranchIfOp, BranchOp, HaltOp` 之后）添加：
```python
    CallOp,
    RetOp,
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_dialect_bindings.py -k "call_op or ret_op" -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add compiler/python/pllu/dialects/pllu_low.py compiler/tests/pytest/test_dialect_bindings.py
git commit -m "feat(isa): 新增 PlluLow CallOp/RetOp 方言定义"
```

---

### Task 2: 修复 skip_scheduling — 所有 target 均启用 NOP 插入

**Files:**
- Modify: `scripts/compile_model.py:648`
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py:59,72,91`

- [ ] **Step 1: 删除 compile_model.py 中的 skip_scheduling=True**

在 `scripts/compile_model.py` 第 648 行，删除 `skip_scheduling=True`：
```python
# Before:
result = compile_high_module_to_pllu(
    high_module, out_path, use_new_lowering=True,
    num_pllus=64, skip_scheduling=True,
    verify_target=verify_target)

# After:
result = compile_high_module_to_pllu(
    high_module, out_path, use_new_lowering=True,
    num_pllus=64,
    verify_target=verify_target)
```

同时检查 `compile_tiny` 函数中是否也有 `skip_scheduling`，如有也删除。

- [ ] **Step 2: 从 compile_pipeline.py 移除 skip_scheduling 参数**

将 `_compile_pipeline_impl` 和 `compile_high_module_to_pllu` 的 `skip_scheduling` 参数删除，NOP 插入始终执行：

```python
# compile_pipeline.py — _compile_pipeline_impl
# 删除 skip_scheduling 参数和条件判断：
# Before:
    if not skip_scheduling:
        module, _sched_report = schedule_instructions_module(module)
# After:
    module, _sched_report = schedule_instructions_module(module)
```

- [ ] **Step 3: 编译 Qwen 查看实际指令数（含 NOP）**

Run: `python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_nop --target sim 2>&1 | grep '指令\|IRAM'`

记录含 NOP 的指令数（预计 > 3025）。此数字是后续优化的真实基线。

- [ ] **Step 4: 运行全量测试**

Run: `python -m pytest compiler/tests/pytest/ sim/test/ -x -q`
Expected: 全量通过（某些测试可能需要调整预期指令数）

- [ ] **Step 5: Commit**

```bash
git add scripts/compile_model.py compiler/python/pllu_compiler/passes/compile_pipeline.py
git commit -m "fix: 移除 skip_scheduling — 所有 target 均启用流水线 NOP 插入"
```

---

### Task 3: 测量真实指令基线

- [ ] **Step 1: 运行 Qwen E2E 推理验证**

Run:
```bash
bash scripts/run_qwen25_05b.sh all --prompt "Hello" --max-tokens 1
```

记录：
- 含 NOP 的指令数
- 推理输出是否仍为 `,`
- cycle 数变化（NOP 增加了周期数）

- [ ] **Step 2: 记录基线到 findings**

将含 NOP 的指令数记录到 `devlog/findings/step18-findings.md`。
此数字是子程序提取需要压缩到 ≤1024 的真实目标。

- [ ] **Step 3: Commit**

```bash
git add devlog/findings/step18-findings.md
git commit -m "docs: Step 18 基线 — 含 NOP 的真实指令数"
```

---

## Chunk 2: 子程序提取框架

### Task 4: op_lowering 子程序边界标记

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`
- Test: `compiler/tests/pytest/test_op_lowering.py`

- [ ] **Step 1: 添加标记辅助函数**

在 `op_lowering.py` 顶部（helper 函数区域）添加：

```python
def _mark_subroutine_begin(sub_id: str):
    """在当前 InsertionPoint 插入子程序开始标记 NOP。"""
    marker = lo.NopOp.build()
    marker.operation.attributes["sub.id"] = StringAttr.get(sub_id)
    marker.operation.attributes["sub.role"] = StringAttr.get("begin")
    return marker

def _mark_subroutine_end(sub_id: str):
    """在当前 InsertionPoint 插入子程序结束标记 NOP。"""
    marker = lo.NopOp.build()
    marker.operation.attributes["sub.id"] = StringAttr.get("end")
    marker.operation.attributes["sub.role"] = StringAttr.get(sub_id)
    return marker
```

注意：`sub.id` 和 `sub.role` 中一个存 sub_id，一个存 begin/end。需要统一格式（建议 `sub.id` 始终存子程序名，`sub.role` 始终存 begin/end）。

- [ ] **Step 2: 在 _lower_rms_norm 中添加标记**

在 `_lower_rms_norm` 函数的 `with ip:` 开头，参数设置之后、主体计算之前插入 begin 标记；在函数返回前插入 end 标记：

```python
def _lower_rms_norm(op, ip):
    # ... 读取参数 ...
    with ip:
        # 参数设置（不进入子程序）
        lo.LoadImmOp.build(11, norm_idx)  # R11 = gamma slot

        # 子程序边界
        _mark_subroutine_begin("rmsnorm")

        # ... 原有 RMSNorm 指令体 ...

        _mark_subroutine_end("rmsnorm")
```

类似地标记 `_emit_l2_global_reduce` (sub_id="l2_reduce_max" / "l2_reduce_sum") 和 `_lower_bias_add` (sub_id="bias_add")。

- [ ] **Step 3: 写测试验证标记存在**

```python
def test_rmsnorm_has_subroutine_markers(self):
    """RMSNorm lowering 应包含 sub.id=rmsnorm 的 begin/end 标记。"""
    mod = self._make_rmsnorm_module()
    result = op_lowering_pass(mod)
    ops = _ops_list(result)
    markers = [o for o in ops if _get_str_attr(o, "sub.id") == "rmsnorm"]
    roles = [_get_str_attr(o, "sub.role") for o in markers]
    assert "begin" in roles
    assert "end" in roles
```

- [ ] **Step 4: 运行测试**

Run: `python -m pytest compiler/tests/pytest/test_op_lowering.py -k "subroutine_marker" -v`

- [ ] **Step 5: Commit**

```bash
git add compiler/python/pllu_compiler/passes/op_lowering.py compiler/tests/pytest/test_op_lowering.py
git commit -m "feat(lowering): 子程序边界标记 — RMSNorm/L2Reduce/BiasAdd"
```

---

### Task 5: subroutine_extraction_pass 实现

**Files:**
- Create: `compiler/python/pllu_compiler/passes/subroutine_extraction.py`
- Test: `compiler/tests/pytest/test_subroutine_extraction.py`

- [ ] **Step 1: 写核心逻辑测试**

```python
class TestSubroutineExtraction:
    def test_single_subroutine_extraction(self):
        """相同 sub.id 出现两次时，第二次应替换为 CALL。"""
        # 构造包含 2 个 "rmsnorm" 标记区域的 IR
        mod = _build_module_with_two_rmsnorm_regions()
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        # 主程序区应包含 CALL
        call_ops = [o for o in ops if CallOp.isa(o)]
        assert len(call_ops) >= 1
        # 子程序区应以 RET 结尾
        ret_ops = [o for o in ops if RetOp.isa(o)]
        assert len(ret_ops) >= 1

    def test_no_extraction_for_single_occurrence(self):
        """只出现一次的 sub.id 不应提取。"""
        mod = _build_module_with_one_region()
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        assert not any(CallOp.isa(o) for o in ops)

    def test_nested_subroutines(self):
        """嵌套标记应正确处理（rmsnorm 内含 l2_reduce）。"""
        mod = _build_module_with_nested_regions()
        result = subroutine_extraction_pass(mod)
        ops = _ops_list(result)
        call_ops = [o for o in ops if CallOp.isa(o)]
        ret_ops = [o for o in ops if RetOp.isa(o)]
        # 应有多个子程序
        assert len(ret_ops) >= 2
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_subroutine_extraction.py -v`
Expected: FAIL — `ModuleNotFoundError`

- [ ] **Step 3: 实现 subroutine_extraction_pass**

核心逻辑：

```python
"""Pass 6: SubroutineExtraction — 将标记的重复指令区域提取为 CALL/RET 子程序

输入: PlluLow Module（含 sub.id/sub.role 标记 NOP）
输出: PlluLow Module（重复区域替换为 CALL，子程序体追加在末尾）

算法:
  1. 扫描所有 ops，按 sub.id 收集标记区域 [begin..end]
  2. 按 sub.id 分组，出现 ≥2 次的是提取候选
  3. 保留第一个实例作为子程序体（追加 RET）
  4. 后续实例替换为参数设置 + CALL
  5. 嵌套处理：先提取内层（l2_reduce），再提取外层（rmsnorm）
"""

def subroutine_extraction_pass(module: Module) -> Module:
    ...
```

关键实现细节：
- 嵌套优先级：**内层优先提取**（l2_reduce 先于 rmsnorm），因为 rmsnorm 内部的 CALL 指令也是子程序体的一部分
- 地址分配：子程序放在主程序之后，地址 = 主程序长度 + 偏移
- 标记 NOP 在提取后移除（不占 IRAM 空间）

- [ ] **Step 4: 运行测试**

Run: `python -m pytest compiler/tests/pytest/test_subroutine_extraction.py -v`

- [ ] **Step 5: Commit**

```bash
git add compiler/python/pllu_compiler/passes/subroutine_extraction.py \
    compiler/tests/pytest/test_subroutine_extraction.py
git commit -m "feat: subroutine_extraction_pass — CALL/RET 子程序提取框架"
```

---

### Task 6: 集成到编译管线

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py`
- Modify: `compiler/python/pllu_compiler/passes/lowering_pipeline.py`

- [ ] **Step 1: 在 lowering_pipeline.py 中添加 subroutine_extraction**

在 `op_lowering_pass` 之后添加：
```python
from pllu_compiler.passes.subroutine_extraction import subroutine_extraction_pass

def run_lowering_pipeline(module, layout=None, num_pllus=0):
    ...
    module = op_lowering_pass(module)
    module = subroutine_extraction_pass(module)
    return module
```

- [ ] **Step 2: 编译 Qwen 验证指令数减少**

Run: `python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_sub --target sim 2>&1 | grep '指令'`

记录子程序提取后的指令数。

- [ ] **Step 3: 运行全量测试**

Run: `python -m pytest compiler/tests/pytest/ sim/test/ -x -q`

- [ ] **Step 4: Commit**

```bash
git add compiler/python/pllu_compiler/passes/lowering_pipeline.py \
    compiler/python/pllu_compiler/passes/compile_pipeline.py
git commit -m "feat: 子程序提取集成到编译管线 — op_lowering 之后执行"
```

---

## Chunk 3: RMSNorm 分支压缩 + E2E 验证

### Task 7: RMSNorm prescale 循环查表替代多分支展开

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py` (`_lower_rms_norm` 中的 prescale 区域)
- Modify: `compiler/python/pllu_compiler/core/l1_layout.py` (参数表新增 threshold/scale slots)
- Modify: `scripts/compile_model.py` (参数表生成写入 threshold/scale)
- Test: `compiler/tests/pytest/test_op_lowering.py`

- [ ] **Step 1: 在 ParamTableLayout 新增 prescale 查表 slots**

```python
# l1_layout.py — ParamTableLayout 中新增
PRESCALE_THRESHOLD_BASE = 0xD8  # 4 × 2B = 8B (FP16 位模式)
PRESCALE_SCALE_BASE = 0xE0      # 4 × 2B = 8B (FP16 位模式)
```

同步更新 `_MAX_SLOTS` dict。

- [ ] **Step 2: 重写 prescale 分支为循环**

在 `_lower_rms_norm` 中，将 4 路 threshold-compare + case-jump 替换为：

```python
# 新版 prescale: 循环查表
lo.LoadImmOp.build(15, 0)       # R15 = case index
lo.LoadImmOp.build(14, 4)       # R14 = total cases
# loop top
lo.NopOp.build()                # branch target
lo.LoadL1Op.build(7, 3, threshold_slot_base)  # R7 = threshold[R15]
# 注意：LoadL1 的 imm 是固定的，不能用寄存器索引
# 需要用 R15 递增 threshold_slot_base 来实现
lo.AddROp.build(4, threshold_slot_base_reg, 15)
lo.LoadL1Op.build(7, 3, ???)    # 问题：LoadL1 imm 不支持寄存器寻址
```

**关键问题**: `LOAD_L1` 指令的 imm 是立即数，不支持寄存器间接寻址。这意味着不能用循环遍历参数表。

**替代方案**: 将 4 个 threshold/scale 对用 `LOAD_L1` 连续读取到不同寄存器，然后用 4 条 CMP+BRANCH 链（但不展开 case 体），每个 case 体共享一个通用的 "apply scale" 子程序。

实际上更好的方案：保持 4 路比较（~28 条），但将 case 体（16条/case × 4 = 64条）提取为子程序（每个 case 设置 scale 寄存器后 CALL sub_apply_prescale）。

```python
# 4 路比较 + 跳转 (~28 条)
_emit_load_u16_fixed(7, threshold_0)
lo.CmpROp.build(4, 12, 7, 0)  # sum < threshold_0?
lo.BranchIfOp.build(4, case0_offset)
... 3 more thresholds ...

# case 0: load scale, CALL sub_apply_scale (~3 条)
_emit_load_u16(4, scale_0_bits)
lo.CallOp.build(sub_apply_scale_addr)
lo.BranchOp.build(end_offset)

# sub_apply_scale: 通用 scale 应用体 (~16 条)
# 读取 R4 中的 scale 值，执行 VEC_OP scale ...
# RET
```

这样 4 个 case 体从 4×16=64 条减为 4×3=12 条 + 16 条子程序 = 28 条，节省 36 条。
加上 2 个 RMSNorm，共节省 72 条。

判断：prescale 分支压缩收益有限（72 条），应在子程序提取效果评估后决定是否实施。

**决策**: 本 Task 改为"评估 + 按需实施"。先完成 Task 6 的子程序提取，测量实际指令数，如果仍超 1024 再实施此优化。

- [ ] **Step 1: 编译 Qwen 测量子程序提取后的指令数**

如果已 ≤1024：跳过本 Task，标记为不需要。
如果仍 >1024：实施 prescale case 体子程序化。

- [ ] **Step 2: 如需要，实施 case 体压缩**

- [ ] **Step 3: Commit**

---

### Task 8: E2E 验证 + 最终确认

**Files:**
- 无新文件

- [ ] **Step 1: Qwen 编译 target=asic 无 V1 error**

Run: `python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_final --target asic 2>&1 | grep -E '指令|IRAM|V1'`

Expected: 指令数 ≤1024, 无 V1 error

- [ ] **Step 2: Qwen E2E 推理正确**

Run:
```bash
bash scripts/run_qwen25_05b.sh run --prompt "Hello" --max-tokens 1
```

Expected: 输出 `,`

- [ ] **Step 3: 全量测试**

Run: `python -m pytest compiler/tests/pytest/ sim/test/ -x -q`
Expected: 全量通过

- [ ] **Step 4: 更新 PROGRESS.md**

记录：
- 指令数从 3025 降至 N（含 NOP）
- 子程序提取节省的指令数
- IRAM 合规状态

- [ ] **Step 5: Commit**

```bash
git add PROGRESS.md
git commit -m "docs: IRAM 合规 — 子程序提取将 Qwen 指令数降至 ≤1024"
```
