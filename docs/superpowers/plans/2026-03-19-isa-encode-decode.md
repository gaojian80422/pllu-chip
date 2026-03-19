# ISA 编解码实现计划 (Phase 0 Step 1)

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 实现 35 条 PLLU ISA 指令的编码/解码/汇编/反汇编，作为整个仿真器的基石。

**Architecture:** `isa.py` 定义 Opcode 枚举和 Instruction 数据类 + encode/decode 函数；`assembler.py` 将助记符文本解析为 Instruction 再编码为 32-bit；`disassembler.py` 将 32-bit 解码为助记符文本。三者共享 `isa.py` 中的指令元信息表，避免重复定义操作数格式。

**Tech Stack:** Python 3.10+, enum, dataclasses, pytest

**验收标准（来自 dev_guide.md §4 Step 1）：**
- 35 条指令编码/解码往返一致
- 汇编 `LOAD_IMM R1, 42` → 32-bit 编码 → 反汇编回原文

**规格参考：** `docs/hardware_spec.md` §3.1-3.4

---

## 文件结构

| 文件 | 职责 |
|------|------|
| `sim/isa.py` | Opcode 枚举、指令元信息表（操作数格式）、Instruction 数据类、encode/decode 函数 |
| `sim/assembler.py` | 文本→Instruction→uint32，支持单行和多行汇编 |
| `sim/disassembler.py` | uint32→Instruction→文本 |
| `sim/test/test_isa.py` | 全部测试：编解码往返、汇编/反汇编往返、边界值、错误处理 |

---

## Chunk 1: isa.py 核心定义与编解码

### Task 1: Opcode 枚举与指令元信息

**Files:**
- Modify: `sim/isa.py`
- Test: `sim/test/test_isa.py`

- [ ] **Step 1: 写 Opcode 枚举计数测试**

```python
# sim/test/test_isa.py
import pytest
from sim.isa import Opcode

def test_opcode_count():
    """35条指令，每条都有唯一opcode"""
    assert len(Opcode) == 35
```

- [ ] **Step 2: 运行测试确认失败**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py::test_opcode_count -v`
Expected: FAIL (ImportError)

- [ ] **Step 3: 实现 Opcode 枚举**

在 `sim/isa.py` 中实现：
- `Opcode(enum.IntEnum)` 包含全部 35 条指令
- opcode 值与 hardware_spec.md §3.2 完全一致：
  - 数据移动: NOP=0x00, LOAD_IMM=0x01, LOAD_L1=0x02, STORE_L1=0x03, LOAD_L1_V=0x04, MOVE=0x05
  - 计算触发: MAC_START=0x08, MAC_CONFIG=0x09, VEC_OP=0x0A, LUT_EXEC=0x0B, REDUCE_OP=0x0C, PQ_PUSH=0x0D, PQ_POP=0x0E, PQ_RESET=0x0F
  - 配置: SET_ROUTE=0x10, SET_LUT=0x11, SET_PREC=0x12, CONFIG_MSG=0x13, MAC_SET_SCALE=0x14
  - DMA: DMA_REQ=0x18, DMA_REQ_2D=0x19, SWAP_BUFFER=0x1A, DMA_WAIT=0x1B
  - 同步: WAIT_DONE=0x1C, WAIT_MSG=0x1D, BARRIER=0x1E, SEND_MSG=0x1F
  - 控制流: LOOP_START=0x20, LOOP_END=0x21, BRANCH_IF=0x22, BRANCH=0x23, HALT=0x24
  - 寄存器算术: ADD_R=0x28, SUB_R=0x29, MUL_R=0x2A, SHL_R=0x2B, SHR_R=0x2C, AND_R=0x2D, OR_R=0x2E, CMP_R=0x2F

- [ ] **Step 4: 运行测试确认通过**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py::test_opcode_count -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add sim/isa.py sim/test/test_isa.py
git commit -m "feat(isa): Opcode枚举 35条指令"
```

---

### Task 2: Instruction 数据类 + encode/decode

**Files:**
- Modify: `sim/isa.py`
- Test: `sim/test/test_isa.py`

- [ ] **Step 1: 写编解码往返测试**

```python
from sim.isa import Opcode, Instruction, encode, decode

def test_encode_decode_nop():
    """NOP: opcode=0, 所有字段=0"""
    inst = Instruction(opcode=Opcode.NOP)
    word = encode(inst)
    assert word == 0x00000000
    assert decode(word) == inst

def test_encode_decode_load_imm():
    """LOAD_IMM R1, 42: opcode=1, dst=1, imm=42"""
    inst = Instruction(opcode=Opcode.LOAD_IMM, dst=1, imm=42)
    word = encode(inst)
    # opcode=000001, dst=0001, src1=0000, src2=0000, imm=00000000101010
    assert word == (0x01 << 26) | (1 << 22) | 42
    assert decode(word) == inst

def test_encode_decode_add_r():
    """ADD_R R3, R1, R2"""
    inst = Instruction(opcode=Opcode.ADD_R, dst=3, src1=1, src2=2)
    word = encode(inst)
    assert decode(word) == inst

def test_roundtrip_all_opcodes():
    """每条指令编码后解码回同一条指令"""
    for op in Opcode:
        inst = Instruction(opcode=op, dst=1, src1=2, src2=3, imm=7)
        assert decode(encode(inst)) == inst
```

- [ ] **Step 2: 运行测试确认失败**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "encode_decode or roundtrip" -v`
Expected: FAIL (ImportError)

- [ ] **Step 3: 实现 Instruction + encode + decode**

在 `sim/isa.py` 中添加：

```python
@dataclasses.dataclass(frozen=True)
class Instruction:
    opcode: Opcode
    dst: int = 0     # 4-bit [25:22]
    src1: int = 0    # 4-bit [21:18]
    src2: int = 0    # 4-bit [17:14]
    imm: int = 0     # 14-bit [13:0], 原始无符号值

def encode(inst: Instruction) -> int:
    """Instruction → 32-bit uint"""
    return ((inst.opcode & 0x3F) << 26 |
            (inst.dst & 0xF) << 22 |
            (inst.src1 & 0xF) << 18 |
            (inst.src2 & 0xF) << 14 |
            (inst.imm & 0x3FFF))

def decode(word: int) -> Instruction:
    """32-bit uint → Instruction"""
    return Instruction(
        opcode=Opcode((word >> 26) & 0x3F),
        dst=(word >> 22) & 0xF,
        src1=(word >> 18) & 0xF,
        src2=(word >> 14) & 0xF,
        imm=word & 0x3FFF,
    )
```

- [ ] **Step 4: 运行测试确认通过**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "encode_decode or roundtrip" -v`
Expected: 4 PASS

- [ ] **Step 5: 提交**

```bash
git add sim/isa.py sim/test/test_isa.py
git commit -m "feat(isa): Instruction数据类 + encode/decode往返正确"
```

---

### Task 3: 立即数符号扩展 + 边界值测试

**Files:**
- Modify: `sim/isa.py`
- Test: `sim/test/test_isa.py`

- [ ] **Step 1: 写符号扩展和边界值测试**

```python
from sim.isa import sign_extend_14

def test_sign_extend_positive():
    assert sign_extend_14(42) == 42
    assert sign_extend_14(0x1FFF) == 8191  # 最大正值

def test_sign_extend_negative():
    # -1 编码为 14-bit: 0x3FFF
    assert sign_extend_14(0x3FFF) == -1
    # -8192 编码为 14-bit: 0x2000
    assert sign_extend_14(0x2000) == -8192

def test_encode_negative_imm():
    """BRANCH imm=-3 (向后跳3条)"""
    inst = Instruction(opcode=Opcode.BRANCH, imm=(-3) & 0x3FFF)
    word = encode(inst)
    decoded = decode(word)
    assert sign_extend_14(decoded.imm) == -3

def test_field_boundary():
    """所有字段最大值"""
    inst = Instruction(opcode=Opcode.CMP_R, dst=15, src1=15, src2=15, imm=0x3FFF)
    word = encode(inst)
    decoded = decode(word)
    assert decoded.dst == 15
    assert decoded.src1 == 15
    assert decoded.src2 == 15
    assert decoded.imm == 0x3FFF
```

- [ ] **Step 2: 运行测试确认失败**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "sign_extend or boundary" -v`
Expected: FAIL (ImportError for sign_extend_14)

- [ ] **Step 3: 实现 sign_extend_14**

```python
def sign_extend_14(val: int) -> int:
    """14-bit值符号扩展为Python int"""
    val &= 0x3FFF
    return val - 0x4000 if val & 0x2000 else val
```

- [ ] **Step 4: 运行测试确认通过**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "sign_extend or boundary" -v`
Expected: 4 PASS

- [ ] **Step 5: 提交**

```bash
git add sim/isa.py sim/test/test_isa.py
git commit -m "feat(isa): 14-bit符号扩展 + 边界值测试"
```

---

## Chunk 2: 指令元信息 + 汇编器 + 反汇编器

### Task 4: 指令元信息表（操作数格式定义）

**Files:**
- Modify: `sim/isa.py`
- Test: `sim/test/test_isa.py`

- [ ] **Step 1: 写元信息完整性测试**

```python
from sim.isa import Opcode, INST_META

def test_all_opcodes_have_meta():
    """每条指令在元信息表中都有定义"""
    for op in Opcode:
        assert op in INST_META, f"{op.name} missing from INST_META"

def test_meta_operand_format():
    """验证关键指令的操作数格式"""
    assert INST_META[Opcode.NOP].operands == ()
    assert INST_META[Opcode.LOAD_IMM].operands == ("dst", "imm")
    assert INST_META[Opcode.LOAD_L1].operands == ("dst", "src1", "imm")
    assert INST_META[Opcode.ADD_R].operands == ("dst", "src1", "src2")
    assert INST_META[Opcode.MAC_START].operands == ("src1", "src2", "imm")
    assert INST_META[Opcode.HALT].operands == ()
    assert INST_META[Opcode.VEC_OP].operands == ("dst", "src1", "src2", "imm")
    assert INST_META[Opcode.SEND_MSG].operands == ("src1", "src2", "imm")
```

- [ ] **Step 2: 运行测试确认失败**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "meta" -v`
Expected: FAIL

- [ ] **Step 3: 实现 INST_META**

在 `sim/isa.py` 中添加 `InstMeta` 数据类和 `INST_META` 字典。每条指令描述其使用哪些操作数字段。操作数格式严格遵循 hardware_spec.md §3.2 每条指令的语义描述：

```python
@dataclasses.dataclass(frozen=True)
class InstMeta:
    mnemonic: str          # 助记符，大写
    operands: tuple[str, ...]  # 使用的字段子集: "dst","src1","src2","imm"

INST_META: dict[Opcode, InstMeta] = {
    Opcode.NOP:           InstMeta("NOP", ()),
    Opcode.LOAD_IMM:      InstMeta("LOAD_IMM", ("dst", "imm")),
    Opcode.LOAD_L1:       InstMeta("LOAD_L1", ("dst", "src1", "imm")),
    Opcode.STORE_L1:      InstMeta("STORE_L1", ("src2", "src1", "imm")),
    Opcode.LOAD_L1_V:     InstMeta("LOAD_L1_V", ("dst", "src1")),
    Opcode.MOVE:          InstMeta("MOVE", ("dst", "src1")),
    Opcode.MAC_START:     InstMeta("MAC_START", ("src1", "src2", "imm")),
    Opcode.MAC_CONFIG:    InstMeta("MAC_CONFIG", ("imm",)),
    Opcode.VEC_OP:        InstMeta("VEC_OP", ("dst", "src1", "src2", "imm")),
    Opcode.LUT_EXEC:      InstMeta("LUT_EXEC", ("dst", "src1", "imm")),
    Opcode.REDUCE_OP:     InstMeta("REDUCE_OP", ("dst", "src1", "imm")),
    Opcode.PQ_PUSH:       InstMeta("PQ_PUSH", ("src1",)),
    Opcode.PQ_POP:        InstMeta("PQ_POP", ("dst",)),
    Opcode.PQ_RESET:      InstMeta("PQ_RESET", ("imm",)),
    Opcode.SET_ROUTE:     InstMeta("SET_ROUTE", ("src1",)),
    Opcode.SET_LUT:       InstMeta("SET_LUT", ("src1", "imm")),
    Opcode.SET_PREC:      InstMeta("SET_PREC", ("imm",)),
    Opcode.CONFIG_MSG:    InstMeta("CONFIG_MSG", ("src1", "imm")),
    Opcode.MAC_SET_SCALE: InstMeta("MAC_SET_SCALE", ("src1",)),
    Opcode.DMA_REQ:       InstMeta("DMA_REQ", ("src1", "src2", "imm")),
    Opcode.DMA_REQ_2D:    InstMeta("DMA_REQ_2D", ("src1", "src2", "imm")),
    Opcode.SWAP_BUFFER:   InstMeta("SWAP_BUFFER", ()),
    Opcode.DMA_WAIT:      InstMeta("DMA_WAIT", ()),
    Opcode.WAIT_DONE:     InstMeta("WAIT_DONE", ("imm",)),
    Opcode.WAIT_MSG:      InstMeta("WAIT_MSG", ("imm",)),
    Opcode.BARRIER:       InstMeta("BARRIER", ("imm",)),
    Opcode.SEND_MSG:      InstMeta("SEND_MSG", ("src1", "src2", "imm")),
    Opcode.LOOP_START:    InstMeta("LOOP_START", ("imm",)),
    Opcode.LOOP_END:      InstMeta("LOOP_END", ()),
    Opcode.BRANCH_IF:     InstMeta("BRANCH_IF", ("src1", "imm")),
    Opcode.BRANCH:        InstMeta("BRANCH", ("imm",)),
    Opcode.HALT:          InstMeta("HALT", ()),
    Opcode.ADD_R:         InstMeta("ADD_R", ("dst", "src1", "src2")),
    Opcode.SUB_R:         InstMeta("SUB_R", ("dst", "src1", "src2")),
    Opcode.MUL_R:         InstMeta("MUL_R", ("dst", "src1", "src2")),
    Opcode.SHL_R:         InstMeta("SHL_R", ("dst", "src1", "imm")),
    Opcode.SHR_R:         InstMeta("SHR_R", ("dst", "src1", "imm")),
    Opcode.AND_R:         InstMeta("AND_R", ("dst", "src1", "src2")),
    Opcode.OR_R:          InstMeta("OR_R", ("dst", "src1", "src2")),
    Opcode.CMP_R:         InstMeta("CMP_R", ("dst", "src1", "src2", "imm")),
}
```

- [ ] **Step 4: 运行测试确认通过**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "meta" -v`
Expected: 2 PASS

- [ ] **Step 5: 提交**

```bash
git add sim/isa.py sim/test/test_isa.py
git commit -m "feat(isa): 指令元信息表 INST_META"
```

---

### Task 5: 汇编器

**Files:**
- Modify: `sim/assembler.py`
- Test: `sim/test/test_isa.py`

- [ ] **Step 1: 写汇编器测试**

```python
from sim.assembler import assemble_line, assemble

def test_assemble_nop():
    assert assemble_line("NOP") == 0x00000000

def test_assemble_load_imm():
    word = assemble_line("LOAD_IMM R1, 42")
    assert word == encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42))

def test_assemble_add_r():
    word = assemble_line("ADD_R R3, R1, R2")
    assert word == encode(Instruction(Opcode.ADD_R, dst=3, src1=1, src2=2))

def test_assemble_mac_start():
    word = assemble_line("MAC_START R4, R5, 8")
    assert word == encode(Instruction(Opcode.MAC_START, src1=4, src2=5, imm=8))

def test_assemble_halt():
    assert assemble_line("HALT") == encode(Instruction(Opcode.HALT))

def test_assemble_branch_negative():
    """负立即数: BRANCH -3"""
    word = assemble_line("BRANCH -3")
    decoded = decode(word)
    assert decoded.opcode == Opcode.BRANCH
    assert sign_extend_14(decoded.imm) == -3

def test_assemble_multiline():
    """多行汇编"""
    program = """
    LOAD_IMM R1, 42
    LOAD_IMM R2, 10
    ADD_R R3, R1, R2
    HALT
    """
    words = assemble(program)
    assert len(words) == 4
    assert decode(words[0]).opcode == Opcode.LOAD_IMM
    assert decode(words[3]).opcode == Opcode.HALT

def test_assemble_ignores_comments_and_blanks():
    program = """
    ; 这是注释
    NOP
    # 这也是注释
    HALT
    """
    words = assemble(program)
    assert len(words) == 2
```

- [ ] **Step 2: 运行测试确认失败**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "assemble" -v`
Expected: FAIL (ImportError)

- [ ] **Step 3: 实现汇编器**

`sim/assembler.py` 核心逻辑：
1. 构建 mnemonic→Opcode 查找表（从 INST_META）
2. `assemble_line(text)`: 解析助记符和操作数 → 构造 Instruction → encode
   - 操作数解析: `R3` → 寄存器号 3, `42` → 立即数, `-3` → 负立即数 & 0x3FFF
   - 操作数按 INST_META 中的 operands 顺序映射到 dst/src1/src2/imm
3. `assemble(text)`: 按行分割，跳过空行和 `;`/`#` 注释行，逐行 assemble_line

- [ ] **Step 4: 运行测试确认通过**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "assemble" -v`
Expected: 8 PASS

- [ ] **Step 5: 提交**

```bash
git add sim/assembler.py sim/test/test_isa.py
git commit -m "feat(asm): 汇编器 assemble_line + assemble"
```

---

### Task 6: 反汇编器

**Files:**
- Modify: `sim/disassembler.py`
- Test: `sim/test/test_isa.py`

- [ ] **Step 1: 写反汇编器测试**

```python
from sim.disassembler import disassemble

def test_disassemble_nop():
    assert disassemble(0x00000000) == "NOP"

def test_disassemble_load_imm():
    word = encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42))
    assert disassemble(word) == "LOAD_IMM R1, 42"

def test_disassemble_add_r():
    word = encode(Instruction(Opcode.ADD_R, dst=3, src1=1, src2=2))
    assert disassemble(word) == "ADD_R R3, R1, R2"

def test_disassemble_halt():
    word = encode(Instruction(Opcode.HALT))
    assert disassemble(word) == "HALT"

def test_disassemble_branch_negative():
    """负偏移显示为负数"""
    word = encode(Instruction(Opcode.BRANCH, imm=(-3) & 0x3FFF))
    assert disassemble(word) == "BRANCH -3"
```

- [ ] **Step 2: 运行测试确认失败**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "disassemble" -v`
Expected: FAIL

- [ ] **Step 3: 实现反汇编器**

`sim/disassembler.py` 核心逻辑：
1. `disassemble(word)`: decode → 从 INST_META 获取助记符和操作数格式 → 格式化输出
   - 寄存器: `R{n}`
   - 立即数: 对 BRANCH/BRANCH_IF 做符号扩展后显示，其他显示无符号值
   - 无操作数指令: 只输出助记符

- [ ] **Step 4: 运行测试确认通过**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -k "disassemble" -v`
Expected: 5 PASS

- [ ] **Step 5: 提交**

```bash
git add sim/disassembler.py sim/test/test_isa.py
git commit -m "feat(disasm): 反汇编器 disassemble"
```

---

### Task 7: 端到端往返测试

**Files:**
- Test: `sim/test/test_isa.py`

- [ ] **Step 1: 写完整往返测试**

```python
def test_asm_disasm_roundtrip():
    """汇编→编码→反汇编→重新汇编，验证往返一致"""
    cases = [
        "NOP",
        "LOAD_IMM R1, 42",
        "LOAD_L1 R2, R1, 100",
        "STORE_L1 R3, R1, 50",
        "MOVE R5, R1",
        "MAC_START R4, R5, 8",
        "MAC_CONFIG 19",
        "VEC_OP R6, R7, R8, 5",
        "HALT",
        "ADD_R R3, R1, R2",
        "BRANCH -3",
        "LOOP_START 32",
        "LOOP_END",
        "DMA_WAIT",
        "SWAP_BUFFER",
        "BARRIER 0",
    ]
    for text in cases:
        word = assemble_line(text)
        result = disassemble(word)
        word2 = assemble_line(result)
        assert word == word2, f"Roundtrip failed: '{text}' -> '{result}' -> {word2:#010x} != {word:#010x}"

def test_full_35_instructions_roundtrip():
    """35条指令全覆盖：encode→decode往返"""
    for op in Opcode:
        inst = Instruction(opcode=op, dst=2, src1=5, src2=7, imm=123)
        word = encode(inst)
        assert decode(word) == inst, f"Roundtrip failed for {op.name}"
```

- [ ] **Step 2: 运行全部测试**

Run: `source .venv/bin/activate && pytest sim/test/test_isa.py -v`
Expected: 全部 PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_isa.py
git commit -m "test(isa): 完整往返测试 35条指令全覆盖"
```

---

## 完成标志

- [ ] `pytest sim/test/test_isa.py -v` 全部通过
- [ ] 35 条指令 encode/decode 往返一致
- [ ] `assemble_line("LOAD_IMM R1, 42")` → 编码 → `disassemble()` → `"LOAD_IMM R1, 42"`
- [ ] 更新 PROGRESS.md
