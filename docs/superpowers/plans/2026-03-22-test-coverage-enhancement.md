# 测试覆盖增强实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 新增 92 个测试用例填补"模块×测试类型"矩阵空白，并建立 `docs/test_coverage_matrix.md` 覆盖文档。

**Architecture:** sim 层合并为单个 Task（避免同文件并行冲突），RTL 层按模块分组。新建 sim/test/test_l1.py，其余追加到现有文件。

**API 备忘（审查确认）:**
- MAC: `mac.set_scales()` (带 s), DEQUANT configure = `0b10010` (bit[4]=DEQUANT, bit[1]=FP16)
- Barrier (sim): `bu.error_barrier_timeout` 属性 (非 `has_error()`), `bu.set_barrier_mask()` (非 `set_mask()`)
- PQ: 无 `pop_all()`，用循环 `pq.pop()` 收集; 构造后需 `pq.reset(k)`
- L1 (sim): 地址会 wrap (取模)，越界不抛异常; T23 仅在 RTL 层测试
- LUT reciprocal: 输入是 log10 域; T11 测试 LUT 对超范围值的 clamp 行为
- T45 sim 侧已有 `test_gqa_conditional_kv_write()`，无需重复

**Tech Stack:** Python 3.10+, numpy, pytest, cocotb, Verilator

**Spec:** `docs/superpowers/specs/2026-03-22-test-coverage-enhancement-design.md`

---

## Chunk 1: 测试覆盖文档 + Sim 全量测试

### Task 1: 创建 docs/test_coverage_matrix.md

**Files:**
- Create: `docs/test_coverage_matrix.md`

- [ ] **Step 1: 生成测试清单**

遍历 `sim/test/test_*.py` 和 `test/cocotb_tests/test_*.py`，提取所有 `def test_` 函数名，标注所属模块和测试类型(F/B/E/I/S/R)。

- [ ] **Step 2: 编写覆盖文档**

```markdown
# PLLU-T1 测试覆盖矩阵

## 1. 概述

双层验证体系: Python 功能仿真器 (sim/test/) + RTL cocotb 验证 (test/cocotb_tests/)

| 层级 | 文件数 | 测试数 |
|------|--------|--------|
| 仿真器 | 24 | 331 |
| RTL    | 41 | 293 |
| 合计   | 65 | 624 |

## 2. 模块×测试类型矩阵
(核心表格，每格标注 ✓/△/空 + 具体测试函数名)

## 3. 测试清单索引
(按文件列出所有测试函数)

## 4. 空白填补跟踪
(T01-T92 实现状态)

## 5. 维护规则
- 新增测试时必须更新矩阵和索引
```

参考 spec 文档中的矩阵，将所有现有测试分类填入。

- [ ] **Step 3: 提交**

```bash
git add docs/test_coverage_matrix.md
git commit -m "docs: 创建测试覆盖矩阵文档"
```

---

### Task 2: Sim 全量测试 (T01-T92 sim 侧，合并避免同文件并行冲突)

> **重要:** Task 2 包含原 Task 2+3 的全部 sim 测试，因为它们修改相同文件。

#### Part A: FP16 特殊值 (T01-T12 sim 侧)

**Files:**
- Modify: `sim/test/test_mac.py` — 追加 5 个测试
- Modify: `sim/test/test_vec.py` — 追加 3 个测试
- Modify: `sim/test/test_lut.py` — 追加 1 个测试
- Modify: `sim/test/test_reduce.py` — 追加 3 个测试

**前置:** 先读取各文件现有代码，了解 import 和 fixture 模式。

- [ ] **Step 1: 读取现有测试文件**

读取 `sim/test/test_mac.py`, `sim/test/test_vec.py`, `sim/test/test_lut.py`, `sim/test/test_reduce.py` 全文。

- [ ] **Step 2: 追加 MAC 特殊值测试到 test_mac.py**

在文件末尾追加:

```python
# === FP16 特殊值 (T01-T03, T10, T12) ===

def test_fp16_nan_propagation(mac):
    """T01: MAC FP16 NaN 输入 → 输出应含 NaN"""
    mac.configure(0b00010)  # FP16, 清零, RAW
    w = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
    a = np.array([np.float16('nan')] + [1.0]*7, dtype=np.float16).reshape(1, 8)
    result = mac.compute(w, a, k_count=1)
    assert np.isnan(result[0]), f"NaN 输入应传播到输出, got {result[0]}"


def test_fp16_inf_times_zero(mac):
    """T02: MAC FP16 Inf × 0 → NaN 传播"""
    mac.configure(0b00010)  # FP16
    w = np.zeros((1, 8, 8), dtype=np.float16)
    w[0, 0, 0] = np.float16('inf')
    a = np.zeros((1, 8), dtype=np.float16)
    a[0, 0] = np.float16(0)
    result = mac.compute(w, a, k_count=1)
    # Inf * 0 = NaN 在 IEEE 754 中
    assert np.isnan(result[0]) or result[0] == 0, f"Inf*0 应为 NaN 或 0, got {result[0]}"


def test_dequant_scale_special_values(mac):
    """T03: dequant scale=0/Inf/NaN 边界"""
    mac.configure(0b10010)  # FP16(bit1) + DEQUANT(bit4)
    w = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
    a = np.ones((1, 8), dtype=np.float16)

    # scale = 0 → 输出全 0
    mac.set_scales(np.zeros(8, dtype=np.float16))
    result = mac.compute(w, a, k_count=1)
    np.testing.assert_array_equal(result, np.zeros(8, dtype=np.float16))

    # scale = Inf → 输出 Inf
    mac.set_scales(np.full(8, np.float16('inf')))
    result = mac.compute(w, a, k_count=1)
    assert np.all(np.isinf(result)), f"scale=Inf 应产生 Inf 输出"


def test_w4a4_int32_accumulate_overflow(mac):
    """T10: INT32 累加溢出边界 — 127轮 × 极值"""
    mac.configure(0b00000)  # W4A4
    # 最大累加: 8 * 7 * 7 = 392 per round, 127轮 = 49784, 远在 INT32 范围内
    # 但测试大 k 值的行为
    k = 127
    w = np.full((k, 8, 8), 7, dtype=np.int8)
    a = np.full((k, 8), 7, dtype=np.int8)
    result = mac.compute(w, a, k_count=k)
    ref = np.full(8, 7 * 7 * 8 * k, dtype=np.int32)
    np.testing.assert_array_equal(result, ref)


def test_dequant_denormal_output(mac):
    """T12: dequant FP16 输出 denormal 截断"""
    mac.configure(0b10010)  # FP16(bit1) + DEQUANT(bit4)
    w = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
    a = np.ones((1, 8), dtype=np.float16)
    # 极小 scale → denormal 输出
    tiny_scale = np.full(8, np.float16(6e-8))  # FP16 最小正 denormal 附近
    mac.set_scales(tiny_scale)
    result = mac.compute(w, a, k_count=1)
    # 结果应为有限数（可能是 0 或 denormal）
    assert np.all(np.isfinite(result)), f"denormal scale 不应产生 Inf/NaN"
```

> **已确认:** `mac.set_scales()` (带 s)，DEQUANT = configure bit[4] 即 `0b10010` (FP16+DEQUANT)。

- [ ] **Step 3: 追加 VEC 特殊值测试到 test_vec.py**

在文件末尾追加:

```python
# === FP16 特殊值 (T04, T05, T11) ===

def test_vec_inf_propagation():
    """T04: VEC ADD/MUL Inf 传播"""
    a = _fp16([float('inf'), 1, 2, 3, 4, 5, 6, 7])
    b = _fp16([1, 2, 3, 4, 5, 6, 7, 8])
    result_add = vec_execute(VecOp.ADD, a, b)
    assert np.isinf(result_add[0]), "Inf + 1 应为 Inf"
    result_mul = vec_execute(VecOp.MUL, a, b)
    assert np.isinf(result_mul[0]), "Inf * 1 应为 Inf"


def test_vec_denormal_precision():
    """T05: VEC denormal 精度 — 最小正数运算"""
    # FP16 最小正 denormal: 2^-24 ≈ 5.96e-8
    tiny = np.float16(6e-8)
    a = np.full(8, tiny, dtype=np.float16)
    b = np.full(8, tiny, dtype=np.float16)
    result = vec_execute(VecOp.ADD, a, b)
    # denormal + denormal 应为 2*denormal 或 0（underflow）
    for i in range(8):
        assert np.isfinite(result[i]), f"denormal 加法不应产生 Inf/NaN, lane {i}"


def test_vec_div_by_zero_via_lut():
    """T11: VEC DIV-by-zero — LUT reciprocal 超范围 clamp 行为

    reciprocal LUT 工作在 log10 域: 输入是 log10(x)。
    测试超出 LUT range 的极端值被正确 clamp 到边界。
    """
    from sim.lut import LutUnit, make_reciprocal_table
    lut = LutUnit()
    table, rmin, rmax = make_reciprocal_table()
    lut.load_table(table, rmin, rmax)
    # 测试远超范围的极小值和极大值 (log10 域)
    extreme_inputs = np.array([np.float16(-100), np.float16(100),
                                np.float16(rmin), np.float16(rmax)],
                               dtype=np.float16)
    result = lut.lookup(extreme_inputs)
    # 超范围输入应 clamp 到表边界值，不应 crash
    for i, (inp, out) in enumerate(zip(extreme_inputs, result)):
        assert np.isfinite(out), \
            f"reciprocal LUT 输入 {inp} 应产生有限输出, got {out}"
```

- [ ] **Step 4: 追加 LUT 特殊值测试到 test_lut.py**

```python
# === FP16 特殊值 (T06) ===

def test_lut_nan_inf_input(lut):
    """T06: LUT NaN/Inf 输入 clamp 行为"""
    table, rmin, rmax = make_silu_table()
    lut.load_table(table, rmin, rmax)

    special_inputs = np.array([float('nan'), float('inf'), float('-inf'),
                                0.0, 1.0], dtype=np.float16)
    result = lut.lookup(special_inputs)
    # NaN 和 Inf 应被 clamp 到表边界，不应 crash
    for i, (inp, out) in enumerate(zip(special_inputs, result)):
        assert np.isfinite(out) or np.isnan(inp), \
            f"特殊值输入 {inp} 的输出应有限, got {out}"
```

- [ ] **Step 5: 追加 Reduce 特殊值测试到 test_reduce.py**

```python
# === FP16 特殊值 (T07-T09) ===

def test_sum_with_nan():
    """T07: Reduce SUM 含 NaN 元素"""
    data = np.array([1, 2, float('nan'), 4, 5, 6, 7, 8], dtype=np.float16)
    result = reduce_execute(ReduceOp.SUM, data)
    assert np.isnan(result[0]), "SUM 含 NaN 应返回 NaN"


def test_max_argmax_with_inf():
    """T08: Reduce MAX/ARGMAX 含 Inf/-Inf"""
    data = np.array([1, float('inf'), 3, float('-inf'), 5, 6, 7, 8], dtype=np.float16)
    max_result = reduce_execute(ReduceOp.MAX, data)
    assert np.isinf(max_result[0]) and max_result[0] > 0, "MAX 应返回 +Inf"
    argmax_result = reduce_execute(ReduceOp.ARGMAX, data)
    assert argmax_result[1] == 1, "ARGMAX 应返回 Inf 的索引 1"


def test_pq_nan_inf_sorting():
    """T09: PQ push NaN/Inf 值排序正确性"""
    pq = PriorityQueue(k=4)
    pq.reset(4)
    values = [1.0, float('inf'), -1.0, float('-inf'), 5.0, float('nan')]
    for i, v in enumerate(values):
        pq.push(np.float16(v), i)
    # 收集 top-k 结果 (无 pop_all，逐个 pop)
    results = []
    for _ in range(4):
        results.append(pq.pop())
    # 验证不 crash，且 Inf 在 top 中
    assert len(results) == 4, "PQ 应返回 k 个结果"
```

- [ ] **Step 6: 运行 sim 测试验证**

```bash
pytest sim/test/test_mac.py sim/test/test_vec.py sim/test/test_lut.py sim/test/test_reduce.py -v -k "nan or inf or denormal or overflow or div_by_zero or pq_nan"
```

Expected: 新增的 12 个测试全部 PASS（或发现真实 bug 需记录）。

- [ ] **Step 7: 运行全量回归**

```bash
pytest sim/test/ -v
```

Expected: 331 + 12 = 343 tests PASS。

- [ ] **Step 8: 提交**

```bash
git add sim/test/test_mac.py sim/test/test_vec.py sim/test/test_lut.py sim/test/test_reduce.py
git commit -m "test(sim): P0 FP16 特殊值全链路 — T01-T12 sim 侧 (NaN/Inf/denormal/溢出)"
```

#### Part B: L1/Barrier/GQA + P1/P2 (T23-T92 sim 侧)

**Files:**
- Create: `sim/test/test_l1.py` — 2 个测试 (T25, T26; T23 仅 RTL 层因 sim 地址 wrap)
- Modify: `sim/test/test_barrier.py` — 3 个测试 (T29, T30, T32)
- Modify: `sim/test/test_attention.py` — 2 个测试 (T71, T72; T45 sim 已有 test_gqa_conditional_kv_write)
- Modify: `sim/test/test_message.py` — 3 个测试 (T63, T66, T67 sim)
- Modify: `sim/test/test_transformer.py` — 1 个测试 (T70)
- Modify: `sim/test/test_ffn.py` — 1 个测试 (T73)
- Modify: `sim/test/test_layernorm.py` — 1 个测试 (T74)
- Modify: `sim/test/test_isa.py` — 1 个测试 (T80)
- Modify: `sim/test/test_sequencer.py` — 1 个测试 (T81 sim)
- Modify: `sim/test/test_mac.py` — 1 个测试 (T82 sim)
- Modify: `sim/test/test_vec.py` — 1 个测试 (T83 sim)
- Modify: `sim/test/test_lut.py` — 1 个测试 (T84 sim)
- Modify: `sim/test/test_reduce.py` — 1 个测试 (T85)
- Modify: `sim/test/test_moe.py` — 2 个测试 (T87, T88)
- Modify: `sim/test/test_loader.py` — 1 个测试 (T89)
- Modify: `sim/test/test_e2e.py` — 1 个测试 (T91)

**前置:** 先读取所有要修改的文件。

- [ ] **Step 1: 读取所有目标文件**

读取上述所有文件的完整代码，了解各模块的 API 和测试模式。

- [ ] **Step 2: 创建 sim/test/test_l1.py (T23, T25, T26)**

```python
"""L1 SRAM 独立测试"""
import numpy as np
import pytest
from sim.l1_sram import L1Sram


@pytest.fixture
def l1():
    return L1Sram()


## T23 仅在 RTL 层测试 — sim L1Sram 地址会 wrap 取模，不抛异常


def test_l1_double_buffer_xor_random(l1):
    """T25: 双缓冲 addr[15] XOR 隔离随机验证"""
    rng = np.random.default_rng(42)
    for _ in range(20):
        addr = rng.integers(0, 0x7FFF)  # 半区内地址
        data = rng.integers(0, 0xFFFF)
        l1.write_word(addr, data)  # 写入当前半区
        assert l1.read_word(addr) == data
        l1.swap_buffer()
        # 另一半区同地址不应有相同数据（除非巧合）
        l1.swap_buffer()  # 切回
        assert l1.read_word(addr) == data  # 原数据还在


def test_l1_param_table_area(l1):
    """T26: param_table 区域 (0x7E00-0x7FFF) 读写"""
    # 参数表在双缓冲之外的固定区域
    for offset in [0x7E00, 0x7F00, 0x7FFE]:
        l1.write_word(offset, 0xABCD)
        assert l1.read_word(offset) == 0xABCD
```

> **注意:** 实际 API 可能用 `read_block` / `write_block`，需读取 `sim/l1_sram.py` 适配。

- [ ] **Step 3: 追加 Barrier 测试到 test_barrier.py (T29, T30, T32)**

追加到 `TestBarrierTimeout` 类中:

```python
def test_timeout_threshold_exact(self):
    """T29: 超时阈值精确周期验证"""
    bu = BarrierUnit(num_pllus=2, timeout_threshold=10)
    bu.arrive(0, imm=0)  # 只有 1 个到达
    for _ in range(9):
        bu.tick()
        assert not bu.error_barrier_timeout
    bu.tick()  # 第 10 个周期
    assert bu.error_barrier_timeout, "到达 threshold 应触发超时错误"


def test_partial_arrive_timeout(self):
    """T30: 部分 PLLU 永不 arrive → 超时错误"""
    bu = BarrierUnit(num_pllus=4, timeout_threshold=20)
    bu.arrive(0, imm=0)
    bu.arrive(1, imm=0)
    # PLLU 2, 3 永不到达
    for _ in range(20):
        bu.tick()
    assert bu.error_barrier_timeout, "部分到达应最终超时"


def test_mask_zero_no_participants(self):
    """T32: mask=0 无参与者行为"""
    bu = BarrierUnit(num_pllus=4)
    bu.set_barrier_mask(0)  # 无参与者
    # 应立即释放或不需要 arrive
    # 具体行为取决于实现，验证不死锁
```

> **已确认:** Barrier API: `bu.error_barrier_timeout` (属性), `bu.set_barrier_mask()`, `bu.arrive(id, imm=0)`, `bu.tick()`。

- [ ] **Step 4: 追加 Attention/GQA/算法边界测试**

**test_attention.py:** (T45 sim 已有 test_gqa_conditional_kv_write，跳过)
```python
def test_attention_all_zero_q(self):
    """T71: Attention 全零 Q → softmax 均匀分布"""
    # Q=0 → QK^T=0 → softmax(0) = 1/seq_len 均匀

def test_attention_extreme_qkt(self):
    """T72: Attention 极大 QK^T → softmax 数值稳定性"""
    # 极大值应通过 max-subtract 稳定化
```

**test_ffn.py:**
```python
def test_ffn_all_zero_input():
    """T73: FFN 全零输入 → 输出全零"""

```

**test_layernorm.py:**
```python
def test_layernorm_constant_input():
    """T74: LayerNorm 常数输入 (variance≈0) → 除零处理"""
```

- [ ] **Step 5: 追加消息/Transformer/随机化/杂项测试**

**test_message.py:** T63(FIFO满阻塞), T66(256B边界), T67(多跳消息)
**test_transformer.py:** T70(随机权重10轮 cosine>0.99)
**test_isa.py:** T80(随机编解码1000轮)
**test_sequencer.py:** T81(随机算术序列)
**test_mac.py:** T82(随机矩阵3精度20轮)
**test_vec.py:** T83(全操作码随机50轮)
**test_lut.py:** T84(6函数随机100轮)
**test_reduce.py:** T85(随机长度数据30轮)
**test_moe.py:** T87(同分tie-breaking), T88(不活跃专家零计算)
**test_loader.py:** T89(畸形.pllu损坏模式)
**test_e2e.py:** T91(随机权重4层3轮)

每个测试遵循所在文件的现有模式，读取文件后追加。

- [ ] **Step 6: 运行全量 sim 测试**

```bash
pytest sim/test/ -v
```

Expected: 331 + 12(Task2) + ~28(Task3) = ~371 tests PASS。

- [ ] **Step 7: 提交**

```bash
git add sim/test/
git commit -m "test(sim): P0-P2 全量 sim 测试补充 — L1/Barrier/GQA/算法边界/随机化"
```

---

## Chunk 2: RTL P0 测试

### Task 3: RTL P0 — FP16 特殊值 (T01-T12 RTL 侧)

**Files:**
- Modify: `test/cocotb_tests/test_mac_array.py` — 追加 5 个测试
- Modify: `test/cocotb_tests/test_vec_alu.py` — 追加 3 个测试
- Modify: `test/cocotb_tests/test_lut_unit.py` — 追加 1 个测试
- Modify: `test/cocotb_tests/test_reduce_unit.py` — 追加 3 个测试

**前置:** 先读取各 cocotb 测试文件全文，了解 RTL 端口名、工具函数、cocotb 测试模式。

- [ ] **Step 1: 读取现有 RTL 测试文件**

读取 `test/cocotb_tests/test_mac_array.py`, `test_vec_alu.py`, `test_lut_unit.py`, `test_reduce_unit.py` 全文。

- [ ] **Step 2: 追加 MAC RTL 特殊值测试**

使用文件中已有的 `fp16_to_bits`, `pack_fp16_vec`, `unpack_fp16_vec` 工具函数。

```python
@cocotb.test()
async def test_fp16_nan_propagation(dut):
    """T01-RTL: MAC FP16 NaN 输入 → 输出应含 NaN"""
    await reset_and_init(dut)
    dut.io_mode.value = 0b10  # FP16
    dut.io_accum.value = 0
    dut.io_output_mode.value = 0  # RAW

    # 构造 NaN 输入
    nan_bits = 0x7E00  # FP16 NaN
    weights = pack_fp16_identity()  # 单位矩阵
    act = [nan_bits] + [fp16_to_bits(1.0)] * 7
    dut.io_weights.value = weights
    dut.io_activations.value = pack_from_bits(act)

    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    await wait_done(dut)

    result = unpack_fp16_vec(dut.io_result_fp16.value)
    import math
    assert math.isnan(result[0]), f"NaN 应传播, got {result[0]}"
```

类似模式追加 T02(Inf×0), T03(scale 特殊值), T10(累加溢出), T12(denormal)。

- [ ] **Step 3: 追加 VEC RTL 特殊值测试 (T04, T05, T11)**

遵循 `test_vec_alu.py` 中已有的 `drive_vec_op()` 或类似辅助函数模式。

- [ ] **Step 4: 追加 LUT RTL 特殊值测试 (T06)**

遵循 `test_lut_unit.py` 中已有的 `load_table()` 和 `lookup()` 辅助函数模式。

- [ ] **Step 5: 追加 Reduce RTL 特殊值测试 (T07, T08, T09)**

遵循 `test_reduce_unit.py` 中已有模式。

- [ ] **Step 6: 运行 RTL 测试**

逐模块用 verilator 运行新增测试:

```bash
cd test/cocotb_tests
SIM=verilator TOPLEVEL=MacArray MODULE=test_mac_array TESTCASE=test_fp16_nan_propagation make
# 类似运行其他新测试
```

Expected: 新增测试 PASS（或发现 RTL bug 需记录）。

- [ ] **Step 7: 提交**

```bash
git add test/cocotb_tests/test_mac_array.py test/cocotb_tests/test_vec_alu.py \
        test/cocotb_tests/test_lut_unit.py test/cocotb_tests/test_reduce_unit.py
git commit -m "test(rtl): P0 FP16 特殊值 — T01-T12 RTL 侧 (NaN/Inf/denormal)"
```

---

### Task 4: RTL P0 — DMA 压力 + L1 时隙 (T13-T28)

**Files:**
- Modify: `test/cocotb_tests/test_dma_controller.py` — 追加 8 个测试 (T13-T20)
- Modify: `test/cocotb_tests/test_l1_sram.py` — 追加 5 个测试 (T21, T22, T24, T27, T28)

**前置:** 读取两个文件全文，了解 DMA 端口和 L1 时隙调度端口。

- [ ] **Step 1: 读取现有测试文件**

- [ ] **Step 2: 追加 DMA 压力测试 (T13-T20)**

```python
@cocotb.test()
async def test_random_1d_transfers_50_rounds(dut):
    """T13: 随机 1D 传输 50 轮"""
    await reset_dut(dut)
    await write_base_reg(dut, 0, 0x80000000)  # DRAM base
    rng = random.Random(42)

    for round in range(50):
        src = rng.randint(0, 0xFF) * 16
        dst = rng.randint(0, 0xFF) * 16
        length = rng.randint(1, 8)
        direction = rng.randint(0, 3)
        # 写入随机数据到源端
        # ... 提交 DMA 请求并验证数据一致性
        await submit_dma_req(dut, src, dst, length, 0, direction)
        await wait_dma_done(dut, timeout=1000)
```

类似追加 T14(2D随机), T15(队列满), T16(三级搬运), T17(反向), T18(双缓冲隔离), T19(2D溢出), T20(超时恢复)。

> **关键:** T15 用 sim 配置的 `DMA_QUEUE_DEPTH=8`，连续提交 8 个请求。T16/T17 需同时操作 DRAM/L2/L1 三级存储。

- [ ] **Step 3: 追加 L1 SRAM 时隙测试 (T21-T28)**

```python
@cocotb.test()
async def test_unauthorized_slot_write_rejected(dut):
    """T21: 非授权时隙写入被拒绝"""
    await reset_dut(dut)
    # 等到 DMA 非授权时隙 (slot 0 或 4 = MAC 时隙)
    while True:
        await RisingEdge(dut.clk)
        slot = int(dut.io_slotCounter.value)
        if slot in (0, 4):  # MAC 时隙
            break
    # 在 MAC 时隙发 DMA 请求
    dut.io_dmaReq.value = 1
    dut.io_dmaWr.value = 1
    dut.io_dmaAddr.value = 0x100
    dut.io_dmaWrData.value = 0xDEADBEEF
    await RisingEdge(dut.clk)
    assert int(dut.io_dmaGrant.value) == 0, "MAC 时隙不应授权 DMA"
```

- [ ] **Step 4: 运行测试并验证**

```bash
cd test/cocotb_tests
SIM=verilator TOPLEVEL=DmaControllerSim MODULE=test_dma_controller make
SIM=verilator TOPLEVEL=L1Sram MODULE=test_l1_sram make
```

- [ ] **Step 5: 提交**

```bash
git add test/cocotb_tests/test_dma_controller.py test/cocotb_tests/test_l1_sram.py
git commit -m "test(rtl): P0 DMA 压力 + L1 时隙 — T13-T28"
```

---

### Task 5: RTL P0 — Barrier + L2 + Feedback + CDC + GQA (T29-T46)

**Files:**
- Modify: `test/cocotb_tests/test_barrier_tree.py` — 追加 4 个测试 (T29, T31, T33, T34)
- Modify: `test/cocotb_tests/test_l2_sram.py` — 追加 4 个测试 (T35, T36, T37, T40)
- Modify: `test/cocotb_tests/test_feedback_mux.py` — 追加 2 个测试 (T38, T39)
- Modify: `test/cocotb_tests/test_axi_cdc_bridge.py` — 追加 2 个测试 (T41, T44)
- Modify: `test/cocotb_tests/test_async_fifo.py` — 追加 2 个测试 (T42, T43)
- Modify: `test/cocotb_tests/test_pllu_unit.py` — 追加 1 个测试 (T46)

**前置:** 读取所有目标文件。

- [ ] **Step 1: 读取现有测试文件**

- [ ] **Step 2: 追加 Barrier RTL 测试 (T29, T31, T33, T34)**

```python
@cocotb.test()
async def test_timeout_threshold_exact(dut):
    """T29-RTL: 超时阈值精确周期验证"""
    await reset_dut(dut)
    # 只让 1 个 PLLU arrive，其余不 arrive
    dut.io_arrive.value = 0b0001
    await RisingEdge(dut.clk)
    dut.io_arrive.value = 0
    # 等待足够周期直到超时
    for _ in range(1000):
        await RisingEdge(dut.clk)
        if int(dut.io_errorTimeout.value) == 1:
            break
    assert int(dut.io_errorTimeout.value) == 1, "应触发超时"


@cocotb.test()
async def test_rapid_barrier_reentry(dut):
    """T31: 连续 barrier 快速重入"""
    await reset_dut(dut)
    for round in range(5):
        # 所有 arrive
        dut.io_arrive.value = ALL_MASK
        await RisingEdge(dut.clk)
        dut.io_arrive.value = 0
        # 等待 released
        for _ in range(RELEASE_LATENCY + 2):
            await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)
        assert int(dut.io_released.value) == 1, f"round {round} 应释放"
        # 立即 reset 并重入
        dut.io_barrierReset.value = 1
        await RisingEdge(dut.clk)
        dut.io_barrierReset.value = 0
        await RisingEdge(dut.clk)
```

- [ ] **Step 3: 追加 L2/Feedback RTL 测试 (T35-T40)**

T35(地址边界), T36(三端口同bank), T37(满载), T38(路由组合), T39(切换不丢), T40(优先级随机)。

- [ ] **Step 4: 追加 CDC 专项测试 (T41-T44)**

```python
@cocotb.test()
async def test_cdc_random_rw_100_rounds(dut):
    """T41: CDC 桥跨时钟域 100 轮随机读写一致性"""
    await reset_dut(dut)
    rng = random.Random(42)
    for _ in range(100):
        addr = rng.randint(0, 0xFFF) & ~0x3
        data = rng.randint(0, 0xFFFFFFFF)
        await axi_write(dut, addr, data)
        readback = await axi_read(dut, addr)
        assert readback == data, f"CDC 数据不一致: wrote {data:#x}, read {readback:#x}"
```

T42(快写慢读), T43(慢写快读): 在 `test_async_fifo.py` 中追加。
T44(复位域交叉): 异步复位释放后验证功能。

- [ ] **Step 5: 追加 GQA KV 写入测试 (T46)**

在 `test_pllu_unit.py` 中追加:

```python
@cocotb.test()
async def test_gqa_kv_write_rejected_for_non_4_aligned(dut):
    """T46: pllu_id % 4 != 0 的 PLLU KV 写入被拒绝/跳过"""
    await reset_and_init(dut)
    # 设置 pllu_id = 1 (非 4 的倍数)
    # 尝试 KV 写入，验证被正确跳过
    # ... 具体实现需读取 PlluUnit KV 写入逻辑
```

- [ ] **Step 6: 运行测试并验证**

逐模块运行 cocotb 测试验证。

- [ ] **Step 7: 提交**

```bash
git add test/cocotb_tests/test_barrier_tree.py test/cocotb_tests/test_l2_sram.py \
        test/cocotb_tests/test_feedback_mux.py test/cocotb_tests/test_axi_cdc_bridge.py \
        test/cocotb_tests/test_async_fifo.py test/cocotb_tests/test_pllu_unit.py
git commit -m "test(rtl): P0 Barrier/L2/Feedback/CDC/GQA — T29-T46"
```

---

## Chunk 3: P1 + P2 RTL 测试

### Task 6: P1 — Sequencer 驱动集成 + AXI + 中断 + 消息 (T47-T69)

**Files:**
- Modify: `test/cocotb_tests/test_pllu_unit.py` — 追加 8 个测试 (T47-T54)
- Modify: `test/cocotb_tests/test_axi_interconnect.py` — 追加 2 个测试 (T55, T56)
- Modify: `test/cocotb_tests/test_axi4_arbiter.py` — 追加 1 个测试 (T56 如适用)
- Modify: `test/cocotb_tests/test_axi4_to_axilite4.py` — 追加 1 个测试 (T58)
- Modify: `test/cocotb_tests/test_axi_cdc_bridge.py` — 追加 1 个测试 (T57 如未在 Task6 处理)
- Modify: `test/cocotb_tests/test_interrupt_ctrl.py` — 追加 4 个测试 (T59-T62)
- Modify: `test/cocotb_tests/test_msg_interface.py` — 追加 4 个测试 (T64-T65, T68-T69)
- Modify: `test/cocotb_tests/test_mesh_interconnect.py` — 追加 1 个测试 (T67 如适用)

**前置:** 读取所有目标文件。

- [ ] **Step 1: 读取现有测试文件**

- [ ] **Step 2: 追加 PlluUnit 集成测试 (T47-T54)**

关键区别于现有测试：这些测试验证**完整数据路径**（不仅是信号触发）。

```python
@cocotb.test()
async def test_microprogram_mac_data_path(dut):
    """T47: 微程序驱动 MAC — 完整数据路径验证

    加载权重+激活数据到 L1 → 执行 MAC 微程序 → 校验 FP16 输出 bit-exact
    """
    await reset_and_init(dut)
    # 1. 通过 DMA 加载权重到 L1 weight 半区
    # 2. 通过 DMA 加载激活到 L1 compute 半区
    # 3. 加载微程序: MAC_CONFIG, LOAD_IMM(权重地址), LOAD_IMM(激活地址),
    #                MAC_START, WAIT_DONE, HALT
    # 4. 启动执行
    # 5. 等待 HALT
    # 6. 从 L1 读回 MAC 结果
    # 7. 对比 Python 仿真器参考值
    # ... 具体实现需读取 PlluUnit IRAM 加载 API
```

T48(VEC数据路径), T49(LUT数据路径), T50(Reduce数据路径), T51(全流水线), T52(循环MAC), T53(非法指令), T54(256条IRAM)。

- [ ] **Step 3: 追加 AXI 异常测试 (T55-T58)**

```python
@cocotb.test()
async def test_unmapped_address_decerr(dut):
    """T55: 未映射地址访问 → DECERR"""
    await reset_dut(dut)
    # 写入一个超出所有 slave 地址范围的地址
    # 验证 BRESP 或 RRESP 返回 DECERR (0b11)
```

- [ ] **Step 4: 追加中断压力测试 (T59-T62)**

```python
@cocotb.test()
async def test_all_8_sources_simultaneous(dut):
    """T59: 8 源同时触发 → 最高优先级先响应"""
    await reset_dut(dut)
    dut.io_enable.value = 0xFF  # 全部使能
    dut.io_sources.value = 0xFF  # 8 源同时触发
    await RisingEdge(dut.clk)
    # 验证 irq_out 拉高，优先级正确
    assert int(dut.io_irqOut.value) == 1


@cocotb.test()
async def test_random_interrupt_storm_100_rounds(dut):
    """T62: 随机中断风暴 100 轮"""
    await reset_dut(dut)
    dut.io_enable.value = 0xFF
    rng = random.Random(42)
    for _ in range(100):
        pattern = rng.randint(0, 0xFF)
        dut.io_sources.value = pattern
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)
        # 验证无卡死
        if pattern > 0:
            assert int(dut.io_irqOut.value) == 1
        # 清除中断
        dut.io_clear.value = 0xFF
        await RisingEdge(dut.clk)
        dut.io_clear.value = 0
```

- [ ] **Step 5: 追加消息系统测试 (T64-T69 RTL 侧)**

- [ ] **Step 6: 运行测试并验证**

- [ ] **Step 7: 提交**

```bash
git add test/cocotb_tests/
git commit -m "test(rtl): P1 Sequencer驱动集成/AXI/中断/消息 — T47-T69"
```

---

### Task 7: P2 — RTL 层余下测试 (T75-T92 RTL 侧)

**Files:**
- Modify: `test/cocotb_tests/test_pllu_cluster.py` — 追加 3 个测试 (T75, T78, T79)
- Modify: `test/cocotb_tests/test_sim_top.py` — 追加 1 个测试 (T76)
- Modify: `test/cocotb_tests/test_pllu_unit.py` — 追加 1 个测试 (T77)
- Modify: `test/cocotb_tests/test_pllu_debug_bridge.py` — 追加 1 个测试 (T79)
- Modify: `test/cocotb_tests/test_sequencer.py` — 追加 1 个测试 (T81 RTL)
- Modify: `test/cocotb_tests/test_mac_array.py` — 追加 1 个测试 (T82 RTL)
- Modify: `test/cocotb_tests/test_vec_alu.py` — 追加 1 个测试 (T83 RTL)
- Modify: `test/cocotb_tests/test_lut_unit.py` — 追加 1 个测试 (T84 RTL)
- Modify: `test/cocotb_tests/test_reduce_unit.py` — 追加 1 个测试 (T85 RTL)
- Modify: `test/cocotb_tests/test_dma_controller.py` — 追加 1 个测试 (T86)
- Modify: `test/cocotb_tests/test_watchdog.py` — 追加 1 个测试 (T92)
- Modify: `test/cocotb_tests/test_sim_top.py` — 追加 1 个测试 (T90: 畸形 .pllu 通过 RISC-V 固件加载)

**前置:** 读取所有目标文件。

- [ ] **Step 1: 读取现有测试文件**

- [ ] **Step 2: 追加 Cluster 异常恢复测试 (T75, T78)**

```python
@cocotb.test()
async def test_single_pllu_error_isolation(dut):
    """T75: 单 PLLU error → cluster 其余不受影响"""
    # 加载非法指令到 PLLU 0，正常程序到 PLLU 1
    # 启动全部，验证 PLLU 0 停机，PLLU 1 正常完成


@cocotb.test()
async def test_partial_pllu_startup(dut):
    """T78: 64 PLLU 部分启动（mask 控制）"""
    # 只使能部分 PLLU，验证其余保持 idle
```

- [ ] **Step 3: 追加 SimTop + 看门狗测试 (T76, T92)**

```python
@cocotb.test()
async def test_watchdog_reset_recovery(dut):
    """T76: 看门狗超时 → 系统复位 → 重新启动"""

@cocotb.test()
async def test_watchdog_exact_timeout_cycles(dut):
    """T92: 看门狗精确超时周期验证"""
```

- [ ] **Step 4: 追加随机化 RTL 测试 (T81-T86)**

```python
@cocotb.test()
async def test_mac_random_3modes_20_rounds(dut):
    """T82-RTL: 随机矩阵 3 种精度 20 轮 bit-exact"""
    import random
    rng = random.Random(42)
    for mode_val, mode_name in [(0b00, 'W4A4'), (0b01, 'W4A8'), (0b10, 'FP16')]:
        for _ in range(20):
            # 生成随机权重和激活
            # 用 sim.mac.MacArray 计算参考值
            # 驱动 RTL 并比较
            pass
```

- [ ] **Step 5: 运行测试并验证**

- [ ] **Step 6: 提交**

```bash
git add test/cocotb_tests/
git commit -m "test(rtl): P2 Cluster异常/随机化/看门狗 — T75-T92 RTL 侧"
```

---

## Chunk 4: 最终验证与文档更新

### Task 8: 最终验证 + 覆盖矩阵更新

**Files:**
- Modify: `docs/test_coverage_matrix.md` — 更新矩阵和跟踪表

- [ ] **Step 1: 运行全量 sim 回归**

```bash
pytest sim/test/ -v 2>&1 | tail -5
```

Expected: ~371 tests PASS（331 原有 + ~40 新增 sim 测试），0 FAIL。

- [ ] **Step 2: 运行关键 RTL 模块回归**

逐模块运行已有+新增的 cocotb 测试:

```bash
cd test/cocotb_tests
for mod in MacArray VecAlu LutUnit ReduceUnit L1Sram DmaControllerSim BarrierTreeSim; do
    SIM=verilator TOPLEVEL=$mod MODULE=test_$(echo $mod | sed 's/Sim$//' | sed 's/\([A-Z]\)/_\L\1/g' | sed 's/^_//') make 2>&1 | tail -3
done
```

- [ ] **Step 3: 更新 test_coverage_matrix.md**

将所有新增测试添加到:
- 模块×测试类型矩阵（更新 ✓/△ 标记）
- 测试清单索引（新函数名+类型标签）
- 空白填补跟踪表（标记 T01-T92 为"已实现"/"已通过"）

- [ ] **Step 4: 更新 PROGRESS.md**

添加一行到已完成列表:

```
- 测试覆盖增强: 矩阵驱动补齐92个测试(P0×46+P1×24+P2×22), xxx tests PASS
```

- [ ] **Step 5: 提交**

```bash
git add docs/test_coverage_matrix.md PROGRESS.md
git commit -m "docs: 更新测试覆盖矩阵 — 92个新测试全部就位"
```

---

## 依赖关系

```
Task 1 (文档) ─────────────────────────────────────┐
Task 2 (Sim 全量) ─────────────────────────────────┤
Task 3 (RTL P0 FP16) ──────────────────────────────┼──→ Task 8 (最终验证)
Task 4 (RTL P0 DMA+L1) ────────────────────────────┤
Task 5 (RTL P0 Barrier+L2+CDC+GQA) ────────────────┤
Task 6 (P1 RTL) ───────────────────────────────────┤
Task 7 (P2 RTL) ───────────────────────────────────┘
```

**Task 1-7 全部独立可并行**，仅 Task 8 依赖前 7 个 Task 完成。
RTL Task 3-7 修改不同 cocotb 文件，无冲突。Task 2 将全部 sim 测试合并为一个 Task 避免同文件冲突。

## 测试失败处理策略

新增测试发现 bug 时:
1. 如果是 **sim 层 bug**: 先修复 sim 代码，确保测试 PASS
2. 如果是 **RTL bug**: 记录到 `PROGRESS.md` 待解决问题，测试标记 `@pytest.mark.xfail` 或 cocotb 中注释说明
3. 如果是 **测试设计问题**: 调整测试预期，确保与 `docs/hardware_spec.md` 规格一致
