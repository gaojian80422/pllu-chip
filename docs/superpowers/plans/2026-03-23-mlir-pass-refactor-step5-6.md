# MLIR Pass 重构 Step 5-6 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将 regalloc、static_verify、inst_scheduling、peephole 四个 PlluLow Pass 从文本处理迁移到 MLIR Module API，移除 Pipeline 中对应的 shim 包装

**Architecture:** 为每个 Pass 添加 `_module` 后缀的新函数（如 `allocate_registers_module(module)`），内部用 MLIR Operation 属性读取替代正则解析，保留旧函数供直接测试调用。Pipeline 直接调用新函数，不再经过 `_shim_pass`。分析 Pass（regalloc/verify）只读不写；变换 Pass（scheduling/peephole）构建新 Module。

**Tech Stack:** Python 3.12, mlir-python-bindings, pytest, pllu.dialects.pllu_low wrapper 类

**Spec:** `docs/superpowers/specs/2026-03-23-mlir-pass-refactor-design.md` §3.2 + §4.1 Step 5-6

---

## 共通模式：从文本解析到 Module 遍历

所有 Pass 共享同一提取模式。旧代码用正则提取 op 名称和参数：

```python
# 旧：正则解析文本
ops = _parse_ops(ir_text)  # → [(op_name, [positional_args], line_no)]
```

新代码直接从 MLIR Module 读取：

```python
# 新：遍历 Module
from mlir.ir import IntegerAttr

def _extract_ops_from_module(module):
    """从 MLIR Module 提取 PlluLow op 信息列表"""
    ops = []
    for func_op in module.body.operations:
        for op in func_op.regions[0].blocks[0].operations:
            name = str(op.name)
            if not name.startswith("pllu_low."):
                continue
            ops.append((name, op))
    return ops

def _get_i32(op, field, default=0):
    """从 MLIR op 读取 i32 属性"""
    try:
        return IntegerAttr(op.attributes[field]).value
    except (KeyError, IndexError):
        return default
```

**关键区别：** 旧代码用位置参数（`args[0]`, `args[1]`），新代码用字段名（`_get_i32(op, "dst")`）。不再需要 `_OP_FIELDS` 位置映射。

---

## Chunk 1: 分析 Pass（regalloc + static_verify）

### Task 1: regalloc — allocate_registers_module()

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/regalloc.py` — 追加新函数
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py` — 移除 shim
- Test: `compiler/tests/pytest/test_regalloc.py` — 追加 Module 测试

**接口：** `allocate_registers_module(module: Module) -> RegAllocReport`（不修改 Module，纯分析）

**实现策略：** 复用已有逻辑结构，替换数据提取层。

- [ ] **Step 1: 添加 allocate_registers_module() 函数**

在 `regalloc.py` 末尾追加。核心变化：
- `_extract_instructions(text)` → 遍历 `module.body.operations` 提取 op 列表
- `_get_reg_fields(inst)` → 直接 `_get_i32(op, "dst")`, `_get_i32(op, "src1")`, `_get_i32(op, "src2")`
- `_compute_liveness()`, `_compute_peak_pressure()`, `_check_constraints()` 逻辑不变，只改数据来源
- 不需要 `_OP_FIELDS` 位置映射，因为直接按字段名读取

```python
def allocate_registers_module(module) -> RegAllocReport:
    """对 MLIR Module 执行寄存器分配分析（不修改 Module）"""
    from mlir.ir import IntegerAttr
    from pllu_compiler.backend.isa_encoder import _OP_FIELDS

    # 步骤 1：提取指令序列
    instructions = []
    idx = 0
    for func_op in module.body.operations:
        for op in func_op.regions[0].blocks[0].operations:
            op_name = str(op.name)
            if not op_name.startswith("pllu_low."):
                continue
            mnemonic = op_name.split(".", 1)[1]  # "load_imm"

            # 读取寄存器字段
            dst_reg = None
            src_regs = []
            fields = _OP_FIELDS.get(op_name, [])
            for field in fields:
                try:
                    val = IntegerAttr(op.attributes[field]).value
                except (KeyError, IndexError):
                    continue
                if field == "dst":
                    dst_reg = val
                elif field in ("src1", "src2"):
                    src_regs.append(val)

            imm = 0
            try:
                imm = IntegerAttr(op.attributes["imm"]).value
            except (KeyError, IndexError):
                pass

            instructions.append({
                "op": op_name,
                "mnemonic": mnemonic,
                "dst": dst_reg,
                "srcs": src_regs,
                "imm": imm,
                "idx": idx,
            })
            idx += 1

    total = len(instructions)
    if total == 0:
        return RegAllocReport(
            total_instructions=0, registers_used=set(),
            peak_live_registers=0, spill_count=0, issues=[],
        )

    # 步骤 2-5：复用 _compute_liveness, _compute_peak_pressure, _check_constraints
    # 需要将 instructions 适配为现有函数期望的格式
    # 现有函数调用 _get_reg_fields(inst) 来获取 dst/srcs
    # 我们直接构造兼容格式
    compat_instructions = []
    for inst in instructions:
        # _get_reg_fields 通过 _OP_FIELDS 和 args 提取 dst/srcs
        # 我们已经提取好了，构造兼容 dict
        compat_inst = {
            "op": inst["op"],
            "mnemonic": inst["mnemonic"],
            "args": [],  # 不再需要位置参数
            "idx": inst["idx"],
            "_dst": inst["dst"],      # 预计算字段
            "_srcs": inst["srcs"],
            "_imm": inst["imm"],
        }
        compat_instructions.append(compat_inst)

    liveness = _compute_liveness_from_fields(compat_instructions)
    regs_used = {r for r in liveness if _GP_REG_MIN <= r <= _GP_REG_MAX}
    peak = _compute_peak_pressure_from_fields(compat_instructions, liveness)

    spill_count = 0
    spill_issues = []
    if peak > 10:
        gp_liveness = [(r, info) for r, info in liveness.items()
                       if _GP_REG_MIN <= r <= _GP_REG_MAX]
        gp_liveness.sort(key=lambda x: x[1]["last_use"] - x[1]["first_def"], reverse=True)
        spill_count = peak - 10
        for reg, info in gp_liveness[:spill_count]:
            spill_issues.append(f"spill candidate R{reg} (live [{info['first_def']}, {info['last_use']}])")

    issues = _check_constraints_from_fields(compat_instructions, liveness) + spill_issues

    return RegAllocReport(
        total_instructions=total, registers_used=regs_used,
        peak_live_registers=peak, spill_count=spill_count, issues=issues,
    )
```

**注意：** 上面的代码是指导性的，实现时需要：
1. 添加 `_compute_liveness_from_fields()` — 与 `_compute_liveness()` 相同逻辑，但直接从 `inst["_dst"]` / `inst["_srcs"]` 读取寄存器号而非调用 `_get_reg_fields()`
2. 添加 `_compute_peak_pressure_from_fields()` — 同上
3. 添加 `_check_constraints_from_fields()` — 同上

**最简实现方式：** 复制 `_compute_liveness`、`_compute_peak_pressure`、`_check_constraints` 三个函数，将内部的 `_get_reg_fields(inst)` 调用替换为直接读取 `inst["_dst"]` / `inst["_srcs"]`。函数名加 `_from_fields` 后缀。

- [ ] **Step 2: 写测试**

在 `test_regalloc.py` 末尾追加 `TestRegAllocModule` 类。使用通用汇编格式 IR 构造 Module 作为输入：

```python
class TestRegAllocModule:
    """allocate_registers_module 的 Module 接口测试"""

    def _parse(self, ir_text):
        from mlir.ir import Context, Module
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        return Module.parse(ir_text, ctx)

    def test_empty_function(self):
        from pllu_compiler.passes.regalloc import allocate_registers_module
        mod = self._parse('func.func @t() { return }')
        report = allocate_registers_module(mod)
        assert report.total_instructions == 0
        assert report.peak_live_registers == 0

    def test_basic_register_usage(self):
        from pllu_compiler.passes.regalloc import allocate_registers_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.load_imm"() {dst = 4 : i32, imm = 20 : i32} : () -> ()
                "pllu_low.add_r"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        report = allocate_registers_module(mod)
        assert report.total_instructions == 4
        assert 3 in report.registers_used
        assert 4 in report.registers_used
        assert 5 in report.registers_used
        assert report.peak_live_registers >= 2

    def test_matches_text_version(self):
        """Module 版本结果与文本版本一致"""
        from pllu_compiler.passes.regalloc import (
            allocate_registers, allocate_registers_module,
        )
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from mlir.ir import Context

        simple_ir = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.load_imm 4, 20
            pllu_low.add_r 5, 3, 4
            pllu_low.halt
            return
        }'''
        _, text_report = allocate_registers(simple_ir)

        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, simple_ir)
        mod_report = allocate_registers_module(mod)

        assert text_report.total_instructions == mod_report.total_instructions
        assert text_report.registers_used == mod_report.registers_used
        assert text_report.peak_live_registers == mod_report.peak_live_registers
```

- [ ] **Step 3: 运行测试**

Run: `python -m pytest compiler/tests/pytest/test_regalloc.py -v`
Expected: 新旧测试全部 PASS

- [ ] **Step 4: Commit**

```bash
git add compiler/python/pllu_compiler/passes/regalloc.py compiler/tests/pytest/test_regalloc.py
git commit -m "feat(compiler): allocate_registers_module — Module 版寄存器分配分析"
```

---

### Task 2: static_verify — verify_module()

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/static_verify.py` — 追加新函数
- Test: `compiler/tests/pytest/test_static_verify.py` — 追加 Module 测试

**接口：** `verify_module(module, target="asic") -> VerifyResult`（不修改 Module，纯分析）

**实现策略：** 旧 `_parse_ops()` 返回 `[(op_name, [args], line_no)]`，新版直接从 Module 构造等价数据：

```python
def verify_module(module, target="asic") -> VerifyResult:
    from mlir.ir import IntegerAttr
    from pllu_compiler.backend.isa_encoder import _OP_FIELDS

    ops = []
    idx = 0
    for func_op in module.body.operations:
        for op in func_op.regions[0].blocks[0].operations:
            op_name = str(op.name)
            if not op_name.startswith("pllu_low."):
                continue
            # 构造与 _parse_ops 相同格式的 args 列表（按 _OP_FIELDS 顺序）
            fields = _OP_FIELDS.get(op_name, [])
            args = []
            for field in fields:
                try:
                    args.append(IntegerAttr(op.attributes[field]).value)
                except (KeyError, IndexError):
                    args.append(0)
            ops.append((op_name, args, idx))
            idx += 1

    issues = []
    _check_v1_iram(ops, target, issues)
    _check_v2_registers(ops, issues)
    _check_v3_loop_nesting(ops, issues)
    _check_v4_barrier_reachability(ops, issues)
    _check_v5_dma_pairing(ops, issues)
    _check_v6_imm_range(ops, issues)
    _check_v7_branch_range(ops, issues)
    _check_w1_fp16_overflow(ops, issues)
    _check_w2_scatter(ops, issues)
    _check_w3_argmax_dst(ops, issues)
    _check_w4_near_limit(ops, issues)
    _check_w5_no_halt(ops, issues)

    passed = not any(issue.level == "error" for issue in issues)
    return VerifyResult(passed=passed, issues=issues)
```

**关键洞察：** `verify_module` 可以直接复用所有现有 `_check_*` 函数！只需将 `_parse_ops()` 替换为 Module 遍历构造同格式 `ops` 列表。这是最简单的迁移。

- [ ] **Step 1: 添加 verify_module() 函数**

在 `static_verify.py` 末尾追加上述代码。

- [ ] **Step 2: 写测试**

```python
class TestVerifyModule:
    def _parse(self, ir_text):
        from mlir.ir import Context, Module
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        return Module.parse(ir_text, ctx)

    def test_valid_program(self):
        from pllu_compiler.passes.static_verify import verify_module
        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        result = verify_module(mod)
        assert result.passed

    def test_matches_text_version(self):
        from pllu_compiler.passes.static_verify import verify_pllu_low_ir, verify_module
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from mlir.ir import Context

        ir = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.halt
            return
        }'''
        text_result = verify_pllu_low_ir(ir)
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        mod = simple_ir_to_module(ctx, ir)
        mod_result = verify_module(mod)

        assert text_result.passed == mod_result.passed
        assert len(text_result.issues) == len(mod_result.issues)
```

- [ ] **Step 3: 运行测试**

Run: `python -m pytest compiler/tests/pytest/test_static_verify.py -v`

- [ ] **Step 4: Commit**

```bash
git add compiler/python/pllu_compiler/passes/static_verify.py compiler/tests/pytest/test_static_verify.py
git commit -m "feat(compiler): verify_module — Module 版静态验证"
```

---

### Task 3: 更新 Pipeline — 移除分析 Pass 的 shim

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py`

- [ ] **Step 1: 导入新函数，移除分析 Pass 的 shim 调用**

```python
# 新增导入
from pllu_compiler.passes.regalloc import allocate_registers_module
from pllu_compiler.passes.static_verify import verify_module

# compile_high_ir_to_pllu 中替换:
# 旧: module, _reg_report = _shim_pass_with_report(allocate_registers, module, ctx)
# 新:
_reg_report = allocate_registers_module(module)

# 旧: verify_ir = module_to_simple_ir(module)
#      verify_result = verify_pllu_low_ir(verify_ir)
# 新:
verify_result = verify_module(module)
```

- [ ] **Step 2: 运行 Pipeline 测试**

Run: `python -m pytest compiler/tests/pytest/test_isa_encoder.py::TestCompilePipeline -v`
Expected: 7 tests PASS

- [ ] **Step 3: Commit**

```bash
git add compiler/python/pllu_compiler/passes/compile_pipeline.py
git commit -m "refactor(compiler): Pipeline 移除 regalloc/verify 的 shim 包装"
```

---

## Chunk 2: 变换 Pass（inst_scheduling + peephole）

### Task 4: inst_scheduling — schedule_instructions_module()

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/inst_scheduling.py` — 追加新函数
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py` — 移除 shim
- Test: `compiler/tests/pytest/test_inst_scheduling.py` — 追加 Module 测试

**接口：** `schedule_instructions_module(module) -> tuple[Module, ScheduleReport]`

**实现策略：** 构建新 Module，遍历旧 Module 的 ops 逐条复制，在需要的位置插入 NOP。

```python
def schedule_instructions_module(module):
    """对 MLIR Module 执行指令调度（NOP 插入）"""
    from mlir.ir import Context, Module, Location, InsertionPoint, IntegerAttr, StringAttr
    from pllu.dialects.pllu_low import NopOp

    ctx = module.context
    nops_inserted = 0
    total_before = 0

    with ctx, Location.unknown():
        new_module = Module.create()
        for func_op in module.body.operations:
            func_name = StringAttr(func_op.attributes["sym_name"]).value
            # 创建新的 func op（使用 Operation.create 保持 unregistered dialect 兼容）
            # ... 在新 func 的 block 中逐条复制 op，插入 NOP ...

    # 具体的 NOP 插入规则（4 条）与旧版 _schedule_body 相同：
    # 1. BRANCH/BRANCH_IF 后插 1 NOP（控制冒险）
    # 2. LOOP_END 后插 1 NOP（控制冒险）
    # 3. VEC_OP 后如果下一条读同一 dst，插 1 NOP（数据冒险，延迟 2 周期）
    # 4. LUT_EXEC 后如果下两条内读同一 dst，插 1-2 NOP（数据冒险，延迟 3 周期）
    # 5. LOOP_END 后如果下一条有 dst 写，插 1 NOP（结构冒险）

    return new_module, ScheduleReport(
        nops_inserted=nops_inserted,
        delay_slots_filled=0,
        total_instructions_before=total_before,
        total_instructions_after=total_before + nops_inserted,
    )
```

**构建新 Module 的具体方法：** 实现者需要阅读旧版 `_schedule_body()` 函数（第 264-400 行）理解 5 条规则的完整逻辑，然后用 Module API 重新实现。关键 API：
- `Operation.create(name, attributes={...})` — 复制 op
- `NopOp.build()` — 插入 NOP
- `InsertionPoint(block)` — 设置插入位置
- 创建 `func.func` op：使用 `from mlir.dialects.func import FuncOp, ReturnOp` 或 `Operation.create("func.func", ...)`

- [ ] **Step 1: 实现 schedule_instructions_module()**
- [ ] **Step 2: 写测试（包括与文本版一致性检查）**
- [ ] **Step 3: 运行测试**

Run: `python -m pytest compiler/tests/pytest/test_inst_scheduling.py -v`

- [ ] **Step 4: 更新 Pipeline 移除 shim**

```python
# compile_pipeline.py 中替换:
# 旧: module, _sched_report = _shim_pass_with_report(schedule_instructions, module, ctx)
# 新:
from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
module, _sched_report = schedule_instructions_module(module)
```

- [ ] **Step 5: 运行 Pipeline 测试**
- [ ] **Step 6: Commit**

```bash
git add compiler/python/pllu_compiler/passes/inst_scheduling.py compiler/tests/pytest/test_inst_scheduling.py compiler/python/pllu_compiler/passes/compile_pipeline.py
git commit -m "feat(compiler): schedule_instructions_module — Module 版指令调度 + 移除 shim"
```

---

### Task 5: peephole — peephole_module()

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/peephole.py` — 追加新函数
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py` — 移除 shim
- Test: `compiler/tests/pytest/test_peephole.py` — 追加 Module 测试

**接口：** `peephole_module(module) -> Module`

**实现策略：** 构建新 Module。遍历旧 Module 的 ops，应用 6 条优化规则，将结果 ops 写入新 Module。

6 条规则（与旧版逻辑完全相同）：
1. **重复 load_imm 消除 → move**：如果两条 load_imm 目标不同但值相同，第二条替换为 move
2. **冗余 mac_config 消除**：连续两条相同 imm 的 mac_config，删除第二条
3. **双 swap_buffer 消除**：连续两条 swap_buffer 互相抵消，删除两条
4. **vec_op ADD(x, R0) 标记**：识别 src2=R0 的 ADD 为数据拷贝（添加注释属性）
5. **MUL by 2^n → SHL**：mul_r 中 src2 为已知 2^n 常量时替换为 shl_r
6. **常量折叠**：add_r/sub_r/mul_r 两操作数均为已知常量时折叠为 load_imm

**关键复杂度：** 规则 1、5、6 需要跟踪寄存器常量值（哪个寄存器通过 load_imm 加载了已知常量）。这要求一遍扫描中维护 `reg_const: dict[int, int]` 映射。

- [ ] **Step 1: 实现 peephole_module()**

实现者需要：
1. 阅读 `peephole.py` 中 6 条规则的旧实现（全文 578 行）
2. 用 Module API 重写：遍历 ops，维护状态（前一条 op、常量追踪），构建新 Module
3. 使用 wrapper 类 build 方法创建新 op（如 `MoveOp.build(dst, src1)`）

- [ ] **Step 2: 写测试（6 条规则 + 与文本版一致性）**
- [ ] **Step 3: 运行测试**

Run: `python -m pytest compiler/tests/pytest/test_peephole.py -v`

- [ ] **Step 4: 更新 Pipeline 移除 shim**

```python
# compile_pipeline.py 中替换:
# 旧: module = _shim_pass(peephole_optimize, module, ctx)
# 新:
from pllu_compiler.passes.peephole import peephole_module
module = peephole_module(module)
```

- [ ] **Step 5: 运行全部编译器测试回归**

Run: `python -m pytest compiler/tests/pytest/ -v`
Expected: 无新增 regression

- [ ] **Step 6: Commit**

```bash
git add compiler/python/pllu_compiler/passes/peephole.py compiler/tests/pytest/test_peephole.py compiler/python/pllu_compiler/passes/compile_pipeline.py
git commit -m "feat(compiler): peephole_module — Module 版 Peephole 优化 + 移除 shim"
```

---

## Pipeline 最终状态（Step 5-6 完成后）

```python
def compile_high_ir_to_pllu(high_ir, output_path, ...):
    # PlluHigh 文本 Pass（仍为文本，Step 7 迁移）
    fused_ir = fuse_operators(high_ir)
    variants = specialize_prefill_decode(fused_ir, mode=mode)
    low_ir = lower_high_to_low(variants[mode])

    # PlluLow Module Pass（全部直接调用，无 shim）
    ctx = _make_ctx()
    module = simple_ir_to_module(ctx, low_ir)

    module = peephole_module(module)                           # Step 5: 直接
    module, _sched_report = schedule_instructions_module(module)  # Step 6: 直接
    _reg_report = allocate_registers_module(module)            # Step 6: 直接
    verify_result = verify_module(module)                      # Step 6: 直接

    instructions = encode_module(module)
    ...
```

`_shim_pass` 和 `_shim_pass_with_report` 函数可保留（Step 7 仍需），但 PlluLow Pass 不再使用。
