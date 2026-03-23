# MLIR Pass 重构 Step 2-3 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** ISA 编码器重构为 Module→encode，编译管线迁移为 Module 内部流转 + shim 包装旧 Pass

**Architecture:** Step 2 新增 `encode_module(Module)` 直接从 MLIR Operation 属性读取字段编码；Step 3 新增 IR 格式转换器（简单格式↔通用汇编）+ pipeline shim 包装，使管线内部以 Module 流转，旧 Pass 通过 `module_to_simple_ir` / `simple_ir_to_module` 桥接

**Tech Stack:** Python 3.12, mlir-python-bindings (mlir-wheels), pytest, sim.isa

**Spec:** `docs/superpowers/specs/2026-03-23-mlir-pass-refactor-design.md` §3.4 + §4.1 Step 2-3

---

## Chunk 1: Step 2 — ISA 编码器重构

### Task 1: 修复 LoadL1VOp 命名不一致

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_low.py:153`

ISA 编码器和所有 Pass 使用 `pllu_low.load_l1_v`（带下划线），但 Python wrapper 用 `pllu_low.load_l1v`（无下划线）。统一为 `load_l1_v`。

- [ ] **Step 1: 修改 OPERATION_NAME**

```python
# pllu_low.py line 153，将：
OPERATION_NAME = "pllu_low.load_l1v"
# 改为：
OPERATION_NAME = "pllu_low.load_l1_v"
```

- [ ] **Step 2: 运行已有 dialect 测试验证不破坏**

Run: `cd /root/gaojian/working/pllu-chip && source compiler/.venv312/bin/activate && unset PYTHONPATH && python -m pytest compiler/tests/pytest/test_dialect_bindings.py -v`
Expected: 34 tests PASS

- [ ] **Step 3: Commit**

```bash
git add compiler/python/pllu/dialects/pllu_low.py
git commit -m "fix(compiler): LoadL1VOp OPERATION_NAME load_l1v → load_l1_v 统一命名"
```

---

### Task 2: 实现 encode_module()

**Files:**
- Modify: `compiler/python/pllu_compiler/backend/isa_encoder.py`
- Test: `compiler/tests/pytest/test_isa_encoder.py`

新增 `encode_module(module: Module) -> list[int]`，直接从 MLIR Module 的 Operation 属性读取 dst/src1/src2/imm 编码为机器码。不使用正则解析，不依赖 `_OP_FIELDS` 位置映射。

- [ ] **Step 1: 写失败测试 — 单条 HALT 指令**

在 `test_isa_encoder.py` 末尾新增：

```python
# ============================================================
# TestModuleEncoder — Module 对象编码测试
# ============================================================

class TestModuleEncoder:
    """encode_module 的单元测试（MLIR Module → 32-bit 机器码）"""

    def _parse(self, ir_text):
        """解析通用汇编格式 IR 为 Module"""
        from mlir.ir import Context, Module
        ctx = Context()
        ctx.allow_unregistered_dialects = True
        return Module.parse(ir_text, ctx)

    def test_encode_halt_module(self):
        """单条 HALT → opcode 正确"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        assert len(codes) == 1
        assert (codes[0] >> 26) == Opcode.HALT
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_isa_encoder.py::TestModuleEncoder::test_encode_halt_module -v`
Expected: FAIL — `ImportError: cannot import name 'encode_module'`

- [ ] **Step 3: 实现 encode_module**

在 `isa_encoder.py` 末尾新增：

```python
def encode_module(module) -> list[int]:
    """将 MLIR Module 中的 PlluLow ops 编码为 32-bit 机器码列表

    与 encode_pllu_low_ir（文本版）功能相同，但直接读取 MLIR Operation 属性，
    无需正则解析。每个 pllu_low.* op 读取 dst/src1/src2/imm 四个可选 i32 属性。

    Args:
        module: 包含 pllu_low.* ops 的 MLIR Module 对象

    Returns:
        list[int]：每条指令对应一个 32-bit 无符号整数
    """
    from sim.isa import Instruction, encode as isa_encode
    from mlir.ir import IntegerAttr

    op_map = _build_op_map()
    words = []

    for func_op in module.body.operations:
        for block in func_op.regions[0].blocks:
            for op in block.operations:
                op_name = str(op.name)
                if op_name not in op_map:
                    continue

                opcode = op_map[op_name]
                kwargs = {"dst": 0, "src1": 0, "src2": 0, "imm": 0}
                for field in ("dst", "src1", "src2", "imm"):
                    try:
                        kwargs[field] = IntegerAttr(op.attributes[field]).value
                    except (KeyError, IndexError):
                        pass

                inst = Instruction(opcode=opcode, **kwargs)
                words.append(isa_encode(inst))

    return words
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_isa_encoder.py::TestModuleEncoder::test_encode_halt_module -v`
Expected: PASS

- [ ] **Step 5: 补充更多测试用例**

在 `TestModuleEncoder` 类中追加：

```python
    def test_encode_load_imm_module(self):
        """LOAD_IMM — dst 和 imm 字段正确"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 42 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        assert len(codes) == 2
        inst = decode(codes[0])
        assert inst.dst == 3
        assert inst.imm == 42

    def test_encode_mac_start_module(self):
        """MAC_START — src1/src2/imm 三字段"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.mac_start"() {src1 = 8 : i32, src2 = 9 : i32, imm = 64 : i32} : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.MAC_START
        assert inst.src1 == 8
        assert inst.src2 == 9
        assert inst.imm == 64

    def test_encode_store_l1_module(self):
        """STORE_L1 — src2 在第一位（特殊字段顺序）"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.store_l1"() {src2 = 6 : i32, src1 = 3 : i32, imm = 8 : i32} : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.STORE_L1
        assert inst.src2 == 6
        assert inst.src1 == 3
        assert inst.imm == 8

    def test_encode_sequence_module(self):
        """多指令序列编码 → 解码往返一致"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @gemm() {
                "pllu_low.mac_config"() {imm = 2 : i32} : () -> ()
                "pllu_low.load_imm"() {dst = 8 : i32, imm = 0 : i32} : () -> ()
                "pllu_low.load_imm"() {dst = 9 : i32, imm = 16 : i32} : () -> ()
                "pllu_low.mac_start"() {src1 = 8 : i32, src2 = 9 : i32, imm = 1 : i32} : () -> ()
                "pllu_low.swap_buffer"() : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        assert len(codes) == 6
        opcodes = [decode(c).opcode for c in codes]
        assert opcodes == [
            Opcode.MAC_CONFIG, Opcode.LOAD_IMM, Opcode.LOAD_IMM,
            Opcode.MAC_START, Opcode.SWAP_BUFFER, Opcode.HALT,
        ]

    def test_encode_no_attr_ops_module(self):
        """无属性 op（nop/halt/swap_buffer/dma_wait/loop_end）编码正确"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.nop"() : () -> ()
                "pllu_low.swap_buffer"() : () -> ()
                "pllu_low.dma_wait"() : () -> ()
                "pllu_low.loop_end"() : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        assert len(codes) == 5
        opcodes = [decode(c).opcode for c in codes]
        assert opcodes == [
            Opcode.NOP, Opcode.SWAP_BUFFER, Opcode.DMA_WAIT,
            Opcode.LOOP_END, Opcode.HALT,
        ]

    def test_encode_vec_op_4_fields_module(self):
        """VEC_OP — 4 字段 op（dst/src1/src2/imm）"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.vec_op"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32, imm = 0 : i32} : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.VEC_OP
        assert inst.dst == 5
        assert inst.src1 == 3
        assert inst.src2 == 4
        assert inst.imm == 0

    def test_encode_load_l1_v_naming_fix(self):
        """LOAD_L1_V — 验证 Task 1 命名修复后编码正确"""
        from pllu_compiler.backend.isa_encoder import encode_module
        from sim.isa import decode, Opcode

        mod = self._parse('''
            func.func @t() {
                "pllu_low.load_l1_v"() {dst = 3 : i32, src1 = 5 : i32} : () -> ()
                return
            }
        ''')
        codes = encode_module(mod)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.LOAD_L1_V
        assert inst.dst == 3
        assert inst.src1 == 5

    def test_encode_module_matches_text_encoder(self):
        """Module 编码结果与文本编码结果一致"""
        from pllu_compiler.backend.isa_encoder import encode_module, encode_pllu_low_ir

        simple_ir = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.load_imm 4, 20
            pllu_low.add_r 5, 3, 4
            pllu_low.halt
            return
        }'''
        text_codes = encode_pllu_low_ir(simple_ir)

        generic_ir = '''
            func.func @t() {
                "pllu_low.load_imm"() {dst = 3 : i32, imm = 10 : i32} : () -> ()
                "pllu_low.load_imm"() {dst = 4 : i32, imm = 20 : i32} : () -> ()
                "pllu_low.add_r"() {dst = 5 : i32, src1 = 3 : i32, src2 = 4 : i32} : () -> ()
                "pllu_low.halt"() : () -> ()
                return
            }
        '''
        mod = self._parse(generic_ir)
        module_codes = encode_module(mod)

        assert text_codes == module_codes
```

- [ ] **Step 6: 运行全部 Module 编码测试**

Run: `python -m pytest compiler/tests/pytest/test_isa_encoder.py::TestModuleEncoder -v`
Expected: 9 tests PASS

- [ ] **Step 7: Commit**

```bash
git add compiler/python/pllu_compiler/backend/isa_encoder.py compiler/tests/pytest/test_isa_encoder.py
git commit -m "feat(compiler): encode_module — MLIR Module 直接编码为 32-bit 机器码"
```

---

## Chunk 2: Step 3 — IR 格式转换器 + Pipeline Shim

### Task 3: 实现 IR 格式转换器

**Files:**
- Create: `compiler/python/pllu_compiler/backend/ir_format.py`
- Test: `compiler/tests/pytest/test_ir_format.py`

两个方向的转换：
- `simple_ir_to_module(ctx, text)` — 简单格式（`pllu_low.load_imm 3, 42`）→ MLIR Module
- `module_to_simple_ir(module)` — MLIR Module → 简单格式文本

转换仅支持 PlluLow ops（Step 3 只在 lowering 之后使用 Module 流转）。

- [ ] **Step 1: 写失败测试 — 简单格式转 Module 再编码**

创建 `compiler/tests/pytest/test_ir_format.py`：

```python
"""IR 格式转换器测试

覆盖：simple_ir_to_module + module_to_simple_ir 往返一致性
"""
from mlir.ir import Context


def make_ctx():
    ctx = Context()
    ctx.allow_unregistered_dialects = True
    return ctx


class TestSimpleIrToModule:
    """简单格式文本 → MLIR Module"""

    def test_single_halt(self):
        """单条 halt → Module 含一个 op"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.halt
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        ops = list(func_op.regions[0].blocks[0].operations)
        pllu_ops = [op for op in ops if str(op.name).startswith("pllu_low.")]
        assert len(pllu_ops) == 1
        assert str(pllu_ops[0].name) == "pllu_low.halt"

    def test_load_imm_attrs(self):
        """load_imm 参数正确映射为 dst/imm 属性"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from mlir.ir import IntegerAttr

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.load_imm 5, 42
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        func_op = mod.body.operations[0]
        for op in func_op.regions[0].blocks[0].operations:
            if str(op.name) == "pllu_low.load_imm":
                assert IntegerAttr(op.attributes["dst"]).value == 5
                assert IntegerAttr(op.attributes["imm"]).value == 42

    def test_multi_ops(self):
        """多条指令按序转换"""
        from pllu_compiler.backend.ir_format import simple_ir_to_module
        from pllu_compiler.backend.isa_encoder import encode_module, encode_pllu_low_ir

        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.mac_config 2
            pllu_low.mac_start 8, 9, 1
            pllu_low.halt
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        module_codes = encode_module(mod)
        text_codes = encode_pllu_low_ir(ir)
        assert module_codes == text_codes
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_ir_format.py::TestSimpleIrToModule -v`
Expected: FAIL — `ImportError: cannot import name 'simple_ir_to_module'`

- [ ] **Step 3: 实现 simple_ir_to_module**

创建 `compiler/python/pllu_compiler/backend/ir_format.py`：

```python
"""PlluLow IR 格式转换器

在简单文本格式（pllu_low.load_imm 3, 42）和 MLIR Module 之间双向转换。
用于 Pipeline shim 模式：旧 Pass 使用简单格式，新管线内部使用 Module。
"""

import re
from mlir.ir import Context, Module, IntegerAttr

from pllu_compiler.backend.isa_encoder import _OP_FIELDS


def simple_ir_to_module(ctx, ir_text):
    """将简单格式 IR 文本转为 MLIR Module

    将每行 'pllu_low.<op> arg1, arg2, ...' 转为通用汇编格式
    '"pllu_low.<op>"() {field1 = val1 : i32, ...} : () -> ()'
    然后用 Module.parse 解析。

    Args:
        ctx: MLIR Context（需 allow_unregistered_dialects = True）
        ir_text: 简单格式 IR 文本

    Returns:
        MLIR Module 对象
    """
    lines = ir_text.splitlines()
    output = []
    for line in lines:
        converted = _simple_line_to_generic(line)
        output.append(converted)
    generic_ir = "\n".join(output)
    with ctx:
        return Module.parse(generic_ir, ctx)


def _simple_line_to_generic(line):
    """将单行简单格式转为通用汇编格式

    'pllu_low.load_imm 3, 42' → '"pllu_low.load_imm"() {dst = 3 : i32, imm = 42 : i32} : () -> ()'
    非 pllu_low 行原样返回。
    """
    # 去掉行内注释
    code_part = re.sub(r'//.*$', '', line).rstrip()
    if not code_part.strip():
        return line

    m = re.match(r'^(\s*)(pllu_low\.\w+)\s*(.*?)\s*$', code_part)
    if not m:
        return code_part

    indent = m.group(1)
    op_name = m.group(2)
    args_str = m.group(3)

    fields = _OP_FIELDS.get(op_name, [])

    # 提取整数参数
    args = []
    if args_str:
        for part in args_str.split(','):
            part = part.strip()
            if part:
                try:
                    args.append(int(part))
                except ValueError:
                    pass

    # 构造属性字典
    attrs = []
    for i, field_name in enumerate(fields):
        val = args[i] if i < len(args) else 0
        attrs.append(f"{field_name} = {val} : i32")

    attr_str = ""
    if attrs:
        attr_str = f" {{{', '.join(attrs)}}}"

    return f'{indent}"{op_name}"(){attr_str} : () -> ()'
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_ir_format.py::TestSimpleIrToModule -v`
Expected: 3 tests PASS

- [ ] **Step 5: 写失败测试 — Module 转简单格式**

在 `test_ir_format.py` 追加：

```python
class TestModuleToSimpleIr:
    """MLIR Module → 简单格式文本"""

    def test_single_halt(self):
        """Module 含 halt → 简单文本含 'pllu_low.halt'"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.halt
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        result = module_to_simple_ir(mod)
        assert "pllu_low.halt" in result
        assert "return" in result

    def test_load_imm_args_order(self):
        """load_imm 属性按 _OP_FIELDS 顺序输出为位置参数"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        ctx = make_ctx()
        ir = '''func.func @t() {
            pllu_low.load_imm 7, 255
            return
        }'''
        mod = simple_ir_to_module(ctx, ir)
        result = module_to_simple_ir(mod)
        # 输出应含 "pllu_low.load_imm 7, 255"
        assert "pllu_low.load_imm 7, 255" in result

    def test_roundtrip_encode(self):
        """simple → module → simple → 文本编码结果一致"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ctx = make_ctx()
        original = '''func.func @t() {
            pllu_low.load_imm 3, 10
            pllu_low.load_imm 4, 20
            pllu_low.add_r 5, 3, 4
            pllu_low.swap_buffer
            pllu_low.halt
            return
        }'''
        mod = simple_ir_to_module(ctx, original)
        roundtrip = module_to_simple_ir(mod)

        codes_original = encode_pllu_low_ir(original)
        codes_roundtrip = encode_pllu_low_ir(roundtrip)
        assert codes_original == codes_roundtrip

    def test_store_l1_field_order(self):
        """store_l1 特殊字段顺序（src2, src1, imm）保持正确"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ctx = make_ctx()
        original = '''func.func @t() {
            pllu_low.store_l1 6, 3, 8
            return
        }'''
        mod = simple_ir_to_module(ctx, original)
        roundtrip = module_to_simple_ir(mod)

        codes_original = encode_pllu_low_ir(original)
        codes_roundtrip = encode_pllu_low_ir(roundtrip)
        assert codes_original == codes_roundtrip

    def test_vec_op_4_fields(self):
        """4 字段 op（vec_op: dst/src1/src2/imm）往返正确"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ctx = make_ctx()
        original = '''func.func @t() {
            pllu_low.vec_op 5, 3, 4, 0
            return
        }'''
        mod = simple_ir_to_module(ctx, original)
        roundtrip = module_to_simple_ir(mod)

        codes_original = encode_pllu_low_ir(original)
        codes_roundtrip = encode_pllu_low_ir(roundtrip)
        assert codes_original == codes_roundtrip

    def test_negative_imm(self):
        """负数立即数往返正确"""
        from pllu_compiler.backend.ir_format import (
            simple_ir_to_module, module_to_simple_ir,
        )
        from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir

        ctx = make_ctx()
        original = '''func.func @t() {
            pllu_low.branch -5
            return
        }'''
        mod = simple_ir_to_module(ctx, original)
        roundtrip = module_to_simple_ir(mod)

        codes_original = encode_pllu_low_ir(original)
        codes_roundtrip = encode_pllu_low_ir(roundtrip)
        assert codes_original == codes_roundtrip
```

- [ ] **Step 6: 实现 module_to_simple_ir**

在 `ir_format.py` 追加：

```python
def module_to_simple_ir(module):
    """将 MLIR Module 转为简单格式 IR 文本

    遍历 Module 中的 func ops，对每个 pllu_low.* op 按 _OP_FIELDS
    定义的字段顺序输出位置参数。

    Args:
        module: MLIR Module 对象

    Returns:
        简单格式 IR 文本字符串
    """
    from mlir.ir import StringAttr

    lines = []
    for func_op in module.body.operations:
        func_name = StringAttr(func_op.attributes["sym_name"]).value
        lines.append(f"func.func @{func_name}() {{")
        for op in func_op.regions[0].blocks[0].operations:
            op_name = str(op.name)
            if op_name.startswith("pllu_low."):
                fields = _OP_FIELDS.get(op_name, [])
                args = []
                for field in fields:
                    try:
                        args.append(IntegerAttr(op.attributes[field]).value)
                    except (KeyError, IndexError):
                        args.append(0)
                if args:
                    lines.append(f"    {op_name} {', '.join(str(a) for a in args)}")
                else:
                    lines.append(f"    {op_name}")
            elif op_name == "func.return":
                lines.append("    return")
        lines.append("}")
    return "\n".join(lines)
```

- [ ] **Step 7: 运行全部格式转换测试**

Run: `python -m pytest compiler/tests/pytest/test_ir_format.py -v`
Expected: 9 tests PASS

- [ ] **Step 8: Commit**

```bash
git add compiler/python/pllu_compiler/backend/ir_format.py compiler/tests/pytest/test_ir_format.py
git commit -m "feat(compiler): IR 格式转换器 — simple text ↔ MLIR Module 双向转换"
```

---

### Task 4: Pipeline Shim 重构

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py`
- Test: `compiler/tests/pytest/test_isa_encoder.py` (已有 TestCompilePipeline 类)

管线在 lowering 后切换到 Module 流转：旧 Pass 通过 shim 包装（Module → simple text → 旧 Pass → simple text → Module），最终用 `encode_module` 编码。

- [ ] **Step 1: 添加 shim 辅助函数**

在 `compile_pipeline.py` 中添加 shim 函数：

```python
from mlir.ir import Context
from pllu import register_pllu_dialects
from pllu_compiler.backend.ir_format import simple_ir_to_module, module_to_simple_ir
from pllu_compiler.backend.isa_encoder import encode_module


def _make_ctx():
    """创建允许未注册 dialect 的 MLIR Context"""
    ctx = Context()
    register_pllu_dialects(ctx)
    return ctx


def _shim_pass(pass_fn, module, ctx):
    """将 str→str 旧 Pass 包装为 Module→Module

    Module → simple text → pass_fn → simple text → Module
    """
    ir_text = module_to_simple_ir(module)
    result_text = pass_fn(ir_text)
    return simple_ir_to_module(ctx, result_text)


def _shim_pass_with_report(pass_fn, module, ctx):
    """将 str→(str, Report) 旧 Pass 包装为 Module→(Module, Report)"""
    ir_text = module_to_simple_ir(module)
    result_text, report = pass_fn(ir_text)
    return simple_ir_to_module(ctx, result_text), report
```

- [ ] **Step 1.5: 清理 import**

在 `compile_pipeline.py` 顶部：
- 删除 `from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir`（不再直接使用）
- 新增上述 shim 相关 import

- [ ] **Step 2: 重构 compile_high_ir_to_pllu — Module 流转**

将 `compile_high_ir_to_pllu` 改为 lowering 后使用 Module：

```python
def compile_high_ir_to_pllu(
    high_ir: str,
    output_path: Path,
    model_name: str = "compiled",
    quant_type: int = 2,
    prefill_decode_mode: str = "decode",
) -> CompilerModel:
    """PlluHigh IR → 融合 → 特化 → lower → encode → .pllu"""
    output_path = Path(output_path)

    # --- PlluHigh 文本 Pass（保持不变）---
    fused_ir = fuse_operators(high_ir)
    mode = prefill_decode_mode if prefill_decode_mode in ("decode", "prefill") else "decode"
    variants = specialize_prefill_decode(fused_ir, mode=mode)
    specialized_ir = variants.get(mode, fused_ir)
    low_ir = lower_high_to_low(specialized_ir)

    # --- PlluLow Module 流转（shim 模式）---
    ctx = _make_ctx()
    module = simple_ir_to_module(ctx, low_ir)

    module = _shim_pass(peephole_optimize, module, ctx)
    module, _sched_report = _shim_pass_with_report(schedule_instructions, module, ctx)
    module, _reg_report = _shim_pass_with_report(allocate_registers, module, ctx)

    # 验证（只读分析，不修改 Module，直接用文本版）
    verify_ir = module_to_simple_ir(module)
    verify_result = verify_pllu_low_ir(verify_ir)
    for issue in verify_result.issues:
        if issue.level == "error":
            import sys
            print(f"[verify] {issue.code}: {issue.message}", file=sys.stderr)

    # Module → 机器码
    instructions = encode_module(module)

    model = CompilerModel(
        header=CompilerHeader(model_name=model_name, quant_type=quant_type),
        programs=[CompilerProgram(prog_type=0, instructions=instructions)],
    )
    PlluWriter.write(model, output_path)
    return model
```

- [ ] **Step 3: 重构 compile_low_ir_to_pllu — Module 编码**

```python
def compile_low_ir_to_pllu(
    low_ir: str,
    output_path: Path,
    model_name: str = "compiled",
    quant_type: int = 2,
) -> CompilerModel:
    """PlluLow IR → encode → .pllu（跳过 lowering 阶段）"""
    output_path = Path(output_path)

    ctx = _make_ctx()
    module = simple_ir_to_module(ctx, low_ir)
    instructions = encode_module(module)

    model = CompilerModel(
        header=CompilerHeader(model_name=model_name, quant_type=quant_type),
        programs=[CompilerProgram(prog_type=0, instructions=instructions)],
    )
    PlluWriter.write(model, output_path)
    return model
```

- [ ] **Step 4: 运行已有 Pipeline 测试**

Run: `python -m pytest compiler/tests/pytest/test_isa_encoder.py::TestCompilePipeline -v`
Expected: 7 tests PASS（与重构前行为一致）

- [ ] **Step 5: 运行全部编译器测试回归**

Run: `python -m pytest compiler/tests/pytest/ -v`
Expected: 所有测试 PASS（398+ tests），无 regression

- [ ] **Step 6: Commit**

```bash
git add compiler/python/pllu_compiler/passes/compile_pipeline.py
git commit -m "feat(compiler): Pipeline shim 模式 — lowering 后 Module 流转，旧 Pass shim 包装"
```

---

## 注意事项

### 负数立即数处理

MLIR i32 属性存储有符号整数。`IntegerAttr.value` 对负数返回 Python 负整数（如 -5）。`sim.isa.Instruction` 的 `imm` 字段会自动 `& 0x3FFF` 归一化为无符号 14-bit。所以 `encode_module` 无需特殊处理负数。

但 `module_to_simple_ir` 输出负数时（如 `pllu_low.branch -5`），`_simple_line_to_generic` 必须能解析负数参数。`int(part)` 已经支持负数字符串。

### IR 格式差异

- **简单格式**: `pllu_low.load_imm 3, 42`（旧 Pass 使用）
- **通用汇编**: `"pllu_low.load_imm"() {dst = 3 : i32, imm = 42 : i32} : () -> ()`（MLIR Module.parse 需要）

`ir_format.py` 负责两者之间的双向转换。转换依赖 `_OP_FIELDS` 字典提供的字段名→位置映射。

### 与 Spec 的偏差说明

Spec §4.1 Step 3 描述 shim 为 `str(module)` / `Module.parse()`。但实际 `str(module)` 输出**通用汇编格式**（`"pllu_low.halt"() : () -> ()`），旧 Pass 期望**简单格式**（`pllu_low.halt`）。两种格式不兼容，旧 Pass 的正则无法解析通用汇编。

因此本计划用自定义 `module_to_simple_ir()` / `simple_ir_to_module()` 替代 `str()` / `Module.parse()`。这些转换器利用 `_OP_FIELDS` 字典在两种格式间双向转换，保证旧 Pass 收到它们期望的简单格式输入。

### 不在此 Step 范围内

- PlluHigh ops 的格式转换（Step 4+ lowering 重构时才需要）
- 旧 `encode_pllu_low_ir` 函数的删除（Step 8 清理时统一删除）
- 旧 `pllu_mlir_ext` 的删除（Step 8）
