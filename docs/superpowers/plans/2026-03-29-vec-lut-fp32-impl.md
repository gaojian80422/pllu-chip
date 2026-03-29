# VEC ALU + LUT FP32 计算模式 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** VEC ALU 和 LUT 增加 FP32 计算模式，FP32 向量用 2 个连续 L1 slot 存储，使 RMSNorm/Softmax/Attention Value 全程 FP32 计算。验收：Qwen2.5-0.5B "床前明" → "月光"。

**Architecture:** VEC_OP imm[13:12] = input_fp32/output_fp32 2-bit 控制，LUT_EXEC imm[9:8] 同理。仿真器 vec.py/lut.py/pllu.py/sequencer.py 支持 FP32 模式，编译器 op_lowering.py 在 RMSNorm/Softmax/Attention Value 路径生成 FP32 指令。RTL 同步。

**Tech Stack:** Python 3.11, numpy, pytest, SpinalHDL

---

## File Structure

| 文件 | 改动 | 职责 |
|------|------|------|
| `sim/vec.py` | Modify | vec_execute 新增 fp32 模式 |
| `sim/lut.py` | Modify | lookup 新增 output_fp32 参数 |
| `sim/sequencer.py` | Modify | VEC_OP/LUT_EXEC 解码 imm[13:12]/[9:8] |
| `sim/pllu.py` | Modify | _on_vec_op/_on_lut_exec FP32 读写 L1 |
| `compiler/python/pllu_compiler/passes/op_lowering.py` | Modify | _encode_vec_imm 加 fp32 标志，RMSNorm/Softmax 路径启用 |
| `docs/hardware_spec.md` | Modify | §3.3 VEC 操作码 + §LUT imm 编码 |
| `sim/test/test_vec.py` | Modify | FP32 模式测试 |
| `sim/test/test_lut.py` | Modify | FP32 输出测试 |
| RTL `VecAlu.scala` | Modify | FP32 数据通路 |
| RTL `LutUnit.scala` | Modify | FP32 输出路径 |
| RTL `Sequencer.scala` | Modify | imm 解码 |
| RTL `PlluUnit.scala` | Modify | 信号连接 |

---

## Task 1: VEC ALU FP32 仿真器

**Files:** `sim/vec.py`, `sim/test/test_vec.py`

- [ ] **Step 1: 修改 vec_execute 签名**

`sim/vec.py` 新增 `input_fp32` 和 `output_fp32` 参数：

```python
def vec_execute(op, a, b, lane_mask=0xFF, input_fp32=False, output_fp32=False):
```

当 `input_fp32=True`: `a`/`b` 解释为 FP32 数组
当 `output_fp32=True`: 返回 FP32 数组（不截断）
内部计算始终用 FP32（当 input 或 output 任一为 FP32 时）

- [ ] **Step 2: 实现 FP32 计算路径**

```python
if input_fp32 or output_fp32:
    a32 = np.asarray(a, dtype=np.float32)
    b32 = np.asarray(b, dtype=np.float32)
    # 所有操作用 FP32
    if op == VecOp.ADD: out32 = a32 + b32
    elif op == VecOp.SCALE: out32 = a32 * b32[0]
    # ... 其他操作同理
    if output_fp32:
        return out32
    else:
        return out32.astype(np.float16)
else:
    # 现有 FP16 路径不变
```

- [ ] **Step 3: 写 FP32 测试**

```python
class TestVecFp32:
    def test_add_fp32_io(self):
        a = np.array([1.0001, 2.0002, ...], dtype=np.float32)
        b = np.array([0.0001, 0.0002, ...], dtype=np.float32)
        r = vec_execute(VecOp.ADD, a, b, input_fp32=True, output_fp32=True)
        assert r.dtype == np.float32
        np.testing.assert_allclose(r, a + b, rtol=1e-7)

    def test_scale_fp32_precision(self):
        """FP32 SCALE 比 FP16 更精确"""
        ...

    def test_fp16_to_fp32_upcast(self):
        """input_fp32=False, output_fp32=True: FP16 输入 upcast→FP32 输出"""
        ...

    def test_fp32_to_fp16_downcast(self):
        """input_fp32=True, output_fp32=False: FP32 输入→FP16 输出"""
        ...
```

- [ ] **Step 4: 运行测试 + 提交**

---

## Task 2: LUT FP32 输出仿真器

**Files:** `sim/lut.py`, `sim/test/test_lut.py`

- [ ] **Step 1: lookup 新增 output_fp32 参数**

```python
def lookup(self, inputs, output_fp32=False):
    ...
    result = t[idx] * (1.0 - frac) + t[idx + 1] * frac  # 已经是 FP32
    if output_fp32:
        return result  # 保持 FP32
    return result.astype(np.float16)
```

注意: 内部插值已经是 FP32 (第 59-60 行)，只需改返回类型。

输入 FP32 也需支持：当 input 是 FP32 时，归一化计算精度更高。

- [ ] **Step 2: 写测试 + 提交**

---

## Task 3: Sequencer + PLLU FP32 数据通路

**Files:** `sim/sequencer.py`, `sim/pllu.py`

- [ ] **Step 1: Sequencer VEC_OP 解码 imm[13:12]**

```python
elif op == Opcode.VEC_OP:
    cb = self.callbacks.get("vec_op")
    if cb:
        opcode = imm & 0xF
        lane_mask = (imm >> 4) & 0xFF
        input_fp32 = bool((imm >> 12) & 0x1)
        output_fp32 = bool((imm >> 13) & 0x1)
        cb(self._read_reg(dst) * 16, self._read_reg(src1) * 16,
           self._read_reg(src2) * 16, opcode, lane_mask,
           input_fp32, output_fp32)
```

- [ ] **Step 2: Sequencer LUT_EXEC 解码 imm[9:8]**

```python
elif op == Opcode.LUT_EXEC:
    cb = self.callbacks.get("lut_exec")
    if cb:
        count = imm & 0xFF
        input_fp32 = bool((imm >> 8) & 0x1)
        output_fp32 = bool((imm >> 9) & 0x1)
        cb(self._read_reg(dst) * 16, self._read_reg(src1) * 16,
           count, input_fp32, output_fp32)
```

- [ ] **Step 3: PLLU _on_vec_op FP32 读写 L1**

```python
def _on_vec_op(self, out_addr, a_addr, b_addr, opcode, lane_mask,
               input_fp32=False, output_fp32=False):
    if input_fp32:
        # 从 2 个 slot 读 8×FP32 = 32 bytes
        a = np.frombuffer(self.l1.read_block(a_addr, 32), dtype=np.float32)[:8]
        b = np.frombuffer(self.l1.read_block(b_addr, 32), dtype=np.float32)[:8]
    else:
        a = np.frombuffer(self.l1.read_block(a_addr, 16), dtype=np.float16)
        b = np.frombuffer(self.l1.read_block(b_addr, 16), dtype=np.float16)

    result = vec_execute(opcode, a, b, lane_mask=mask,
                        input_fp32=input_fp32, output_fp32=output_fp32)

    if output_fp32:
        self.l1.write_block(out_addr, result.astype(np.float32).tobytes())  # 32 bytes
    else:
        # 现有 FP16 写回路径
        self.l1.write_block(out_addr, result.astype(np.float16).tobytes())
```

- [ ] **Step 4: PLLU _on_lut_exec FP32 读写**

类似逻辑。

- [ ] **Step 5: 运行 sim 全量测试 + 提交**

---

## Task 4: 编译器 — RMSNorm/Softmax/Attention 启用 FP32

**Files:** `compiler/python/pllu_compiler/passes/op_lowering.py`

- [ ] **Step 1: _encode_vec_imm 新增 fp32 标志**

```python
def _encode_vec_imm(op_name, active_lanes=None, input_fp32=False, output_fp32=False):
    op_code = _ELEM_OP_CODE.get(op_name, 0)
    lane_mask = 0
    if active_lanes is not None and 0 < active_lanes < 8:
        lane_mask = (1 << active_lanes) - 1
    imm = (op_code & 0xF) | ((lane_mask & 0xFF) << 4)
    if input_fp32:
        imm |= (1 << 12)
    if output_fp32:
        imm |= (1 << 13)
    return imm
```

- [ ] **Step 2: _encode_lut_imm 工具函数**

```python
def _encode_lut_imm(count, input_fp32=False, output_fp32=False):
    imm = count & 0xFF
    if input_fp32: imm |= (1 << 8)
    if output_fp32: imm |= (1 << 9)
    return imm
```

- [ ] **Step 3: RMSNorm lowering 启用 FP32 链路**

在 `_lower_rms_norm` 中，关键操作改为 FP32：
- VEC SQUARE: `input_fp32=False, output_fp32=True` (FP16 入，FP32 出)
- VEC SCALE (x * prescale): FP32 中间
- LUT rsqrt: `output_fp32=True`
- VEC MUL (x * rsqrt * gamma): `input_fp32=True, output_fp32=False` (FP32 入，FP16 出)

- [ ] **Step 4: Softmax lowering 启用 FP32**

在 `_emit_softmax_fixed` 中：
- VEC SUB (scores - max): `output_fp32=True`
- LUT exp: `input_fp32=True, output_fp32=True`
- LUT reciprocal: `output_fp32=True`
- VEC SCALE (exp * recip): `input_fp32=True, output_fp32=False` (最终回 FP16)

- [ ] **Step 5: Attention Value 加权和启用 FP32 累积**

在 `_lower_attention_value_head_local` 中：
- VEC SCALE (V * score): `output_fp32=True`
- VEC ADD 累积: `input_fp32=True, output_fp32=True`
- 最终结果: `input_fp32=True, output_fp32=False` (截断回 FP16)

- [ ] **Step 6: 运行编译器测试，更新 imm 值断言 + 提交**

---

## Task 5: hardware_spec + RTL 同步

**Files:** `docs/hardware_spec.md`, RTL files

- [ ] **Step 1: 更新 hardware_spec.md**

VEC_OP imm 编码加 `imm[12]=input_fp32, imm[13]=output_fp32`
LUT_EXEC imm 编码加 `imm[8]=input_fp32, imm[9]=output_fp32`

- [ ] **Step 2: RTL VecAlu.scala FP32 数据通路**

添加 FP32 计算路径（8×FP32 add/mul 等），根据 fp32 标志选择。

- [ ] **Step 3: RTL LutUnit.scala FP32 输出**

添加 FP32 输出选择。

- [ ] **Step 4: RTL Sequencer/PlluUnit 信号连接**

- [ ] **Step 5: 提交**

---

## Task 6: E2E 验证

- [ ] **Step 1: 重新编译 Qwen**

```bash
rm -rf /tmp/qwen_compiled
python -u scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_compiled/
```

- [ ] **Step 2: 运行对比推理**

```bash
python -u scripts/compare_inference.py --model-name Qwen/Qwen2.5-0.5B \
    --model-dir /tmp/qwen_compiled/ --prompt "床前明" --max-tokens 2
```

验收: PLLU 输出 "月光" = CPU 参考。

- [ ] **Step 3: 更新 PROGRESS.md + 提交**

---

## 执行顺序

```
Task 1 (VEC FP32) → Task 2 (LUT FP32) → Task 3 (Sequencer+PLLU)
    → Task 4 (编译器) → Task 5 (spec+RTL) → Task 6 (E2E)
```
