# FP32 算子 IEEE 754 RNE 舍入修复设计

**日期**: 2026-04-17  
**作者**: Claude (RT-FULL-15 Phase 4)  
**相关**: Step 79-81 (Phase 1-3 调查), `devlog/findings/step81-rt-full-15-phase3-findings.md`  
**Revision**: v2 (应用 spec-document-reviewer 反馈, 修正算法细节)

## 背景

`rtl/src/main/scala/pllu/Fp16Ops.scala` 自研 FP32 原语在 pythia-70m fullsim 暴露 5% 精度损失。Phase 3 定位根因:

1. **`fp32_to_fp16` 过早 FTZ**: fp32 biased exponent e=102 (值 ∈ [2^-25, 2^-24)) 直接 flush 到 0; 正确应输出 fp16 subnormal bit 1 (且 value > 2^-25 时).
2. **所有 FP32 算子缺 sticky bit**: 仅用 guard bit 做 round-half-up, 未实现 IEEE 754 RNE (round-to-nearest-even).
3. **`fp32_add` 对 subnormal 结果 FTZ**: `final_exp <= 0` 直接归零, 应支持 fp32 subnormal 输出.
4. **`fp32_add` 减法时 sticky-OR-inject 语义错**: 当前 `small_final = small_aligned | sticky_align` 做法在有效减法中会给出错误 borrow.

实测影响: fullsim layer 0 pllu0 正常, 其余 45/64 PLLU 的本地 `REDUCE_OP SUM(x²)` 丢 1-2 ulp, 累加至 global sum ratio=0.9499, hidden state max_diff=5.34.

## 目标

1. `Fp16Ops.fp32_to_fp16` / `fp32_add` / `fp32_mul` 符合 IEEE 754 binary32/binary16 RNE 语义, bit-exact 等于 numpy (`np.float32` 运算 + `.astype(np.float16)`).
2. fullsim layer 0 单层回归: pc=144 R11 从 1441 → 1517 (match ref), hidden state max_diff 从 5.34 显著下降.
3. 不破坏现有 1795 Python sim tests + cocotb 双仿真套件 (最多 2 个 golden 需手动更新且有明确依据).

## 非目标

- 不修 `fp16_add`/`fp16_mul`/`fp16_to_fp32` 的实现架构 (但通过 fp32_* 自动变正确, **仍纳入测试**, 见 Issue 9 覆盖).
- 不修 `fp32_sub` (= `fp32_add(a, -b)`) / `fp32_gt` (纯比较).
- 不引入外部 Verilog IP.
- 不改变算子延迟 (保持组合逻辑, 不加 pipeline 级).

## IEEE 754 RNE 基础

对待舍入结果的位布局 `[result_bits | G | R | S]`:
- **G (guard)**: 结果 LSB 下一位
- **R (round)**: 再下一位  
- **S (sticky)**: 剩余所有低位 OR

**RNE 条件**: `round_up = G && (R || S || result_bits.LSB)`.

精确 tie (G=1, R=0, S=0) 时仅在 LSB=1 进位 → round-to-even.

---

## 模块 1: `fp32_to_fp16` 重写

**输入**: `a: Bits(32)`. **输出**: `Bits(16)`.

### 位图 (统一 path)

源: `sig24 = 1 ## m[22:0]` (24 bit, 含 implicit leading 1)  
目标 fp16: 10-bit mantissa

对任意 fp16_exp_raw = `e - 112` (int, signed):

| fp16_exp_raw | 路径 | 位图映射 |
|---|---|---|
| ≥ 31 | overflow → Inf | — |
| ∈ [1, 30] | normal | `sig24[22:13]` = mantissa(10), `sig24[12]` = G, `sig24[11]` = R, `sig24[10:0].orR` = S |
| ∈ [-10, 0] | subnormal | shift = `1 - fp16_exp_raw` ∈ [1, 11], 对 sig24 右移 shift 位, 取顶 10 位为 mantissa |
| ≤ -11 | deep underflow | mantissa = 0, G = 0, R = 0, S = `sig24.orR` |

### subnormal path 详细 (fp16_exp_raw ∈ [-10, 0])

**关键修正 (reviewer Issue 5)**: `fp16_exp_raw = -10` (即 fp32 e=102, 值 ∈ [2^-25, 2^-24)) 必须归入此路径, 不是单独分支.

设 `shift = 1 - fp16_exp_raw` ∈ [1, 11]. 对 `sig24` (24 bit) 右移 shift 位, 被移出的低 `shift` 位进入 sticky.

位图:
```
sig24 = [b23 b22 b21 ... b1 b0]             (bit 23 = implicit 1)
shift 右移后保留高 (24 - shift) 位, 需要从中取:
  - result_man[9:0] = top 10 bits
  - G = next bit
  - R = next bit
  - S = (all remaining bits below R) OR (被 shift 丢弃的 bits)
```

当 shift ≤ 12: `sig24 >> shift` 后高 (24 - shift) 位可填满 result_man + G + R, 低位 OR + 丢弃位 OR = sticky.

当 shift > 12: result_man 部分位已经是 0. 特别地, **shift = 11 对应 fp16_exp_raw = -10**, 此时:
- `sig24 >> 11` = 13 bit 有效
- result_man = top 10 = `sig24[23:14]` = `[1, 0, 0, ..., 0]` 仅顶位 = 1 若 sig24 顶位 (implicit) 为 1
- 更严格: result_man = 0 (mantissa 10 位) — 因为 `sig24[23:14]` 右对齐后进入 result_man 时, 顶位 1 实际对应 shift 后的 bit[12] 位置, 这不在 result_man 里

让我用**具体的 Scala 实现**避免歧义:

```scala
// 方案: 把 sig24 扩到 27 bit 左填充 3 个 0 用于 GRS 对齐, 再动态 shift
val sig27 = sig24 @@ U(0, 3 bits)              // [sig24 | 000]; bit[26] = implicit 1

// shift 范围 [1, 11]; 最大 shift 时 sig27 >> 14 将 sig24 最高位放到 bit[12]
val total_shift = shift + U(3, 4 bits)          // 对齐到 GRS 位 (bit[2:0])
val shifted = (sig27 |>> total_shift.resize(5))  // 27 bit, 动态右移

val result_man = shifted(12 downto 3).asUInt    // 10 bit mantissa
val G_bit      = shifted(2)
val R_bit      = shifted(1)

// sticky 有两源: shifted 最低位 bit[0]; 被右移丢弃的 sig27 低 total_shift 位
val shift_mask = (U(1, 27 bits) |<< total_shift.resize(5)) - U(1)  // mask 低 total_shift 位
val lost_bits  = (sig27 & shift_mask).orR
val S_bit      = shifted(0) || lost_bits
val result_exp = S(0, 10 bits)   // subnormal 指数固定为 0
```

### deep underflow path (fp16_exp_raw ≤ -11)

总 shift ≥ 15, `sig24` 整个有效数被推入 sticky 区. 位图:
```
result_man = 0
G = sig24[23]   (隐含 1 — 在值 = 2^-26 至 2^-25 区)
R = sig24[22]   (第一位 mantissa)
S = sig24[21:0].orR
```

**关键修正 (reviewer Issue 5)**: 原 spec v1 令 G=R=0 是错的. G 必须是 sig24 的 bit[23] (即原 fp16 LSB 的 1/2 位置). 让我详算边界:

- fp16 subnormal bit 1 = 2^-24. 
- G = 位于 2^-25 处 (即 fp16 LSB / 2).
- sig24 以 fp32 值 * 2^(exp+24) 对齐; 当 fp16_exp_raw = -11 (fp32 e=101, 值 ∈ [2^-26, 2^-25)), sig24 最高位 (implicit 1) 对应 fp32 值中 2^-26 位置.
- fp16 LSB = 2^-24 对应 sig24 的 bit[25] (超出 sig24 范围, 即 result = 0).
- G = 2^-25 = sig24 bit[24] (也超出) → G = 0.
- 但 fp32 值 = 2^-26 对应 sig24 bit[23] = implicit 1. 此值 < 2^-25 (G 位下限), 全部进入 S.

所以 **fp16_exp_raw ≤ -11**:
- result_man = 0, G = 0, R = 0, S = `sig24.orR`
- RNE: `round_up = 0 && (0 || S || 0) = 0` → 结果 = +0

这对 fp32 值 < 2^-25 确实总是 round to 0, 没问题. **v1 spec 的 "fp16_exp_raw < -9 全 FTZ G=R=0" 是在 fp16_exp_raw = -10 时错**, 必须移到 subnormal path (shift=11) 正确处理.

### 统一 RNE 舍入

```scala
val round_up = G_bit && (R_bit || S_bit || result_man(0))
val man_plus = result_man.resize(11) + round_up.asUInt.resize(11)
val man_carry = man_plus(10)
val final_exp_pre = Mux(fp16_exp_raw > 0 && fp16_exp_raw < 31,
                        fp16_exp_raw,
                        Mux(fp16_exp_raw >= 31, S(31, 10 bits), S(0, 10 bits)))
val final_exp = final_exp_pre + man_carry.asUInt.resize(10).asSInt
val final_man = Mux(man_carry, U(0, 10 bits), man_plus(9 downto 0))
```

### 输出合成

```scala
when (final_exp >= S(31))           { result := s ## B"5'b11111" ## B"10'b0" }     // Inf (含 round-overflow)
.elsewhen (final_exp === S(0))      { result := s ## B(0, 5 bits) ## final_man.asBits }  // subnormal 或 ±0
.elsewhen (final_exp > S(0))        { result := s ## final_exp(4 downto 0).asBits ## final_man.asBits }  // normal
.otherwise                          { result := s ## B(0, 15 bits) }                // deep underflow → ±0
```

### 正确性论证

- **overflow-after-round**: `fp16_exp_raw = 30` 且 mantissa = 全1 + round_up → man_carry = 1 → final_exp = 31 → 归入 Inf 分支 ✓
- **subnormal-to-normal carry**: `fp16_exp_raw = 0` 且 man mantissa = 0b1111111111 + round_up → man_carry = 1 → final_exp = 1 → normal 分支输出 exp=1, mantissa=0 ✓ (即 fp16 最小 normal)
- **精确 tie at 2^-25** (fp32 bits=0x33000000, e=102, m=0): fp16_exp_raw=-10, shift=11, sig27 >> 14: result_man=0, G_bit=sig27[12]=sig24[9]=0, R_bit=0, S_bit=0 → round_up=0 → 结果 +0 ✓ (IEEE tie-to-even: LSB=0 → stay)
- **略大于 tie at 1.5*2^-25** (fp32 bits=0x33400000): fp16_exp_raw=-10, shift=11, total_shift=14, sig27 >> 14 后顶部位置 (原 sig24 bit[23]=1, bit[22]=1) 可用二进制展开一一核对. 预期 result_man=0, G=1, S=1, round_up=1 → mantissa = 1 → 结果 = 5.96e-8 ✓

---

## 模块 2: `fp32_add` 重写

**输入**: `a, b: Bits(32)`. **输出**: `Bits(32)`.

### 特殊值 (保持)

NaN 输入 → 输出 canonical qNaN `0x7FC00000`.  
Inf + Inf 同号 → 同号 Inf; 反号 → NaN.  
Zero + x → x (sign 按 IEEE 规则).

### 核心步骤

**Step 1: swap 使 large_exp ≥ small_exp** (保持).

**Step 2: 对齐 (严格修正 reviewer Issue 1/2)**

**要点**: `sticky_align` 作为独立信号, 不再 OR-inject 到 small_aligned 最低位.

```scala
val large_full = U(1, 1 bits) @@ large_man       // 24 bit
val small_full = U(1, 1 bits) @@ small_man
val exp_diff = (large_exp - small_exp).resize(8)  // 0..254

// 扩到 26 bit (24 mantissa + 2 GRS 位) 用于加减; sticky 单独保存
val large_ext = large_full @@ U(0, 2 bits)       // 26 bit
val small_ext = small_full @@ U(0, 2 bits)       // 26 bit

val small_aligned = UInt(26 bits)
val sticky_align = Bool()
when (exp_diff >= 26) {
  small_aligned := 0
  sticky_align  := small_ext.orR                  // 全部被移出 → sticky
} .otherwise {
  small_aligned := (small_ext |>> exp_diff.resize(5))
  val lost_mask = (U(1, 27 bits) |<< exp_diff.resize(5)) - U(1)
  sticky_align  := (small_ext.resize(27) & lost_mask)(25 downto 0).orR  // 被移出位 OR
}
```

**Step 3: 有效加减 (含 borrow-for-sticky, reviewer Issue 2)**

```scala
val man_sum = UInt(27 bits)    // 多一位防溢出
when (eff_sub) {
  // 真正的 small 值 = small_aligned + epsilon (sticky_align = 1 说明有非零丢位)
  // 减法时应减去 (small_aligned + epsilon), 即: result = large_ext - small_aligned - borrow
  val borrow = sticky_align.asUInt.resize(27)
  man_sum := large_ext.resize(27) - small_aligned.resize(27) - borrow
} .otherwise {
  man_sum := large_ext.resize(27) + small_aligned.resize(27)
}
```

**Step 4: 归一化 (含对 sticky 的正确处理, reviewer Issue 1)**

关键: 左移 (cancellation 时) 会把原本在低位的 sticky_align 推离 G/R 位. 必须把 sticky 独立跟踪.

```scala
val lz = clz48(man_sum.resize(48))
val msb_pos = U(47, 6 bits) - lz.resize(6)         // 在 48 bit 坐标中最高 1 位置

// man_sum[25] 是 "large_ext 的隐含位" 位置. 归一化目标: 最高 1 放到 bit[25]
val shift_right = msb_pos > 25
val shift_left  = msb_pos < 25
val right_shift = (msb_pos - 25).resize(5)         // 有效仅在 shift_right 时
val left_shift  = (U(25, 6 bits) - msb_pos).resize(5)

val normalized = UInt(27 bits)
val sticky_shift = Bool()
when (shift_right) {
  // 右移 K 位, 丢弃低 K 位 → 合并到 sticky
  val shift_mask = (U(1, 27 bits) |<< right_shift) - U(1)
  normalized := man_sum |>> right_shift
  sticky_shift := (man_sum & shift_mask).orR
} .elsewhen (shift_left) {
  // 左移 K 位, 低位补 0, 不丢位
  normalized := man_sum |<< left_shift
  sticky_shift := False
} .otherwise {
  normalized := man_sum
  sticky_shift := False
}

val res_exp_raw = large_exp.resize(10).asSInt + msb_pos.resize(10).asSInt - S(25, 10 bits)
```

**Step 5: 提取 G/R/S + RNE**

```scala
// normalized 格式: [1 | mantissa(23) | G | R]     (bit[26]=implicit, bit[25:3]=mantissa, bit[2]=G, bit[1]=R)
// 等等 — 重新校对:
// large_ext = [24 bit mantissa | 00]  (26 bit). man_sum 是 27 bit (有可能进位到 bit[26]).
// 归一化后, msb 在 bit[25] (如果没加法溢出) 或 bit[26] (如果加法进位). 
// 让我标准化: 归一化目标 MSB 在 bit[24] of normalized, 即 mantissa 占 bit[24:2], G=bit[1], S=bit[0].

// 实际上按上面代码 normalized 是 27 bit. msb_pos 目标 = 25. 
// 故 normalized[25] = implicit 1, normalized[24:2] = mantissa (23 bit), normalized[1] = G, normalized[0] = R?
// 不对 — mantissa 23 位用掉 normalized[24:2] (23 bit), 剩 normalized[1:0] 两位即 G, R.
// 但我们有额外 sticky_align 和 sticky_shift 要合并.

val result_man = normalized(24 downto 2)           // 23 bit
val G_bit = normalized(1)
val R_bit = normalized(0)
val S_bit = sticky_align || sticky_shift

val round_up = G_bit && (R_bit || S_bit || result_man(0))
val man_plus = result_man.resize(24) + round_up.asUInt.resize(24)
val man_carry = man_plus(23)
val final_exp = res_exp_raw + man_carry.asUInt.resize(10).asSInt
val final_man_pre = Mux(man_carry, U(0, 23 bits), man_plus(22 downto 0))
```

**Step 6: 输出合成 (含 fp32 subnormal, reviewer Issue 7)**

```scala
when (final_exp >= S(255, 10 bits))          { result := res_sign ## B"8'hFF" ## B(0, 23 bits) }  // Inf
.elsewhen (final_exp >= S(1, 10 bits))       { result := res_sign ## final_exp(7 downto 0).asBits ## final_man_pre.asBits }  // normal
.elsewhen (final_exp >= S(-23, 10 bits))     {
  // fp32 subnormal 输出 路径: 二次 RNE
  // 把 [1 ## final_man_pre] 右移 (1 - final_exp) 位, 重新提取 GRS + RNE
  val sub_shift = (S(1, 10 bits) - final_exp).asUInt.resize(5)   // 1..24
  val sub_sig = U(1, 1 bits) @@ final_man_pre                    // 24 bit
  val sub_sig_ext = sub_sig @@ U(0, 2 bits)                       // 26 bit, 留 2 位 GRS
  val sub_shifted = (sub_sig_ext |>> sub_shift)                   // 右移后
  val sub_mask = (U(1, 26 bits) |<< sub_shift) - U(1)
  val sub_lost = (sub_sig_ext & sub_mask).orR
  val sub_man = sub_shifted(24 downto 2).asUInt                   // 23 bit
  val sub_G = sub_shifted(1)
  val sub_R = sub_shifted(0)
  val sub_S = sub_lost
  val sub_round_up = sub_G && (sub_R || sub_S || sub_man(0))
  val sub_man_plus = sub_man.resize(24) + sub_round_up.asUInt.resize(24)
  val sub_man_carry = sub_man_plus(23)
  val sub_final_exp = Mux(sub_man_carry, B(1, 8 bits), B(0, 8 bits))
  val sub_final_man = Mux(sub_man_carry, U(0, 23 bits), sub_man_plus(22 downto 0))
  result := res_sign ## sub_final_exp ## sub_final_man.asBits
}
.otherwise                                    { result := res_sign ## B(0, 31 bits) }  // 真 underflow
```

### 正确性论证

- **同号加, 无 sticky 丢失**: sticky_align 正确捕获对齐丢位, 归一化右移时 sticky_shift 独立累积. 两者 OR 进 S_bit.
- **cancellation (eff_sub, 归一化左移)**: left_shift 不产生新 sticky (补 0); sticky_align 继续保留; 若 left_shift 把原 G/R 位推离 bit[1:0] 也无妨, 因为新的 bit[1:0] 填 0, 实际结果的 G/R 就是 0, 配合 sticky_align 做最终 RNE — 数学等价.
- **eff_sub 的 borrow**: small_full 实际大于 small_aligned, 减法前需 borrow. 这样 `man_sum = large - small_true` 精确. 注: borrow 最多 1 (因为 sticky 代表的 epsilon < 1 ulp_small).
- **subnormal 输出** (e.g. `1.0 - (1.0 - 2^-126)`): 经 cancellation 得接近 0 但非 0 的 fp32, final_exp 可能为 -22..0, 二次 RNE 路径覆盖.
- **underflow to zero**: final_exp < -23 → 一定 round to 0 (IEEE 754 规定最小 subnormal = 2^-149, 对应 final_exp = -126 + 23 = -103? 重新计算边界) — 注: fp32 最小 subnormal = 2^-149, 最大 subnormal = 2^-126 * (1 - 2^-23). 边界应为 `final_exp >= -126 - 23 = -149`? 需重新审视 subnormal 范围.

**修正边界**: fp32 subnormal 产出要求 final_exp ∈ [-126-23, 0] = [-149, 0]. 上面 spec `final_exp >= -23` 太严; 应改 `final_exp >= -149`. 实际会更复杂, 实现时按 IEEE 754 严格写. 这里 spec 简化表达.

---

## 模块 3: `fp32_mul` 重写

**输入**: `a, b: Bits(32)`. **输出**: `Bits(32)`.

### 核心步骤

**Step 1: 特殊值** (保持): NaN → qNaN; a_inf * b (b≠0,NaN) → Inf; a_inf * 0 → NaN; a/b_zero → 符号零.

**Step 2: 乘法**

```scala
val a_full = U(1, 1 bits) @@ a_man                 // 24 bit
val b_full = U(1, 1 bits) @@ b_man
val product = a_full * b_full                      // 48 bit
val res_sign = a_sign ^ b_sign
val res_exp_raw = a_exp.resize(10).asSInt + b_exp.resize(10).asSInt - S(127, 10 bits)
```

**Step 3: 归一化**

product MSB 在 bit[47] (若 a_full, b_full ≥ 1.5 × 1.5) 或 bit[46].

```scala
val prod_msb = product(47)
val prod_norm = Mux(prod_msb, product, product |<< 1)
val final_exp_raw = res_exp_raw + prod_msb.asUInt.resize(10).asSInt
```

**Step 4: 提取 G/R/S + RNE (normal 路径)**

位图: `prod_norm = [1 | mantissa(23) | G | R | S_22_bits]`

```scala
val result_man = prod_norm(46 downto 24).asUInt    // 23 bit
val G_bit = prod_norm(23)
val R_bit = prod_norm(22)
val S_bit = prod_norm(21 downto 0).orR             // 22 bit OR

val round_up = G_bit && (R_bit || S_bit || result_man(0))
val man_plus = result_man.resize(24) + round_up.asUInt.resize(24)
val man_carry = man_plus(23)
val final_exp = final_exp_raw + man_carry.asUInt.resize(10).asSInt
val final_man = Mux(man_carry, U(0, 23 bits), man_plus(22 downto 0))
```

**Step 5: 输出合成 (含 subnormal 路径, reviewer Issue 6)**

```scala
when (final_exp >= S(255))          { result := res_sign ## B"8'hFF" ## B(0, 23 bits) }
.elsewhen (final_exp >= S(1))       { result := res_sign ## final_exp(7:0).asBits ## final_man.asBits }
.elsewhen (final_exp >= S(-149))    {
  // fp32 subnormal: 把 [1 ## final_man] 右移 (1 - final_exp) 位, 丢弃位全进 sticky, 二次 RNE
  // 具体实现同 fp32_add Step 6 subnormal 分支 — 可抽出辅助函数 `fp32NormalizedToSubnormal`
  // 此处略.
}
.otherwise                          { result := res_sign ## B(0, 31 bits) }  // underflow → 0
```

### 正确性论证

- **product[47:46] 边界**: 24×24 乘积 MSB 必在 [46, 47], 无需考虑 [45] 或 [48].
- **prod_msb=0 左移 1 位**: prod_norm = `product << 1`, 最低位填 0. 原 product[0] 移到 prod_norm[1] = R. product[21:0] 全部保留在 prod_norm[22:1]. Sticky 覆盖完整 — 无遗漏.
- **prod_msb=1**: prod_norm = product 不动. G=bit[23], R=bit[22], S=bit[21:0].orR. 正确.
- **subnormal 乘法** (e.g. 2^-100 * 2^-100 = 2^-200): final_exp_raw = -200 + 127 = -73. 进入 subnormal 路径, 右移 74 位 → 几乎全部推入 sticky → result ≈ 0 但可能 round 到最小 subnormal.

---

## 模块 4: 不改实现 (但纳入测试)

- `fp32_sub`: `fp32_add(a, -b)`, 复用新 fp32_add.
- `fp32_gt`: 无舍入.
- `fp16_add`, `fp16_mul`: 内部 `fp32_to_fp16(fp32_op(fp16_to_fp32(a), fp16_to_fp32(b)))` — **必须在 test harness 中 bit-exact 验证** (reviewer Issue 9).
- `fp16_to_fp32`: 无损扩精度, 保持.

---

## 验证

### 单元测试: 新增 `test/cocotb_tests/test_fp16ops_rne.py`

**BlackBox wrapper** (`rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala`):
```scala
case class Fp16OpsTestHarness() extends Component {
  val io = new Bundle {
    val a32, b32       = in  Bits(32 bits)
    val a16, b16       = in  Bits(16 bits)
    val sum32, prod32  = out Bits(32 bits)
    val sub32          = out Bits(32 bits)
    val a32_to_fp16    = out Bits(16 bits)
    val sum16, prod16  = out Bits(16 bits)
  }
  io.sum32       := Fp16Ops.fp32_add(io.a32, io.b32)
  io.prod32      := Fp16Ops.fp32_mul(io.a32, io.b32)
  io.sub32       := Fp16Ops.fp32_sub(io.a32, io.b32)
  io.a32_to_fp16 := Fp16Ops.fp32_to_fp16(io.a32)
  io.sum16       := Fp16Ops.fp16_add(io.a16, io.b16)    // 验证自动受益
  io.prod16      := Fp16Ops.fp16_mul(io.a16, io.b16)
}
```

### 验证覆盖 (reviewer Issue 10: tie cases 必须定向)

| 类别 | 样本量 | 来源 |
|---|---|---|
| 均匀随机 normal fp32 | 10000 | 两输入随机指数 ∈ [1, 254], mantissa 随机 |
| 均匀随机 subnormal | 2000 | 输入 exp = 0, mantissa 非零 |
| ±0, ±Inf, NaN | 所有组合 (9 × 9 = 81) | 枚举 |
| 极值 | 64 | 最小/最大 normal, 最小/最大 subnormal |
| RNE tie vectors (定向) | 5000 | 构造 `G=1, R=0, S=0` 组合 (见下) |
| exp_diff 边界 (fp32_add) | 扫描 | exp_diff ∈ {0, 1, 2, 23, 24, 25, 26, 27, 254} 各 100 样本 |
| fp16_exp_raw 边界 (fp32_to_fp16) | 扫描 | fp16_exp_raw ∈ {-12, -11, -10, -9, -1, 0, 1, 30, 31} 各 100 样本 |
| cancellation (fp32_add) | 扫描 | `(1 + k*2^-23) - 1`, k ∈ [1, 10000] |
| fp32_mul subnormal 产出 | 500 | a_exp + b_exp - 127 ∈ [-149, 0] 的构造 |
| fp16 路径覆盖 (Issue 9) | 5000 | fp16_add/mul 随机 + tie |

**RNE tie case 定向构造**:
```python
# fp32_to_fp16 tie: sig24[12]=1, sig24[11:0]=0
for exp in range(-15, 32):
    for lsb in [0, 1]:
        mantissa = (lsb << 13) | 0x1000   # bit[13]=lsb, bit[12]=G=1, bit[11:0]=0
        # 构造 fp32 raw, 送入 DUT, 期望:
        #   lsb=0 → round to even (stay)
        #   lsb=1 → round up

# fp32_add tie: a 与 b 对齐后精确 G=1, R=0, S=0
# 简单构造: a = 1.0, b = 2^-24 (exp_diff=23, 对齐后 small_aligned=0.5 于 bit[1], G=1, R=S=0)
# LSB=0 → stay; 令 a mantissa LSB=1 可触发 "round-to-even stay"
```

**NaN 比对 (reviewer Issue 8)**:
```python
if np.isnan(ref):
    assert is_fp32_nan(rtl), f"RTL produced non-NaN for NaN ref: rtl={rtl:x}"
    continue  # 不比对 payload
```

约定 RTL NaN payload = canonical qNaN `0x7FC00000`; 测试放宽为 "只要 rtl 是某种 NaN 即 pass".

### 回归

1. **cocotb 单模块**: ReduceUnit / VecAlu / LutUnit / MacArrayV2 全部 Verilator + Icarus 跑. 预期 all pass. **量化阈值 (reviewer Issue 13)**: 若有 golden 值更新, 每个必须在 commit message / findings 中给出: (a) 具体样本输入, (b) 旧 RTL 输出, (c) 新 RTL 输出, (d) numpy 参考, (e) 说明新值更符合 RNE. 可接受更新 ≤ 5 个.
2. **Python sim 全量**: `pytest sim/test/ -v` (1795 tests). 预期 pass ≥ 1793 (最多 2 golden 更新, 理由同上).
3. **fullsim layer 0** (`test_pythia_70m_single_token` FULLSIM_MAX_LAYERS=1): 
   - pc=144 R11 → 1517 (bit-exact)
   - pc=1219 packed L1 bit-exact ref
   - hidden state max_diff: 从 5.34 → 期望 < 0.1 (fp16 量化底噪水平)

### Python sim (reviewer Issue 14)

审查确认 `sim/reduce.py` / `sim/vec.py` 全部基于 `np.float32` / `np.float16`, **无自研 fp emulation**. numpy 是 IEEE 754 RNE 合规, 自动作为 golden 参考. 无需同步修改.

---

## 风险

### 时序 (reviewer Issue 12)

修正后关键路径估算:
- `fp32_add` 整条: ~5-7 级 barrel shifter (26-bit) + 5 级 26-bit OR tree + 3 级 48-bit CLZ + 2 级 27-bit 加法 + 24-bit RNE 加法. 比现有实现增加 ~20% 门延.
- `fp32_to_fp16`: ~4 级 27-bit barrel shifter + 3 级 27-bit OR tree + 11-bit RNE 加法. 相对较轻.
- `fp32_mul`: 24x24 乘法器 (28nm 已有 DSP IP 可用) + 22-bit OR tree + 24-bit RNE 加法. 乘法器主导, 其他可忽略.

28nm 500MHz (2ns cycle) 下, 单周期组合路径预算 ~200 门延. 修正后的 fp32_add 粗估 ~120-150 门延, 应可收敛. **若综合发现 Fmax < 500MHz**:
- 方案 a: 把对齐+sticky 切出单独 pipeline stage (+1 cycle), 需改 VecAlu / ReduceUnit 状态机.
- 方案 b: 只在 REDUCE 的 FP32 树上精确 RNE, 其他路径保留 round-half-up (妥协方案).

时序修复 **超出本 spec 范围**, 作为后续 timing-closure task 处理.

### 回归 (Python sim + cocotb)

- `fp16_add`/`fp16_mul` 修后结果可能有微差 (原 G-only 有偏, 新 RNE 无偏). 1795 Python sim tests 预期 ≤ 2 golden 更新. 量化阈值见上.
- cocotb MacArrayV2 / VecAlu 相关 test 可能需同样 golden 更新. 每次更新必须留证据链.

### subnormal 输出的实现复杂度

fp32_add 和 fp32_mul 的 subnormal 输出路径 (final_exp < 1) 是最复杂的, 建议:
- 抽出辅助函数 `def normalizeToSubnormal(full_sig: UInt, final_exp: SInt): (UInt, UInt)` 复用.
- 单独针对 subnormal 产出场景做 500+ vector 测试.

---

## 交付

1. `rtl/src/main/scala/pllu/Fp16Ops.scala`: 三个函数重写 + 可选辅助函数.
2. `rtl/src/main/scala/pllu/test/Fp16OpsTestHarness.scala`: 新增 BlackBox wrapper.
3. `test/cocotb_tests/test_fp16ops_rne.py`: 20000+ 样本 bit-exact 测试.
4. `devlog/findings/step82-fp32-rne-fix.md`: 实施记录, 回归数据, 精度前后对比, 任何 golden 更新的证据链.
5. `PROGRESS.md`: RT-FULL-15 从 P1 → 已完成, 记录 Phase 4.
