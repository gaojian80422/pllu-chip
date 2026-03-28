# Reduce FP32 累积模式 — 对齐行业混合精度标准

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reduce 单元的 SUM/PREFIX_SUM 操作增加 FP32 累积模式，解决 RMSNorm 和 Softmax 的精度问题，使多 token 推理输出与 CPU FP16 参考一致。

**Architecture:** 用 REDUCE_OP imm[7] 控制累积精度：0=FP16（向后兼容），1=FP32 累积后截断 FP16 输出。仿真器、编译器（lowering 中所有 SUM/PREFIX_SUM 默认启用 FP32）、hardware_spec 同步更新。

**Tech Stack:** Python 3.11, numpy, pytest, sim

---

## File Structure

| 文件 | 职责 | 改动类型 |
|------|------|---------|
| `sim/reduce.py` | Reduce 仿真，新增 `fp32_accum` 参数 | Modify |
| `sim/sequencer.py` | 解码 imm[7] 传递 fp32 标志 | Modify |
| `sim/pllu.py` | 回调传递 fp32 标志 | Modify |
| `compiler/python/pllu_compiler/passes/op_lowering.py` | `_encode_reduce_imm` 默认启用 FP32 | Modify |
| `docs/hardware_spec.md` | §3.4 Reduce 操作码文档更新 | Modify |
| `sim/test/test_reduce.py` | FP32 累积模式测试 | Modify |
| `scripts/compare_inference.py` | E2E 验证 | 不改 |

---

## Task 1: Reduce 仿真器 FP32 累积模式

**Files:**
- Modify: `sim/reduce.py`
- Test: `sim/test/test_reduce.py`

- [ ] **Step 1: 修改 `reduce_execute` 签名，新增 `fp32_accum` 参数**

`sim/reduce.py`:
```python
def reduce_execute(op: int, data: np.ndarray, fp32_accum: bool = False) -> tuple:
```

当 `fp32_accum=True` 时：
- SUM: `np.float16(np.sum(d.astype(np.float32)))` （FP32 累加后截断）
- PREFIX_SUM: `np.cumsum(d.astype(np.float32)).astype(np.float16)`
- 其他操作（MAX/MIN/ARGMAX/ARGMIN）不受影响

- [ ] **Step 2: 写 FP32 累积测试**

在 `sim/test/test_reduce.py` 中添加：
```python
def test_sum_fp32_accum():
    """FP32 累积 vs FP16 累积：大值数组 SUM 精度差异"""
    data = np.array([1000, 1000, 1000, 1000, 1000, 1000, 1000, 1000], dtype=np.float16)
    # FP16 累积: 逐步加可能溢出
    result_fp16 = reduce_execute(ReduceOp.SUM, data, fp32_accum=False)
    result_fp32 = reduce_execute(ReduceOp.SUM, data, fp32_accum=True)
    # FP32 累积结果应为 8000.0
    assert result_fp32[0] == np.float16(8000.0)

def test_sum_fp32_accum_precision():
    """FP32 累积精度优于 FP16 — 小值累加"""
    data = np.array([0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001, 0.001], dtype=np.float16)
    result_fp32 = reduce_execute(ReduceOp.SUM, data, fp32_accum=True)
    expected = np.float16(8 * 0.001)
    assert result_fp32[0] == expected
```

- [ ] **Step 3: 运行测试**

```bash
python -m pytest sim/test/test_reduce.py -v
```

- [ ] **Step 4: 提交**

---

## Task 2: Sequencer + PLLU 传递 FP32 标志

**Files:**
- Modify: `sim/sequencer.py` (REDUCE_OP 解码 imm[7])
- Modify: `sim/pllu.py` (`_on_reduce_op` 传递 fp32 标志)

- [ ] **Step 1: Sequencer 解码 imm[7]**

`sim/sequencer.py` REDUCE_OP 处理中：
```python
elif op == Opcode.REDUCE_OP:
    cb = self.callbacks.get("reduce_op")
    if cb:
        reduce_op = imm & 0x7
        length = (imm >> 3) & 0xF
        fp32_accum = bool((imm >> 7) & 0x1)
        result = cb(dst, self._read_reg(src1) * 16, reduce_op, length, fp32_accum)
```

- [ ] **Step 2: PLLU 回调传递 fp32**

`sim/pllu.py` `_on_reduce_op`:
```python
def _on_reduce_op(self, dst_reg, src_addr, op, length, fp32_accum=False):
    count = min(max(1, length), 8) if length > 0 else 8
    data = self.l1.read_block(src_addr, count * 2)
    values = np.frombuffer(data, dtype=np.float16)[:count]
    return reduce_execute(op, values, fp32_accum=fp32_accum)
```

- [ ] **Step 3: 运行全量测试确保向后兼容**

```bash
python -m pytest sim/test/ -v --tb=short -q
```
imm[7]=0 时行为不变。

- [ ] **Step 4: 提交**

---

## Task 3: 编译器 — RMSNorm/Softmax 的 Reduce SUM 启用 FP32

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py` (`_encode_reduce_imm`)

- [ ] **Step 1: `_encode_reduce_imm` 新增 `fp32` 参数**

```python
def _encode_reduce_imm(op_name: str, length: int, fp32: bool = False) -> int:
    op_code = _REDUCE_OP_CODE.get(op_name, 0)
    imm = (op_code & 0x7) | ((length & 0xF) << 3)
    if fp32:
        imm |= (1 << 7)
    return imm
```

- [ ] **Step 2: 所有 SUM 调用启用 FP32**

在 `op_lowering.py` 中搜索 `_encode_reduce_imm("sum"` 和 `_encode_reduce_imm("max"`：
- **SUM**: 全部加 `fp32=True`（RMSNorm sum-of-squares、Softmax sum-of-exp、L2 global reduce）
- **MAX**: 保持 FP16（max 操作不需要 FP32 累积，取最大值不累加）

- [ ] **Step 3: 运行编译器测试**

```bash
python -m pytest compiler/tests/pytest/ -v --tb=short -q
```
如果有 reduce imm 值的硬编码断言，需要更新（imm 值会因 bit[7]=1 而增加 128）。

- [ ] **Step 4: 提交**

---

## Task 4: hardware_spec 文档更新

**Files:**
- Modify: `docs/hardware_spec.md` §3.4

- [ ] **Step 1: 更新 Reduce 操作码文档**

在 §3.4 `imm[2:0]` 说明后添加：
```
imm[6:3] = length (1-8, 操作的元素数量)
imm[7]   = fp32_accum (0=FP16累积, 1=FP32累积后截断FP16输出)
           FP32模式仅影响 SUM 和 PREFIX_SUM，其他操作忽略此位。
           建议: RMSNorm/Softmax 的 SUM 归约始终使用 FP32 模式。
```

- [ ] **Step 2: 提交**

---

## Task 5: E2E 验证 — 重新编译 + 推理

- [ ] **Step 1: 重新编译 Qwen 模型**

```bash
rm -rf /tmp/qwen_compiled
python -u scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_compiled/
```

- [ ] **Step 2: 运行对比推理**

```bash
python -u scripts/compare_inference.py \
    --model-name Qwen/Qwen2.5-0.5B \
    --model-dir /tmp/qwen_compiled/ \
    --prompt "床前明" --max-tokens 2
```

验证标准：PLLU 输出与 CPU 参考更接近（理想情况 token 一致）。

- [ ] **Step 3: 提交 + 更新 PROGRESS.md**

---

## 执行顺序

```
Task 1 (Reduce FP32) → Task 2 (Sequencer/PLLU) → Task 3 (编译器) → Task 4 (文档) → Task 5 (E2E)
```
