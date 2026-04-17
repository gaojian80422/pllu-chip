# FP32 算子 IEEE 754 RNE 舍入修复设计

**日期**: 2026-04-17  
**作者**: Claude (RT-FULL-15 Phase 4)  
**相关**: Step 79-81 (Phase 1-3 调查), `devlog/findings/step81-rt-full-15-phase3-findings.md`  
**Revision**: v3 (应用 2 轮 spec-review, 修正位宽/边界/sticky 对齐)

## 背景

`rtl/src/main/scala/pllu/Fp16Ops.scala` 自研 FP32 原语在 pythia-70m fullsim 暴露 5% 精度损失。Phase 3 定位根因:

1. **`fp32_to_fp16` 过早 FTZ**: fp32 biased exponent e=102 (值 ∈ [2^-25, 2^-24)) 直接 flush 到 0; 正确应在 sig24 顶位作 guard, 通过 RNE 正确 round 到 fp16 subnormal bit 1.
2. **所有 FP32 算子缺 sticky bit**: 仅用 guard bit 做 round-half-up, 未实现 IEEE 754 RNE.
3. **`fp32_add` 对 subnormal 结果 FTZ**: `final_exp <= 0` 直接归零, 应支持 fp32 subnormal 输出.

实测影响: fullsim layer 0 pllu0 正常, 其余 45/64 PLLU 丢 1-2 ulp, global sum ratio=0.9499, hidden max_diff=5.34.

## 目标

1. `Fp16Ops.fp32_to_fp16` / `fp32_add` / `fp32_mul` 符合 IEEE 754 binary32/binary16 RNE 语义, bit-exact 等于 numpy.
2. fullsim layer 0: pc=144 R11 → 1517, hidden max_diff 从 5.34 显著下降.
3. 回归影响可控 (golden 更新 ≤ 2 Python, ≤ 5 cocotb, 每项留证据).

## 非目标

- 不修 `fp16_add`/`fp16_mul`/`fp16_to_fp32` 架构 (但纳入 bit-exact 测试)
- 不引入外部 Verilog IP
- 不改变算子延迟 (保持组合逻辑)

---

## IEEE 754 RNE 基础

对待舍入结果位布局 `[result_bits | G | R | S]`:
- **G**: 结果 LSB 下一位
- **R**: 再下一位
- **S**: 剩余所有低位 OR

**RNE 进位**: `round_up = G && (R || S || result_LSB)`. 精确 tie (G=1, R=0, S=0) 仅在 LSB=1 进位 → round-to-even.

---

## 模块 1: `fp32_to_fp16` 重写

### 路径分段

根据 `fp16_exp_raw = e - 112` (6-bit signed) 四段:

| fp16_exp_raw | 路径 | 输出 |
|---|---|---|
| ≥ 31 | overflow | Inf |
| [1, 30] | normal | `sig24[22:13]` = mantissa, `sig24[12]`=G, `sig24[11]`=R, `sig24[10:0].orR`=S |
| [-14, 0] | subnormal (统一) | 见下 |
| ≤ -15 | 保险丝 underflow | mantissa=0, G=0, R=0, S=sig24.orR |

**关键修正 (v3)**: 取消 v2 的 "fp16_exp_raw ≤ -11 deep underflow" 特例. 只要 fp16_exp_raw ∈ [-14, 0] 都走统一 subnormal path; 通过变宽 shift 自然处理边界.  
当 fp16_exp_raw = -15 即 fp32 biased exp = 97, 值 < 2^-30, 远低于 fp16 最小 subnormal (= 2^-24); 这时 G 位也全是 0, RNE 输出 0. 为降低 barrel shifter 位宽, -15 以下直接保险丝归零.

### Subnormal path 位图 (统一处理 fp16_exp_raw ∈ [-14, 0])

**核心 shift 量**:
```
shift = 14 - fp16_exp_raw      (range: [14, 28])
```

对 `sig24` 右移 shift 位 (含填 0). sig24 本身 24-bit, 隐含 1 在 bit[23]. 右移 shift 位后:
- **mantissa**: 输出位置 = sig24 在 bit[shift+9 .. shift] 区 (10 位)
- **G**: sig24[shift - 1]
- **R**: sig24[shift - 2]
- **S**: OR of sig24[shift - 3 .. 0]

当 shift > 24, `sig24[shift-1]` 是越界位 (= 0). shift = 25 时 G=0, R=sig24[23]=implicit 1=1, S=sig24[22:0].orR. RNE: `0 && (...)` = 0 → result 0. ✓

### Scala 实现 (参考, 最终由实施者调整)

```scala
// 共享变量
val fp16_exp_raw = (e.asSInt - S(112, 10 bits)).resize(10)  // 10-bit signed

val overflow   = fp16_exp_raw >= S(31, 10 bits)
val normal     = fp16_exp_raw >= S(1, 10 bits) && !overflow
val subnormal  = fp16_exp_raw <= S(0, 10 bits) && fp16_exp_raw >= S(-14, 10 bits)
val tiny       = fp16_exp_raw < S(-14, 10 bits)   // 保险丝 underflow

// --- normal path ---
val norm_man = sig24(22 downto 13).asUInt       // 10 bit
val norm_G   = sig24(12)
val norm_R   = sig24(11)
val norm_S   = sig24(10 downto 0).orR
val norm_exp = fp16_exp_raw(4 downto 0).asBits  // 5-bit normal exp

// --- subnormal path (fp16_exp_raw ∈ [-14, 0]) ---
// shift ∈ [14, 28]. 用 5-bit unsigned 即可覆盖.
val shift = (S(14, 6 bits) - fp16_exp_raw).asUInt.resize(5)  // [14, 28]

// 把 sig24 扩到 32-bit (高位填 0) 避免越界访问后自动为 0
val sig32 = U(0, 8 bits) @@ sig24               // 32 bit, sig24 在 [23:0]

// 右移 (shift - 2) 位 — 让 G/R 对齐到 bit[1:0], mantissa 在 bit[11:2]
// 若 shift < 2 不会发生 (subnormal 下 shift ≥ 14), 无需边界
val eff_shift = (shift - U(2, 5 bits)).resize(5)  // [12, 26]
val shifted = sig32 |>> eff_shift                 // 32 bit

val sub_man = shifted(11 downto 2).asUInt        // 10 bit
val sub_G   = shifted(1)
val sub_R   = shifted(0)
// sticky = OR of bits below R, 即 sig32 的低 eff_shift 位 (被 shift 丢弃)
val mask_low = ((U(1, 32 bits) |<< eff_shift) - U(1))(31 downto 0)
val sub_S   = (sig32 & mask_low).orR

// --- 多路 Mux 选择 G/R/S ---
val resultMan = UInt(10 bits)
val G, R, S   = Bool()
val resultExp = SInt(10 bits)

when (normal) {
  resultMan := norm_man;  G := norm_G;  R := norm_R;  S := norm_S
  resultExp := fp16_exp_raw
} .elsewhen (subnormal) {
  resultMan := sub_man;   G := sub_G;   R := sub_R;   S := sub_S
  resultExp := S(0, 10 bits)   // subnormal exp = 0
} .elsewhen (overflow) {
  resultMan := 0;         G := False;   R := False;   S := False
  resultExp := S(31, 10 bits)
} .otherwise { // tiny
  resultMan := 0;         G := False;   R := False;   S := sig24.orR
  resultExp := S(0, 10 bits)
}

// --- 统一 RNE ---
val round_up  = G && (R || S || resultMan(0))
val man_plus  = resultMan.resize(11) + round_up.asUInt.resize(11)
val man_carry = man_plus(10)
val final_exp = resultExp + man_carry.asUInt.resize(10).asSInt
val final_man = Mux(man_carry, U(0, 10 bits), man_plus(9 downto 0))

// --- 输出合成 (含 round-overflow, subnormal→normal carry) ---
when (fp32_isNaN(a))   { result := B"16'h7E00" }
.elsewhen (fp32_isInf(a)) { result := s ## B"5'b11111" ## B"10'b0" }
.elsewhen (fp32_isZero(a)) { result := s ## B(0, 15 bits) }
.elsewhen (final_exp >= S(31)) { result := s ## B"5'b11111" ## B"10'b0" }    // Inf
.elsewhen (final_exp === S(0)) { result := s ## B(0, 5 bits) ## final_man.asBits }  // subnormal 或 ±0
.elsewhen (final_exp > S(0))   { result := s ## final_exp(4 downto 0).asBits ## final_man.asBits }  // normal
.otherwise                     { result := s ## B(0, 15 bits) }              // 保险丝 underflow
```

### 正确性验证 (手算)

| 输入 fp32 | e | fp16_exp_raw | shift | 期望 | 验算 |
|---|---|---|---|---|---|
| 2^-25 精确 (0x33000000) | 102 | -10 | 24 | 0 (tie-to-even) | eff_shift=22; sig32>>22: bit[1]=sig24[23]=1, bit[0]=sig24[22]=0. G=1, R=0, S=sig24[21:0].orR=0, LSB=0. round_up=0. ✓ |
| 1.5×2^-25 (0x33400000) | 102 | -10 | 24 | fp16 bit 1 | eff_shift=22; bit[1]=sig24[23]=1, bit[0]=sig24[22]=1. G=1, R=1. round_up=1. final_man=1. ✓ |
| 2^-26 (0x32800000) | 101 | -11 | 25 | 0 | eff_shift=23; sig32>>23: bit[1]=sig24[24]=0 (越界), bit[0]=sig24[23]=1. G=0, R=1. round_up=0. ✓ |
| 2^-14 (0x38800000, fp16 最小 normal) | 113 | 1 | — | fp16 exp=1 mant=0 | 走 normal path, norm_man=sig24[22:13]=0. resultExp=1. ✓ |
| fp16_exp_raw=30 mant=全1 round_up | — | 30 | — | Inf | man_carry=1, final_exp=31 → overflow 分支. ✓ |

---

## 模块 2: `fp32_add` 重写

### 关键架构决策 (v3 修正 P0-C)

sticky_align 不再 OR-inject 到 small_aligned 最低位 (会在 cancellation 左移时丢权重). 改为:

**扩展操作数到 27-bit 并在最低位保留 "sticky 标记":**
- large_27 = large_full ## 000 (27 bit, GRS 槽位全 0)
- small_27 = (small_full ## 000) >> exp_diff 的 27-bit 结果, 然后**最低位 OR sticky_from_align**

这个注入使得 small_27 数值上严格 ≥ truncated small, 至多差 1 ulp of bit[0]. 对加法/减法的影响都在 bit[0] 下方, 归一化后进入最终 RNE 的 S 位, 正好是 IEEE 754 要求的语义.

### Step 1: 特殊值 (保持)

NaN → canonical qNaN `0x7FC00000`. Inf+Inf 同号→Inf, 反号→qNaN. ±0 等 IEEE 规则.

### Step 2: swap + 对齐 (27-bit + sticky)

```scala
// swap 使 large_exp >= small_exp (同 v2)
val a_full = U(1) @@ a_man  // 24 bit
val b_full = U(1) @@ b_man
val swap = (b_exp > a_exp) || (b_exp === a_exp && b_full > a_full)
val large_sign = Mux(swap, b_sign, a_sign)
val small_sign = Mux(swap, a_sign, b_sign)
val large_exp  = Mux(swap, b_exp, a_exp)
val small_exp  = Mux(swap, a_exp, b_exp)
val large_full = Mux(swap, b_full, a_full)
val small_full = Mux(swap, a_full, b_full)
val exp_diff   = (large_exp - small_exp).resize(8)    // 0..254

val large_27 = large_full @@ U(0, 3 bits)              // 27 bit
val small_27_pre = small_full @@ U(0, 3 bits)

val small_aligned = UInt(27 bits)
val sticky_align  = Bool()
when (exp_diff >= U(27, 8 bits)) {
  small_aligned := 0
  sticky_align  := small_27_pre.orR
} .otherwise {
  small_aligned := small_27_pre |>> exp_diff.resize(5)
  val mask = ((U(1, 28 bits) |<< exp_diff.resize(5)) - U(1)).resize(27)
  sticky_align  := (small_27_pre & mask).orR
}

// 注入 sticky_align 到 small_27 最低位 (见上方架构决策)
val small_27 = small_aligned | sticky_align.asUInt.resize(27)
```

### Step 3: 有效加/减

```scala
val eff_sub = (large_sign =/= small_sign)
val man_sum = UInt(28 bits)                            // 多 1 bit 防加法溢出
when (eff_sub) {
  man_sum := large_27.resize(28) - small_27.resize(28)
} .otherwise {
  man_sum := large_27.resize(28) + small_27.resize(28)
}
val res_sign = large_sign
```

### Step 4: 归一化 (含 sticky_from_shift)

```scala
val man_sum_ext = man_sum.resize(48)                  // 用 48-bit CLZ
val lz = CountLeadingZeros48(man_sum_ext)             // 0..48
val msb_pos = U(47, 6 bits) - lz.resize(6)            // 在 48-bit 坐标中

// 归一化目标: 最高 1 放到 bit[26] of normalized (= 27-bit 位置, implicit 1 位置)
// 若加法溢出到 bit[27], 右移 1; 否则左移至 bit[26]
val normalized = UInt(28 bits)
val sticky_shift = Bool()
val res_exp_raw = SInt(10 bits)

when (msb_pos > U(26, 6 bits)) {
  val shift_r = (msb_pos - U(26, 6 bits)).resize(5)
  normalized := man_sum |>> shift_r
  val mask_r = ((U(1, 28 bits) |<< shift_r) - U(1))
  sticky_shift := (man_sum & mask_r).orR
  res_exp_raw := large_exp.resize(10).asSInt + shift_r.resize(10).asSInt
} .elsewhen (msb_pos < U(26, 6 bits)) {
  val shift_l = (U(26, 6 bits) - msb_pos).resize(5)
  normalized := man_sum |<< shift_l
  sticky_shift := False                               // 左移不丢位
  res_exp_raw := large_exp.resize(10).asSInt - shift_l.resize(10).asSInt
} .otherwise {
  normalized := man_sum
  sticky_shift := False
  res_exp_raw := large_exp.resize(10).asSInt
}
```

### Step 5: RNE (normal 路径)

normalized 格式 (28 bit): `[overflow(1) | implicit(1) | mantissa(23) | G | R | S_combined]` = `bit[27:0]`.

实际上 `man_sum` 29-bit 视野下, 归一化后 bit[26] = implicit 1 (正常), bit[25:3] = mantissa 23 bit, bit[2] = G, bit[1] = R, bit[0] = 加法/减法遗留的最低位.

**sticky 合成**: `S_bit = normalized[0] || sticky_align || sticky_shift`

- `normalized[0]`: 加/减后最低位 (包括 sticky_align 注入到 small_27[0] 后传播的效果)
- `sticky_align`: 对齐阶段原始 sticky
- `sticky_shift`: 归一化右移新产生的 sticky

**为什么三项 OR 不重复**: sticky_align 已经通过 small_27[0] 注入 man_sum[0], 但归一化左移时 man_sum[0] 会被推离 bit[0], 此时要靠 sticky_align 的显式变量补回 (sticky_shift 左移下为 False, 不冲突). 归一化右移时, 原 bit[0] 保留或进入 sticky_shift.

```scala
val result_man = normalized(25 downto 3).asUInt       // 23 bit
val G_bit = normalized(2)
val R_bit = normalized(1)
val S_bit = normalized(0) || sticky_align || sticky_shift

val round_up = G_bit && (R_bit || S_bit || result_man(0))
val man_plus = result_man.resize(24) + round_up.asUInt.resize(24)
val man_carry = man_plus(23)
val final_exp = res_exp_raw + man_carry.asUInt.resize(10).asSInt
val final_man = Mux(man_carry, U(0, 23 bits), man_plus(22 downto 0))
```

### Step 6: 输出合成 (含 fp32 subnormal)

**关键边界 (v3 修正 P0-D)**: final_exp 对应 fp32 biased exp. fp32 subnormal exp=0, mantissa 非零. `final_exp < 1` 时应进 subnormal 路径, 直到 final_exp ≥ -22 (对应最小 subnormal 2^-126 = bit_raw 1, mantissa 需要右移 1-final_exp = 23 位; 最深 subnormal = 2^-149 对应 final_exp = -149).

```scala
when (final_exp >= S(255, 10 bits))     { result := res_sign ## B"8'hFF" ## B(0, 23 bits) }    // Inf
.elsewhen (final_exp >= S(1, 10 bits))  { result := res_sign ## final_exp(7 downto 0).asBits ## final_man.asBits }  // normal
.elsewhen (final_exp >= S(-149, 10 bits)) { result := fp32NormalizedToSubnormal(... final_man, final_exp, res_sign) }
.otherwise                              { result := res_sign ## B(0, 31 bits) }               // underflow → 0
```

### 辅助函数 `fp32NormalizedToSubnormal`

接受已归一化的 mantissa (含 implicit 1) 和 exp, 把 mantissa 右移 (1-exp) 位, 对丢弃位做 RNE, 合成 fp32 subnormal 或进位到最小 normal.

```scala
// 签名
def fp32NormalizedToSubnormal(
    implicit_man: UInt,   // 1 + 23-bit (=24 bit total), 归一化后 bit[23]=1
    final_exp:    SInt,   // 10-bit signed, 范围 [-149, 0]
    sign:         Bool,
    existing_sticky: Bool  // 上游已积累的 sticky (sticky_align || sticky_shift)
): Bits = { // 32 bits
  val shift = (S(1, 10 bits) - final_exp).asUInt.resize(8)  // 范围 [1, 150], 需 8-bit
  // 饱和: shift ≥ 24 时 mantissa 全落入 sticky
  val safe_shift = Mux(shift > U(26, 8 bits), U(26, 5 bits), shift.resize(5))
  val sig_ext = implicit_man @@ U(0, 2 bits)                 // 26 bit, 留 GRS
  val shifted = sig_ext |>> safe_shift
  val mask = ((U(1, 27 bits) |<< safe_shift) - U(1))(25 downto 0)
  val lost = (sig_ext & mask).orR

  val sub_man = shifted(24 downto 2).asUInt
  val sub_G = shifted(1)
  val sub_R = shifted(0)
  val sub_S = lost || existing_sticky ||
              (shift > U(26, 8 bits)) && sig_ext.orR   // 过度 shift 仍需 sticky
  val sub_round_up = sub_G && (sub_R || sub_S || sub_man(0))
  val sub_man_plus = sub_man.resize(24) + sub_round_up.asUInt.resize(24)
  val sub_carry = sub_man_plus(23)
  // subnormal→normal carry: sub_carry=1 时 mantissa 变 0, exp 从 0 升到 1
  val out_exp = Mux(sub_carry, B(1, 8 bits), B(0, 8 bits))
  val out_man = Mux(sub_carry, U(0, 23 bits), sub_man_plus(22 downto 0))
  sign ## out_exp ## out_man.asBits
}
```

### 正确性 (手算示例)

- **同号加大 + 极小 sticky**: a=1.0 (fp32 exp=127, man=0), b=2^-50. exp_diff=50 ≥ 27 → small_aligned=0, sticky_align=1. small_27 = 1. man_sum = large_27 + 1 = 0x4000001. 归一化: msb_pos=26, 无 shift. normalized[0]=1, S_bit=1. G=0, R=0. round_up=0 && (...)=0. result = 1.0 (正确, sticky 不改变 a 本身).
- **减极小 sticky (v1 bug 场景)**: a=1.0, b=2^-50, eff_sub=True. small_27=1. man_sum = 0x4000000 - 1 = 0x3FFFFFF. 归一化: msb_pos=25 (MSB 从 bit[25]), shift_l=1. normalized = 0x7FFFFFE. G=bit[2]=1, R=bit[1]=1, S=normalized[0] || sticky_align || sticky_shift = 0 || 1 || 0 = 1. round_up = 1 && (1 || 1 || LSB) = 1. man_plus = result_man + 1. 但 result_man 当前 = 0x7FFFFE / 4 = mantissa 23-bit 全 1. man_plus 溢出, man_carry=1, final_man=0, final_exp += 1 恢复. res_exp_raw = 127 - 1 = 126. final_exp = 127. 结果 = 1.0 - epsilon 本应略小于 1.0, 但 RNE 精度仅 fp32 1 ulp = 2^-23. 2^-50 << 2^-23 → round to 1.0. ✓
- **精确 tie (round-to-even)**: a=1.0, b=2^-24. eff_sub=True. exp_diff=24. small_27_pre = b_full ## 000 = 0x4000000. small_27_pre >> 24 = 4 (in 27-bit: 0x00000004). sticky_align = 丢弃位 = 0 (b_full 低位 0). man_sum = 0x4000000 - 4 = 0x3FFFFFC. MSB at bit[25], shift_l=1. normalized = 0x7FFFFF8. result_man = normalized[25:3] = 0xFFFFFF (23 bit 全 1). G=bit[2]=0, R=bit[1]=0, S=0. round_up = 0. final_exp = 126, mantissa 全 1 → 2^1 × (2-2^-23) / 2 = 1 - 2^-24. ✓ (精确结果).

---

## 模块 3: `fp32_mul` 重写

### Step 1: 特殊值 (保持)

### Step 2: 有效数乘法

```scala
val a_full = U(1) @@ a_man       // 24 bit
val b_full = U(1) @@ b_man
val product = a_full * b_full    // 48 bit
val res_sign = a_sign ^ b_sign
val res_exp_raw = a_exp.asSInt.resize(10) + b_exp.asSInt.resize(10) - S(127, 10 bits)
```

### Step 3: 归一化

product[47:46] ∈ {01, 10, 11}:
- prod[47]=1: no adjust
- prod[47]=0, prod[46]=1: shift left 1
- (两者均 0 仅当 a 或 b = 0, 已在特殊值排除)

```scala
val prod_msb = product(47)
val prod_norm = Mux(prod_msb, product, (product |<< 1)(47 downto 0))
val final_exp_raw = res_exp_raw + prod_msb.asUInt.resize(10).asSInt   // 10-bit signed
```

### Step 4: RNE (normal 路径)

位图: `prod_norm[47:46] = 1_[mantissa top]`, `prod_norm[46:24] = mantissa(23 bit)`, `prod_norm[23] = G`, `prod_norm[22] = R`, `prod_norm[21:0] = sticky_22_bits`.

```scala
val result_man = prod_norm(46 downto 24).asUInt
val G_bit = prod_norm(23)
val R_bit = prod_norm(22)
val S_bit = prod_norm(21 downto 0).orR

val round_up = G_bit && (R_bit || S_bit || result_man(0))
val man_plus = result_man.resize(24) + round_up.asUInt.resize(24)
val man_carry = man_plus(23)
val final_exp = final_exp_raw + man_carry.asUInt.resize(10).asSInt
val final_man = Mux(man_carry, U(0, 23 bits), man_plus(22 downto 0))
```

### Step 5: 输出合成 (含 subnormal)

同 fp32_add Step 6, 调用 `fp32NormalizedToSubnormal(U(1) @@ final_man, final_exp, res_sign, existing_sticky = False)`:
- fp32_mul 的 sticky 已全部被 S_bit 捕获进 round_up, existing_sticky=False.

```scala
when (final_exp >= S(255, 10 bits))       { result := res_sign ## B"8'hFF" ## B(0, 23 bits) }
.elsewhen (final_exp >= S(1, 10 bits))    { result := res_sign ## final_exp(7 downto 0).asBits ## final_man.asBits }
.elsewhen (final_exp >= S(-149, 10 bits)) { result := fp32NormalizedToSubnormal(U(1) @@ final_man, final_exp, res_sign, False) }
.otherwise                                { result := res_sign ## B(0, 31 bits) }
```

---

## 模块 4: 不改实现 (但纳入测试)

- `fp32_sub = fp32_add(a, -b)`: 保持.
- `fp32_gt`: 无舍入.
- `fp16_add`, `fp16_mul`: 内部 `fp32_to_fp16(fp32_op(fp16_to_fp32(a), fp16_to_fp32(b)))`, 自动 bit-exact — **仍在 test harness 验证**.
- `fp16_to_fp32`: 无损扩精度.

---

## 验证

### BlackBox wrapper

`rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala`:
```scala
case class Fp16OpsTestHarness() extends Component {
  val io = new Bundle {
    val a32, b32     = in  Bits(32 bits)
    val a16, b16     = in  Bits(16 bits)
    val sum32, prod32, sub32 = out Bits(32 bits)
    val a32_to_fp16  = out Bits(16 bits)
    val sum16, prod16 = out Bits(16 bits)
  }
  io.sum32       := Fp16Ops.fp32_add(io.a32, io.b32)
  io.prod32      := Fp16Ops.fp32_mul(io.a32, io.b32)
  io.sub32       := Fp16Ops.fp32_sub(io.a32, io.b32)
  io.a32_to_fp16 := Fp16Ops.fp32_to_fp16(io.a32)
  io.sum16       := Fp16Ops.fp16_add(io.a16, io.b16)
  io.prod16      := Fp16Ops.fp16_mul(io.a16, io.b16)
}
```

### 测试覆盖

| 类别 | 样本量 | 构造方法 |
|---|---|---|
| 均匀随机 normal fp32 | 10000 | exp ∈ [1, 254] 均匀, mantissa 均匀 |
| 随机 subnormal fp32 | 2000 | exp = 0, mantissa 非零 |
| ±0, ±Inf, NaN 组合 | 81 | 枚举 (3 种 × 3 种 × 9 =... 略, 见 Python) |
| 极值 | 64 | (±minNormal, ±maxNormal, ±minSubnormal, ±maxSubnormal) 两两 |
| RNE tie vectors (定向) | 5000 | 见下 |
| exp_diff 边界 | 扫描 | {0, 1, 2, 23, 24, 25, 26, 27, 254} × 100 随机 |
| fp16_exp_raw 边界 | 扫描 | {-16, -15, -14, -13, -12, -11, -10, -9, -1, 0, 1, 30, 31, 32} × 100 |
| cancellation | 扫描 | `a - (a - k*ulp)` for k ∈ [1, 10000] |
| fp32_mul subnormal 产出 | 500 | 构造 a, b 使 a_exp + b_exp - 127 ∈ [-149, 0] |
| fp16 路径交叉验证 | 5000 | fp16 随机 + tie |

### RNE tie vectors 可运行构造 (Python)

```python
def make_fp32(sign: int, exp: int, mantissa: int) -> int:
    """sign ∈ {0,1}, exp ∈ [0,255] biased, mantissa ∈ [0, 2^23). 返回 32-bit raw."""
    return (sign << 31) | ((exp & 0xFF) << 23) | (mantissa & 0x7FFFFF)

def fp32_bits_to_float(raw: int) -> float:
    import struct
    return struct.unpack('<f', struct.pack('<I', raw & 0xFFFFFFFF))[0]

# --- fp32_to_fp16 tie: 对 fp16 mantissa LSB 位置 G=1 R=S=0 ---
# fp16 normal path: G = fp32 mantissa bit[12], R/S = bit[11:0]. tie: mantissa = (lsb << 13) | (1 << 12) | 0
# fp32 exp = fp16_exp + 112
tie_vectors_to_fp16 = []
for fp16_exp in range(-14, 31):
    fp32_exp = fp16_exp + 112
    if fp32_exp < 0 or fp32_exp > 254:
        continue
    for lsb in (0, 1):
        # Normal range: fp16_exp ∈ [1, 30]
        if fp16_exp >= 1:
            mantissa = (lsb << 13) | (1 << 12)
            tie_vectors_to_fp16.append(make_fp32(0, fp32_exp, mantissa))
        else:
            # Subnormal: shift = 14 - fp16_exp, G position in fp32 mantissa depends
            shift = 14 - fp16_exp
            # G is at sig24 bit[shift-1] = fp32 mantissa bit[shift-1-1] = bit[shift-2]
            # (因 sig24[23] = implicit 1 = fp32 mantissa bit[22] + 1)
            # 更准确: sig24[k] = fp32 mantissa bit[k-1] for k < 23; sig24[23] = implicit 1
            g_pos_in_mant = shift - 2
            if 0 <= g_pos_in_mant < 23:
                mantissa = (lsb << (g_pos_in_mant + 1)) | (1 << g_pos_in_mant)
                tie_vectors_to_fp16.append(make_fp32(0, fp32_exp, mantissa))

# --- fp32_add tie: exp_diff = 24, small 只有 implicit 1 恰好 = 0.5 ulp of large ---
tie_vectors_add = []
for exp_large in range(24, 255 - 1):  # 保证 exp_small >= 0
    a_raw = make_fp32(0, exp_large, 0)      # large = 1.0 * 2^(exp_large-127), mantissa=0
    b_raw = make_fp32(0, exp_large - 24, 0) # b = 2^(exp_large-127-24), mantissa=0 → 对齐后正好在 large 的 G 位
    # G=1, R=0, S=0, LSB(large)=0 → tie → round-to-even → stay at large
    tie_vectors_add.append((a_raw, b_raw))
    # 变体: LSB(large)=1
    a_raw_odd = make_fp32(0, exp_large, 1)
    tie_vectors_add.append((a_raw_odd, b_raw))

# --- fp32_mul tie: product[23]=1, [22:0]=0 ---
tie_vectors_mul = []
# 最简: a=1.0, b = 1 + 2^-22 (mantissa bit[1]=1). product = 1.0 * (1 + 2^-22), mantissa bit[1]=1, [22:0] 高位
# 严格构造需 product[23:0] = 0x800000. 即 a_man * b_man (24-bit multiply) 产出特定模式.
# 简化: 随机 a, 构造 b = round(0x800000 / a_full) 反推
for _ in range(100):
    a_man = random.randint(1, 2**23 - 1)
    a_full = (1 << 23) | a_man
    # 要求 a_full * b_full 的低 24 位 = 0x800000
    # → b_full = 0x800000 * inv(a_full) mod 2^24, 若 a_full 奇数则唯一解
    if a_full % 2 == 0:
        continue
    inv_a = pow(a_full, -1, 1 << 24)
    b_full_low = (0x800000 * inv_a) & 0xFFFFFF
    if b_full_low >= (1 << 23):  # 合法 b_full (top bit = 1)
        b_man = b_full_low & 0x7FFFFF
        tie_vectors_mul.append((make_fp32(0, 127, a_man), make_fp32(0, 127, b_man)))
```

### NaN 比对 (v3 确定单一约定)

RTL 约定: **所有 NaN 输入输出 canonical qNaN `0x7FC00000`**. 测试对 ref 使用:
```python
ref_float = ...  # numpy 结果
if math.isnan(ref_float):
    assert rtl_raw == 0x7FC00000, f"RTL should emit canonical qNaN, got {rtl_raw:x}"
else:
    assert rtl_raw == fp32_to_bits(ref_float)
```

即: NaN 时 bit-exact 要求 RTL = canonical qNaN (不比 ref payload 因 numpy 可能用不同 payload).

### 回归

1. **cocotb 单模块**: ReduceUnit / VecAlu / LutUnit / MacArrayV2 全部 Verilator + Icarus. 预期 pass. Golden 更新上限 5 个, 每个留证据 (旧/新 bit pattern + numpy 参考 + 理由).
2. **Python sim 全量**: `pytest sim/test/ -v` (1795 tests). 预期 pass ≥ 1793, 最多 2 golden 更新.
3. **fullsim layer 0**: pc=144 R11 → 1517 bit-exact; hidden max_diff 从 5.34 → < 0.1.

### Python sim 审查 (Issue 14)

`sim/reduce.py` / `sim/vec.py` 全基于 `np.float32`/`np.float16`, 无自研 emulation. numpy 默认 IEEE 754 RNE. 无需同步.

---

## 风险与时序

### 时序评估

修正后 fp32_add 关键路径估算 (28nm 500MHz = 2ns cycle, 预算 ~200 门延):

- swap + 对齐 barrel shifter (5-bit shift, 27-bit 宽): ~5 级
- 27-bit OR tree (sticky_align): ~5 级
- 28-bit 加减法: ~5 级
- 48-bit CLZ tree: ~6 级
- 归一化 barrel shifter (5-bit shift, 28-bit 宽): ~5 级
- 28-bit OR tree (sticky_shift): ~5 级
- 24-bit RNE 加法: ~5 级
- subnormal 分支 (仅触发时): +15 级

**合计 ~35-50 级**, 保守估计 100-150 门延. 28nm 500MHz 应可收敛, 接近 timing budget 上限.

**如果 out-of-context synth 发现 Fmax < 500MHz (slack < 10%)**:
- 方案 a: 对齐阶段切 pipeline (+1 cycle), ReduceUnit/VecAlu 状态机从 1-cycle-combinational 改 2-cycle (需审核 seqGrant 时序).
- 方案 b: 只对 REDUCE 的 FP32 SUM 树用 RNE, 其他算子 (fp32_mul 在 MAC) 保留 round-half-up (风险: fp32_mul 精度缺失, 但 MAC 链里多次 add/mul 的随机误差对齐可能比 systematic bias 危害小).

**时序修复超出本 spec 范围**, 单独作为 timing closure task.

### 回归

- fp16 路径 (fp16_add/fp16_mul) 结果微变: 1795 Python sim tests 最多 2 golden 更新. 更新需证据: 旧 raw, 新 raw, numpy ref, 理由说明.
- 同样标准适用 cocotb MacArrayV2 / VecAlu 测试 (golden 更新上限 5).

### subnormal 输出复杂度

`fp32NormalizedToSubnormal` 辅助函数统一 fp32_add 和 fp32_mul 的 subnormal 输出, 减少重复. 单独 500+ vector 针对 final_exp ∈ [-149, 0] 范围测试.

---

## 交付

1. `rtl/src/main/scala/pllu/Fp16Ops.scala`: 三个函数重写 + `fp32NormalizedToSubnormal` 辅助.
2. `rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala`: BlackBox wrapper (新文件).
3. `test/cocotb_tests/test_fp16ops_rne.py`: 22000+ 样本 bit-exact 测试 + tie vectors.
4. `devlog/findings/step82-fp32-rne-fix.md`: 实施记录, 回归数据, 精度前后对比, golden 更新证据链.
5. `PROGRESS.md`: RT-FULL-15 完成.
