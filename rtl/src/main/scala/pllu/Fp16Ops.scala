package pllu

import spinal.core._

/** IEEE 754 FP16 运算辅助对象
  *
  * FP16格式: [15]=sign, [14:10]=exponent(5-bit, bias=15), [9:0]=mantissa(10-bit, hidden bit)
  * 特殊值: 0x0000=+0, 0x8000=-0, 0x7C00=+inf, 0xFC00=-inf, exp=31&man!=0 -> NaN
  *
 * 注意: FP16 计算需要保留次正规数 (subnormal)，与 Python/numpy 参考保持一致。
  *
  * 提供: 比较、乘法、加法、减法 (纯组合逻辑)
  */
object Fp16Ops {
  val EXP_BITS = 5
  val MAN_BITS = 10
  val BIAS     = 15

  /** 提取 FP16 字段 */
  def sign(a: Bits): Bool        = a(15)
  def exp(a: Bits): UInt         = a(14 downto 10).asUInt
  def man(a: Bits): UInt         = a(9 downto 0).asUInt

  /** 是否为零 (包括 +0 和 -0) */
  def isZero(a: Bits): Bool      = (a(14 downto 0) === B(0, 15 bits))

  /** 是否为 Inf */
  def isInf(a: Bits): Bool       = (exp(a) === 31) && (man(a) === 0)

  /** 是否为 NaN */
  def isNaN(a: Bits): Bool       = (exp(a) === 31) && (man(a) =/= 0)

  /** Flush denormalized FP16 to signed zero (preserve sign bit) */
  def fp16_flush_denorm(x: Bits): Bits = {
    val isDenorm = x(14 downto 10) === 0 && x(9 downto 0) =/= 0
    Mux(isDenorm, x(15) ## B(0, 15 bits), x)
  }

  /** FP16 比较: a > b — NaN 守卫: IEEE 754 规定 NaN 参与比较结果为 False */
  def fp16_gt(a: Bits, b: Bits): Bool = {
    Mux(isNaN(a) || isNaN(b), False, {
      val sa = sign(a)
      val sb = sign(b)
      val ma = a(14 downto 0).asUInt
      val mb = b(14 downto 0).asUInt
      ((!sa) && sb && !(isZero(a) && isZero(b))) ||
      ((!sa) && (!sb) && (ma > mb)) ||
      (sa && sb && (ma < mb))
    })
  }

  /** FP16 比较: a >= b — NaN 守卫 */
  def fp16_ge(a: Bits, b: Bits): Bool = {
    Mux(isNaN(a) || isNaN(b), False, !fp16_gt(b, a))
  }

  // =========================================================================
  // FP16 乘法 (纯组合逻辑)
  // =========================================================================
  def fp16_mul(a: Bits, b: Bits): Bits = {
    fp32_to_fp16(fp32_mul(fp16_to_fp32(a), fp16_to_fp32(b)))
  }

  // =========================================================================
  // FP16 加法 (纯组合逻辑)
  //
  // 步骤:
  //   1. 特殊值 (NaN, Inf, Zero)
  //   2. 比较指数, swap 使 large 是较大指数
  //   3. 将 small 尾数右移 exp_diff 位对齐
  //   4. 根据符号做有效加法或有效减法
  //   5. 归一化 (前导零计数 + 左移)
  //   6. 舍入
  //   7. 溢出/下溢检查
  // =========================================================================
  def fp16_add(a: Bits, b: Bits): Bits = {
    fp32_to_fp16(fp32_add(fp16_to_fp32(a), fp16_to_fp32(b)))
  }

  /** FP16 减法: a - b = a + (-b) */
  def fp16_sub(a: Bits, b: Bits): Bits = {
    fp32_to_fp16(fp32_sub(fp16_to_fp32(a), fp16_to_fp32(b)))
  }

  // =========================================================================
  // CLZ (Count Leading Zeros) 分治法
  // =========================================================================
  def clz4(x: UInt): UInt = {
    val result = UInt(3 bits)
    when (x(3)) {
      result := U(0, 3 bits)
    } .elsewhen (x(2)) {
      result := U(1, 3 bits)
    } .elsewhen (x(1)) {
      result := U(2, 3 bits)
    } .elsewhen (x(0)) {
      result := U(3, 3 bits)
    } .otherwise {
      result := U(4, 3 bits)
    }
    result
  }

  def clz8(x: UInt): UInt = {
    val upper = x(7 downto 4)
    val lower = x(3 downto 0)
    val upperZero = (upper === 0)
    val half = Mux(upperZero, lower, upper)
    val clz4val = clz4(half)
    Mux(upperZero, U(4, 4 bits) + clz4val.resize(4), clz4val.resize(4))
  }

  def clz16(x: UInt): UInt = {
    val upper = x(15 downto 8)
    val lower = x(7 downto 0)
    val upperZero = (upper === 0)
    val half = Mux(upperZero, lower, upper)
    val clz8val = clz8(half)
    Mux(upperZero, U(8, 5 bits) + clz8val.resize(5), clz8val.resize(5))
  }

  def clz32(x: UInt): UInt = {
    val upper = x(31 downto 16)
    val lower = x(15 downto 0)
    val upperZero = (upper === 0)
    val half = Mux(upperZero, lower, upper)
    val clz16val = clz16(half)
    Mux(upperZero, U(16, 6 bits) + clz16val.resize(6), clz16val.resize(6))
  }

  // =========================================================================
  // INT32 -> FP16 转换 (CLZ 分治法优化)
  // =========================================================================
  def int32ToFp16(x: SInt): Bits = {
    val result = Bits(16 bits)
    val is_neg  = x.msb
    val abs_val = Mux(is_neg, (-x).asUInt, x.asUInt)

    when (x === 0) {
      result := B(0, 16 bits)
    } .otherwise {
      val lz = clz32(abs_val)

      // FP16 指数 = (31 - lz) + 15 (bias) = 46 - lz
      val raw_exp = (U(46, 7 bits) - lz.resize(7))

      // 归一化: 将 abs_val 左移 lz 位, 隐含位在 bit[31]
      val shifted = (abs_val |<< lz)  // 32 bits, MSB = 1 (隐含位)
      // 尾数: bit[30:21] (去掉隐含位[31], 取高10位)
      val raw_man   = shifted(30 downto 21)
      // 舍入位: bit[20]
      val round_bit = shifted(20)

      // 舍入
      val man_plus  = (raw_man.resize(11) + round_bit.asUInt.resize(11))
      val man_carry = man_plus(10)
      val final_exp = (raw_exp + man_carry.asUInt.resize(7))
      val final_man = UInt(10 bits)
      when (man_carry) {
        final_man := 0
      } .otherwise {
        final_man := man_plus(9 downto 0)
      }

      when (final_exp >= 31) {
        // 溢出: +/- Inf
        result := is_neg ## B"5'b11111" ## B"10'b0000000000"
      } .elsewhen (final_exp === 0) {
        result := is_neg ## B(0, 15 bits)
      } .otherwise {
        result := is_neg ## final_exp(4 downto 0).asBits ## final_man.asBits
      }
    }
    result
  }

  // =========================================================================
  // FP32 辅助函数与常量
  // =========================================================================
  val FP32_EXP_BITS = 8
  val FP32_MAN_BITS = 23
  val FP32_BIAS = 127

  def fp32_sign(a: Bits): Bool   = a(31)
  def fp32_exp(a: Bits): UInt    = a(30 downto 23).asUInt
  def fp32_man(a: Bits): UInt    = a(22 downto 0).asUInt
  def fp32_isZero(a: Bits): Bool = (a(30 downto 0) === B(0, 31 bits))
  def fp32_isInf(a: Bits): Bool  = (fp32_exp(a) === 255) && (fp32_man(a) === 0)
  def fp32_isNaN(a: Bits): Bool  = (fp32_exp(a) === 255) && (fp32_man(a) =/= 0)

  // =========================================================================
  // CLZ48: 48-bit 前导零计数 (FP32 加法归一化用)
  // =========================================================================
  def clz48(x: UInt): UInt = {
    val upper = x(47 downto 32)
    val lower = x(31 downto 0)
    val upperZero = (upper === 0)
    val half16 = Mux(upperZero, lower(31 downto 16), upper)
    val clz16val = clz16(half16)
    val upper32clz = Mux(upperZero, U(16, 6 bits) + clz16val.resize(6), clz16val.resize(6))

    val lower16 = lower(15 downto 0)
    val clz_lower16 = clz16(lower16)
    val full32clz = Mux(lower(31 downto 16) === 0,
      U(16, 6 bits) + clz_lower16.resize(6),
      clz16(lower(31 downto 16)).resize(6))

    // upper32 是 x(47 downto 16), lower16 是 x(15 downto 0)
    // 重新用分治: 上 32 bits, 下 16 bits
    val upper32 = x(47 downto 16)
    val upper32Zero = (upper32 === 0)
    val clz32val = clz32(upper32)
    Mux(upper32Zero, U(32, 6 bits) + clz16(x(15 downto 0)).resize(6), clz32val)
  }

  // =========================================================================
  // FP16 → FP32 扩展 (纯组合逻辑)
  //
  // sign 直接复制
  // exp: normal → exp + 112；subnormal 通过 leading-one 规范化后映射到 FP32 normal
  // man: normal 直接复制高位；subnormal 先左移把最高位移到隐含位
  // =========================================================================
  def fp16_to_fp32(a: Bits): Bits = {
    val result = Bits(32 bits)

    val s = sign(a)
    val e = exp(a)
    val m = man(a)

    when (e === 0) {
      when (m === 0) {
        result := s ## B(0, 31 bits)
      } .otherwise {
        val lz16 = clz16(m.resize(16))
        val lz10 = (lz16 - U(6, 5 bits)).resize(5)
        val shift = (lz10 + U(1, 5 bits)).resize(5)
        val normalized = UInt(11 bits)
        normalized := m.resize(11) |<< shift
        val fp32_e = (U(113, 8 bits) - shift.resize(8)).asBits
        val fp32_m = normalized(9 downto 0).asBits ## B(0, 13 bits)
        result := s ## fp32_e ## fp32_m
      }
    } .elsewhen (e === 31) {
      result := s ## B"8'hFF" ## m.asBits ## B(0, 13 bits)
    } .otherwise {
      result := s ## (e.resize(8) + U(112, 8 bits)).asBits ## m.asBits ## B(0, 13 bits)
    }
    result
  }

  // =========================================================================
  // FP32 subnormal 输出辅助: 把"已归一化"的 fp32 → subnormal raw bits
  // =========================================================================
  /** 把"已归一化"的 fp32 (implicit_man ∈ [2^23, 2^24), exp ≤ 0) 转为 fp32 subnormal 输出.
    *
    * 用于 fp32_add / fp32_mul 的 subnormal 输出分支. 内部做二次 RNE.
    *
    * @param implicit_man 24-bit, bit[23] = implicit 1
    * @param final_exp    10-bit signed, ≤ 0 时走此路径 (正常值范围 [-149, 0])
    * @param sign         结果符号
    * @param existing_sticky 上游积累的 sticky (来自对齐 / 归一化)
    */
  def fp32NormalizedToSubnormal(
      implicit_man: UInt,
      final_exp: SInt,
      sign: Bool,
      existing_sticky: Bool
  ): Bits = {
    val result = Bits(32 bits)
    val shift = (S(1, 10 bits) - final_exp).asUInt.resize(8)         // ∈ [1, 150]
    val safe_shift = Mux(shift > U(26, 8 bits), U(26, 5 bits), shift.resize(5))

    val sig_ext = (implicit_man @@ U(0, 2 bits)).resize(26)          // 26 bit, bit[25]=implicit 1
    val shifted = (sig_ext |>> safe_shift).resize(26)
    val mask    = ((U(1, 27 bits) |<< safe_shift) - U(1))(25 downto 0)
    val lost    = (sig_ext & mask).orR

    val sub_man = shifted(24 downto 2)
    val sub_G   = shifted(1)
    val sub_R   = shifted(0)
    // 饱和 shift > 26 时 implicit 1 完全落入 sticky
    val shift_sat_sticky = (shift > U(26, 8 bits)) && sig_ext.orR
    val sub_sticky = lost || existing_sticky || shift_sat_sticky

    val sub_round_up = sub_G && (sub_R || sub_sticky || sub_man(0))
    val sub_man_plus = sub_man.resize(24) + sub_round_up.asUInt.resize(24)
    val sub_carry    = sub_man_plus(23)
    // 若 carry: mantissa=0, exp 从 0 升到 1 (subnormal→normal)
    val out_exp = Mux(sub_carry, B(1, 8 bits), B(0, 8 bits))
    val out_man = Mux(sub_carry, U(0, 23 bits), sub_man_plus(22 downto 0))
    result := sign ## out_exp ## out_man.asBits
    result
  }

  // =========================================================================
  // FP32 加法 (纯组合逻辑, IEEE 754 RNE)
  //
  // 修正 v3:
  //   - sticky_align 独立追踪, 注入 small_27[0] 使减法自然吸收 borrow
  //   - 归一化后 S = normalized[0] || sticky_align || sticky_shift
  //   - RNE: round_up = G && (R || S || LSB)
  //   - 支持 fp32 subnormal 输出 (final_exp ∈ [-149, 0])
  // =========================================================================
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
    .elsewhen (a_is_zero && b_is_zero) {
      // IEEE 754 RNE: -0 + -0 = -0, 其他组合 = +0
      result := (a_sign && b_sign) ## B(0, 31 bits)
    }
    .elsewhen (a_is_zero) { result := b }
    .elsewhen (b_is_zero) { result := a }
    .otherwise {
      // Subnormal: implicit bit = 0, effective biased exp = 1
      val a_is_sub = (a_exp === U(0, 8 bits))
      val b_is_sub = (b_exp === U(0, 8 bits))
      val a_implicit = Mux(a_is_sub, U(0, 1 bits), U(1, 1 bits))
      val b_implicit = Mux(b_is_sub, U(0, 1 bits), U(1, 1 bits))
      val a_eff_exp  = Mux(a_is_sub, U(1, 8 bits), a_exp)
      val b_eff_exp  = Mux(b_is_sub, U(1, 8 bits), b_exp)
      val a_full = a_implicit @@ a_man          // 24 bit
      val b_full = b_implicit @@ b_man
      val swap   = (b_eff_exp > a_eff_exp) || ((b_eff_exp === a_eff_exp) && (b_full > a_full))
      val large_sign = Mux(swap, b_sign, a_sign)
      val small_sign = Mux(swap, a_sign, b_sign)
      val large_exp  = Mux(swap, b_eff_exp, a_eff_exp)
      val small_exp  = Mux(swap, a_eff_exp, b_eff_exp)
      val large_full = Mux(swap, b_full, a_full)
      val small_full = Mux(swap, a_full, b_full)
      val exp_diff   = (large_exp - small_exp).resize(8)

      // 对齐到 27-bit, 独立 sticky_align
      val large_27      = large_full @@ U(0, 3 bits)                 // 27 bit
      val small_27_pre  = small_full @@ U(0, 3 bits)
      val small_aligned = UInt(27 bits)
      val sticky_align  = Bool()
      when (exp_diff >= U(27, 8 bits)) {
        small_aligned := 0
        sticky_align  := small_27_pre.orR
      } .otherwise {
        small_aligned := (small_27_pre |>> exp_diff.resize(5))
        val mask = (((U(1, 28 bits) |<< exp_diff.resize(5)) - U(1))(26 downto 0))
        sticky_align := (small_27_pre & mask).orR
      }
      // 注入 sticky 到 bit[0], 让减法/加法自然吸收
      val small_27 = small_aligned | sticky_align.asUInt.resize(27)

      // 加/减
      val eff_sub = (large_sign =/= small_sign)
      val man_sum = UInt(28 bits)
      when (eff_sub) { man_sum := large_27.resize(28) - small_27.resize(28) }
      .otherwise     { man_sum := large_27.resize(28) + small_27.resize(28) }
      val res_sign = large_sign

      when (man_sum === U(0, 28 bits)) { result := B(0, 32 bits) }
      .otherwise {
        // 归一化: 目标 MSB 在 bit[26]
        val man_sum_48 = man_sum.resize(48)
        val lz = clz48(man_sum_48)                                   // 0..48
        val msb_pos = (U(47, 6 bits) - lz.resize(6))                 // 0..47
        val normalized   = UInt(28 bits)
        val sticky_shift = Bool()
        val res_exp_raw  = SInt(10 bits)
        when (msb_pos > U(26, 6 bits)) {
          val shift_r = (msb_pos - U(26, 6 bits)).resize(5)
          normalized   := (man_sum |>> shift_r).resize(28)
          val mask_r   = ((U(1, 29 bits) |<< shift_r) - U(1))(27 downto 0)
          sticky_shift := (man_sum & mask_r).orR
          res_exp_raw  := large_exp.resize(10).asSInt + shift_r.resize(10).asSInt
        } .elsewhen (msb_pos < U(26, 6 bits)) {
          val shift_l = (U(26, 6 bits) - msb_pos).resize(5)
          normalized   := (man_sum |<< shift_l).resize(28)
          sticky_shift := False
          res_exp_raw  := large_exp.resize(10).asSInt - shift_l.resize(10).asSInt
        } .otherwise {
          normalized   := man_sum
          sticky_shift := False
          res_exp_raw  := large_exp.resize(10).asSInt
        }

        // RNE: [bit26 = implicit 1] [bit25:3 = mantissa 23] [bit2 = G] [bit1 = R] [bit0 = residual]
        val result_man = normalized(25 downto 3)
        val g_bit      = normalized(2)
        val r_bit      = normalized(1)
        val sticky_bit = normalized(0) || sticky_align || sticky_shift

        val round_up  = g_bit && (r_bit || sticky_bit || result_man(0))
        val man_plus  = result_man.resize(24) + round_up.asUInt.resize(24)
        val man_carry = man_plus(23)
        val final_exp = res_exp_raw + man_carry.asUInt.resize(10).asSInt
        val final_man = Mux(man_carry, U(0, 23 bits), man_plus(22 downto 0))

        when (final_exp >= S(255, 10 bits)) {
          result := res_sign ## B"8'hFF" ## B(0, 23 bits)
        }
        .elsewhen (final_exp >= S(1, 10 bits)) {
          result := res_sign ## final_exp(7 downto 0).asBits ## final_man.asBits
        }
        .elsewhen (final_exp >= S(-149, 10 bits)) {
          result := fp32NormalizedToSubnormal(
            U(1, 1 bits) @@ final_man,
            final_exp,
            res_sign,
            sticky_align || sticky_shift
          )
        }
        .otherwise { result := res_sign ## B(0, 31 bits) }
      }
    }
    result
  }

  // =========================================================================
  // FP32 → FP16 截断 (含舍入, 纯组合逻辑)
  //
  // sign 直接复制
  // exp: normal 走 exp - 112；当指数落到 [-24, -15] 时生成 FP16 subnormal
  // man: 保留 round-to-nearest，避免把 subnormal 无条件刷成 0
  // =========================================================================
  /** FP32 → FP16 转换, IEEE 754 round-to-nearest-even.
    *
    * 统一路径处理 normal / subnormal / overflow / 保险丝 underflow.
    * 对 fp16_exp_raw ∈ [-14, 0] 都走 subnormal 路径, 通过 eff_shift=shift-2
    * 把 G/R 对齐到 bit[1:0], mantissa 在 bit[11:2].
    *
    * 修正 v3: 原实现 e<103 过早 FTZ + round-half-up (无 sticky).
    * 新实现: G/R/S 完整 RNE, subnormal 统一处理.
    */
  def fp32_to_fp16(a: Bits): Bits = {
    val result = Bits(16 bits)
    val s = fp32_sign(a)
    val e = fp32_exp(a)
    val m = fp32_man(a)
    val sig24 = (U(1, 1 bits) @@ m)                            // 24 bit, bit[23]=implicit 1

    val fp16_exp_raw = (e.resize(10).asSInt - S(112, 10 bits)).resize(10)  // 10-bit signed

    val overflow  = fp16_exp_raw >= S(31, 10 bits)
    val normal    = fp16_exp_raw >= S(1, 10 bits) && fp16_exp_raw < S(31, 10 bits)
    val subnormal = fp16_exp_raw <= S(0, 10 bits) && fp16_exp_raw >= S(-14, 10 bits)

    // Normal path G/R/S
    val norm_man = sig24(22 downto 13)
    val norm_G   = sig24(12)
    val norm_R   = sig24(11)
    val norm_S   = sig24(10 downto 0).orR

    // Subnormal path: shift = 14 - fp16_exp_raw ∈ [14, 28]
    //   把 sig24 扩到 32-bit (高位填 0) 避免越界, 右移 (shift-2) 位
    //   让 mantissa 落 shifted[11:2], G=shifted[1], R=shifted[0], 其余入 S
    val shift = (S(14, 6 bits) - fp16_exp_raw.resize(6)).asUInt.resize(5)     // [14, 28]
    val sig32 = U(0, 8 bits) @@ sig24                              // 32 bit
    val eff_shift = (shift - U(2, 5 bits)).resize(5)               // [12, 26]
    val shifted = (sig32 |>> eff_shift)                            // 32 bit
    val sub_man = shifted(11 downto 2)
    val sub_G   = shifted(1)
    val sub_R   = shifted(0)
    val mask_low = ((U(1, 33 bits) |<< eff_shift) - U(1))(31 downto 0)
    val sub_S   = (sig32 & mask_low).orR

    // 4-way Mux 选 G/R/S/mantissa/resultExp
    val resultMan = UInt(10 bits)
    val G         = Bool()
    val R         = Bool()
    val sticky    = Bool()
    val resultExp = SInt(10 bits)
    when (normal) {
      resultMan := norm_man
      G         := norm_G
      R         := norm_R
      sticky    := norm_S
      resultExp := fp16_exp_raw
    } .elsewhen (subnormal) {
      resultMan := sub_man
      G         := sub_G
      R         := sub_R
      sticky    := sub_S
      resultExp := S(0, 10 bits)
    } .elsewhen (overflow) {
      resultMan := U(0, 10 bits)
      G         := False
      R         := False
      sticky    := False
      resultExp := S(31, 10 bits)
    } .otherwise {
      // 保险丝 underflow: fp16_exp_raw < -14, 值远小于 0.5 × minSubnormal → round to 0
      resultMan := U(0, 10 bits)
      G         := False
      R         := False
      sticky    := sig24.orR
      resultExp := S(0, 10 bits)
    }

    // RNE
    val round_up = G && (R || sticky || resultMan(0))
    val man_plus = resultMan.resize(11) + round_up.asUInt.resize(11)
    val man_carry = man_plus(10)
    val final_exp = resultExp + man_carry.asUInt.resize(10).asSInt
    val final_man = Mux(man_carry, U(0, 10 bits), man_plus(9 downto 0))

    // 输出合成
    when (fp32_isNaN(a))       { result := B"16'h7E00" }
    .elsewhen (fp32_isInf(a))  { result := s ## B"5'b11111" ## B"10'b0000000000" }
    .elsewhen (fp32_isZero(a)) { result := s ## B(0, 15 bits) }
    .elsewhen (final_exp >= S(31, 10 bits))      { result := s ## B"5'b11111" ## B"10'b0000000000" }
    .elsewhen (final_exp === S(0, 10 bits))      { result := s ## B(0, 5 bits) ## final_man.asBits }
    .elsewhen (final_exp > S(0, 10 bits))        { result := s ## final_exp(4 downto 0).asBits ## final_man.asBits }
    .otherwise                                   { result := s ## B(0, 15 bits) }
    result
  }

  /** FP32 减法: a - b = a + (-b) */
  def fp32_sub(a: Bits, b: Bits): Bits = {
    val neg_b = (~b(31)) ## b(30 downto 0)
    fp32_add(a, neg_b)
  }

  /** FP32 大于比较: a > b */
  def fp32_gt(a: Bits, b: Bits): Bool = {
    val a_s = fp32_sign(a)
    val b_s = fp32_sign(b)
    val a_mag = a(30 downto 0).asUInt
    val b_mag = b(30 downto 0).asUInt
    val a_zero = fp32_isZero(a)
    val b_zero = fp32_isZero(b)
    val result = Bool()
    when (fp32_isNaN(a) || fp32_isNaN(b)) {
      result := False
    } .elsewhen (a_zero && b_zero) {
      result := False
    } .elsewhen (!a_s && b_s) {
      // positive > negative (除非都是零，已处理)
      result := !(a_zero && b_zero)
    } .elsewhen (a_s && !b_s) {
      result := False
    } .elsewhen (!a_s) {
      result := (a_mag > b_mag)
    } .otherwise {
      result := (a_mag < b_mag)
    }
    result
  }

  /** FP32 乘法, IEEE 754 round-to-nearest-even.
    *
    * 修正 v3:
    *   - 正确的 G/R/S 提取 + RNE (G=prod_norm[23], R=prod_norm[22], S=prod_norm[21:0].orR)
    *   - subnormal 输入: implicit bit = 0, eff_exp = 1
    *   - subnormal 输出: 复用 fp32NormalizedToSubnormal
    *   - 去 FTZ, 支持 final_exp ∈ [-149, 0]
    *   - clz48 统一归一化 (鲁棒处理 subnormal × subnormal / subnormal × normal)
    */
  def fp32_mul(a: Bits, b: Bits): Bits = {
    val result = Bits(32 bits)
    val a_sign = fp32_sign(a); val b_sign = fp32_sign(b)
    val a_exp  = fp32_exp(a);  val b_exp  = fp32_exp(b)
    val a_man  = fp32_man(a);  val b_man  = fp32_man(b)
    val a_is_zero = fp32_isZero(a); val b_is_zero = fp32_isZero(b)
    val a_is_inf  = fp32_isInf(a);  val b_is_inf  = fp32_isInf(b)
    val a_is_nan  = fp32_isNaN(a);  val b_is_nan  = fp32_isNaN(b)
    val a_is_sub  = (a_exp === 0) && (a_man =/= 0)
    val b_is_sub  = (b_exp === 0) && (b_man =/= 0)

    val res_sign = a_sign ^ b_sign

    when (a_is_nan || b_is_nan) {
      result := B"32'h7FC00000"
    } .elsewhen ((a_is_inf && b_is_zero) || (a_is_zero && b_is_inf)) {
      result := B"32'h7FC00000"                         // inf × 0 = NaN
    } .elsewhen (a_is_inf || b_is_inf) {
      result := res_sign ## B"8'hFF" ## B(0, 23 bits)
    } .elsewhen (a_is_zero || b_is_zero) {
      result := res_sign ## B(0, 31 bits)
    } .otherwise {
      // 处理 subnormal 输入: implicit=0, 等效 exp = 1 (IEEE 754)
      val a_full    = Mux(a_is_sub, U(0, 1 bits) @@ a_man, U(1, 1 bits) @@ a_man)  // 24 bit
      val b_full    = Mux(b_is_sub, U(0, 1 bits) @@ b_man, U(1, 1 bits) @@ b_man)
      val a_eff_exp = Mux(a_is_sub, U(1, 8 bits), a_exp)
      val b_eff_exp = Mux(b_is_sub, U(1, 8 bits), b_exp)

      val product = (a_full * b_full).resize(48)        // 48 bit, [0, 2^48)

      // 用 clz48 统一归一化: 找 product 的 MSB 位置
      // product 不为 0 (a_full/b_full 都非零, 否则已在 is_zero 分支)
      val lz = clz48(product)                           // 0..47 (product != 0 时)
      // msb_pos = 47 - lz; 要把 MSB 移到 bit[47]: shift_l = lz
      val shift_l = lz.resize(6)
      val prod_normalized = (product |<< shift_l).resize(48)
      // 两个 implicit-1 normal 相乘: a ∈ [1,2), b ∈ [1,2), product ∈ [1,4). 若 bit47=1
      // (product ≥ 2), 结果指数 = a_exp + b_exp - 127 + 1. 若 bit46=1 (product ∈ [1,2)),
      // 结果指数 = a_exp + b_exp - 127. 一般, final_exp = a_exp + b_exp - 127 + (msb_pos - 46)
      //                                              = a_eff_exp + b_eff_exp - 126 - lz.
      val res_exp_base = a_eff_exp.resize(10).asSInt +
                         b_eff_exp.resize(10).asSInt - S(126, 10 bits)
      val final_exp = res_exp_base - shift_l.resize(10).asSInt

      // RNE 提取 (prod_normalized[47]=implicit 1, prod_normalized[46:24]=mantissa)
      val result_man = prod_normalized(46 downto 24)
      val g_bit      = prod_normalized(23)
      val r_bit      = prod_normalized(22)
      val sticky_bit = prod_normalized(21 downto 0).orR

      val round_up = g_bit && (r_bit || sticky_bit || result_man(0))
      val man_plus = result_man.resize(24) + round_up.asUInt.resize(24)
      val man_carry = man_plus(23)
      val final_exp_rounded = final_exp + man_carry.asUInt.resize(10).asSInt
      val final_man = Mux(man_carry, U(0, 23 bits), man_plus(22 downto 0))

      when (final_exp_rounded >= S(255, 10 bits)) {
        result := res_sign ## B"8'hFF" ## B(0, 23 bits)   // overflow → Inf
      } .elsewhen (final_exp_rounded >= S(1, 10 bits)) {
        result := res_sign ## final_exp_rounded(7 downto 0).asBits ## final_man.asBits
      } .elsewhen (final_exp >= S(-149, 10 bits)) {
        // subnormal 输出: 用 pre-round 24-bit normalized mantissa + pre-round exp +
        // 低位 sticky, 让 fp32NormalizedToSubnormal 单次 RNE 避免双重舍入.
        result := fp32NormalizedToSubnormal(
          prod_normalized(47 downto 24),
          final_exp,
          res_sign,
          prod_normalized(23 downto 0).orR
        )
      } .otherwise {
        result := res_sign ## B(0, 31 bits)               // underflow → ±0
      }
    }
    result
  }
}
