# Spec 1: Python仿真层修复 + 测试补齐 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复 Python 仿真器的 8 个 bug + 补齐 5 个测试空白，确保 303+ 测试全 PASS

**Architecture:** 逐模块修复 sim/*.py 中的边界条件/精度/语义问题，然后补齐覆盖空白的新测试。所有修改遵循 TDD：先写失败测试，再修代码，再确认通过。

**Tech Stack:** Python 3.10+, numpy, pytest

**Spec:** `docs/superpowers/specs/2026-03-21-full-repo-review-fixes-design.md` (Spec 1 部分)

---

## Chunk 1: Bug修复 F1-F3 (Sequencer PC + SRAM 边界)

### Task 1: F1 — Sequencer PC 环绕

**Files:**
- Modify: `sim/sequencer.py:108` (step 方法 PC 检查)
- Modify: `sim/sequencer.py:343-348` (BRANCH/BRANCH_IF)
- Test: `sim/test/test_sequencer.py`

- [ ] **Step 1: 写失败测试 — PC 环绕**

在 `sim/test/test_sequencer.py` 末尾添加：

```python
def test_branch_wraps_at_iram_size():
    """PC 超出 IRAM_SIZE 时应环绕而非停止"""
    seq = _make_seq()
    # 在地址 254 放一条 BRANCH +4 → PC 应环绕到 2
    seq.iram[254] = encode(Instruction(Opcode.BRANCH, imm=4))
    seq.iram[2] = encode(Instruction(Opcode.HALT))
    seq.pc = 254
    seq.run(max_cycles=10)
    assert seq.halted
    assert seq.pc == 3  # HALT 后 PC 在 HALT 的下一条
```

- [ ] **Step 2: 运行测试确认失败**

```bash
cd /root/gaojian/working/pllu-chip && python -m pytest sim/test/test_sequencer.py::test_branch_wraps_at_iram_size -v
```

Expected: FAIL (PC >= IRAM_SIZE 导致 step() 直接返回 False)

- [ ] **Step 3: 实现修复**

`sim/sequencer.py` 第 108 行附近，在 `step()` 方法开头、取指之前添加 PC 环绕：

```python
def step(self) -> bool:
    self.pc %= self.IRAM_SIZE  # 新增：环绕 PC
    if self.halted or self.pc >= self.IRAM_SIZE:
        return False
```

- [ ] **Step 4: 运行测试确认通过**

```bash
python -m pytest sim/test/test_sequencer.py::test_branch_wraps_at_iram_size -v
```

Expected: PASS

- [ ] **Step 5: 运行全量回归**

```bash
python -m pytest sim/test/ -v --tb=short
```

Expected: 303+ PASS, 0 FAIL

- [ ] **Step 6: 提交**

```bash
git add sim/sequencer.py sim/test/test_sequencer.py
git commit -m "fix(sim): Sequencer PC wrap at IRAM_SIZE boundary"
```

### Task 2: F2 — L1 SRAM 边界保护

**Files:**
- Modify: `sim/l1_sram.py:42-63` (read_word/read_block/write_block)
- Test: `sim/test/test_sequencer.py` (复用现有测试 + 新测试)

- [ ] **Step 1: 写失败测试**

在 `sim/test/test_sequencer.py` 末尾（或新建 `sim/test/test_l1_sram.py`，如果不存在）添加：

```python
def test_l1_read_block_oob_raises():
    """L1 read_block 越界应抛异常"""
    from sim.l1_sram import L1Sram
    l1 = L1Sram()
    with pytest.raises(AssertionError):
        l1.read_block(l1.SIZE - 8, 32)  # 读 32 字节但只剩 8 字节

def test_l1_write_block_oob_raises():
    """L1 write_block 越界应抛异常"""
    from sim.l1_sram import L1Sram
    l1 = L1Sram()
    with pytest.raises(AssertionError):
        l1.write_block(l1.SIZE - 4, b'\x00' * 16)
```

- [ ] **Step 2: 运行测试确认失败**

```bash
python -m pytest sim/test/test_sequencer.py::test_l1_read_block_oob_raises sim/test/test_sequencer.py::test_l1_write_block_oob_raises -v
```

Expected: FAIL (当前无 assert，numpy 静默截断)

- [ ] **Step 3: 实现修复**

`sim/l1_sram.py`:

在 `read_block` (line 54) 开头添加：
```python
def read_block(self, addr: int, size: int, is_dma: bool = False) -> np.ndarray:
    phys = self._map_addr(addr, is_dma) % self.SIZE
    assert phys + size <= self.SIZE, f"L1 read_block OOB: {phys}+{size} > {self.SIZE}"
    return self.data[phys:phys+size].copy()
```

在 `write_block` (line 59) 开头添加：
```python
def write_block(self, addr: int, data, is_dma: bool = False):
    d = data if isinstance(data, bytes) else bytes(data)
    phys = self._map_addr(addr, is_dma) % self.SIZE
    assert phys + len(d) <= self.SIZE, f"L1 write_block OOB: {phys}+{len(d)} > {self.SIZE}"
    self.data[phys:phys+len(d)] = np.frombuffer(d, dtype=np.uint8)
```

在 `read_word` (line 42) 添加：
```python
def read_word(self, addr: int) -> int:
    phys = self._map_addr(addr, False) % self.SIZE
    assert phys + 2 <= self.SIZE, f"L1 read_word OOB: {phys}+2 > {self.SIZE}"
    return int.from_bytes(self.data[phys:phys+2], 'little')
```

- [ ] **Step 4: 运行测试确认通过 + 全量回归**

```bash
python -m pytest sim/test/test_sequencer.py::test_l1_read_block_oob_raises sim/test/test_sequencer.py::test_l1_write_block_oob_raises -v
python -m pytest sim/test/ -v --tb=short
```

Expected: 全部 PASS

- [ ] **Step 5: 提交**

```bash
git add sim/l1_sram.py sim/test/test_sequencer.py
git commit -m "fix(sim): L1 SRAM boundary check on read_block/write_block/read_word"
```

### Task 3: F3 — L2 SRAM 边界保护

**Files:**
- Modify: `sim/l2_sram.py:18-27` (read_block/write_block)
- Test: `sim/test/test_sequencer.py`

- [ ] **Step 1: 写失败测试**

```python
def test_l2_read_block_oob_raises():
    from sim.l2_sram import L2Sram
    l2 = L2Sram()
    with pytest.raises(AssertionError):
        l2.read_block(l2.SIZE - 8, 32)

def test_l2_write_block_oob_raises():
    from sim.l2_sram import L2Sram
    l2 = L2Sram()
    with pytest.raises(AssertionError):
        l2.write_block(l2.SIZE - 4, b'\x00' * 16)
```

- [ ] **Step 2: 运行测试确认失败**

- [ ] **Step 3: 实现修复**

`sim/l2_sram.py` 的 `read_block`/`write_block` 入口添加 assert，与 F2 同模式：

```python
def read_block(self, addr: int, size: int) -> np.ndarray:
    assert addr + size <= self.SIZE, f"L2 read_block OOB: {addr}+{size} > {self.SIZE}"
    return self.data[addr:addr + size].copy()

def write_block(self, addr: int, data):
    d = data if isinstance(data, bytes) else bytes(data)
    assert addr + len(d) <= self.SIZE, f"L2 write_block OOB: {addr}+{len(d)} > {self.SIZE}"
    self.data[addr:addr + len(d)] = np.frombuffer(d, dtype=np.uint8)
```

- [ ] **Step 4: 运行测试确认通过 + 全量回归**

- [ ] **Step 5: 提交**

```bash
git add sim/l2_sram.py sim/test/test_sequencer.py
git commit -m "fix(sim): L2 SRAM boundary check on read_block/write_block"
```

---

## Chunk 2: Bug修复 F4-F6 (DMA/VEC/Reduce 语义)

### Task 4: F4 — DMA_REQ_2D 继承语义

**Files:**
- Modify: `sim/dma.py:39-45` (__init__ 添加 last_direction/last_base_sel)
- Modify: `sim/pllu.py:178-192` (_on_dma_req 保存 + _on_dma_req_2d 继承)
- Test: `sim/test/test_dma.py`

- [ ] **Step 1: 写失败测试**

在 `sim/test/test_dma.py` 末尾添加：

```python
def test_dma_req_2d_inherits_direction():
    """DMA_REQ_2D 应继承上一次 DMA_REQ 的 direction/base_sel"""
    from sim.dma import Dma, DmaDirection
    from sim.l1_sram import L1Sram
    from sim.l2_sram import L2Sram
    l1, l2 = L1Sram(), L2Sram()
    dram = bytearray(1024)
    dma = Dma(l1, l2, lambda a, s: dram[a:a+s], lambda a, d: None)
    # 先做一次 DMA_REQ 设置 direction=L2_TO_L1, base_sel=0
    dma.transfer(read_offset=0, write_offset=0, length=16,
                 base_sel=0, direction=DmaDirection.L2_TO_L1)
    # 验证 last_direction 和 last_base_sel 被保存
    assert dma.last_direction == DmaDirection.L2_TO_L1
    assert dma.last_base_sel == 0
```

- [ ] **Step 2: 运行测试确认失败** (last_direction 属性不存在)

- [ ] **Step 3: 实现修复**

`sim/dma.py` `__init__` (line 39-45) 添加：
```python
self.last_direction = DmaDirection.DRAM_TO_L1
self.last_base_sel = 0
```

`sim/dma.py` `transfer()` 方法内（执行传输前）添加：
```python
self.last_direction = direction
self.last_base_sel = base_sel
```

`sim/pllu.py` `_on_dma_req_2d` (line 184-192) 修改：
```python
def _on_dma_req_2d(self, dst, src1, src2, imm):
    num_rows = imm & 0x7F
    # 继承上一次 DMA_REQ 的 direction 和 base_sel
    direction = self.dma.last_direction
    base_sel = self.dma.last_base_sel
    # ... 其余逻辑不变
```

- [ ] **Step 4: 运行测试 + 全量回归**

- [ ] **Step 5: 提交**

```bash
git add sim/dma.py sim/pllu.py sim/test/test_dma.py
git commit -m "fix(sim): DMA_REQ_2D inherits direction/base_sel from last DMA_REQ"
```

### Task 5: F5 — CAST_F16_I4 写回类型

**Files:**
- Modify: `sim/pllu.py:136-145` (_on_vec_op)
- Test: `sim/test/test_pllu.py`

- [ ] **Step 1: 写失败测试**

在 `sim/test/test_pllu.py` 末尾添加：

```python
def test_vec_cast_f16_i4_writes_int_bytes():
    """CAST_F16_I4 应将 int8 字节写回 L1，而非 float16 位模式"""
    from sim.vec import VecOp
    pllu = Pllu(pllu_id=0)
    # L1 地址 0 存 8 个 FP16 值 [1.0, 2.0, ..., 7.0, -8.0]
    vals = np.array([1, 2, 3, 4, 5, 6, 7, -8], dtype=np.float16)
    pllu.l1.write_block(0, vals.tobytes())
    pllu.l1.write_block(32, b'\x00' * 16)  # 输出区
    # 执行 VEC_OP CAST_F16_I4: src=0, dst=32
    prog = [
        encode(Instruction(Opcode.VEC_OP, dst=0, src1=2, imm=(VecOp.CAST_F16_I4 << 0) | (0xFF << 4))),
        encode(Instruction(Opcode.HALT)),
    ]
    pllu.sequencer.load_program(prog)
    pllu.sequencer.run()
    result = pllu.l1.read_block(32, 8)  # int8 = 8 bytes
    expected = np.array([1, 2, 3, 4, 5, 6, 7, -8], dtype=np.int8)
    np.testing.assert_array_equal(np.frombuffer(result, dtype=np.int8), expected)
```

注意：需要根据实际 VEC_OP 指令的编码格式调整。关键断言是结果应为 int8 字节而非 float16。

- [ ] **Step 2: 运行测试确认失败**

- [ ] **Step 3: 实现修复**

`sim/pllu.py` `_on_vec_op` (line 136-145) 修改结果写回逻辑：

```python
result = vec_execute(opcode, a, b, lane_mask=effective_mask)
# 根据 opcode 判断输出类型
if opcode == VecOp.CAST_F16_I4:
    self.l1.write_block(out_addr, np.asarray(result, dtype=np.int8).tobytes())
else:
    self.l1.write_block(out_addr, np.asarray(result, dtype=np.float16).tobytes())
```

- [ ] **Step 4: 运行测试 + 全量回归**

- [ ] **Step 5: 提交**

```bash
git add sim/pllu.py sim/test/test_pllu.py
git commit -m "fix(sim): CAST_F16_I4 writes int8 bytes instead of float16 bit pattern"
```

### Task 6: F6 — REDUCE_OP length 上界

**Files:**
- Modify: `sim/pllu.py:165` (_on_reduce_op)
- Test: `sim/test/test_reduce.py`

- [ ] **Step 1: 写失败测试**

```python
def test_reduce_length_capped_at_8():
    """length > 8 应被截断到 8"""
    data = np.array([1, 2, 3, 4, 5, 6, 7, 8, 99, 99], dtype=np.float16)
    # 若 length=10 不截断，会读到 99
    result = reduce_execute(ReduceOp.SUM, data[:8], length=10)
    expected = reduce_execute(ReduceOp.SUM, data[:8], length=8)
    assert result == expected
```

注意：需要确认 `reduce_execute` 的签名是否接受 `length` 参数。如果不是，则在 `_on_reduce_op` 层面测试。

- [ ] **Step 2: 运行测试确认失败**

- [ ] **Step 3: 修复 `sim/pllu.py:165`**

```python
# 原: count = max(1, length) if length > 0 else 8
count = min(max(1, length), 8) if length > 0 else 8
```

- [ ] **Step 4: 运行测试 + 全量回归**

- [ ] **Step 5: 提交**

```bash
git add sim/pllu.py sim/test/test_reduce.py
git commit -m "fix(sim): REDUCE_OP clamp length to 8-lane maximum"
```

---

## Chunk 3: Bug修复 F7-F8 (MAC精度 + 小修复)

### Task 7: F7 — MAC FP16 精度对齐

**Files:**
- Modify: `sim/mac.py:98-111` (_compute_fp16 方法)
- Test: `sim/test/test_mac.py`

- [ ] **Step 1: 写失败测试**

```python
def test_fp16_accumulation_step_by_step():
    """FP16 模式应逐步截断到 FP16，而非用 float32 中间精度"""
    mac = MacArray()
    mac.set_precision('fp16')
    # 构造特定权重和激活使得 float32 和 FP16 逐步累加结果不同
    w = np.ones((8, 8), dtype=np.float16) * np.float16(0.1)
    a = np.ones(8, dtype=np.float16) * np.float16(1000.0)
    mac.load_weights(w)
    result = mac.compute(a)
    # 手动逐步 FP16 累加
    expected = np.zeros(8, dtype=np.float16)
    for j in range(8):
        prod = (w[:, j] * np.float16(a[j])).astype(np.float16)
        expected = (expected + prod).astype(np.float16)
    np.testing.assert_array_equal(result, expected)
```

- [ ] **Step 2: 运行测试确认失败**

- [ ] **Step 3: 修复 `sim/mac.py` FP16 路径**

在 `_compute_fp16` (line ~109) 替换矩阵乘法为逐步累加：

```python
# 原: self.accum_fp16 += (w @ a).astype(np.float16)
# 新: 逐 k 步向量化 FP16 累加
for j in range(w.shape[1]):
    prod = (w[:, j].astype(np.float16) * np.float16(a[j])).astype(np.float16)
    self.accum_fp16 = (self.accum_fp16 + prod).astype(np.float16)
```

- [ ] **Step 4: 运行测试 + 全量回归**

注意：此修改可能导致 `test_fp16_random_vs_numpy` 失败，因为之前的参考值基于 float32 精度。需要同步更新参考值或放宽容差。

- [ ] **Step 5: 提交**

```bash
git add sim/mac.py sim/test/test_mac.py
git commit -m "fix(sim): MAC FP16 mode uses step-by-step FP16 accumulation"
```

### Task 8: F8a — VEC SCATTER 冲突检测

**Files:**
- Modify: `sim/vec.py:70-79` (SCATTER 操作)
- Test: `sim/test/test_vec.py`

- [ ] **Step 1: 写测试**

```python
def test_scatter_duplicate_index_warns():
    """SCATTER 索引冲突应发出警告"""
    import warnings
    a = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
    b = np.array([0, 0, 2, 3, 4, 5, 6, 7], dtype=np.float16)  # 索引0重复
    with warnings.catch_warnings(record=True) as w:
        warnings.simplefilter("always")
        vec_execute(VecOp.SCATTER, a, b)
        assert len(w) == 1
        assert "duplicate" in str(w[0].message).lower()
```

- [ ] **Step 2: 确认失败 → Step 3: 实现**

`sim/vec.py` SCATTER 分支 (line ~70-79)，在赋值循环前添加：

```python
elif op == VecOp.SCATTER:
    indices = b.astype(np.int32) % LANES
    # 检测索引冲突
    if len(set(indices)) < len(indices):
        import warnings
        warnings.warn(f"SCATTER duplicate indices: {indices.tolist()}")
    out = np.zeros(LANES, dtype=np.float16)
    # ... 原有逻辑
```

- [ ] **Step 4: 测试通过 + 回归 → Step 5: 提交**

```bash
git add sim/vec.py sim/test/test_vec.py
git commit -m "fix(sim): SCATTER warns on duplicate index conflict"
```

### Task 9: F8b — Tile barrier 超时保护

**Files:**
- Modify: `sim/tile.py:90-96` (barrier 重置逻辑)
- Test: `sim/test/test_barrier.py`

- [ ] **Step 1: 写测试 → Step 2: 确认失败 → Step 3: 实现**

`sim/tile.py` 的 `run()` 中，barrier 重置逻辑增加超时计数器：

```python
# 在 __init__ 中添加
self._barrier_release_cycle = None

# 在 run() 的 barrier 检查部分
if self.barrier.is_released():
    if self._barrier_release_cycle is None:
        self._barrier_release_cycle = cycle
    elapsed = cycle - self._barrier_release_cycle
    all_resumed = all(
        not p.sequencer.stalled or p.sequencer.stall_reason != "barrier"
        for p in self.pllus
    )
    if all_resumed or elapsed > 1000:
        if elapsed > 1000:
            import warnings
            warnings.warn(f"Barrier auto-reset after {elapsed} cycles timeout")
        self.barrier.reset()
        self._barrier_release_cycle = None
```

- [ ] **Step 4: 测试通过 + 回归 → Step 5: 提交**

```bash
git add sim/tile.py sim/test/test_barrier.py
git commit -m "fix(sim): Tile barrier auto-reset with 1000-cycle timeout protection"
```

### Task 10: F8c — DMA 变量名修正

**Files:**
- Modify: `sim/dma.py:52-62` (transfer 方法签名)
- Modify: 所有调用 `transfer()` 的地方

- [ ] **Step 1: 搜索所有 transfer 调用点**

```bash
grep -rn "\.transfer(" sim/ --include="*.py"
```

- [ ] **Step 2: 修改签名和所有调用**

`sim/dma.py`:
```python
def transfer(self, read_offset: int, write_offset: int, length: int,
             base_sel: int, direction: int) -> str | None:
```

同步修改 `sim/pllu.py` 和 `sim/test/test_dma.py` 中的所有调用点。

- [ ] **Step 3: 全量回归确认无破坏**

```bash
python -m pytest sim/test/ -v --tb=short
```

- [ ] **Step 4: 提交**

```bash
git add sim/dma.py sim/pllu.py sim/test/test_dma.py
git commit -m "refactor(sim): rename DMA transfer params to read_offset/write_offset"
```

---

## Chunk 4: 测试补齐 T1-T5

### Task 11: T1 — test_l2_store_v

**Files:**
- Test: `sim/test/test_pllu.py`

- [ ] **Step 1: 写测试**

参考 `test_l2_load_v_wakeup` (line 157-172) 的模式，反方向（L1→L2）：

```python
def test_l2_store_v():
    """L2_STORE_V 应将 128-bit 从 L1 写入 L2"""
    l2 = L2Sram()
    pllu = Pllu(pllu_id=0, l2=l2)
    # 在 L1 写入测试数据
    test_data = np.arange(8, dtype=np.float16)
    pllu.l1.write_block(0, test_data.tobytes())
    # R3=L1地址(0), R4=L2偏移(0x100=256)
    pllu.sequencer._write_reg(3, 0)
    pllu.sequencer._write_reg(4, 256 // 16)  # L2 地址粒度=16 bytes
    prog = [
        encode(Instruction(Opcode.L2_STORE_V, dst=3, src1=4, imm=0)),
        encode(Instruction(Opcode.HALT)),
    ]
    for i, inst in enumerate(prog):
        pllu.sequencer.iram[i] = inst
    for _ in range(10):
        pllu.tick()
    assert pllu.sequencer.halted
    l2_data = l2.read_block(256, 16)
    np.testing.assert_array_equal(
        np.frombuffer(l2_data, dtype=np.float16), test_data
    )
```

- [ ] **Step 2: 运行测试**

```bash
python -m pytest sim/test/test_pllu.py::test_l2_store_v -v
```

Expected: PASS (如果实现正确) 或 FAIL (如果有 bug，则需修复)

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_pllu.py
git commit -m "test(sim): add L2_STORE_V execution test"
```

### Task 12: T2 — test_dma_wait

**Files:**
- Test: `sim/test/test_sequencer.py`

- [ ] **Step 1: 写测试**

参考 `test_wait_msg_stalls` 的模式：

```python
def test_dma_wait_does_not_hang():
    """DMA_WAIT 在仿真中应立即完成（同步 DMA）"""
    dma_wait_called = []
    seq = Sequencer(callbacks={
        "dma_wait": lambda: dma_wait_called.append(True)
    })
    seq.load_program([
        encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42)),
        encode(Instruction(Opcode.DMA_WAIT)),
        encode(Instruction(Opcode.HALT)),
    ])
    seq.run(max_cycles=10)
    assert seq.halted
    assert seq._read_reg(1) == 42  # LOAD_IMM 正常执行
    assert len(dma_wait_called) >= 1  # 回调被调用
```

- [ ] **Step 2: 运行测试 → Step 3: 提交**

### Task 13: T3 — test_set_prec

**Files:**
- Test: `sim/test/test_pllu.py`

- [ ] **Step 1: 写测试**

```python
def test_set_prec_switches_mac_precision():
    """SET_PREC 设置全局精度后 MAC 应使用该精度"""
    pllu = Pllu(pllu_id=0)
    # 先 SET_PREC 到 W4A8 (precision=1)
    prog = [
        encode(Instruction(Opcode.SET_PREC, imm=1)),  # W4A8
        encode(Instruction(Opcode.HALT)),
    ]
    pllu.sequencer.load_program(prog)
    pllu.sequencer.run()
    assert pllu.mac.precision == 'w4a8' or pllu.default_precision == 1
```

注意：需要根据实际 SET_PREC 的实现方式调整断言。

- [ ] **Step 2: 运行测试 → Step 3: 提交**

### Task 14: T4 — test_argmin 补充

**Files:**
- Test: `sim/test/test_reduce.py`

- [ ] **Step 1: 写 2 个测试**

```python
def test_argmin_tie_returns_first():
    """多个相同最小值应返回第一个索引"""
    data = np.array([5, 1, 3, 1, 7, 1, 2, 4], dtype=np.float16)
    idx, val = reduce_execute(ReduceOp.ARGMIN, data)
    assert idx == 1  # 第一个最小值的索引
    assert val == np.float16(1.0)

def test_argmin_random_vs_numpy():
    """随机数据 ARGMIN vs numpy.argmin"""
    np.random.seed(99)
    data = np.random.randn(8).astype(np.float16)
    idx, val = reduce_execute(ReduceOp.ARGMIN, data)
    assert idx == np.argmin(data)
    assert val == data[np.argmin(data)]
```

- [ ] **Step 2: 运行测试**

```bash
python -m pytest sim/test/test_reduce.py::test_argmin_tie_returns_first sim/test/test_reduce.py::test_argmin_random_vs_numpy -v
```

Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_reduce.py
git commit -m "test(sim): add ARGMIN tie-breaking and random-vs-numpy tests"
```

### Task 15: T5 — Transformer cos_sim 阈值

**Files:**
- Modify: `sim/test/test_transformer.py:696-698`

- [ ] **Step 1: 修改阈值**

`sim/test/test_transformer.py` line 696-698:

```python
# 原: assert sim_final_numpy > 0.90
# 新:
# 纯参考级阈值（FP16逐步累加修复后应提升）
assert sim_final_numpy > 0.95, (
    f"Phase 6 (最终输出 vs numpy 纯参考) cos_sim={sim_final_numpy:.6f}, "
    f"threshold=0.95 (仿真级 > 0.99, 纯参考级 > 0.95)"
)
```

- [ ] **Step 2: 运行测试**

```bash
python -m pytest sim/test/test_transformer.py::TestTransformer::test_transformer_layer_end_to_end -v
```

Expected: PASS (F7 修复后精度应提升)。若 FAIL，降低到实际可达值但不低于 0.92，记录到 devlog。

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_transformer.py
git commit -m "test(sim): raise Transformer pure-reference cos_sim threshold to 0.95"
```

### Task 16: 最终全量验证

- [ ] **Step 1: 全量回归**

```bash
python -m pytest sim/test/ -v --tb=short 2>&1 | tail -20
```

Expected: 310+ PASS (303 原有 + 7 新增), 0 FAIL

- [ ] **Step 2: 更新 PROGRESS.md**

添加 Spec 1 完成记录。
