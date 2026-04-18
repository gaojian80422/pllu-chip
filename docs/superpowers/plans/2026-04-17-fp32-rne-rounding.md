# FP32 算子 IEEE 754 RNE 舍入修复 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 把 `Fp16Ops.fp32_to_fp16` / `fp32_add` / `fp32_mul` 重写为 IEEE 754 round-to-nearest-even, bit-exact 等于 numpy, 解决 RT-FULL-15 fullsim hidden_state max_diff=5.34 的根因 (45/64 PLLU local sum 丢 1-2 ulp).

**Architecture:** 按 spec v3 (`docs/superpowers/specs/2026-04-17-fp32-rne-rounding-design.md`) 重写三个 FP32 原语: 引入 G/R/S 完整舍入位 + 统一 subnormal 路径 + `fp32NormalizedToSubnormal` 辅助函数. 保持组合逻辑 (不加 pipeline). 新增 BlackBox harness 做 bit-exact cocotb 验证.

**Tech Stack:** SpinalHDL 1.12 / Scala 2.12, cocotb + Verilator, numpy (RNE 参考).

**Spec reference:** `docs/superpowers/specs/2026-04-17-fp32-rne-rounding-design.md` (v3, 已过 3 轮 spec-review 批准).

---

## 文件结构

| 文件 | 动作 | 职责 |
|---|---|---|
| `rtl/src/main/scala/pllu/Fp16Ops.scala` | modify line 414-471 | `fp32_to_fp16` 重写 |
| `rtl/src/main/scala/pllu/Fp16Ops.scala` | modify line 263-405 | `fp32_add` 重写 |
| `rtl/src/main/scala/pllu/Fp16Ops.scala` | modify line 506+ | `fp32_mul` 重写 |
| `rtl/src/main/scala/pllu/Fp16Ops.scala` | add 新函数 | `fp32NormalizedToSubnormal` 辅助 |
| `rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala` | create | BlackBox wrapper 暴露 `Fp16Ops.*` 给 cocotb |
| `rtl/src/main/scala/pllu/GenerateVerilog.scala` | modify | 注册 `Fp16OpsTestHarness` 生成入口 |
| `test/cocotb_tests/test_fp16ops_rne.py` | create | bit-exact 随机 + 定向 + tie 测试 |
| `test/cocotb_tests/test_fp16ops_helpers.py` | create | Python fp32/fp16 bit helper + tie vector 构造 |
| `devlog/findings/step82-fp32-rne-fix.md` | create | 实施记录 + 回归数据 + golden 更新证据链 |
| `PROGRESS.md` | modify | RT-FULL-15 P1 → 已完成 |

---

## 实施顺序原则 (TDD + 分层)

**自底向上**: 先写 bit-exact 单元测试 (test harness + Python helper), 再逐函数 TDD 重写, 每写完一个函数立即 cocotb 验证. 顺序:

1. 建 test harness (Scala + cocotb 空壳)
2. fp32_to_fp16: 写测试 → 实现 → 验证 → commit
3. fp32_add: 同上
4. fp32_mul: 同上
5. 辅助函数 fp32NormalizedToSubnormal: 在 add/mul 实现过程中抽出
6. 回归 (cocotb 单模块 + Python sim + fullsim)

---

## Chunk 1: Test harness 基础设施

### Task 1: 建 Python bit-level helper

**Files:**
- Create: `test/cocotb_tests/test_fp16ops_helpers.py`

- [ ] **Step 1: 写 helper**

```python
"""FP32/FP16 bit-exact 验证辅助.

提供 numpy ↔ raw bit 的无损转换, 以及定向 RNE tie case 构造.
"""
import math
import random
import struct
from typing import Iterable


def fp32_to_bits(f: float) -> int:
    """float → 32-bit raw (uint32)."""
    return struct.unpack('<I', struct.pack('<f', float(f)))[0]


def bits_to_fp32(raw: int) -> float:
    """32-bit raw → float."""
    return struct.unpack('<f', struct.pack('<I', raw & 0xFFFFFFFF))[0]


def fp16_to_bits(f: float) -> int:
    return struct.unpack('<H', struct.pack('<e', float(f)))[0]


def bits_to_fp16(raw: int) -> float:
    return struct.unpack('<e', struct.pack('<H', raw & 0xFFFF))[0]


def make_fp32(sign: int, biased_exp: int, mantissa: int) -> int:
    """构造 32-bit raw. sign ∈ {0,1}, biased_exp ∈ [0, 255], mantissa ∈ [0, 2^23)."""
    return ((sign & 1) << 31) | ((biased_exp & 0xFF) << 23) | (mantissa & 0x7FFFFF)


def is_fp32_nan(raw: int) -> bool:
    return ((raw >> 23) & 0xFF) == 0xFF and (raw & 0x7FFFFF) != 0


def is_fp16_nan(raw: int) -> bool:
    return ((raw >> 10) & 0x1F) == 0x1F and (raw & 0x3FF) != 0


CANONICAL_QNAN_FP32 = 0x7FC00000
CANONICAL_QNAN_FP16 = 0x7E00


# --- 随机采样 ---

def random_normal_fp32(rng: random.Random) -> int:
    """随机 fp32 normal (包括符号), 指数 ∈ [1, 254]."""
    sign = rng.randint(0, 1)
    exp = rng.randint(1, 254)
    man = rng.randint(0, (1 << 23) - 1)
    return make_fp32(sign, exp, man)


def random_subnormal_fp32(rng: random.Random) -> int:
    """随机 fp32 subnormal (exp=0, mantissa 非零)."""
    sign = rng.randint(0, 1)
    man = rng.randint(1, (1 << 23) - 1)
    return make_fp32(sign, 0, man)


# --- 定向 tie vectors ---

def tie_vectors_fp32_to_fp16() -> Iterable[int]:
    """生成 fp32_to_fp16 RNE tie 样本 (G=1, R=0, S=0, LSB=0/1 各一).

    Normal 范围: fp16_exp_raw ∈ [1, 30], fp32 exp = fp16_exp_raw + 112.
    Tie: mantissa = (lsb << 13) | (1 << 12), 其余 bit = 0.

    Subnormal 范围: fp16_exp_raw ∈ [-14, 0], 对应 fp32 exp ∈ [98, 112].
    Tie 位置在 sig24 bit[shift-1]=G, 其中 shift = 14 - fp16_exp_raw.
    sig24 bit[k] (k<23) = fp32 mantissa bit[k-1] 其实不对: sig24 = implicit_1 ## mantissa[22:0],
    即 sig24[23] = implicit 1, sig24[22:0] = mantissa[22:0]. G 位对应 mantissa bit[shift-2].
    Tie 构造: mantissa = (lsb << (shift-1)) | (1 << (shift-2)), 高位 mantissa[22:shift-1] 任意 (此处置 0 简化).
    """
    # Normal tie
    for fp16_exp_raw in range(1, 31):
        fp32_exp = fp16_exp_raw + 112
        for lsb in (0, 1):
            mantissa = (lsb << 13) | (1 << 12)
            yield make_fp32(0, fp32_exp, mantissa)
            yield make_fp32(1, fp32_exp, mantissa)  # 含负号

    # Subnormal tie
    for fp16_exp_raw in range(-14, 1):
        fp32_exp = fp16_exp_raw + 112
        shift = 14 - fp16_exp_raw
        g_pos = shift - 2
        if 0 <= g_pos < 23:
            for lsb in (0, 1):
                mantissa = (lsb << (g_pos + 1)) | (1 << g_pos)
                yield make_fp32(0, fp32_exp, mantissa)


def tie_vectors_fp32_add() -> Iterable[tuple[int, int]]:
    """生成 fp32_add RNE tie: exp_diff=24, small 值对齐到 large 的 G 位精确 0.5 ulp."""
    for exp_large in range(24, 254):
        exp_small = exp_large - 24
        a = make_fp32(0, exp_large, 0)
        b = make_fp32(0, exp_small, 0)
        yield (a, b)
        # LSB=1 的变体 (round-to-even → round up)
        a_odd = make_fp32(0, exp_large, 1)
        yield (a_odd, b)


def tie_vectors_fp32_mul() -> Iterable[tuple[int, int]]:
    """生成 fp32_mul RNE tie: a_full * b_full 的 24-bit 低位恰好 = 0x800000 (G=1, R=S=0).

    a_full * b_full mod 2^24 = 0x800000 → b_full ≡ 0x800000 * a_full^(-1) mod 2^24.
    需 a_full 为奇数保证可逆.
    """
    rng = random.Random(0xDEADBEEF)
    for _ in range(200):
        a_man = rng.randint(1, (1 << 23) - 1) | 1  # 保证 a_full 奇 → a_full = (1<<23) | a_man 奇
        a_full = (1 << 23) | a_man
        if a_full % 2 == 0:
            continue
        inv_a = pow(a_full, -1, 1 << 24)
        b_full = (0x800000 * inv_a) & 0xFFFFFF
        if b_full >= (1 << 23):
            b_man = b_full & 0x7FFFFF
            yield (make_fp32(0, 127, a_man), make_fp32(0, 127, b_man))
```

- [ ] **Step 2: 跑 helper 自检**

```bash
cd /root/gaojian/working/pllu-chip
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -c "
from test.cocotb_tests.test_fp16ops_helpers import (
    tie_vectors_fp32_to_fp16, tie_vectors_fp32_add, tie_vectors_fp32_mul,
    make_fp32, bits_to_fp32, CANONICAL_QNAN_FP32
)
print('fp32_to_fp16 tie count:', sum(1 for _ in tie_vectors_fp32_to_fp16()))
print('fp32_add tie count:', sum(1 for _ in tie_vectors_fp32_add()))
print('fp32_mul tie count:', sum(1 for _ in tie_vectors_fp32_mul()))
# 验证 make_fp32
assert make_fp32(0, 127, 0) == 0x3F800000, 'make_fp32 1.0 fail'
assert bits_to_fp32(0x3F800000) == 1.0
print('helpers OK')
"
```

Expected:
```
fp32_to_fp16 tie count: 150+
fp32_add tie count: 460
fp32_mul tie count: 100+
helpers OK
```

- [ ] **Step 3: Commit**

```bash
git add test/cocotb_tests/test_fp16ops_helpers.py
git commit -m "test(fp16ops): add bit-level helpers + tie vector generators"
```

---

### Task 2: 建 Fp16OpsTestHarness (Scala BlackBox wrapper)

**Files:**
- Create: `rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala` (加 `outCfg.generate(new Fp16OpsTestHarness())`)

- [ ] **Step 1: 写 Scala test harness**

```scala
// 路径: rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala
package pllu.test

import spinal.core._
import pllu.Fp16Ops

/** Fp16Ops 纯组合 harness — 供 cocotb bit-exact 对比 numpy.
  *
  * 所有 port 都是组合逻辑, 不含时钟. 一次 cycle 可采所有输出.
  */
case class Fp16OpsTestHarness() extends Component {
  val io = new Bundle {
    val a32, b32      = in  Bits(32 bits)
    val a16, b16      = in  Bits(16 bits)

    val sum32         = out Bits(32 bits)
    val prod32        = out Bits(32 bits)
    val sub32         = out Bits(32 bits)
    val a32_to_fp16   = out Bits(16 bits)

    val sum16         = out Bits(16 bits)
    val prod16        = out Bits(16 bits)

    val a32_gt_b32    = out Bool()
  }
  io.sum32       := Fp16Ops.fp32_add(io.a32, io.b32)
  io.prod32      := Fp16Ops.fp32_mul(io.a32, io.b32)
  io.sub32       := Fp16Ops.fp32_sub(io.a32, io.b32)
  io.a32_to_fp16 := Fp16Ops.fp32_to_fp16(io.a32)
  io.sum16       := Fp16Ops.fp16_add(io.a16, io.b16)
  io.prod16      := Fp16Ops.fp16_mul(io.a16, io.b16)
  io.a32_gt_b32  := Fp16Ops.fp32_gt(io.a32, io.b32)

  noIoPrefix()
}
```

- [ ] **Step 2a: 先 Read GenerateVerilog.scala 找插入点**

```bash
grep -n "outCfg.generate\|^import" rtl/src/main/scala/pllu/GenerateVerilog.scala | tail -10
```

记下最后一个 `outCfg.generate(...)` 行号作为插入点. 顶部 import 段落确认有无 `pllu.test`.

- [ ] **Step 2b: 插入 harness generate + import**

在 `import pllu.soc._` 或 `import pllu.platform._` 附近加:
```scala
import pllu.test._
```

在找到的最后一个 `outCfg.generate(...)` 行之后加:
```scala
  outCfg.generate(Fp16OpsTestHarness())
```

- [ ] **Step 3: 跑 sbt 生成 Verilog**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -30
ls -la /root/gaojian/working/pllu-chip/rtl/gen/Fp16OpsTestHarness.v
```

Expected: 文件存在, sbt build success.

- [ ] **Step 4: 确认 gen/*.v 的 git 状态**

```bash
cd /root/gaojian/working/pllu-chip
git check-ignore rtl/gen/Fp16OpsTestHarness.v && echo "IGNORED, skip" || echo "TRACK"
git ls-files rtl/gen/ReduceUnit.v && echo "已有 gen/*.v 入库, 跟随" || echo "gen/ 可能未入库"
```

若 gen 已入库 (ReduceUnit.v 在 git), 继续 Step 5. 若 ignore, 跳过 `rtl/gen/Fp16OpsTestHarness.v` 的 git add.

- [ ] **Step 5: Commit**

```bash
cd /root/gaojian/working/pllu-chip
git add rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala rtl/src/main/scala/pllu/GenerateVerilog.scala
# 若 Step 4 显示 gen 入库, 再加:
git add rtl/gen/Fp16OpsTestHarness.v 2>/dev/null || true
git commit -m "rtl(test): add Fp16OpsTestHarness BlackBox for cocotb bit-exact verification"
```

---

### Task 3: 建 cocotb test 空壳 (先验证基础联通性)

**Files:**
- Create: `test/cocotb_tests/test_fp16ops_rne.py`

- [ ] **Step 1: 写最小 cocotb 测试 (只验证能跑)**

```python
"""Fp16Ops IEEE 754 RNE bit-exact 验证 (vs numpy).

分层覆盖:
  - fp32_to_fp16 / fp32_add / fp32_mul / fp32_sub / fp32_gt
  - fp16_add / fp16_mul (通过 fp32 自动受益验证)
  - 随机 + 定向 tie + 边界
"""
import os
import sys

import cocotb
from cocotb.triggers import Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from test.cocotb_tests.test_fp16ops_helpers import (
    fp32_to_bits, bits_to_fp32, make_fp32, CANONICAL_QNAN_FP32,
    is_fp32_nan,
)


@cocotb.test()
async def test_smoke_fp32_add_one_plus_one(dut):
    """最小 smoke: 1.0 + 1.0 = 2.0, 验证 harness 联通."""
    dut.io_a32.value = fp32_to_bits(1.0)
    dut.io_b32.value = fp32_to_bits(1.0)
    dut.io_a16.value = 0
    dut.io_b16.value = 0
    await Timer(1, unit='ns')
    result = int(dut.io_sum32.value)
    assert result == fp32_to_bits(2.0), f"1.0 + 1.0 got {result:#x}, expected {fp32_to_bits(2.0):#x}"
```

- [ ] **Step 2: 确认 cocotb Makefile 能识别 Fp16OpsTestHarness**

```bash
cat /root/gaojian/working/pllu-chip/test/cocotb_tests/Makefile
```

验证 `VERILOG_SOURCES = $(PWD)/../../rtl/gen/$(TOPLEVEL).v` 这行存在 — 传 `TOPLEVEL=Fp16OpsTestHarness` 会自动找 `gen/Fp16OpsTestHarness.v`. 若 Makefile 里有 per-TOPLEVEL 特殊处理 (如 `ifeq ($(TOPLEVEL),PlluFullSimTop)`), 检查是否需要为新 harness 加分支 — 纯组合逻辑无需 LiteDRAM / EXTRA_ARGS, 大概率不需要改 Makefile.

若需改, 在 `ifeq ($(TOPLEVEL),PlluFullSimTop)` 之后加:
```makefile
ifeq ($(TOPLEVEL),Fp16OpsTestHarness)
# 纯组合, 无特殊需求
endif
```
并单独 commit Makefile 改动.

- [ ] **Step 3: 运行 smoke test**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
unset PYTHONPATH && source ../../compiler/.venv311/bin/activate
make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=test_smoke_fp32_add_one_plus_one 2>&1 | tail -15
```

Expected: `TESTS=1 PASS=1 FAIL=0`. (注: 会使用**当前未修**的 `fp32_add` — 1.0+1.0=2.0 是简单加法无舍入, 应 pass.)

- [ ] **Step 4: Commit**

```bash
cd /root/gaojian/working/pllu-chip
git add test/cocotb_tests/test_fp16ops_rne.py
git commit -m "test(fp16ops): add cocotb smoke test for Fp16OpsTestHarness"
```

---

## Chunk 2: 重写 fp32_to_fp16

### Task 4: 写 fp32_to_fp16 失败测试 (bit-exact vs numpy)

**Files:**
- Modify: `test/cocotb_tests/test_fp16ops_rne.py`

- [ ] **Step 1: 加 bit-exact fp32_to_fp16 随机 + tie 测试**

```python
import numpy as np
import random
from test.cocotb_tests.test_fp16ops_helpers import (
    random_normal_fp32, random_subnormal_fp32, tie_vectors_fp32_to_fp16,
    fp16_to_bits, is_fp16_nan, CANONICAL_QNAN_FP16,
)


def _expected_fp32_to_fp16(fp32_raw: int) -> int:
    """numpy 参考: fp32 raw → fp16 raw (IEEE 754 RNE)."""
    as_f = bits_to_fp32(fp32_raw)
    if np.isnan(as_f):
        return CANONICAL_QNAN_FP16  # RTL 约定
    return fp16_to_bits(np.float16(as_f))


async def _check_fp32_to_fp16(dut, fp32_raw: int, label: str = ""):
    dut.io_a32.value = fp32_raw
    dut.io_b32.value = 0
    dut.io_a16.value = 0
    dut.io_b16.value = 0
    await Timer(1, unit='ns')
    rtl = int(dut.io_a32_to_fp16.value)
    exp = _expected_fp32_to_fp16(fp32_raw)
    if is_fp16_nan(exp):
        assert is_fp16_nan(rtl), f"{label} a={fp32_raw:#010x}: expected NaN, got {rtl:#06x}"
    else:
        assert rtl == exp, f"{label} a={fp32_raw:#010x}: RTL={rtl:#06x} ref={exp:#06x}"


@cocotb.test()
async def test_fp32_to_fp16_random_normal(dut):
    rng = random.Random(0xBEEF0001)
    for _ in range(2000):
        a = random_normal_fp32(rng)
        await _check_fp32_to_fp16(dut, a, "rand_normal")


@cocotb.test()
async def test_fp32_to_fp16_random_subnormal(dut):
    rng = random.Random(0xBEEF0002)
    for _ in range(500):
        a = random_subnormal_fp32(rng)
        await _check_fp32_to_fp16(dut, a, "rand_subnormal")


@cocotb.test()
async def test_fp32_to_fp16_ties(dut):
    for a in tie_vectors_fp32_to_fp16():
        await _check_fp32_to_fp16(dut, a, "tie")


@cocotb.test()
async def test_fp32_to_fp16_boundary(dut):
    """边界扫描 fp16_exp_raw ∈ {-16..32}."""
    cases = []
    for fp16_exp in range(-16, 33):
        fp32_exp = fp16_exp + 112
        if 0 <= fp32_exp <= 255:
            for man in (0, 1, 0x400000, 0x7FFFFF):
                cases.append(make_fp32(0, fp32_exp, man))
                cases.append(make_fp32(1, fp32_exp, man))
    for a in cases:
        await _check_fp32_to_fp16(dut, a, "boundary")


@cocotb.test()
async def test_fp32_to_fp16_special(dut):
    specials = [
        0x00000000,  # +0
        0x80000000,  # -0
        0x7F800000,  # +Inf
        0xFF800000,  # -Inf
        0x7FC00000,  # qNaN
        0x7FA00000,  # sNaN
        0x7F7FFFFF,  # max normal
        0x00800000,  # min normal
        0x007FFFFF,  # max subnormal
        0x00000001,  # min subnormal
    ]
    for a in specials:
        await _check_fp32_to_fp16(dut, a, "special")
```

- [ ] **Step 2: 运行, 确认 FAIL**

```bash
cd test/cocotb_tests
make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=test_fp32_to_fp16_ties 2>&1 | tail -20
```

Expected: **FAIL** — 例如 tie `1.0 + fp16-LSB*0.5` (mantissa LSB=0 case) 现实现 round-half-up, 应 round to even 但 round up.

记下 FAIL 样本作证据; 预期也包括 subnormal boundary (fp16_exp_raw=-10) 的 bug.

- [ ] **Step 3: Commit 失败测试**

```bash
git add test/cocotb_tests/test_fp16ops_rne.py
git commit -m "test(fp16ops): add failing bit-exact fp32_to_fp16 tests (RNE + subnormal + tie)"
```

---

### Task 5: 实现新 fp32_to_fp16

**Files:**
- Modify: `rtl/src/main/scala/pllu/Fp16Ops.scala` line 414-471

- [ ] **Step 1: Read 旧 fp32_to_fp16 取变量声明**

```bash
sed -n '414,471p' rtl/src/main/scala/pllu/Fp16Ops.scala
```

记下函数签名和顶部变量 (`s`, `e`, `m`, `sig24`) 的声明方式, 保持不变.

- [ ] **Step 2: Edit 整个 fp32_to_fp16 函数体**

用 Edit 工具把 `rtl/src/main/scala/pllu/Fp16Ops.scala` 里 `def fp32_to_fp16(a: Bits): Bits = { ... }` 整个函数替换. 新实现按 spec v3 §"模块 1" line 58-163:

函数骨架:
```scala
def fp32_to_fp16(a: Bits): Bits = {
  val result = Bits(16 bits)
  val s = fp32_sign(a)
  val e = fp32_exp(a)
  val m = fp32_man(a)
  val sig24 = U(1, 1 bits) @@ m                         // 24 bit

  val fp16_exp_raw = (e.asSInt - S(112, 10 bits)).resize(10)  // 10-bit signed

  val overflow  = fp16_exp_raw >= S(31, 10 bits)
  val normal    = fp16_exp_raw >= S(1, 10 bits) && !overflow
  val subnormal = fp16_exp_raw <= S(0, 10 bits) && fp16_exp_raw >= S(-14, 10 bits)
  val tiny      = fp16_exp_raw < S(-14, 10 bits)

  // Normal path extraction
  val norm_man = sig24(22 downto 13).asUInt
  val norm_G   = sig24(12)
  val norm_R   = sig24(11)
  val norm_S   = sig24(10 downto 0).orR

  // Subnormal path extraction
  val shift = (S(14, 6 bits) - fp16_exp_raw).asUInt.resize(5)
  val sig32 = U(0, 8 bits) @@ sig24
  val eff_shift = (shift - U(2, 5 bits)).resize(5)
  val shifted = (sig32 |>> eff_shift).resize(32)
  val sub_man = shifted(11 downto 2).asUInt
  val sub_G   = shifted(1)
  val sub_R   = shifted(0)
  val mask_low = ((U(1, 32 bits) |<< eff_shift) - U(1))(31 downto 0)
  val sub_S   = (sig32 & mask_low).orR

  // 4-way Mux
  val resultMan = UInt(10 bits)
  val G, R, S   = Bool()
  val resultExp = SInt(10 bits)
  when (normal) {
    resultMan := norm_man; G := norm_G; R := norm_R; S := norm_S
    resultExp := fp16_exp_raw
  } .elsewhen (subnormal) {
    resultMan := sub_man;  G := sub_G;  R := sub_R;  S := sub_S
    resultExp := S(0, 10 bits)
  } .elsewhen (overflow) {
    resultMan := U(0, 10 bits); G := False; R := False; S := False
    resultExp := S(31, 10 bits)
  } .otherwise {
    resultMan := U(0, 10 bits); G := False; R := False; S := sig24.orR
    resultExp := S(0, 10 bits)
  }

  val round_up = G && (R || S || resultMan(0))
  val man_plus = resultMan.resize(11) + round_up.asUInt.resize(11)
  val man_carry = man_plus(10)
  val final_exp = resultExp + man_carry.asUInt.resize(10).asSInt
  val final_man = Mux(man_carry, U(0, 10 bits), man_plus(9 downto 0))

  when (fp32_isNaN(a))      { result := B"16'h7E00" }
  .elsewhen (fp32_isInf(a)) { result := s ## B"5'b11111" ## B"10'b0000000000" }
  .elsewhen (fp32_isZero(a)){ result := s ## B(0, 15 bits) }
  .elsewhen (final_exp >= S(31, 10 bits)) { result := s ## B"5'b11111" ## B"10'b0000000000" }
  .elsewhen (final_exp === S(0, 10 bits)) { result := s ## B(0, 5 bits) ## final_man.asBits }
  .elsewhen (final_exp > S(0, 10 bits))   { result := s ## final_exp(4 downto 0).asBits ## final_man.asBits }
  .otherwise                              { result := s ## B(0, 15 bits) }
  result
}
```

**注意**: `resize(32)` 不允许 `sig32 |>> eff_shift` 直接返回可能不是 32 bit 的结果 — SpinalHDL 的 `|>>` 保持原位宽, 故 `sig32 |>> eff_shift` 已经是 32 bit, 无需 resize (上面代码的 `.resize(32)` 可删).

- [ ] **Step 3: 重新生成 Verilog**

```bash
cd rtl
sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -10
```

Expected: success.

- [ ] **Step 4: 运行所有 fp32_to_fp16 测试 → PASS**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
for tc in test_fp32_to_fp16_random_normal test_fp32_to_fp16_random_subnormal test_fp32_to_fp16_ties test_fp32_to_fp16_boundary test_fp32_to_fp16_special; do
  make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=$tc 2>&1 | grep -E "TESTS|FAIL|PASS" | tail -3
done
```

Expected: 每个 `TESTS=1 PASS=1 FAIL=0`.

若 FAIL, 记录 `(input, RTL, ref)` 三元组, 回到 Step 2 调试.

- [ ] **Step 5: Commit**

```bash
git add rtl/src/main/scala/pllu/Fp16Ops.scala rtl/gen/Fp16OpsTestHarness.v
git commit -m "$(cat <<'EOF'
rtl(fp16ops): rewrite fp32_to_fp16 with IEEE 754 RNE

修正 v3 spec Module 1:
- 去 e<103 过早 FTZ (原 bug: 值 ∈ [2^-25, 2^-24) 被错误归零)
- 统一 normal/subnormal 舍入, eff_shift=shift-2 对齐 G/R 到 bit[1:0]
- RNE: round_up = G && (R || S || LSB), 支持 tie-to-even
- 四路径 Mux: normal/subnormal/overflow/tiny

cocotb bit-exact vs numpy: 2000 random normal + 500 subnormal + ties + 
boundary + special 全 pass.

RT-FULL-15 Phase 4.
EOF
)"
```

---

## Chunk 3: 重写 fp32_add

### Task 6: 写 fp32_add 失败测试

**Files:**
- Modify: `test/cocotb_tests/test_fp16ops_rne.py`

- [ ] **Step 1: 加 fp32_add bit-exact 测试**

```python
from test.cocotb_tests.test_fp16ops_helpers import (
    tie_vectors_fp32_add, CANONICAL_QNAN_FP32, is_fp32_nan,
)


def _expected_fp32_add(a: int, b: int) -> int:
    a_f = np.float32(bits_to_fp32(a))
    b_f = np.float32(bits_to_fp32(b))
    result = a_f + b_f
    if np.isnan(result):
        return CANONICAL_QNAN_FP32
    return fp32_to_bits(float(result))


async def _check_fp32_add(dut, a: int, b: int, label: str = ""):
    dut.io_a32.value = a
    dut.io_b32.value = b
    dut.io_a16.value = 0
    dut.io_b16.value = 0
    await Timer(1, unit='ns')
    rtl = int(dut.io_sum32.value)
    exp = _expected_fp32_add(a, b)
    if is_fp32_nan(exp):
        assert is_fp32_nan(rtl), f"{label} a={a:#x} b={b:#x}: expected NaN, got {rtl:#x}"
    else:
        assert rtl == exp, f"{label} a={a:#x} b={b:#x}: RTL={rtl:#x} ref={exp:#x}"


@cocotb.test()
async def test_fp32_add_random_normal(dut):
    rng = random.Random(0xADD00001)
    for _ in range(5000):
        a = random_normal_fp32(rng)
        b = random_normal_fp32(rng)
        await _check_fp32_add(dut, a, b, "rand")


@cocotb.test()
async def test_fp32_add_random_subnormal(dut):
    rng = random.Random(0xADD00002)
    for _ in range(500):
        a = random_subnormal_fp32(rng)
        b = random_subnormal_fp32(rng)
        await _check_fp32_add(dut, a, b, "rand_sub")


@cocotb.test()
async def test_fp32_add_ties(dut):
    for (a, b) in tie_vectors_fp32_add():
        await _check_fp32_add(dut, a, b, "tie")


@cocotb.test()
async def test_fp32_add_cancellation(dut):
    """cancellation 扫描: a - (a - k*ulp)."""
    base = make_fp32(0, 127, 0)  # 1.0
    for k in range(1, 500):
        b_man = 0x800000 - k
        if b_man < 0x000000:
            break
        b = make_fp32(1, 127, k & 0x7FFFFF)  # 近似 -1 + k*ulp
        await _check_fp32_add(dut, base, b, f"cancel_{k}")


@cocotb.test()
async def test_fp32_add_exp_diff_boundary(dut):
    """exp_diff ∈ {0, 1, 2, 23, 24, 25, 26, 27, 254} 扫描."""
    for diff in (0, 1, 2, 23, 24, 25, 26, 27, 254):
        for _ in range(50):
            exp_large = random.randint(max(1, diff), 254)
            exp_small = exp_large - diff if diff <= exp_large - 1 else 0
            a = make_fp32(0, exp_large, random.randint(0, 0x7FFFFF))
            b = make_fp32(0, exp_small, random.randint(0, 0x7FFFFF))
            await _check_fp32_add(dut, a, b, f"diff_{diff}")


@cocotb.test()
async def test_fp32_add_special(dut):
    specials = [0x00000000, 0x80000000, 0x7F800000, 0xFF800000, 0x7FC00000]
    for a in specials:
        for b in specials:
            await _check_fp32_add(dut, a, b, "special")
```

- [ ] **Step 2: 运行, 确认 FAIL**

```bash
cd test/cocotb_tests
make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=test_fp32_add_ties 2>&1 | tail -15
```

Expected: **FAIL** (现实现 G-only, tie 处理错).

- [ ] **Step 3: Commit**

```bash
git add test/cocotb_tests/test_fp16ops_rne.py
git commit -m "test(fp16ops): add failing bit-exact fp32_add tests (RNE + cancellation + subnormal)"
```

---

### Task 7: 实现新 fp32_add + fp32NormalizedToSubnormal 辅助

**Files:**
- Modify: `rtl/src/main/scala/pllu/Fp16Ops.scala` line 263-405

- [ ] **Step 1: 先加 `fp32NormalizedToSubnormal` 辅助函数**

按 spec v3 §"辅助函数" (line 290-323):
```scala
def fp32NormalizedToSubnormal(
    implicit_man: UInt,         // 24 bit, bit[23]=1
    final_exp: SInt,            // 10-bit signed, ∈ [-149, 0]
    sign: Bool,
    existing_sticky: Bool
): Bits = {
  val result = Bits(32 bits)
  val shift = (S(1, 10 bits) - final_exp).asUInt.resize(8)
  val safe_shift = Mux(shift > U(26, 8 bits), U(26, 5 bits), shift.resize(5))
  val sig_ext = implicit_man @@ U(0, 2 bits)   // 26 bit
  val shifted = (sig_ext |>> safe_shift).resize(26)
  val mask = ((U(1, 27 bits) |<< safe_shift) - U(1))(25 downto 0)
  val lost = (sig_ext & mask).orR

  val sub_man = shifted(24 downto 2).asUInt
  val sub_G = shifted(1)
  val sub_R = shifted(0)
  val sub_S = lost || existing_sticky

  val sub_round_up = sub_G && (sub_R || sub_S || sub_man(0))
  val sub_man_plus = sub_man.resize(24) + sub_round_up.asUInt.resize(24)
  val sub_carry = sub_man_plus(23)
  val out_exp = Mux(sub_carry, B(1, 8 bits), B(0, 8 bits))
  val out_man = Mux(sub_carry, U(0, 23 bits), sub_man_plus(22 downto 0))
  result := sign.asBits ## out_exp ## out_man.asBits
  result
}
```

- [ ] **Step 2: 先 Read 旧 fp32_add 提取特殊值分支**

```bash
sed -n '263,405p' rtl/src/main/scala/pllu/Fp16Ops.scala
```

保留 NaN/Inf/Zero/swap 逻辑不变, 从"对齐"阶段开始替换.

- [ ] **Step 3: Edit fp32_add 函数体**

新函数骨架 (按 spec v3 Module 2):
```scala
def fp32_add(a: Bits, b: Bits): Bits = {
  val result = Bits(32 bits)
  val a_sign = fp32_sign(a); val b_sign = fp32_sign(b)
  val a_exp  = fp32_exp(a);  val b_exp  = fp32_exp(b)
  val a_man  = fp32_man(a);  val b_man  = fp32_man(b)
  val a_is_zero = fp32_isZero(a); val b_is_zero = fp32_isZero(b)
  val a_is_inf  = fp32_isInf(a);  val b_is_inf  = fp32_isInf(b)
  val a_is_nan  = fp32_isNaN(a);  val b_is_nan  = fp32_isNaN(b)

  when (a_is_nan || b_is_nan) { result := B"32'h7FC00000" }
  .elsewhen (a_is_inf && b_is_inf) {
    when (a_sign =/= b_sign) { result := B"32'h7FC00000" }
    .otherwise               { result := a }
  }
  .elsewhen (a_is_inf)  { result := a }
  .elsewhen (b_is_inf)  { result := b }
  .elsewhen (a_is_zero && b_is_zero) { result := B(0, 32 bits) }
  .elsewhen (a_is_zero) { result := b }
  .elsewhen (b_is_zero) { result := a }
  .otherwise {
    // swap 使 large_exp >= small_exp
    val a_full = U(1, 1 bits) @@ a_man
    val b_full = U(1, 1 bits) @@ b_man
    val swap = (b_exp > a_exp) || ((b_exp === a_exp) && (b_full > a_full))
    val large_sign = Mux(swap, b_sign, a_sign)
    val small_sign = Mux(swap, a_sign, b_sign)
    val large_exp  = Mux(swap, b_exp,  a_exp)
    val small_exp  = Mux(swap, a_exp,  b_exp)
    val large_full = Mux(swap, b_full, a_full)
    val small_full = Mux(swap, a_full, b_full)
    val exp_diff   = (large_exp - small_exp).resize(8)

    // 对齐: 27-bit 扩展 + 独立 sticky_align
    val large_27 = large_full @@ U(0, 3 bits)
    val small_27_pre = small_full @@ U(0, 3 bits)
    val small_aligned = UInt(27 bits)
    val sticky_align  = Bool()
    when (exp_diff >= U(27, 8 bits)) {
      small_aligned := 0
      sticky_align  := small_27_pre.orR
    } .otherwise {
      small_aligned := small_27_pre |>> exp_diff.resize(5)
      val mask = ((U(1, 28 bits) |<< exp_diff.resize(5)) - U(1)).resize(27)
      sticky_align := (small_27_pre & mask).orR
    }
    val small_27 = small_aligned | sticky_align.asUInt.resize(27)

    // 加/减 (28 bit 防溢出)
    val eff_sub = (large_sign =/= small_sign)
    val man_sum = UInt(28 bits)
    when (eff_sub) { man_sum := large_27.resize(28) - small_27.resize(28) }
    .otherwise     { man_sum := large_27.resize(28) + small_27.resize(28) }
    val res_sign = large_sign

    when (man_sum === 0) { result := B(0, 32 bits) }
    .otherwise {
      // 归一化: 目标 MSB 在 bit[26]
      val man_sum_ext = man_sum.resize(48)
      val lz = clz48(man_sum_ext)
      val msb_pos = (U(47, 6 bits) - lz.resize(6))
      val normalized = UInt(28 bits)
      val sticky_shift = Bool()
      val res_exp_raw = SInt(10 bits)
      when (msb_pos > U(26, 6 bits)) {
        val shift_r = (msb_pos - U(26, 6 bits)).resize(5)
        normalized := man_sum |>> shift_r
        val mask_r = ((U(1, 28 bits) |<< shift_r) - U(1))
        sticky_shift := (man_sum & mask_r).orR
        res_exp_raw  := large_exp.resize(10).asSInt + shift_r.resize(10).asSInt
      } .elsewhen (msb_pos < U(26, 6 bits)) {
        val shift_l = (U(26, 6 bits) - msb_pos).resize(5)
        normalized := man_sum |<< shift_l
        sticky_shift := False
        res_exp_raw  := large_exp.resize(10).asSInt - shift_l.resize(10).asSInt
      } .otherwise {
        normalized := man_sum
        sticky_shift := False
        res_exp_raw  := large_exp.resize(10).asSInt
      }

      // RNE
      val result_man = normalized(25 downto 3).asUInt
      val G_bit = normalized(2)
      val R_bit = normalized(1)
      val S_bit = normalized(0) || sticky_align || sticky_shift
      val round_up = G_bit && (R_bit || S_bit || result_man(0))
      val man_plus = result_man.resize(24) + round_up.asUInt.resize(24)
      val man_carry = man_plus(23)
      val final_exp = res_exp_raw + man_carry.asUInt.resize(10).asSInt
      val final_man = Mux(man_carry, U(0, 23 bits), man_plus(22 downto 0))

      when (final_exp >= S(255, 10 bits)) { result := res_sign ## B"8'hFF" ## B(0, 23 bits) }
      .elsewhen (final_exp >= S(1, 10 bits)) { result := res_sign ## final_exp(7 downto 0).asBits ## final_man.asBits }
      .elsewhen (final_exp >= S(-149, 10 bits)) {
        result := fp32NormalizedToSubnormal(U(1, 1 bits) @@ final_man, final_exp, res_sign,
                                            sticky_align || sticky_shift)
      }
      .otherwise { result := res_sign ## B(0, 31 bits) }
    }
  }
  result
}
```

**实施风险 + 决策点**:
- **主方案**: sticky OR-注入到 small_27[0], 减法无额外 borrow (spec v3 line 215). 手算 tie (`a=1.0, b=2^-24`) 已验证, 大概率足够.
- **fallback (显式 borrow)**: 若 tie 测试有 > 10% FAIL 率或任一 cancellation vector FAIL, 切换. 修改为:
  ```scala
  val borrow = sticky_align.asUInt.resize(28)
  when (eff_sub) { man_sum := large_27.resize(28) - small_aligned.resize(28) - borrow }
  ```
  (注意: 用 `small_aligned` 而非 `small_27`, 因后者已注入 sticky.)
- **决策触发**: Task 7 Step 4 测试后, 若 `test_fp32_add_ties` PASS 率 < 90%, 或 `test_fp32_add_cancellation` 任一 FAIL → 切 fallback.

- Step 4: 归一化 (含 sticky_shift), clz48
- Step 5: RNE, `S_bit = normalized[0] || sticky_align || sticky_shift`
- Step 6: 输出合成, subnormal 路径调 `fp32NormalizedToSubnormal(U(1) @@ final_man, final_exp, res_sign, sticky_align || sticky_shift)`

- [ ] **Step 3: 重新生成 Verilog**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5
```

- [ ] **Step 4: 运行 fp32_add 所有测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
for tc in test_fp32_add_random_normal test_fp32_add_random_subnormal test_fp32_add_ties test_fp32_add_cancellation test_fp32_add_exp_diff_boundary test_fp32_add_special; do
  make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=$tc 2>&1 | grep -E "TESTS|FAIL" | tail -3
done
```

Expected: 全 pass. 若 FAIL:
- 记录第一个失败样本 `(a, b, RTL, ref)`
- 在 Python 侧独立手算 G/R/S, 找偏差
- 若是 borrow 语义问题, 改为显式 borrow: `man_sum = large - small_aligned - sticky_align.asUInt.resize(28)`
- 重跑

- [ ] **Step 5: fp32_sub 自动回归**

```python
# 在 test_fp16ops_rne.py 加:
@cocotb.test()
async def test_fp32_sub_random(dut):
    rng = random.Random(0x50B0001)
    for _ in range(2000):
        a = random_normal_fp32(rng)
        b = random_normal_fp32(rng)
        dut.io_a32.value = a
        dut.io_b32.value = b
        await Timer(1, unit='ns')
        rtl = int(dut.io_sub32.value)
        exp_f = np.float32(bits_to_fp32(a)) - np.float32(bits_to_fp32(b))
        exp = CANONICAL_QNAN_FP32 if np.isnan(exp_f) else fp32_to_bits(float(exp_f))
        if is_fp32_nan(exp):
            assert is_fp32_nan(rtl)
        else:
            assert rtl == exp, f"sub a={a:#x} b={b:#x}: RTL={rtl:#x} ref={exp:#x}"
```

运行: `make ... TESTCASE=test_fp32_sub_random` → expect PASS.

- [ ] **Step 6: Commit**

```bash
git add rtl/src/main/scala/pllu/Fp16Ops.scala test/cocotb_tests/test_fp16ops_rne.py rtl/gen/Fp16OpsTestHarness.v
git commit -m "$(cat <<'EOF'
rtl(fp16ops): rewrite fp32_add with IEEE 754 RNE + subnormal support

- sticky_align 独立追踪 + 注入 small_27[0], 正确处理 cancellation
- fp32NormalizedToSubnormal 辅助函数统一 subnormal 输出
- 去 final_exp <= 0 的无脑 FTZ, 支持 fp32 subnormal

cocotb bit-exact vs numpy: 5000 random + 500 subnormal + 460 ties + 
cancellation + exp_diff 边界 + special 全 pass.
fp32_sub 自动通过 (基于 fp32_add).

RT-FULL-15 Phase 4.
EOF
)"
```

---

## Chunk 4: 重写 fp32_mul

### Task 8: 写 fp32_mul 失败测试

**Files:**
- Modify: `test/cocotb_tests/test_fp16ops_rne.py`

- [ ] **Step 1: 加 fp32_mul bit-exact 测试**

```python
from test.cocotb_tests.test_fp16ops_helpers import tie_vectors_fp32_mul


def _expected_fp32_mul(a: int, b: int) -> int:
    result = np.float32(bits_to_fp32(a)) * np.float32(bits_to_fp32(b))
    if np.isnan(result):
        return CANONICAL_QNAN_FP32
    return fp32_to_bits(float(result))


async def _check_fp32_mul(dut, a: int, b: int, label: str = ""):
    dut.io_a32.value = a
    dut.io_b32.value = b
    dut.io_a16.value = 0
    dut.io_b16.value = 0
    await Timer(1, unit='ns')
    rtl = int(dut.io_prod32.value)
    exp = _expected_fp32_mul(a, b)
    if is_fp32_nan(exp):
        assert is_fp32_nan(rtl), f"{label} a={a:#x} b={b:#x}: expected NaN, got {rtl:#x}"
    else:
        assert rtl == exp, f"{label} a={a:#x} b={b:#x}: RTL={rtl:#x} ref={exp:#x}"


@cocotb.test()
async def test_fp32_mul_random_normal(dut):
    rng = random.Random(0xEA100001)
    for _ in range(5000):
        a = random_normal_fp32(rng)
        b = random_normal_fp32(rng)
        await _check_fp32_mul(dut, a, b, "rand")


@cocotb.test()
async def test_fp32_mul_random_subnormal(dut):
    rng = random.Random(0xEA100002)
    for _ in range(500):
        a = random_subnormal_fp32(rng)
        b = random_subnormal_fp32(rng)
        await _check_fp32_mul(dut, a, b, "rand_sub")


@cocotb.test()
async def test_fp32_mul_ties(dut):
    for (a, b) in tie_vectors_fp32_mul():
        await _check_fp32_mul(dut, a, b, "tie")


@cocotb.test()
async def test_fp32_mul_subnormal_output(dut):
    """构造 a*b 产出 subnormal (final_exp ∈ [-149, 0])."""
    rng = random.Random(0xEA100003)
    for _ in range(500):
        # 选小指数确保乘积下溢到 subnormal
        exp_a = rng.randint(1, 50)
        exp_b = rng.randint(1, 50)
        if exp_a + exp_b >= 127:  # 确保 final_exp 可能 <= 0
            continue
        a = make_fp32(0, exp_a, rng.randint(0, 0x7FFFFF))
        b = make_fp32(0, exp_b, rng.randint(0, 0x7FFFFF))
        await _check_fp32_mul(dut, a, b, "sub_out")


@cocotb.test()
async def test_fp32_mul_special(dut):
    specials = [0x00000000, 0x80000000, 0x7F800000, 0xFF800000, 0x7FC00000,
                0x3F800000, 0xBF800000]  # 加 ±1.0
    for a in specials:
        for b in specials:
            await _check_fp32_mul(dut, a, b, "special")
```

- [ ] **Step 2: 运行, 确认 FAIL**

```bash
make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=test_fp32_mul_ties 2>&1 | tail -15
```

Expected: **FAIL** (G-only rounding).

- [ ] **Step 3: Commit**

```bash
git add test/cocotb_tests/test_fp16ops_rne.py
git commit -m "test(fp16ops): add failing bit-exact fp32_mul tests"
```

---

### Task 9: 实现新 fp32_mul

**Files:**
- Modify: `rtl/src/main/scala/pllu/Fp16Ops.scala` line 506+

- [ ] **Step 1a: Read 旧 fp32_mul 特殊值分支**

```bash
sed -n '506,560p' rtl/src/main/scala/pllu/Fp16Ops.scala
```

保留 NaN/Inf/Zero 分支.

- [ ] **Step 1b: Edit fp32_mul 函数体 (非特殊值部分)**

新骨架:
```scala
def fp32_mul(a: Bits, b: Bits): Bits = {
  val result = Bits(32 bits)
  // ...(NaN/Inf/Zero 分支保持不变, 从旧实现复制)...
  .otherwise {
    val a_sign = fp32_sign(a); val b_sign = fp32_sign(b)
    val a_exp  = fp32_exp(a);  val b_exp  = fp32_exp(b)
    val a_man  = fp32_man(a);  val b_man  = fp32_man(b)

    val a_full = U(1, 1 bits) @@ a_man
    val b_full = U(1, 1 bits) @@ b_man
    val product = a_full * b_full                // 48 bit
    val res_sign = a_sign ^ b_sign
    val res_exp_raw = a_exp.asSInt.resize(10) + b_exp.asSInt.resize(10) - S(127, 10 bits)

    // 归一化
    val prod_msb = product(47)
    val prod_norm = Mux(prod_msb, product, (product |<< 1)(47 downto 0))
    val final_exp_raw = res_exp_raw + prod_msb.asUInt.resize(10).asSInt

    // RNE
    val result_man = prod_norm(46 downto 24).asUInt
    val G_bit = prod_norm(23)
    val R_bit = prod_norm(22)
    val S_bit = prod_norm(21 downto 0).orR
    val round_up = G_bit && (R_bit || S_bit || result_man(0))
    val man_plus = result_man.resize(24) + round_up.asUInt.resize(24)
    val man_carry = man_plus(23)
    val final_exp = final_exp_raw + man_carry.asUInt.resize(10).asSInt
    val final_man = Mux(man_carry, U(0, 23 bits), man_plus(22 downto 0))

    when (final_exp >= S(255, 10 bits))    { result := res_sign ## B"8'hFF" ## B(0, 23 bits) }
    .elsewhen (final_exp >= S(1, 10 bits)) { result := res_sign ## final_exp(7 downto 0).asBits ## final_man.asBits }
    .elsewhen (final_exp >= S(-149, 10 bits)) {
      result := fp32NormalizedToSubnormal(U(1, 1 bits) @@ final_man, final_exp, res_sign, False)
    }
    .otherwise                             { result := res_sign ## B(0, 31 bits) }
  }
  result
}
```

- [ ] **Step 2: 重新生成 Verilog**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5
```

- [ ] **Step 3: 运行 fp32_mul 所有测试**

```bash
cd test/cocotb_tests
for tc in test_fp32_mul_random_normal test_fp32_mul_random_subnormal test_fp32_mul_ties test_fp32_mul_subnormal_output test_fp32_mul_special; do
  make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=$tc 2>&1 | grep -E "TESTS|FAIL" | tail -3
done
```

Expected: 全 pass.

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/Fp16Ops.scala rtl/gen/Fp16OpsTestHarness.v
git commit -m "rtl(fp16ops): rewrite fp32_mul with IEEE 754 RNE + subnormal output

5000 random + 500 subnormal in + 100+ ties + 500 subnormal out + special 全 pass.
RT-FULL-15 Phase 4."
```

---

## Chunk 5: fp16 路径 + 回归

### Task 10: fp16_add/fp16_mul 交叉验证

**Files:**
- Modify: `test/cocotb_tests/test_fp16ops_rne.py`

- [ ] **Step 1: 加 fp16 测试**

```python
@cocotb.test()
async def test_fp16_add_random(dut):
    rng = random.Random(0xF1600001)
    for _ in range(3000):
        a16 = rng.randint(0, 0xFFFF)
        b16 = rng.randint(0, 0xFFFF)
        dut.io_a32.value = 0
        dut.io_b32.value = 0
        dut.io_a16.value = a16
        dut.io_b16.value = b16
        await Timer(1, unit='ns')
        rtl = int(dut.io_sum16.value)
        a_f = np.float16(bits_to_fp16(a16))
        b_f = np.float16(bits_to_fp16(b16))
        result = a_f + b_f
        if np.isnan(result):
            assert is_fp16_nan(rtl), f"fp16_add a={a16:#x} b={b16:#x} → NaN, got {rtl:#x}"
        else:
            exp = fp16_to_bits(result)
            assert rtl == exp, f"fp16_add a={a16:#x} b={b16:#x}: RTL={rtl:#x} ref={exp:#x}"


@cocotb.test()
async def test_fp16_mul_random(dut):
    rng = random.Random(0xF1600002)
    for _ in range(3000):
        a16 = rng.randint(0, 0xFFFF)
        b16 = rng.randint(0, 0xFFFF)
        dut.io_a32.value = 0
        dut.io_b32.value = 0
        dut.io_a16.value = a16
        dut.io_b16.value = b16
        await Timer(1, unit='ns')
        rtl = int(dut.io_prod16.value)
        a_f = np.float16(bits_to_fp16(a16))
        b_f = np.float16(bits_to_fp16(b16))
        result = a_f * b_f
        if np.isnan(result):
            assert is_fp16_nan(rtl)
        else:
            exp = fp16_to_bits(result)
            assert rtl == exp, f"fp16_mul a={a16:#x} b={b16:#x}: RTL={rtl:#x} ref={exp:#x}"
```

- [ ] **Step 2: 运行**

```bash
cd test/cocotb_tests
for tc in test_fp16_add_random test_fp16_mul_random; do
  make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=$tc 2>&1 | grep -E "TESTS|FAIL" | tail -3
done
```

Expected: PASS (fp16 路径通过 fp32_* 自动受益).

若 FAIL: fp16 路径可能触发 fp32_to_fp16 在特殊输入上的 corner case, 对应修 Module 1.

- [ ] **Step 3: Commit**

```bash
git add test/cocotb_tests/test_fp16ops_rne.py
git commit -m "test(fp16ops): add fp16_add/fp16_mul random bit-exact via fp32 path"
```

---

### Task 11: 回归跑全量 Fp16Ops 测试 + 统计

- [ ] **Step 1: 跑所有 Fp16Ops cocotb 测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
ALL_TESTS="test_smoke_fp32_add_one_plus_one
test_fp32_to_fp16_random_normal test_fp32_to_fp16_random_subnormal test_fp32_to_fp16_ties test_fp32_to_fp16_boundary test_fp32_to_fp16_special
test_fp32_add_random_normal test_fp32_add_random_subnormal test_fp32_add_ties test_fp32_add_cancellation test_fp32_add_exp_diff_boundary test_fp32_add_special
test_fp32_sub_random
test_fp32_mul_random_normal test_fp32_mul_random_subnormal test_fp32_mul_ties test_fp32_mul_subnormal_output test_fp32_mul_special
test_fp16_add_random test_fp16_mul_random"

PASS=0; FAIL=0
for tc in $ALL_TESTS; do
  out=$(make SIM=verilator TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=$tc 2>&1 | grep -E "TESTS=")
  if echo "$out" | grep -q "PASS=1"; then
    PASS=$((PASS+1))
  else
    FAIL=$((FAIL+1))
    echo "FAIL: $tc — $out"
  fi
done
echo "Total: PASS=$PASS FAIL=$FAIL"
```

Expected: `PASS=20 FAIL=0`.

- [ ] **Step 2: Icarus 交叉验证**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
for tc in test_fp32_to_fp16_ties test_fp32_add_ties test_fp32_mul_ties; do
  make SIM=icarus TOPLEVEL=Fp16OpsTestHarness MODULE=test_fp16ops_rne TESTCASE=$tc 2>&1 | grep -E "TESTS|FAIL" | tail -5
done
```

Expected: 3 个 PASS. Icarus 和 Verilator 一致.

若 Icarus FAIL 但 Verilator PASS: 说明 Verilog 有仿真器相关 UB (未初始化, X-propagation). 查看 RTL 生成.

---

### Task 12: 下游模块 cocotb 回归

- [ ] **Step 1: 跑受影响模块**

ReduceUnit, VecAlu, LutUnit, MacArrayV2 都用 `Fp16Ops.fp32_*`. 使用显式 `(TOPLEVEL, MODULE)` 映射避免 sed 陷阱:

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
# 先确认实际测试文件存在:
ls test_reduce_unit.py test_vec_alu.py test_lut_unit.py test_mac_array_v2.py 2>&1 | head
```

若某些文件名不同 (例如 `test_vec.py` 而非 `test_vec_alu.py`), 调整下列 pairs:

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
declare -a PAIRS=(
  "ReduceUnit:test_reduce_unit"
  "ReduceUnit:test_reduce_unit_extended"
  "VecAlu:test_vec_alu"
  "VecAlu:test_vec_alu_extended"
  "VecAlu:test_vec_alu_fp32"
  "VecAlu:test_vec_alu_fp32_extended"
  "LutUnit:test_lut_unit"
  "LutUnit:test_lut_unit_extended"
  "LutUnit:test_lut_unit_fp32"
  "LutUnit:test_lut_unit_fp32_extended"
  "MacArrayV2:test_mac_array"
  "MacArrayV2:test_mac_array_extended"
)
FAIL_COUNT=0
for pair in "${PAIRS[@]}"; do
  toplevel="${pair%%:*}"
  module="${pair##*:}"
  for sim in verilator icarus; do
    out=$(make SIM=$sim TOPLEVEL=$toplevel MODULE=$module 2>&1 | grep -E "TESTS=")
    echo "$toplevel/$module $sim: $out"
    echo "$out" | grep -q "FAIL=0" || FAIL_COUNT=$((FAIL_COUNT+1))
  done
done
echo "Total FAIL: $FAIL_COUNT"
```

Expected: 每个 `TESTS=N PASS=N FAIL=0`, `FAIL_COUNT=0`.

**注**: MacArrayV2 的 test 实际在 `test_mac_array.py` / `test_mac_array_extended.py` (不是 `test_mac_array_v2.py`, RTL `TOPLEVEL=MacArrayV2` 对应 `gen/MacArrayV2.v`).

**若 golden 更新**: 每个 FAIL 的 test case 单独审查:
1. 提取 RTL 输入
2. 用 numpy 算参考 (RNE)
3. 对比旧 RTL 输出 vs 新 RTL 输出 vs numpy
4. 若新 RTL = numpy 且旧 RTL 偏离 numpy → RTL 变得更对, 更新 golden 到新值
5. 若新 RTL != numpy 且旧 RTL = numpy → 新实现有 bug, 回到对应 Chunk

每个 golden 更新在 commit message 和 `devlog/findings/step82-*.md` 留证据:
```
# 更新 ReduceUnit test_reduce_sum_fp32 golden:
# input: [0x3200, 0x3400, 0x3800] (fp16)
# old RTL: 0x3B00  (round-half-up)
# new RTL: 0x3B01  (RNE, match numpy)
# numpy: np.float16(np.float32([0.125, 0.25, 0.5]).sum()) = 0x3B01 ✓
```

**硬约束**: cocotb golden 更新 ≤ 5 个. 若超过 5 个:
- STOP, 不继续 Task 13.
- 回到 `superpowers:systematic-debugging` skill 重新排查 RNE 实现; 大概率是 Task 5/7/9 某个函数仍有 subtle bug.
- 重跑 Chunk 2-4 单元测试, 逐个函数定位.

- [ ] **Step 2: 若有 golden 更新, commit 对应 fix**

```bash
git add test/cocotb_tests/test_<module>.py
git commit -m "test(<module>): update golden for RNE (see devlog step82)"
```

---

### Task 13: Python sim 回归

- [ ] **Step 1: 跑 Python sim 全量**

```bash
cd /root/gaojian/working/pllu-chip
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/ -v --tb=short 2>&1 | tail -30
```

Expected: `1793+ passed, 40 skipped` (允许 ≤ 2 golden 更新).

- [ ] **Step 2: 若 FAIL, 审查每个失败**

每个失败测试: 确认是 fp16_add/fp16_mul 相关且新 RTL = numpy (参考 Task 12). 更新 Python 侧 golden 并留证据.

**硬约束**: Python sim golden 更新 ≤ 2 个. 若超过 2 个:
- STOP.
- 检查 Python sim 是否有自己的 fp emulation (spec 已确认无, 但 defensive check): `grep -rE "def fp32|def fp16" sim/`.
- 若 Python sim 基于 numpy 而 >2 个 FAIL, 说明 RTL 实现仍有 bug, 回 Task 5/7/9 定位.

- [ ] **Step 3: Commit (如有 golden 更新)**

```bash
git add sim/test/<file>.py
git commit -m "test(sim): update golden for RNE compliance (see devlog step82)"
```

---

## Chunk 6: fullsim 验证 + 收尾

### Task 14: fullsim layer 0 验证

- [ ] **Step 1: 重新生成 Python sim ref npz**

先确认 script CLI + 编译目录是否可复用:
```bash
cd /root/gaojian/working/pllu-chip
unset PYTHONPATH && source compiler/.venv311/bin/activate
python scripts/dump_python_sim_q_mac.py --help 2>&1 | head -20
ls /tmp/q_mac_ref_bpt3q8mx/compiled/model.pllu 2>/dev/null && echo "REUSE" || echo "REBUILD"
```

若 `REUSE`: 直接跑
```bash
python scripts/dump_python_sim_q_mac.py --compiled-dir /tmp/q_mac_ref_bpt3q8mx/compiled --out /tmp/q_mac_ref.npz 2>&1 | tail -10
```

若 `REBUILD`: 先编译 pythia-70m, 再跑 (去掉 `--compiled-dir`):
```bash
python scripts/dump_python_sim_q_mac.py --out /tmp/q_mac_ref.npz 2>&1 | tail -10
```
(脚本内部会自动创建 tmp 目录编译模型.)

- [ ] **Step 2: 跑 cocotb fullsim 1 layer**

```bash
cd test/cocotb_tests
FULLSIM_MAX_LAYERS=1 PRE_Q_REF_NPZ=/tmp/q_mac_ref.npz \
  make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl TESTCASE=test_pythia_70m_single_token \
  2>&1 > /tmp/fullsim_l0_phase4.log
```

(预计 ~15 min 含 verilator 重编译.)

- [ ] **Step 3: 验证关键指标**

```bash
grep -E "pc=144|pc=1219|packed_scalar|L2\[64|hidden" /tmp/fullsim_l0_phase4.log | head -30
```

Expected:
- `pc=144 ... R11=1517` (从 1441 修复到 1517, bit-exact match ref)
- `L1[packed_scalar 64 lanes] diff=0/64` (或极少 diff, 由 fp16 subnormal 量化底噪决定)
- `hidden_state max_diff` 显著下降 (从 5.34 → 期望 < 0.1)

- [ ] **Step 4: 记录数据到 findings**

---

### Task 15: 写 findings + 更新 PROGRESS

- [ ] **Step 1: 建 findings**

```bash
cat > devlog/findings/step82-fp32-rne-fix.md <<'EOF'
# Step 82: RT-FULL-15 Phase 4 — Fp16Ops IEEE 754 RNE 修复

## 目标
按 Phase 3 定位根因, 重写 Fp16Ops.fp32_to_fp16 / fp32_add / fp32_mul 为 IEEE 754 RNE.

## 实施
见 spec `docs/superpowers/specs/2026-04-17-fp32-rne-rounding-design.md` v3.

## 单元测试 (cocotb vs numpy bit-exact)
...(填 Chunk 2-5 数据)...

## 下游回归
- ReduceUnit/VecAlu/LutUnit/MacArrayV2 cocotb: pass N/N
- Python sim: 1795 / 1793+ pass
- Golden 更新: N 个, 每个留证据 (略)

## fullsim layer 0 验证
- pc=144 R11: 1441 → 1517 ✓
- pc=1219 packed L1: 45/64 diff → 0/64 diff ✓
- hidden max_diff: 5.34 → <VALUE> ✓

## 问题分级
RT-FULL-15 从 P1 → 关闭.
EOF
```

填入实际数据.

- [ ] **Step 2: 更新 PROGRESS.md**

把 RT-FULL-15 从 "活跃 P1" 移到 "已完成":

```
### P1 — 当前阻塞

(移除 RT-FULL-15 条目)

## 已完成

- **Step 82: RT-FULL-15 Phase 4** — ...(简洁描述)...
- **Step 81: ...(保持)**
```

- [ ] **Step 3: Commit**

```bash
git add devlog/findings/step82-fp32-rne-fix.md PROGRESS.md
git commit -m "docs(rt-full-15): Phase 4 完成 — Fp16Ops RNE 修复 + fullsim 验证"
```

---

### Task 16: 最终回归确认

- [ ] **Step 1: 跑 Python sim + 选代 cocotb**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/ -v --tb=short 2>&1 | tail -3
```

Expected: `1793+ passed`.

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
# 关键 6 个 cocotb 模块 × 2 仿真器, 用显式 PAIRS 避免 sed 陷阱
declare -a FINAL_PAIRS=(
  "ReduceUnit:test_reduce_unit"
  "VecAlu:test_vec_alu"
  "LutUnit:test_lut_unit"
  "MacArrayV2:test_mac_array"
  "PlluUnit:test_pllu_unit"
  "Fp16OpsTestHarness:test_fp16ops_rne"
)
FAIL_COUNT=0
for pair in "${FINAL_PAIRS[@]}"; do
  toplevel="${pair%%:*}"
  module="${pair##*:}"
  for sim in verilator icarus; do
    out=$(make SIM=$sim TOPLEVEL=$toplevel MODULE=$module 2>&1 | grep -E "TESTS=")
    echo "$toplevel/$module $sim: $out"
    echo "$out" | grep -q "FAIL=0" || FAIL_COUNT=$((FAIL_COUNT+1))
  done
done
echo "Final FAIL: $FAIL_COUNT"
```

Expected: `Final FAIL: 0`.

- [ ] **Step 2: Git push**

```bash
cd /root/gaojian/working/pllu-chip
git log --oneline origin/master..HEAD
git push origin master
```

---

## 总结

**预计工时**: 每个 Chunk 30-60 min (TDD + 调试). 总 4-8 小时.

**关键风险点**:
1. Task 7 fp32_add 的 sticky 注入 vs 显式 borrow — 若 tie 测试 FAIL, 切到显式 borrow.
2. Task 12 Golden 更新数量 — 若 > 5 个需回审 RNE 实现.
3. Task 14 fullsim 若 max_diff 仍 > 0.1 — 说明还有未定位的 bug (非 fp16 量化底噪).

**回滚策略**: 每 Task 独立 commit. 若某 Task 测试持续 FAIL 无法定位, `git reset --hard HEAD~1` 回到上一 Task 状态, 重新审视 spec.
