package pllu

import spinal.core._

/** IEEE 754 FP16 运算辅助对象
  *
  * FP16格式: [15]=sign, [14:10]=exponent(5-bit, bias=15), [9:0]=mantissa(10-bit, hidden bit)
  * 特殊值: 0x0000=+0, 0x8000=-0, 0x7C00=+inf, 0xFC00=-inf, exp=31&man!=0 -> NaN
  *
  * 注意: 所有运算使用 Flush-to-Zero (FTZ) 策略 — denormalized 数 flush 为 0, 匹配 GPU FTZ 模式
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
    val a_f = fp16_flush_denorm(a)
    val b_f = fp16_flush_denorm(b)
    val result = Bits(16 bits)

    val a_sign = sign(a_f)
    val b_sign = sign(b_f)
    val a_exp  = exp(a_f)
    val b_exp  = exp(b_f)
    val a_man  = man(a_f)
    val b_man  = man(b_f)
    val res_sign = a_sign ^ b_sign

    val a_is_zero = isZero(a_f)
    val b_is_zero = isZero(b_f)
    val a_is_inf  = isInf(a_f)
    val b_is_inf  = isInf(b_f)
    val a_is_nan  = isNaN(a_f)
    val b_is_nan  = isNaN(b_f)

    when (a_is_nan || b_is_nan) {
      result := B"16'h7E00"
    } .elsewhen ((a_is_inf && b_is_zero) || (a_is_zero && b_is_inf)) {
      result := B"16'h7E00"
    } .elsewhen (a_is_inf || b_is_inf) {
      result := res_sign ## B"5'b11111" ## B"10'b0000000000"
    } .elsewhen (a_is_zero || b_is_zero) {
      result := res_sign ## B(0, 15 bits)
    } .otherwise {
      // 带隐含位的尾数: 1.mantissa (11 bits)
      val a_full = (U(1, 1 bits) @@ a_man)  // 11 bits
      val b_full = (U(1, 1 bits) @@ b_man)  // 11 bits

      // 乘法: 11 x 11 = 22 bits
      // 结果格式: product[21:0], 隐含位乘积在 [21] 或 [20]
      // 范围: [1.0 * 1.0, 2.0 * 2.0) = [1.0, 4.0)
      // 如果 product[21] = 1: 值 >= 2.0, 需要右移1位, 指数+1
      // 如果 product[21] = 0: 值在 [1.0, 2.0), product[20] = 1
      val product = (a_full * b_full)  // 22 bits

      val prod_msb = product(21)

      // 指数: a_exp + b_exp - bias + (prod_msb ? 1 : 0)
      // 使用有符号计算防止溢出
      val exp_sum = (a_exp.resize(8).asSInt + b_exp.resize(8).asSInt -
                     S(BIAS, 8 bits) + prod_msb.asUInt.resize(8).asSInt)

      // 归一化的尾数 (去掉隐含位, 取高10位用于结果)
      // 如果 prod_msb: 隐含位在 [21], 尾数 = product[20:11], 舍入位 = product[10]
      // 否则:         隐含位在 [20], 尾数 = product[19:10], 舍入位 = product[9]
      val raw_man = UInt(10 bits)
      val round_bit = Bool()
      when (prod_msb) {
        raw_man   := product(20 downto 11)
        round_bit := product(10)
      } .otherwise {
        raw_man   := product(19 downto 10)
        round_bit := product(9)
      }

      // 舍入 (使用 11 bits 检测溢出)
      val man_plus = (raw_man.resize(11) + round_bit.asUInt.resize(11))
      val man_carry = man_plus(10)  // 舍入导致尾数溢出
      val final_exp = (exp_sum + man_carry.asUInt.resize(8).asSInt)
      val final_man = UInt(10 bits)
      when (man_carry) {
        final_man := 0
      } .otherwise {
        final_man := man_plus(9 downto 0)
      }

      // 溢出/下溢检测
      when (final_exp >= 31) {
        result := res_sign ## B"5'b11111" ## B"10'b0000000000"
      } .elsewhen (final_exp <= 0) {
        result := res_sign ## B(0, 15 bits)
      } .otherwise {
        result := res_sign ## final_exp(4 downto 0).asBits ## final_man.asBits
      }
    }
    result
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
    val a_f = fp16_flush_denorm(a)
    val b_f = fp16_flush_denorm(b)
    val result = Bits(16 bits)

    val a_sign = sign(a_f)
    val b_sign = sign(b_f)
    val a_exp  = exp(a_f)
    val b_exp  = exp(b_f)
    val a_man  = man(a_f)
    val b_man  = man(b_f)

    val a_is_zero = isZero(a_f)
    val b_is_zero = isZero(b_f)
    val a_is_inf  = isInf(a_f)
    val b_is_inf  = isInf(b_f)
    val a_is_nan  = isNaN(a_f)
    val b_is_nan  = isNaN(b_f)

    when (a_is_nan || b_is_nan) {
      result := B"16'h7E00"
    } .elsewhen (a_is_inf && b_is_inf) {
      when (a_sign =/= b_sign) {
        result := B"16'h7E00"
      } .otherwise {
        result := a_f
      }
    } .elsewhen (a_is_inf) {
      result := a_f
    } .elsewhen (b_is_inf) {
      result := b_f
    } .elsewhen (a_is_zero && b_is_zero) {
      result := B(0, 16 bits)
    } .elsewhen (a_is_zero) {
      result := b_f
    } .elsewhen (b_is_zero) {
      result := a_f
    } .otherwise {
      // 带隐含位的尾数 (11 bits: 1.xxxxxxxxxx)
      val a_full = (U(1, 1 bits) @@ a_man)  // 11 bits
      val b_full = (U(1, 1 bits) @@ b_man)  // 11 bits

      // 确定哪个指数更大, swap 保证 large_exp >= small_exp
      val swap = (b_exp > a_exp) || ((b_exp === a_exp) && (b_full > a_full))

      val large_sign = Mux(swap, b_sign, a_sign)
      val small_sign = Mux(swap, a_sign, b_sign)
      val large_exp  = Mux(swap, b_exp,  a_exp)
      val small_exp  = Mux(swap, a_exp,  b_exp)
      val large_man  = Mux(swap, b_full, a_full)
      val small_man  = Mux(swap, a_full, b_full)

      val exp_diff = (large_exp - small_exp).resize(5)  // 0~30

      // 扩展到 13 bits: 11 bit mantissa + 2 guard bits
      // 格式: [12] = 隐含位, [11:2] = mantissa, [1:0] = guard bits
      val large_ext = (large_man @@ U(0, 2 bits))  // 13 bits
      val small_ext = (small_man @@ U(0, 2 bits))  // 13 bits

      // 对齐: small_ext >> exp_diff
      // exp_diff 最大为 30, 超过 13 bits 则结果为 0
      val small_aligned = UInt(13 bits)
      when (exp_diff >= 13) {
        small_aligned := 0
      } .otherwise {
        small_aligned := small_ext |>> exp_diff
      }

      // 有效加法 vs 有效减法
      val eff_sub = (large_sign =/= small_sign)

      // 尾数运算 (14 bits 防溢出)
      val man_sum = UInt(14 bits)
      when (eff_sub) {
        man_sum := large_ext.resize(14) - small_aligned.resize(14)
      } .otherwise {
        man_sum := large_ext.resize(14) + small_aligned.resize(14)
      }

      val res_sign = large_sign

      when (man_sum === 0) {
        result := B(0, 16 bits)
      } .otherwise {
        // 归一化
        // 正常情况: 隐含位在 bit[12] (对应 large_ext 的 bit[12])
        // 加法溢出: bit[13] = 1
        // 减法: 可能需要左移

        // 找到最高位 1 的位置 (14 bits: bit[13] 到 bit[0])
        // msb_pos: 最高位1在哪一位
        val msb_pos = UInt(4 bits)
        msb_pos := 0
        when (man_sum(13)) { msb_pos := 13 }
        .elsewhen (man_sum(12)) { msb_pos := 12 }
        .elsewhen (man_sum(11)) { msb_pos := 11 }
        .elsewhen (man_sum(10)) { msb_pos := 10 }
        .elsewhen (man_sum(9))  { msb_pos := 9 }
        .elsewhen (man_sum(8))  { msb_pos := 8 }
        .elsewhen (man_sum(7))  { msb_pos := 7 }
        .elsewhen (man_sum(6))  { msb_pos := 6 }
        .elsewhen (man_sum(5))  { msb_pos := 5 }
        .elsewhen (man_sum(4))  { msb_pos := 4 }
        .elsewhen (man_sum(3))  { msb_pos := 3 }
        .elsewhen (man_sum(2))  { msb_pos := 2 }
        .elsewhen (man_sum(1))  { msb_pos := 1 }
        .otherwise              { msb_pos := 0 }

        // 归一化: 将最高位1移到 bit[12]
        // shift_amount = msb_pos - 12 (正=右移, 负=左移)
        // 指数调整 = msb_pos - 12 (加法进位+1, 减法消位-N)
        //
        // 新指数 = large_exp + (msb_pos - 12)
        // 尾数: 移位后取 [11:2] (去掉隐含位[12]和 guard bits [1:0])
        // 舍入: bit[1]

        val res_exp = SInt(8 bits)
        res_exp := large_exp.resize(8).asSInt + msb_pos.resize(8).asSInt - S(12, 8 bits)

        // 归一化移位: 使最高位1在 bit[12]
        val normalized = UInt(14 bits)
        switch (msb_pos) {
          is(13) { normalized := man_sum |>> 1 }
          is(12) { normalized := man_sum }
          is(11) { normalized := man_sum |<< 1 }
          is(10) { normalized := man_sum |<< 2 }
          is(9)  { normalized := man_sum |<< 3 }
          is(8)  { normalized := man_sum |<< 4 }
          is(7)  { normalized := man_sum |<< 5 }
          is(6)  { normalized := man_sum |<< 6 }
          is(5)  { normalized := man_sum |<< 7 }
          is(4)  { normalized := man_sum |<< 8 }
          is(3)  { normalized := man_sum |<< 9 }
          is(2)  { normalized := man_sum |<< 10 }
          is(1)  { normalized := man_sum |<< 11 }
          default { normalized := man_sum |<< 12 }
        }

        // 提取尾数: normalized[11:2] (去掉 bit[12] 隐含位, 去掉 [1:0] guard bits)
        val raw_man = normalized(11 downto 2)
        val round_bit = normalized(1)

        // 舍入
        val man_plus = raw_man.resize(11) + round_bit.asUInt.resize(11)
        val man_carry = man_plus(10)
        val final_exp = res_exp + man_carry.asUInt.resize(8).asSInt
        val final_man = UInt(10 bits)
        when (man_carry) {
          final_man := 0
        } .otherwise {
          final_man := man_plus(9 downto 0)
        }

        when (final_exp >= 31) {
          result := res_sign ## B"5'b11111" ## B"10'b0000000000"
        } .elsewhen (final_exp <= 0) {
          result := res_sign ## B(0, 15 bits)
        } .otherwise {
          result := res_sign ## final_exp(4 downto 0).asBits ## final_man.asBits
        }
      }
    }
    result
  }

  /** FP16 减法: a - b = a + (-b) */
  def fp16_sub(a: Bits, b: Bits): Bits = {
    val b_neg = (~b(15)) ## b(14 downto 0)
    fp16_add(a, b_neg)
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
  // exp: 0 → 0 (零/denorm flush), 31 → 255 (inf/nan), else → exp + 112
  // man: 高 10 位复制, 低 13 位补零
  // =========================================================================
  def fp16_to_fp32(a: Bits): Bits = {
    val a_f = fp16_flush_denorm(a)
    val result = Bits(32 bits)

    val s = sign(a_f)
    val e = exp(a_f)
    val m = man(a_f)

    val fp32_e = UInt(8 bits)
    when (e === 0) {
      fp32_e := 0
    } .elsewhen (e === 31) {
      fp32_e := 255
    } .otherwise {
      fp32_e := (e.resize(8) + U(112, 8 bits))
    }

    val fp32_m = Bits(23 bits)
    fp32_m := m.asBits ## B(0, 13 bits)

    result := s ## fp32_e.asBits ## fp32_m
    result
  }

  // =========================================================================
  // FP32 加法 (纯组合逻辑)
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
  def fp32_add(a: Bits, b: Bits): Bits = {
    val result = Bits(32 bits)

    val a_sign = fp32_sign(a)
    val b_sign = fp32_sign(b)
    val a_exp  = fp32_exp(a)
    val b_exp  = fp32_exp(b)
    val a_man  = fp32_man(a)
    val b_man  = fp32_man(b)

    val a_is_zero = fp32_isZero(a)
    val b_is_zero = fp32_isZero(b)
    val a_is_inf  = fp32_isInf(a)
    val b_is_inf  = fp32_isInf(b)
    val a_is_nan  = fp32_isNaN(a)
    val b_is_nan  = fp32_isNaN(b)

    when (a_is_nan || b_is_nan) {
      // quiet NaN
      result := B"32'h7FC00000"
    } .elsewhen (a_is_inf && b_is_inf) {
      when (a_sign =/= b_sign) {
        result := B"32'h7FC00000"  // inf + (-inf) = NaN
      } .otherwise {
        result := a
      }
    } .elsewhen (a_is_inf) {
      result := a
    } .elsewhen (b_is_inf) {
      result := b
    } .elsewhen (a_is_zero && b_is_zero) {
      result := B(0, 32 bits)
    } .elsewhen (a_is_zero) {
      result := b
    } .elsewhen (b_is_zero) {
      result := a
    } .otherwise {
      // 带隐含位的尾数 (24 bits: 1.mmmmmmmmmmmmmmmmmmmmmmm)
      val a_full = (U(1, 1 bits) @@ a_man)  // 24 bits
      val b_full = (U(1, 1 bits) @@ b_man)  // 24 bits

      // 确定哪个指数更大, swap 保证 large_exp >= small_exp
      val swap = (b_exp > a_exp) || ((b_exp === a_exp) && (b_full > a_full))

      val large_sign = Mux(swap, b_sign, a_sign)
      val small_sign = Mux(swap, a_sign, b_sign)
      val large_exp  = Mux(swap, b_exp,  a_exp)
      val small_exp  = Mux(swap, a_exp,  b_exp)
      val large_man  = Mux(swap, b_full, a_full)
      val small_man  = Mux(swap, a_full, b_full)

      val exp_diff = (large_exp - small_exp).resize(8)  // 0~254

      // 扩展到 26 bits: 24 bit mantissa + 2 guard bits
      // 格式: [25] = 隐含位, [24:2] = mantissa, [1:0] = guard bits
      val large_ext = (large_man @@ U(0, 2 bits))  // 26 bits
      val small_ext = (small_man @@ U(0, 2 bits))  // 26 bits

      // 对齐: small_ext >> exp_diff
      val small_aligned = UInt(26 bits)
      when (exp_diff >= 26) {
        small_aligned := 0
      } .otherwise {
        small_aligned := small_ext |>> exp_diff
      }

      // 有效加法 vs 有效减法
      val eff_sub = (large_sign =/= small_sign)

      // 尾数运算 (27 bits 防溢出)
      val man_sum = UInt(27 bits)
      when (eff_sub) {
        man_sum := large_ext.resize(27) - small_aligned.resize(27)
      } .otherwise {
        man_sum := large_ext.resize(27) + small_aligned.resize(27)
      }

      val res_sign = large_sign

      when (man_sum === 0) {
        result := B(0, 32 bits)
      } .otherwise {
        // 归一化
        // 正常情况: 隐含位在 bit[25] (对应 large_ext 的 bit[25])
        // 加法溢出: bit[26] = 1
        // 减法: 可能需要左移

        // 扩展 man_sum 到 48 bits 用于 clz48
        val man_sum_ext = man_sum.resize(48)
        val lz = clz48(man_sum_ext)

        // man_sum 是 27 bits, 最高有效位最多在 bit[26]
        // clz48 中前导零 = 48 - 27 + (27 bits 中的前导零) = 21 + clz_in_27
        // 所以最高位1在 bit[47 - lz] 对应 man_sum 的 bit[47 - lz]
        // 正常隐含位在 bit[25], 我们要把最高位1移到 bit[25]
        // msb_pos = 47 - lz (在 48-bit 坐标中)
        // shift = msb_pos - 25

        val msb_pos = UInt(6 bits)
        msb_pos := (U(47, 6 bits) - lz.resize(6))

        val res_exp = SInt(10 bits)
        res_exp := large_exp.resize(10).asSInt + msb_pos.resize(10).asSInt - S(25, 10 bits)

        // 归一化移位: 使最高位1在 bit[25]
        // 如果 msb_pos > 25: 右移 (msb_pos - 25)
        // 如果 msb_pos < 25: 左移 (25 - msb_pos)
        // 如果 msb_pos == 25: 不移
        val normalized = UInt(27 bits)
        when (msb_pos > 25) {
          normalized := man_sum |>> (msb_pos - 25).resize(5)
        } .elsewhen (msb_pos < 25) {
          normalized := man_sum |<< (U(25, 6 bits) - msb_pos).resize(5)
        } .otherwise {
          normalized := man_sum
        }

        // 提取尾数: normalized[24:2] (去掉 bit[25] 隐含位, 去掉 [1:0] guard bits)
        val raw_man = normalized(24 downto 2)
        val round_bit = normalized(1)

        // 舍入
        val man_plus = raw_man.resize(24) + round_bit.asUInt.resize(24)
        val man_carry = man_plus(23)
        val final_exp = res_exp + man_carry.asUInt.resize(10).asSInt
        val final_man = UInt(23 bits)
        when (man_carry) {
          final_man := 0
        } .otherwise {
          final_man := man_plus(22 downto 0)
        }

        when (final_exp >= 255) {
          result := res_sign ## B"8'b11111111" ## B(0, 23 bits)
        } .elsewhen (final_exp <= 0) {
          result := res_sign ## B(0, 31 bits)
        } .otherwise {
          result := res_sign ## final_exp(7 downto 0).asBits ## final_man.asBits
        }
      }
    }
    result
  }

  // =========================================================================
  // FP32 → FP16 截断 (含舍入, 纯组合逻辑)
  //
  // sign 直接复制
  // exp: 0 → 0, 255 → 31 (inf/nan), else → exp - 112
  //      结果 >= 31 → inf, 结果 <= 0 → flush to zero
  // man: 高 10 位 + 第 11 位舍入
  // =========================================================================
  def fp32_to_fp16(a: Bits): Bits = {
    val result = Bits(16 bits)

    val s = fp32_sign(a)
    val e = fp32_exp(a)
    val m = fp32_man(a)

    when (fp32_isNaN(a)) {
      result := B"16'h7E00"  // quiet NaN
    } .elsewhen (fp32_isInf(a)) {
      result := s ## B"5'b11111" ## B"10'b0000000000"
    } .elsewhen (fp32_isZero(a)) {
      result := s ## B(0, 15 bits)
    } .elsewhen (e === 0) {
      // denorm flush to zero
      result := s ## B(0, 15 bits)
    } .otherwise {
      // fp16_exp = fp32_exp - 112
      val fp16_exp_raw = e.resize(10).asSInt - S(112, 10 bits)

      // 尾数: fp32_man 高 10 位 + 第 11 位舍入
      val raw_man   = m(22 downto 13)  // 高 10 位
      val round_bit = m(12)            // 第 11 位

      // 舍入
      val man_plus  = raw_man.resize(11) + round_bit.asUInt.resize(11)
      val man_carry = man_plus(10)
      val final_exp = fp16_exp_raw + man_carry.asUInt.resize(10).asSInt

      val final_man = UInt(10 bits)
      when (man_carry) {
        final_man := 0
      } .otherwise {
        final_man := man_plus(9 downto 0)
      }

      when (final_exp >= 31) {
        // 溢出: inf
        result := s ## B"5'b11111" ## B"10'b0000000000"
      } .elsewhen (final_exp <= 0) {
        // 下溢: flush to zero
        result := s ## B(0, 15 bits)
      } .otherwise {
        result := s ## final_exp(4 downto 0).asBits ## final_man.asBits
      }
    }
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

  /** FP32 乘法 (纯组合逻辑) */
  def fp32_mul(a: Bits, b: Bits): Bits = {
    val result = Bits(32 bits)
    val a_sign = fp32_sign(a); val b_sign = fp32_sign(b)
    val a_exp = fp32_exp(a);   val b_exp = fp32_exp(b)
    val a_man = fp32_man(a);   val b_man = fp32_man(b)
    val res_sign = a_sign ^ b_sign

    when (fp32_isNaN(a) || fp32_isNaN(b)) {
      result := B"32'h7FC00000"  // quiet NaN
    } .elsewhen ((fp32_isInf(a) && fp32_isZero(b)) || (fp32_isZero(a) && fp32_isInf(b))) {
      result := B"32'h7FC00000"  // 0 * inf = NaN
    } .elsewhen (fp32_isInf(a) || fp32_isInf(b)) {
      result := res_sign ## B"8'hFF" ## B(0, 23 bits)  // inf
    } .elsewhen (fp32_isZero(a) || fp32_isZero(b)) {
      result := res_sign ## B(0, 31 bits)  // zero
    } .otherwise {
      val a_full = (U(1, 1 bits) @@ a_man)  // 24 bits
      val b_full = (U(1, 1 bits) @@ b_man)  // 24 bits
      val product = (a_full * b_full)        // 48 bits

      val prod_msb = product(47)

      // exp_sum = a_exp + b_exp - 127 + prod_msb
      val exp_sum = (a_exp.resize(10).asSInt + b_exp.resize(10).asSInt -
                     S(127, 10 bits) + prod_msb.asUInt.resize(10).asSInt)

      // 归一化尾数
      val raw_man = UInt(23 bits)
      val round_bit = Bool()
      when (prod_msb) {
        raw_man   := product(46 downto 24)
        round_bit := product(23)
      } .otherwise {
        raw_man   := product(45 downto 23)
        round_bit := product(22)
      }

      // 舍入
      val man_plus  = (raw_man.resize(24) + round_bit.asUInt.resize(24))
      val man_carry = man_plus(23)
      val final_exp = (exp_sum + man_carry.asUInt.resize(10).asSInt)
      val final_man = UInt(23 bits)
      when (man_carry) { final_man := 0 }
      .otherwise       { final_man := man_plus(22 downto 0) }

      when (final_exp >= 255) {
        result := res_sign ## B"8'hFF" ## B(0, 23 bits)  // overflow → inf
      } .elsewhen (final_exp <= 0) {
        result := res_sign ## B(0, 31 bits)  // underflow → zero
      } .otherwise {
        result := res_sign ## final_exp(7 downto 0).asBits ## final_man.asBits
      }
    }
    result
  }
}
