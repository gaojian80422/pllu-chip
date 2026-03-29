# PUSH/POP 指令 + L2 Reduce 循环化恢复 + E2E/Overlay 验证

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 新增 PUSH/POP 寄存器保存指令，恢复 L2 reduce 循环化（用 PUSH/POP 保存被覆盖的寄存器），验证 Qwen E2E 推理正确性（"你好"→"，"），并测试 overlay 机制。

**Architecture:** PUSH/POP 使用 L1 SRAM 作为栈空间（固定地址 0x7D00，参数表之前），编译器在 L2 reduce 函数入口/出口插入 PUSH/POP 保护 R8/R9。E2E 验证在修复后的模型上运行 2 token 推理。

**Tech Stack:** Python 3.11, MLIR, pytest, sim

---

## Task 1: PUSH/POP ISA 编解码

**Files:**
- Modify: `sim/isa.py` (Opcode 枚举, INST_META)
- Modify: `sim/assembler.py` (imm16 范围已支持)
- Modify: `sim/disassembler.py` (imm16 已支持)
- Test: `sim/test/test_isa.py`

PUSH/POP 设计:
- `PUSH dst` (0x27): L1[SP*2] = R[dst]; SP++（SP 是 Sequencer 内部计数器）
- `POP dst` (0x31): SP--; R[dst] = L1[SP*2]
- SP 初始值由 RISC-V 配置（默认 0x3E80 = L1 byte 0x7D00 / 2，参数表前 256B 栈空间）
- 编码格式: 标准 dst 字段，其余保留

- [ ] **Step 1: 添加 Opcode**

在 `sim/isa.py` Opcode 枚举中:
```python
# 子程序 (0x25-0x27)
CALL = 0x25
RET = 0x26
PUSH = 0x27      # L1[SP*2] = R[dst]; SP++
```
```python
# Overlay (0x30-0x31)
OVERLAY_LOAD = 0x30
POP = 0x31       # SP--; R[dst] = L1[SP*2]
```

- [ ] **Step 2: 添加 InstMeta**

```python
Opcode.PUSH:          InstMeta("PUSH", ("dst",)),
Opcode.POP:           InstMeta("POP", ("dst",)),
```

- [ ] **Step 3: 更新 Opcode 计数测试**

`test_opcode_count`: 49 → 51
`test_roundtrip_all_opcodes` 等: 计数更新
`test_coverage_extended.py`: 48 → 50
`test_dft_extended.py`: 48 → 50

- [ ] **Step 4: 写 PUSH/POP 编解码测试**

```python
def test_encode_decode_push():
    inst = Instruction(Opcode.PUSH, dst=8)
    assert decode(encode(inst)).opcode == Opcode.PUSH
    assert decode(encode(inst)).dst == 8

def test_encode_decode_pop():
    inst = Instruction(Opcode.POP, dst=8)
    assert decode(encode(inst)).opcode == Opcode.POP
    assert decode(encode(inst)).dst == 8
```

- [ ] **Step 5: 运行测试**

```bash
python -m pytest sim/test/test_isa.py -v
```

- [ ] **Step 6: 提交**

---

## Task 2: Sequencer PUSH/POP 执行

**Files:**
- Modify: `sim/sequencer.py` (SP 寄存器, PUSH/POP 执行)
- Test: `sim/test/test_sequencer.py`

- [ ] **Step 1: 在 Sequencer.__init__ 中添加 SP**

```python
self.sp = 0x3E80  # 栈指针, word 地址, 默认指向 L1 0x7D00/2
```

在 `reset()` 中:
```python
self.sp = 0x3E80
```

- [ ] **Step 2: 实现 PUSH 执行**

在 `_execute()` 中, CALL/RET 块之后:
```python
elif op == Opcode.PUSH:
    cb = self.callbacks.get("l1_write_word")
    if cb:
        cb(self.sp * 2, self._read_reg(dst))
    self.sp += 1

elif op == Opcode.POP:
    self.sp -= 1
    cb = self.callbacks.get("l1_read_word")
    if cb:
        self._write_reg(dst, cb(self.sp * 2))
```

- [ ] **Step 3: 写 Sequencer 测试**

```python
class TestPushPop:
    def test_push_pop_roundtrip(self):
        """PUSH R8; PUSH R9; POP R10; POP R11 → R10=R9_val, R11=R8_val (LIFO)"""

    def test_push_pop_preserves_value(self):
        """LOAD_IMM R8, 0x1234; PUSH R8; LOAD_IMM R8, 0; POP R8 → R8=0x1234"""

    def test_sp_after_push_pop(self):
        """SP 在 PUSH/POP 前后正确更新"""
```

- [ ] **Step 4: 运行测试 + 提交**

---

## Task 3: 编译器方言 + ISA Encoder

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_low.py` (PushOp, PopOp)
- Modify: `compiler/python/pllu_compiler/backend/isa_encoder.py`
- Modify: `compiler/tests/pytest/test_dialect_bindings.py` (op 计数)
- Test: `compiler/tests/pytest/test_isa_encoder.py`

- [ ] **Step 1: 在 pllu_low.py 添加 PushOp / PopOp**

```python
class PushOp:
    OPERATION_NAME = "pllu_low.push"
    @staticmethod
    def build(dst):
        return Operation.create(PushOp.OPERATION_NAME,
            attributes={"dst": _i32_attr(dst)})

class PopOp:
    OPERATION_NAME = "pllu_low.pop"
    @staticmethod
    def build(dst):
        return Operation.create(PopOp.OPERATION_NAME,
            attributes={"dst": _i32_attr(dst)})
```

在 ALL_OPS 中注册。

- [ ] **Step 2: 在 isa_encoder.py 添加映射**

```python
"pllu_low.push": Opcode.PUSH,
"pllu_low.pop":  Opcode.POP,
```

```python
"pllu_low.push": ["dst"],
"pllu_low.pop":  ["dst"],
```

- [ ] **Step 3: 更新 test_dialect_bindings.py op 计数**

48 → 50

- [ ] **Step 4: 写 encoder 测试 + 运行 + 提交**

---

## Task 4: L2 Reduce 循环化恢复（用 PUSH/POP）

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py` (_emit_global_scalar_reduce)
- Test: `compiler/tests/pytest/test_op_lowering.py`

- [ ] **Step 1: 重写 _emit_global_scalar_reduce 使用 PUSH/POP + 循环**

```python
def _emit_global_scalar_reduce(...):
    _mark_sub_begin(...)
    # 前导: L2 store + barrier
    lo.StoreL1Op.build(11, 0, _store_word_imm(scalar_slot, 0))
    lo.LoadImmOp.build(12, scalar_slot)
    lo.L2StoreVOp.build(src2=12, src1=1, imm=0)
    lo.BarrierOp.build(barrier_mask)

    # 保存被覆盖的寄存器
    lo.PushOp.build(8)   # 保存 R8 (MAC 权重地址)
    lo.PushOp.build(9)   # 保存 R9 (MAC 激活地址)

    # 循环: L2 load → reduce lane0 → pack
    lo.LoadImmOp.build(12, load_slot_base)        # R12 = temp L1 slot
    lo.LoadImmOp.build(8, 0)                       # R8 = L2 slot counter
    lo.LoadImm16Op.build(9, packed_slot_base * 8)  # R9 = packed word addr
    lo.LoadImmOp.build(10, 1)                      # R10 = constant 1

    reduce_imm = _encode_reduce_imm(reduce_op_name, 1)
    def _emit_loop_body():
        lo.L2LoadVOp.build(dst=12, src1=8, imm=0)
        lo.ReduceOpOp.build(11, 12, reduce_imm)
        lo.StoreL1ROp.build(11, 9, 0)
        lo.AddROp.build(8, 8, 10)
        lo.AddROp.build(9, 9, 10)

    _emit_loop_body()
    if num_pllus > 1:
        lo.LoopStartOp.build(num_pllus - 2)
        _emit_loop_body()
        lo.LoopEndOp.build()

    # 恢复寄存器 (LIFO 顺序)
    lo.PopOp.build(9)    # 恢复 R9
    lo.PopOp.build(8)    # 恢复 R8

    _emit_reduce_packed_scalars(...)
    _mark_sub_end(...)
```

注意: R10 在 RMSNorm 上下文中未被使用（不需要保存）。

- [ ] **Step 2: 更新 test_op_lowering.py 断言值**

ReduceOp/StoreL1/L2LoadV 数量会变化。运行一次获取实际值后更新。

- [ ] **Step 3: 运行全量测试**

```bash
python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q
```

- [ ] **Step 4: 提交**

---

## Task 5: Qwen E2E 推理验证

**Files:**
- Modify: `scripts/run_inference.py` (SP 初始化)

- [ ] **Step 1: 在 prepare_pllu_l1 中初始化 SP**

```python
pllu.sequencer.sp = 0x3E80  # 栈指针初始化
```

- [ ] **Step 2: 编译 Qwen 模型**

```bash
python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_push/
# 验证: 指令数应在 ~1560 条左右 (循环化 + PUSH/POP 开销)
```

- [ ] **Step 3: 运行 1 token 推理验证首 token**

```bash
python scripts/run_inference.py --model-dir /tmp/qwen_push/ \
    --tokenizer Qwen/Qwen2.5-0.5B --prompt "你好" --max-tokens 1
# 期望: next=3837 (首 token "，")
```

- [ ] **Step 4: 运行 2 token 推理验证多 token**

```bash
python scripts/run_inference.py --model-dir /tmp/qwen_push/ \
    --tokenizer Qwen/Qwen2.5-0.5B --prompt "你好" --max-tokens 2
# 期望: 2 个 decode token 正常完成，不卡死
```

- [ ] **Step 5: 提交**

---

## Task 6: Overlay 机制验证

**Files:**
- Test: `sim/test/test_sequencer.py` (新增 overlay 集成测试)

- [ ] **Step 1: 写 overlay + PUSH/POP 集成测试**

在 `sim/test/test_sequencer.py` 中:
```python
class TestOverlayWithPushPop:
    def test_overlay_preserves_stack(self):
        """PUSH → OVERLAY_LOAD → POP 跨 overlay 保持栈数据"""
        # Bootstrap: PUSH R5=111, OVERLAY_LOAD 0
        # Overlay 0: POP R6 → R6 应为 111

    def test_overlay_full_program(self):
        """完整 overlay 流程: bootstrap 计算 → overlay 0 继续计算 → HALT"""
```

- [ ] **Step 2: 写编译器 overlay_split_pass E2E 测试**

构造一个超过 max_phase_size 的程序，验证切分后通过 overlay 执行结果与不切分一致。

- [ ] **Step 3: 运行测试 + 提交**

---

## 执行顺序

```
Task 1 (PUSH/POP ISA) → Task 2 (Sequencer 执行) → Task 3 (编译器方言)
                                                       ↓
                                              Task 4 (L2 Reduce 恢复)
                                                       ↓
                                              Task 5 (Qwen E2E)
                                                       ↓
                                              Task 6 (Overlay 验证)
```
