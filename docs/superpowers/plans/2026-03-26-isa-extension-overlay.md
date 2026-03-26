# ISA 扩展 + Overlay 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 新增 4 条 ISA 指令（LOAD_L1_R, STORE_L1_R, LOAD_IMM16, OVERLAY_LOAD）+ 编译器循环化 + Overlay 机制，将 Qwen 0.5B 微程序从 2249 条压缩到 ~1300 条。

**Architecture:** ISA 层（编解码+仿真）→ 编译器层（方言+encoder+lowering）→ Overlay 机制（仿真+编译器）→ E2E 验证。分层实现，逐层测试，最终集成。

**Tech Stack:** Python 3.11, MLIR Python bindings, pytest, SpinalHDL (RTL), cocotb

**Spec:** `docs/superpowers/specs/2026-03-26-iram-isa-overlay-design.md`

---

## Task 1: ISA 编解码 — 4 条新指令

**Files:**
- Modify: `sim/isa.py` (Opcode 枚举 L9-64, InstMeta L122-176, encode L81-89, decode L92-105)
- Test: `sim/test/test_isa.py`

- [ ] **Step 1: 在 Opcode 枚举中添加 4 个新 opcode**

在 `sim/isa.py` Opcode 枚举中，按 opcode 值顺序插入：
```python
LOAD_L1_R    = 0x15  # 在 SET_PREC (0x12) 之后
STORE_L1_R   = 0x16
LOAD_IMM16   = 0x17
# ...
OVERLAY_LOAD = 0x30  # 在 OR_R (0x2E) / CMP_R (0x2F) 之后
```

- [ ] **Step 2: 在 Instruction dataclass 中添加 imm16 字段**

```python
@dataclass
class Instruction:
    opcode: Opcode = Opcode.NOP
    dst: int = 0
    src1: int = 0
    src2: int = 0
    imm: int = 0
    imm16: int = 0  # 仅 LOAD_IMM16 使用
```

- [ ] **Step 3: 修改 encode() 支持 LOAD_IMM16 特殊编码**

```python
def encode(inst: Instruction) -> int:
    if inst.opcode == Opcode.LOAD_IMM16:
        return ((inst.opcode.value & 0x3F) << 26 |
                (inst.dst & 0xF) << 22 |
                (inst.imm16 & 0xFFFF) << 6)
    # 现有逻辑不变
    return ((inst.opcode.value & 0x3F) << 26 | ...)
```

- [ ] **Step 4: 修改 decode() 支持 LOAD_IMM16 特殊解码**

```python
def decode(word: int) -> Instruction:
    opcode_val = (word >> 26) & 0x3F
    opcode = Opcode(opcode_val)
    if opcode == Opcode.LOAD_IMM16:
        return Instruction(
            opcode=opcode,
            dst=(word >> 22) & 0xF,
            imm16=(word >> 6) & 0xFFFF,
        )
    # 现有逻辑不变
    ...
```

- [ ] **Step 5: 添加 InstMeta 条目**

```python
Opcode.LOAD_L1_R:    InstMeta("LOAD_L1_R",    ("dst", "src1", "src2")),
Opcode.STORE_L1_R:   InstMeta("STORE_L1_R",   ("dst", "src1", "src2")),
Opcode.LOAD_IMM16:   InstMeta("LOAD_IMM16",   ("dst", "imm16")),
Opcode.OVERLAY_LOAD: InstMeta("OVERLAY_LOAD",  ("imm",)),
```

- [ ] **Step 6: 写 ISA 测试**

在 `sim/test/test_isa.py` 中添加：
```python
def test_encode_decode_load_l1_r():
    inst = Instruction(Opcode.LOAD_L1_R, dst=5, src1=3, src2=7)
    assert decode(encode(inst)) == inst

def test_encode_decode_store_l1_r():
    inst = Instruction(Opcode.STORE_L1_R, dst=5, src1=3, src2=7)
    assert decode(encode(inst)) == inst

def test_encode_decode_load_imm16():
    for val in [0, 0x7FFF, 0x8000, 0xFFFF, 42]:
        inst = Instruction(Opcode.LOAD_IMM16, dst=5, imm16=val)
        decoded = decode(encode(inst))
        assert decoded.opcode == Opcode.LOAD_IMM16
        assert decoded.dst == 5
        assert decoded.imm16 == val

def test_encode_decode_overlay_load():
    inst = Instruction(Opcode.OVERLAY_LOAD, imm=3)
    assert decode(encode(inst)) == inst

def test_roundtrip_all_opcodes_updated():
    """验证所有 48 条指令（含 4 新指令）往返一致"""
    # 更新现有 test_roundtrip_all_opcodes 的计数
```

- [ ] **Step 7: 运行测试**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/test_isa.py -v
```

- [ ] **Step 8: 提交**

```bash
git add sim/isa.py sim/test/test_isa.py
git commit -m "feat(isa): 4 条新指令编解码 — LOAD_L1_R, STORE_L1_R, LOAD_IMM16, OVERLAY_LOAD"
```

---

## Task 2: 仿真器执行 — Sequencer 新指令

**Files:**
- Modify: `sim/sequencer.py` (step/execute 逻辑)
- Test: `sim/test/test_sequencer.py`, `sim/test/test_sequencer_extended.py`

- [ ] **Step 1: 实现 LOAD_L1_R 执行**

在 `sim/sequencer.py` 的 `_execute()` 中，紧接 LOAD_L1 (行 ~174) 之后添加：
```python
elif op == Opcode.LOAD_L1_R:
    base = self._read_reg(src1)
    offset = self._read_reg(src2)
    word_addr = base + offset
    cb = self.callbacks.get("l1_read_word")
    if cb:
        self._write_reg(dst, cb(word_addr))
```

- [ ] **Step 2: 实现 STORE_L1_R 执行**

```python
elif op == Opcode.STORE_L1_R:
    base = self._read_reg(src1)
    offset = self._read_reg(src2)
    word_addr = base + offset
    cb = self.callbacks.get("l1_write_word")
    if cb:
        cb(word_addr, self._read_reg(dst))
```

- [ ] **Step 3: 实现 LOAD_IMM16 执行**

```python
elif op == Opcode.LOAD_IMM16:
    self._write_reg(dst, inst.imm16 & 0xFFFF)
```

- [ ] **Step 4: 实现 OVERLAY_LOAD 执行**

在 Sequencer 类中添加 overlay 支持：
```python
# __init__ 中添加:
self.overlay_table = [{"l2_addr": 0, "length": 0} for _ in range(8)]

# _execute() 中添加:
elif op == Opcode.OVERLAY_LOAD:
    overlay_id = imm & 0x7
    entry = self.overlay_table[overlay_id]
    if entry["length"] == 0:
        self.error_illegal_inst = True
        self.halted = True
    else:
        # 从 L2 读取代码段写入 IRAM
        cb = self.callbacks.get("overlay_load")
        if cb:
            words = cb(entry["l2_addr"], entry["length"])
            for i, w in enumerate(words):
                self.iram[i] = w
            self.pc = 0
        else:
            self.error_illegal_inst = True
            self.halted = True
```

在 `reset()` 中添加：
```python
# overlay_table 不 reset（模型加载时配置，跨 token 保留）
```

- [ ] **Step 5: 写仿真器测试**

在 `sim/test/test_sequencer.py` 或新文件中添加：

```python
class TestIndirectAddressing:
    def test_store_l1_r_and_load_l1_r(self):
        """间接写后间接读，值一致"""
        # 设置 R3=slot_base(word addr), R4=offset, R5=value
        # STORE_L1_R R5, R3, R4 → L1[(R3+R4)*2] = R5
        # LOAD_L1_R R6, R3, R4 → R6 = L1[(R3+R4)*2]
        # assert R6 == R5

    def test_indirect_loop_vs_unrolled(self):
        """循环+间接写 N 个 word，与逐条写对比 bit-exact"""

class TestLoadImm16:
    def test_load_imm16_values(self):
        """0x0000, 0x7FFF, 0x8000, 0xFFFF"""

    def test_load_imm16_r0_ignored(self):
        """写 R0 后仍为 0"""

class TestOverlayLoad:
    def test_overlay_basic(self):
        """段表配置 → OVERLAY_LOAD → IRAM 内容正确 → PC=0"""

    def test_overlay_register_preserved(self):
        """overlay 前写 R5=111, overlay 后 R5 仍为 111"""

    def test_overlay_l1_preserved(self):
        """overlay 前写 L1, overlay 后读回不变"""

    def test_overlay_chain(self):
        """段0 → OVERLAY_LOAD 1 → 段1 → OVERLAY_LOAD 2 → 段2 → HALT"""

    def test_overlay_invalid_id(self):
        """overlay_id=8 → error + halt"""

    def test_overlay_zero_length(self):
        """length=0 → error + halt"""
```

- [ ] **Step 6: 运行测试**

```bash
python -m pytest sim/test/test_sequencer.py sim/test/test_sequencer_extended.py -v -k "indirect or imm16 or overlay"
```

- [ ] **Step 7: 提交**

```bash
git commit -m "feat(sim): Sequencer 执行 LOAD_L1_R/STORE_L1_R/LOAD_IMM16/OVERLAY_LOAD"
```

---

## Task 3: 编译器方言 + ISA Encoder

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_low.py` (新 Op 类)
- Modify: `compiler/python/pllu_compiler/backend/isa_encoder.py` (_OP_FIELDS, encode)
- Test: `compiler/tests/pytest/test_isa_encoder.py`

- [ ] **Step 1: 在 pllu_low.py 中添加 4 个新 Op 类**

仿照 LoadL1Op/StoreL1Op/CallOp 的模式：

```python
class LoadL1ROp:
    OPERATION_NAME = "pllu_low.load_l1_r"
    @staticmethod
    def build(dst, src1, src2): ...
    @staticmethod
    def isa(op): return str(op.name) == LoadL1ROp.OPERATION_NAME
    @staticmethod
    def dst(op): return IntegerAttr(op.attributes["dst"]).value
    # ... src1, src2

class StoreL1ROp:
    OPERATION_NAME = "pllu_low.store_l1_r"
    # ... 同上

class LoadImm16Op:
    OPERATION_NAME = "pllu_low.load_imm16"
    @staticmethod
    def build(dst, imm16): ...
    # imm16 存储为 "imm16" 属性

class OverlayLoadOp:
    OPERATION_NAME = "pllu_low.overlay_load"
    @staticmethod
    def build(overlay_id): ...
```

在 ALL_OPS 映射表中注册。

- [ ] **Step 2: 在 isa_encoder.py 中添加字段映射和编码逻辑**

```python
# _OP_FIELDS 中添加:
"pllu_low.load_l1_r":    ["dst", "src1", "src2"],
"pllu_low.store_l1_r":   ["dst", "src1", "src2"],
"pllu_low.load_imm16":   ["dst", "imm16"],
"pllu_low.overlay_load": ["imm"],

# _build_op_map() 中添加 op_name → Opcode 映射

# encode_module() 中对 LOAD_IMM16 特殊处理:
# 读取 "imm16" 属性，构造 Instruction(imm16=val)
```

- [ ] **Step 3: 写编译器编码测试**

```python
def test_encode_load_l1_r():
    ir = _make_func("pllu_low.load_l1_r 5, 3, 7")
    codes = encode_pllu_low_ir(ir)
    inst = decode(codes[0])
    assert inst.opcode == Opcode.LOAD_L1_R
    assert inst.dst == 5 and inst.src1 == 3 and inst.src2 == 7

def test_encode_load_imm16():
    # Module 版: 直接构造 MLIR op with imm16 属性
    # 验证编码后 decode 得到正确 imm16 值

def test_encode_overlay_load():
    ir = _make_func("pllu_low.overlay_load 3")
    codes = encode_pllu_low_ir(ir)
    inst = decode(codes[0])
    assert inst.opcode == Opcode.OVERLAY_LOAD and inst.imm == 3
```

- [ ] **Step 4: 运行测试**

```bash
python -m pytest compiler/tests/pytest/test_isa_encoder.py sim/test/test_isa.py -v
```

- [ ] **Step 5: 提交**

```bash
git commit -m "feat(compiler): 4 条新指令的方言定义 + ISA encoder"
```

---

## Task 4: 编译器 — LOAD_IMM16 Lowering

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py` (_emit_load_u16_fixed)
- Test: 现有编译器测试回归

- [ ] **Step 1: 修改 _emit_load_u16_fixed 使用 LOAD_IMM16**

当前 (行 177-185) 生成 4 条指令。改为 1 条：
```python
def _emit_load_u16_fixed(dst_reg, value, temp_reg=7):
    """加载 16-bit 无符号立即数到寄存器（固定 1 条指令）"""
    lo.LoadImm16Op.build(dst_reg, int(value) & 0xFFFF)
```

返回值和调用方接口不变（函数名保持，只是内部实现从 4 条变 1 条）。

- [ ] **Step 2: 更新所有依赖固定指令数的 branch 偏移计算**

搜索 `_emit_load_u16_fixed` 的调用处，检查是否有代码依赖"此函数生成 4 条指令"的假设（如 branch offset 计算中的 `prescale_cmp_block_len = 6`）。将这些硬编码数字改为动态计算或更新为新的值。

关键位置：
- `op_lowering.py:1111` — `prescale_cmp_block_len = 6`（含 _emit_load_u16_fixed 的 4 条）
- `op_lowering.py:1112` — `prescale_case_block_len = 11`
- `op_lowering.py:1190-1191` — `cmp_block_len = 6`, `case_block_len = 16`

这些值需要减少（每处 _emit_load_u16_fixed 从 4 条变 1 条，减 3）。

- [ ] **Step 3: 运行全量测试验证无回归**

```bash
python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q
```

- [ ] **Step 4: 提交**

```bash
git commit -m "feat(compiler): LOAD_IMM16 替代 SHL+OR 模式 — 每处节省 3 条指令"
```

---

## Task 5: 编译器 — 间接寻址 L2 Reduce 循环化

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py` (_emit_global_scalar_reduce 等)
- Test: `compiler/tests/pytest/test_subroutine_extraction.py` (回归), E2E

- [ ] **Step 1: 重写 _emit_global_scalar_reduce 使用间接寻址+循环**

当前展开 72 × (LOAD_IMM + REDUCE_OP + STORE_L1)。改为循环：
```python
def _emit_global_scalar_reduce(num_pllus, load_slot_base, reduce_op_name):
    """全局标量归约: L2 汇聚后逐 PLLU 归约到 R11（循环化版本）"""
    _mark_sub_begin(f"l2_reduce_{reduce_op_name}")

    # 初始化循环变量
    lo.LoadImmOp.build(12, load_slot_base * 8)  # R12 = 起始 word 地址
    lo.LoadImmOp.build(13, 0)                    # R13 = word 偏移 (固定 0)
    lo.LoadImmOp.build(4, 1)                     # R4 = 常量 1 (循环外)

    # 初始 reduce: R11 = L1[R12], R12++
    lo.LoadL1ROp.build(11, 12, 13)               # R11 = L1[(R12+R13)*2]
    lo.AddROp.build(12, 12, 4)                   # R12++

    # 循环归约剩余 (num_pllus - 1) 个值
    lo.LoopStartOp.build(num_pllus - 2)          # LOOP (num_pllus-1) 次
    lo.LoadL1ROp.build(6, 12, 13)                # R6 = L1[(R12+R13)*2]
    lo.ReduceOpOp.build(11, 6, _encode_reduce_imm(reduce_op_name, 1))
    lo.AddROp.build(12, 12, 4)                   # R12++
    lo.LoopEndOp.build()

    _mark_sub_end(f"l2_reduce_{reduce_op_name}")
```

注意: 这里使用 LOAD_L1_R 而非 STORE_L1_R，因为归约是读取多个 slot 的值累加到 R11。

- [ ] **Step 2: 验证 l2_reduce_max 和 l2_reduce_sum 可合并**

由于两者现在都是参数化的（reduce_op_name 不同），且 subroutine_extraction_pass 已能处理嵌套，确认：
- 两个子程序的指令序列仍然各自内部一致
- 合并为一个带参数的子程序（或保持两个但各自只 ~10 条）

- [ ] **Step 3: 运行全量测试 + E2E 编译**

```bash
python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q
# 编译 Qwen 验证指令数减少
python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_opt/ 2>&1 | tail -5
```

- [ ] **Step 4: 提交**

```bash
git commit -m "feat(compiler): L2 reduce 间接寻址循环化 — 702→~20 条"
```

---

## Task 6: Overlay 机制 — Tile 集成

**Files:**
- Modify: `sim/sequencer.py` (overlay_table 已在 Task 2 添加)
- Modify: `sim/pllu.py` (overlay callback 注册)
- Modify: `sim/tile.py` (overlay L2 读取)
- Test: `sim/test/test_sequencer.py`

- [ ] **Step 1: 在 PLLU/Tile 中注册 overlay_load 回调**

PLLU 初始化时注册回调，从 L2 读取代码段：
```python
# pllu.py 中:
def _overlay_load(self, l2_addr, length):
    """从 L2 读取 length 个 32-bit 指令 word"""
    data = self.tile.l2.read_block(l2_addr, length * 4)
    words = []
    for i in range(length):
        w = struct.unpack_from("<I", data, i * 4)[0]
        words.append(w)
    return words

# 注册到 sequencer callbacks:
self.sequencer = Sequencer(callbacks={
    ...,
    "overlay_load": self._overlay_load,
})
```

- [ ] **Step 2: 在 run_inference.py 中支持 overlay 段表配置**

```python
# setup_tile() 中：
# 如果 .pllu 文件包含 overlay 段，配置段表
if "overlays" in model:
    for pllu in tile.pllus:
        for i, overlay in enumerate(model["overlays"]):
            pllu.sequencer.overlay_table[i] = {
                "l2_addr": overlay["l2_addr"],
                "length": overlay["length"],
            }
```

- [ ] **Step 3: 写 overlay 集成测试**

```python
def test_overlay_full_flow():
    """完整 overlay 流程: bootstrap → phase0 → phase1 → HALT"""
    # 1. 在 L2 中放置两段代码
    # 2. 配段表
    # 3. bootstrap: OVERLAY_LOAD 0
    # 4. phase0: 写 R5=111, OVERLAY_LOAD 1
    # 5. phase1: 验证 R5=111, HALT
```

- [ ] **Step 4: 运行测试**

```bash
python -m pytest sim/test/ -v -k overlay
```

- [ ] **Step 5: 提交**

```bash
git commit -m "feat(sim): Overlay L2→IRAM 加载机制集成到 Tile/PLLU"
```

---

## Task 7: 编译器 — Overlay Split Pass

**Files:**
- Create: `compiler/python/pllu_compiler/passes/overlay_split.py`
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py`
- Modify: `compiler/python/pllu_compiler/backend/pllu_writer.py` (overlay 段写入)
- Modify: `scripts/compile_model.py` (overlay 元数据)
- Test: `compiler/tests/pytest/test_overlay_split.py`

- [ ] **Step 1: 实现 overlay_split_pass**

```python
def overlay_split_pass(module, max_phase_size=1024):
    """将 PlluLow Module 按功能边界切分为 overlay 段。

    切分点: CALL 指令边界（子程序调用是天然的 phase 边界）

    Returns:
        (bootstrap_module, overlay_segments[])
    """
```

- [ ] **Step 2: 修改 .pllu writer 支持 overlay 段**

在 .pllu 文件格式中添加 overlay 段数据区（program_type=1 表示 overlay）。

- [ ] **Step 3: 修改 compile_pipeline 可选启用 overlay**

```python
# compile_pipeline.py:
if use_overlay:
    bootstrap, overlays = overlay_split_pass(module)
    # 编码 bootstrap + overlay 段
```

- [ ] **Step 4: 写测试**

- [ ] **Step 5: 运行测试 + 提交**

---

## Task 8: E2E 验证

**Files:**
- Modify: `scripts/run_inference.py` (overlay 支持)
- Create: `compiler/tests/pytest/test_e2e_token_verify.py`

- [ ] **Step 1: 编译 Qwen 并验证指令数减少**

```bash
python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_optimized/
# 验证: metadata.json 中 num_instructions_per_layer < 1500
```

- [ ] **Step 2: 运行推理验证 2 token 输出**

```bash
python scripts/run_inference.py --model-dir /tmp/qwen_optimized/ \
    --tokenizer Qwen/Qwen2.5-0.5B --prompt "你好" --max-tokens 2
# 期望输出: "，我"
```

- [ ] **Step 3: 写自动化 E2E token 验证测试**

```python
class TestE2ETokenVerify:
    """E2E token 验证: PLLU 仿真器输出与 HF 参考一致"""

    # HF 参考值（硬编码）
    PROMPT = "你好"
    EXPECTED_TOKENS = [3837, 35946]  # "，我"

    def test_first_token(self):
        """首 token 正确"""
        # 编译 + 推理 + 验证 token[0] == 3837

    def test_two_tokens(self):
        """前 2 个 token 正确"""
        # 编译 + 推理 + 验证 token[0:2] == [3837, 35946]

    def _compile_and_infer(self, max_tokens):
        """共享编译+推理逻辑"""
        # ...

    def test_print_result(self):
        """打印 PASS/FAIL + 实际 vs 期望"""
```

- [ ] **Step 4: 运行全量测试**

```bash
python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q
```

- [ ] **Step 5: 最终提交**

```bash
git commit -m "feat: ISA 扩展 + Overlay 完整集成 — Qwen E2E 验证通过"
git push
```

---

## Task 9: RTL 同步（可后续单独做）

**Files:**
- Modify: `rtl/src/main/scala/pllu/Config.scala` (iramDepth 4096)
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala` (4 条新指令解码+执行)
- Modify: `rtl/src/main/scala/pllu/PlluL2Bridge.scala` (overlay 数据路由)
- Test: `test/cocotb_tests/test_sequencer.py` (cocotb)

RTL 改动与仿真器/编译器独立，可在仿真验证通过后单独实施。cocotb 测试验证 RTL 与仿真器行为一致。

---

## 执行顺序

```
Task 1 (ISA 编解码) → Task 2 (仿真器执行) → Task 3 (编译器方言+encoder)
                                                    ↓
                              Task 4 (LOAD_IMM16 lowering) + Task 5 (L2 reduce 循环化)
                                                    ↓
                                          Task 6 (Overlay Tile 集成)
                                                    ↓
                                          Task 7 (Overlay Split Pass)
                                                    ↓
                                          Task 8 (E2E 验证)
                                                    ↓
                                          Task 9 (RTL 同步，可后续)
```
