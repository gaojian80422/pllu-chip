package pllu

import spinal.core._

/** 8x8 MAC Array (脉动阵列简化版, Phase 1)
  *
  * 支持 W4A4/W4A8/FP16 三种精度模式, 含 dequant (INT32 -> FP16)。
  * Phase 1 简化: 不做脉动流水线, 单行计算 (k=1), 通过多次调用实现 k>1。
  *
  * FSM: IDLE -> COMPUTE -> DEQUANT -> DONE -> IDLE
  *   COMPUTE: 1 cycle, 8个点积 (每个8个乘加)
  *   DEQUANT: 1 cycle, 8x INT32->FP16->xscale (仅 output_mode=DEQUANT 时)
  *   DONE:    1 cycle, 输出结果
  *
  * INT4 打包格式 (256 bits = 64 INT4 = 8行x8列):
  *   每行 4 bytes = 32 bits = 8 个 INT4, 交织打包:
  *   byte[0] = { col1[3:0], col0[3:0] }
  *   byte[1] = { col3[3:0], col2[3:0] }
  *   byte[2] = { col5[3:0], col4[3:0] }
  *   byte[3] = { col7[3:0], col6[3:0] }
  *
  * W4A4: weights 256 bits (8行x32bits), activations 32 bits (低位 8xINT4)
  * W4A8: weights 256 bits (8行x32bits), activations 64 bits (低位 8xINT8)
  * FP16: weights 低128 bits = 一行 8xFP16, weights[130:128] = 行索引
  *        activations 128 bits = 8xFP16
  */
case class MacArrayV1(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start       = in  Bool()
    val mode        = in  UInt(2 bits)    // 00=W4A4, 01=W4A8, 10=FP16
    val accum       = in  Bool()          // 1=续累加, 0=清零
    val output_mode = in  Bool()          // 0=RAW, 1=DEQUANT
    val weights     = in  Bits(256 bits)  // 权重数据
    val activations = in  Bits(128 bits)  // 激活向量
    val scale_data  = in  Bits(128 bits)  // 8xFP16 dequant scale
    val scale_load  = in  Bool()          // 加载 scale 脉冲
    val kCount      = in  UInt(14 bits)   // k 迭代次数 (V1 不使用, 保持接口兼容)
    val weightWr    = in  Bool()          // 权重写使能 (V1 不使用, 保持接口兼容)
    val done        = out Bool()          // 计算完成
    val busy        = out Bool()          // 正在计算
    val result_raw  = out Bits(256 bits)  // 8xINT32 原始累加结果
    val result_fp16 = out Bits(128 bits)  // 8xFP16 dequant 结果
  }

  // =========================================================================
  // 精度模式常量
  // =========================================================================
  val MODE_W4A4 = U(0, 2 bits)
  val MODE_W4A8 = U(1, 2 bits)
  val MODE_FP16 = U(2, 2 bits)

  // =========================================================================
  // FSM 状态 (二进制编码)
  // =========================================================================
  val ST_IDLE    = B"2'b00"
  val ST_COMPUTE = B"2'b01"
  val ST_DEQUANT = B"2'b10"
  val ST_DONE    = B"2'b11"
  val state = Reg(Bits(2 bits)) init ST_IDLE

  // =========================================================================
  // 累加器寄存器: 8xINT32 和 8xFP16
  // =========================================================================
  val accum_int = Vec(Reg(SInt(32 bits)) init S(0), 8)
  val accum_fp  = Vec(Reg(Bits(16 bits)) init B(0, 16 bits), 8)

  // =========================================================================
  // Scale 寄存器: 8xFP16
  // =========================================================================
  val scale_regs = Vec(Reg(Bits(16 bits)) init B(0, 16 bits), 8)
  when (io.scale_load) {
    for (i <- 0 until 8) {
      scale_regs(i) := io.scale_data((i * 16 + 15) downto (i * 16))
    }
  }

  // =========================================================================
  // 输入锁存 (start 时锁存)
  // =========================================================================
  val lat_mode    = Reg(UInt(2 bits)) init 0
  val lat_accum   = Reg(Bool()) init False
  val lat_outmode = Reg(Bool()) init False
  val lat_weights = Reg(Bits(256 bits)) init B(0, 256 bits)
  val lat_acts    = Reg(Bits(128 bits)) init B(0, 128 bits)

  // =========================================================================
  // INT4 解包辅助方法
  //
  // 打包格式: 每字节含 2 个 INT4, 低 nibble = 偶数列, 高 nibble = 奇数列
  // 行 i, 列 j 的 INT4:
  //   byte_offset = i*4 + j/2
  //   if j even: nibble = byte[3:0]
  //   if j odd:  nibble = byte[7:4]
  // =========================================================================

  /** 从 weights 中提取行 row, 列 col 的 INT4, 符号扩展到 SInt(32 bits)
    * row, col 是编译时常量 (Scala Int)
    */
  def extractInt4Weight(weights: Bits, row: Int, col: Int): SInt = {
    val byte_idx = row * 4 + col / 2
    val bit_base = byte_idx * 8
    val nibble = if (col % 2 == 0) {
      weights((bit_base + 3) downto bit_base)      // 低 nibble
    } else {
      weights((bit_base + 7) downto (bit_base + 4)) // 高 nibble
    }
    // 符号扩展 4 -> 32 bit: nibble 视为 4-bit 有符号
    nibble.asSInt.resize(32)
  }

  /** 从 activations 中提取列 col 的 INT4 (低 32 bits 范围) */
  def extractInt4Act(acts: Bits, col: Int): SInt = {
    val byte_idx = col / 2
    val bit_base = byte_idx * 8
    val nibble = if (col % 2 == 0) {
      acts((bit_base + 3) downto bit_base)
    } else {
      acts((bit_base + 7) downto (bit_base + 4))
    }
    nibble.asSInt.resize(32)
  }

  /** 从 activations 中提取列 col 的 INT8 (低 64 bits 范围) */
  def extractInt8Act(acts: Bits, col: Int): SInt = {
    val byte_val = acts((col * 8 + 7) downto (col * 8))
    byte_val.asSInt.resize(32)
  }

  // =========================================================================
  // 组合计算逻辑: W4A4/W4A8 点积 (8 行, 每行 8 个乘加)
  // =========================================================================
  val dot_int = Vec(SInt(32 bits), 8)
  for (row <- 0 until 8) {
    val products = Vec(SInt(32 bits), 8)
    for (col <- 0 until 8) {
      val w = extractInt4Weight(lat_weights, row, col)
      val a_w4a4 = extractInt4Act(lat_acts, col)
      val a_w4a8 = extractInt8Act(lat_acts, col)
      products(col) := Mux(lat_mode === MODE_W4A8, (w * a_w4a8).resize(32), (w * a_w4a4).resize(32))
    }
    // 树形累加 8 个乘积
    val sum_l0 = Vec(SInt(32 bits), 4)
    for (i <- 0 until 4) {
      sum_l0(i) := products(2 * i) + products(2 * i + 1)
    }
    val sum_l1 = Vec(SInt(32 bits), 2)
    for (i <- 0 until 2) {
      sum_l1(i) := sum_l0(2 * i) + sum_l0(2 * i + 1)
    }
    dot_int(row) := sum_l1(0) + sum_l1(1)
  }

  // =========================================================================
  // 组合计算逻辑: FP16 点积 (一行权重 x 激活向量)
  //
  // FP16 模式:
  //   weights[127:0] = 一行 8xFP16 权重
  //   weights[130:128] = 行索引 (0~7)
  //   activations[127:0] = 8xFP16 激活
  //   点积 = sum(w[j]*a[j], j=0..7) -> 写入 accum_fp[row_idx]
  // =========================================================================

  // FP16 乘法
  val fp_products = Vec(Bits(16 bits), 8)
  for (j <- 0 until 8) {
    val w_fp16 = lat_weights((j * 16 + 15) downto (j * 16))
    val a_fp16 = lat_acts((j * 16 + 15) downto (j * 16))
    fp_products(j) := Fp16Ops.fp16_mul(w_fp16, a_fp16)
  }

  // FP16 树形累加 (3级)
  val fp_sum_l0 = Vec(Bits(16 bits), 4)
  for (i <- 0 until 4) {
    fp_sum_l0(i) := Fp16Ops.fp16_add(fp_products(2 * i), fp_products(2 * i + 1))
  }
  val fp_sum_l1 = Vec(Bits(16 bits), 2)
  for (i <- 0 until 2) {
    fp_sum_l1(i) := Fp16Ops.fp16_add(fp_sum_l0(2 * i), fp_sum_l0(2 * i + 1))
  }
  val fp_dot_result = Fp16Ops.fp16_add(fp_sum_l1(0), fp_sum_l1(1))

  // FP16 行索引
  val fp_row_idx = lat_weights(130 downto 128).asUInt

  // =========================================================================
  // INT32 -> FP16 转换 (用于 dequant)
  // =========================================================================
  def int32ToFp16(v: SInt): Bits = {
    val result = Bits(16 bits)
    val is_neg  = v(31)
    val abs_val = UInt(32 bits)
    abs_val := Mux(is_neg, (-v).asUInt, v.asUInt)

    when (v === 0) {
      result := B(0, 16 bits)
    } .otherwise {
      // 找最高位 1 的位置 (优先级编码器)
      val msb_pos = UInt(5 bits)
      msb_pos := 0
      for (b <- 1 to 31) {
        when (abs_val(b)) { msb_pos := U(b, 5 bits) }
      }

      // FP16 指数 = msb_pos + 15 (bias)
      val raw_exp = (msb_pos.resize(7) + U(15, 7 bits))

      // 尾数: 从 abs_val 中提取 msb 之后的 10 位 + 舍入位
      // 用 msb_pos 索引直接提取, 不用 switch-shift 模式
      val raw_man   = UInt(10 bits)
      val round_bit = Bool()
      raw_man   := 0
      round_bit := False
      when      (msb_pos === 0)  { raw_man := 0;                                           round_bit := False }
      .elsewhen (msb_pos === 1)  { raw_man := (abs_val(0) ## B(0, 9 bits)).asUInt;         round_bit := False }
      .elsewhen (msb_pos === 2)  { raw_man := (abs_val(1 downto 0) ## B(0, 8 bits)).asUInt; round_bit := False }
      .elsewhen (msb_pos === 3)  { raw_man := (abs_val(2 downto 0) ## B(0, 7 bits)).asUInt; round_bit := False }
      .elsewhen (msb_pos === 4)  { raw_man := (abs_val(3 downto 0) ## B(0, 6 bits)).asUInt; round_bit := False }
      .elsewhen (msb_pos === 5)  { raw_man := (abs_val(4 downto 0) ## B(0, 5 bits)).asUInt; round_bit := False }
      .elsewhen (msb_pos === 6)  { raw_man := (abs_val(5 downto 0) ## B(0, 4 bits)).asUInt; round_bit := False }
      .elsewhen (msb_pos === 7)  { raw_man := (abs_val(6 downto 0) ## B(0, 3 bits)).asUInt; round_bit := False }
      .elsewhen (msb_pos === 8)  { raw_man := (abs_val(7 downto 0) ## B(0, 2 bits)).asUInt; round_bit := False }
      .elsewhen (msb_pos === 9)  { raw_man := (abs_val(8 downto 0) ## B(0, 1 bits)).asUInt; round_bit := False }
      .elsewhen (msb_pos === 10) { raw_man := abs_val(9 downto 0);                          round_bit := False }
      .elsewhen (msb_pos === 11) { raw_man := abs_val(10 downto 1);                         round_bit := abs_val(0) }
      .elsewhen (msb_pos === 12) { raw_man := abs_val(11 downto 2);                         round_bit := abs_val(1) }
      .elsewhen (msb_pos === 13) { raw_man := abs_val(12 downto 3);                         round_bit := abs_val(2) }
      .elsewhen (msb_pos === 14) { raw_man := abs_val(13 downto 4);                         round_bit := abs_val(3) }
      .elsewhen (msb_pos === 15) { raw_man := abs_val(14 downto 5);                         round_bit := abs_val(4) }
      .elsewhen (msb_pos === 16) { raw_man := abs_val(15 downto 6);                         round_bit := abs_val(5) }
      .elsewhen (msb_pos === 17) { raw_man := abs_val(16 downto 7);                         round_bit := abs_val(6) }
      .elsewhen (msb_pos === 18) { raw_man := abs_val(17 downto 8);                         round_bit := abs_val(7) }
      .elsewhen (msb_pos === 19) { raw_man := abs_val(18 downto 9);                         round_bit := abs_val(8) }
      .elsewhen (msb_pos === 20) { raw_man := abs_val(19 downto 10);                        round_bit := abs_val(9) }
      .elsewhen (msb_pos === 21) { raw_man := abs_val(20 downto 11);                        round_bit := abs_val(10) }
      .elsewhen (msb_pos === 22) { raw_man := abs_val(21 downto 12);                        round_bit := abs_val(11) }
      .elsewhen (msb_pos === 23) { raw_man := abs_val(22 downto 13);                        round_bit := abs_val(12) }
      .elsewhen (msb_pos === 24) { raw_man := abs_val(23 downto 14);                        round_bit := abs_val(13) }
      .elsewhen (msb_pos === 25) { raw_man := abs_val(24 downto 15);                        round_bit := abs_val(14) }
      .elsewhen (msb_pos === 26) { raw_man := abs_val(25 downto 16);                        round_bit := abs_val(15) }
      .elsewhen (msb_pos === 27) { raw_man := abs_val(26 downto 17);                        round_bit := abs_val(16) }
      .elsewhen (msb_pos === 28) { raw_man := abs_val(27 downto 18);                        round_bit := abs_val(17) }
      .elsewhen (msb_pos === 29) { raw_man := abs_val(28 downto 19);                        round_bit := abs_val(18) }
      .elsewhen (msb_pos === 30) { raw_man := abs_val(29 downto 20);                        round_bit := abs_val(19) }
      .otherwise                 { raw_man := abs_val(30 downto 21);                        round_bit := abs_val(20) }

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
        result := is_neg ## B"5'b11111" ## B"10'b0000000000"
      } .elsewhen (final_exp === 0) {
        result := is_neg ## B(0, 15 bits)
      } .otherwise {
        result := is_neg ## final_exp(4 downto 0).asBits ## final_man.asBits
      }
    }
    result
  }

  // Dequant 结果: int32_to_fp16(accum[i]) * scale[i]
  val dequant_fp16 = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    val converted = int32ToFp16(accum_int(i))
    dequant_fp16(i) := Fp16Ops.fp16_mul(converted, scale_regs(i))
  }

  // =========================================================================
  // 结果寄存器
  // =========================================================================
  val result_raw_reg  = Vec(Reg(Bits(32 bits)) init B(0, 32 bits), 8)
  val result_fp16_reg = Vec(Reg(Bits(16 bits)) init B(0, 16 bits), 8)

  // =========================================================================
  // FSM
  // =========================================================================
  val done_reg = Reg(Bool()) init False
  val busy_reg = Reg(Bool()) init False

  done_reg := False  // 默认无 done 脉冲

  switch (state) {
    is (ST_IDLE) {
      busy_reg := False
      when (io.start) {
        // 锁存输入
        lat_mode    := io.mode
        lat_accum   := io.accum
        lat_outmode := io.output_mode
        lat_weights := io.weights
        lat_acts    := io.activations

        // 非累加模式: 清零
        when (!io.accum) {
          for (i <- 0 until 8) {
            accum_int(i) := S(0)
            accum_fp(i)  := B(0, 16 bits)
          }
        }

        state    := ST_COMPUTE
        busy_reg := True
      }
    }

    is (ST_COMPUTE) {
      busy_reg := True
      when (lat_mode === MODE_FP16) {
        // FP16: 点积结果累加到 accum_fp[row_idx]
        for (i <- 0 until 8) {
          when (fp_row_idx === i) {
            accum_fp(i) := Fp16Ops.fp16_add(accum_fp(i), fp_dot_result)
          }
        }
      } .otherwise {
        // W4A4/W4A8: 8 个整数点积累加
        for (i <- 0 until 8) {
          accum_int(i) := accum_int(i) + dot_int(i)
        }
      }

      when (lat_outmode) {
        state := ST_DEQUANT
      } .otherwise {
        state := ST_DONE
      }
    }

    is (ST_DEQUANT) {
      busy_reg := True
      // 锁存 dequant 结果
      for (i <- 0 until 8) {
        result_fp16_reg(i) := dequant_fp16(i)
      }
      state := ST_DONE
    }

    is (ST_DONE) {
      // 锁存 raw 结果
      for (i <- 0 until 8) {
        when (lat_mode === MODE_FP16) {
          result_raw_reg(i) := B(0, 16 bits) ## accum_fp(i)
        } .otherwise {
          result_raw_reg(i) := accum_int(i).asBits
        }
      }
      // FP16 RAW 模式: 输出 FP16 累加结果
      when (lat_mode === MODE_FP16 && (!lat_outmode)) {
        for (i <- 0 until 8) {
          result_fp16_reg(i) := accum_fp(i)
        }
      }
      done_reg := True
      state    := ST_IDLE
    }
  }

  // =========================================================================
  // 输出
  // =========================================================================
  io.done := done_reg
  io.busy := busy_reg

  io.result_raw := result_raw_reg(7) ## result_raw_reg(6) ## result_raw_reg(5) ## result_raw_reg(4) ##
                   result_raw_reg(3) ## result_raw_reg(2) ## result_raw_reg(1) ## result_raw_reg(0)

  io.result_fp16 := result_fp16_reg(7) ## result_fp16_reg(6) ## result_fp16_reg(5) ## result_fp16_reg(4) ##
                    result_fp16_reg(3) ## result_fp16_reg(2) ## result_fp16_reg(1) ## result_fp16_reg(0)
}
