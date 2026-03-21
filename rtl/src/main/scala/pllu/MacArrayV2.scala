package pllu

import spinal.core._

/** 8x8 MAC Array V2 (脉动阵列, weight-stationary)
  *
  * 支持 W4A4/W4A8/FP16 三种精度模式, 含 dequant (INT32 -> FP16)。
  * 权重固定式: 权重预加载到 PE, 激活数据逐周期流入。
  *
  * FSM: IDLE -> LOAD_WEIGHT -> COMPUTE -> [kRemain>0? -> LOAD_WEIGHT] -> DEQUANT -> DONE -> IDLE
  *   LOAD_WEIGHT: 8 cycles, 每周期加载 1 行权重到 PE
  *   COMPUTE:     8 cycles, 每周期输入 1 个激活元素, 8 行 PE 同时计算
  *   DEQUANT:     1 cycle, 8x INT32->FP16->xscale
  *   DONE:        1 cycle, 输出结果
  *
  * 接口与 V1 兼容 (done/busy/result_fp16/result_raw), 新增 kCount/weightWr
  */
case class MacArrayV2(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start       = in  Bool()
    val mode        = in  UInt(2 bits)    // 00=W4A4, 01=W4A8, 10=FP16
    val accum       = in  Bool()          // 1=续累加, 0=清零
    val output_mode = in  Bool()          // 0=RAW, 1=DEQUANT
    val weights     = in  Bits(256 bits)  // 权重数据 (V1 兼容, V2 仅用低128-bit)
    val activations = in  Bits(128 bits)  // 激活向量
    val scale_data  = in  Bits(128 bits)  // 8xFP16 dequant scale
    val scale_load  = in  Bool()          // 加载 scale 脉冲
    val kCount      = in  UInt(14 bits)   // k 迭代次数 (0=1次, N=N+1次)
    val weightWr    = in  Bool()          // 权重写使能 (外部控制)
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
  // FSM 状态
  // =========================================================================
  object State extends SpinalEnum {
    val IDLE, LOAD_WEIGHT, COMPUTE, DEQUANT, DONE = newElement()
  }
  val state = RegInit(State.IDLE)

  // =========================================================================
  // 输入锁存 (start 时锁存)
  // =========================================================================
  val lat_mode    = Reg(UInt(2 bits)) init 0
  val lat_accum   = Reg(Bool()) init False
  val lat_outmode = Reg(Bool()) init False

  // =========================================================================
  // 计数器
  // =========================================================================
  val rowCnt     = Reg(UInt(3 bits)) init 0   // 权重加载行计数 (0-7)
  val colCnt     = Reg(UInt(3 bits)) init 0   // 激活列计数 (0-7)
  val kRemain    = Reg(UInt(14 bits)) init 0  // 剩余 k 迭代次数

  // =========================================================================
  // PE 阵列: 8 行 x 8 列
  // 每个 PE 包含: 权重寄存器 + INT32 累加器 + FP16 累加器
  // =========================================================================
  // 权重寄存器: pe_weight(row)(col)
  val pe_weight_int = Vec(Vec(Reg(SInt(8 bits)) init S(0), 8), 8)   // INT4/INT8 -> 扩展到 8-bit
  val pe_weight_fp  = Vec(Vec(Reg(Bits(16 bits)) init B(0, 16 bits), 8), 8) // FP16 权重

  // 累加器: per-row 输出 (8 行, 每行 8 个 PE 累加到一个结果)
  // weight-stationary: 每行权重固定, 每个激活元素广播到所有行
  // 行 i 的输出 = sum(pe_weight[i][j] * activation[j], j=0..7)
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
  // INT4 解包辅助: 从 128-bit weightData 中提取 8 个 INT4 (一行)
  // 打包格式: 每字节含 2 个 INT4, 低 nibble = 偶数列, 高 nibble = 奇数列
  // 一行 = 4 bytes = 32 bits (在 128-bit 的低 32-bit)
  // =========================================================================
  def extractInt4FromRow(data: Bits, col: Int): SInt = {
    val byte_idx = col / 2
    val bit_base = byte_idx * 8
    val nibble = if (col % 2 == 0) {
      data((bit_base + 3) downto bit_base)      // 低 nibble
    } else {
      data((bit_base + 7) downto (bit_base + 4)) // 高 nibble
    }
    nibble.asSInt.resize(8)
  }

  // =========================================================================
  // 从 activations (128-bit) 中按 colCnt 选择一个激活元素
  // W4A4: 8xINT4 在低 32-bit
  // W4A8: 8xINT8 在低 64-bit
  // FP16: 8xFP16 在 128-bit
  // =========================================================================

  // INT4 激活: 从低32-bit提取第 colCnt 个 INT4
  val act_int4 = SInt(8 bits)
  act_int4 := S(0, 8 bits)
  for (c <- 0 until 8) {
    when(colCnt === c) {
      val byte_idx = c / 2
      val bit_base = byte_idx * 8
      val nibble = if (c % 2 == 0) {
        io.activations((bit_base + 3) downto bit_base)
      } else {
        io.activations((bit_base + 7) downto (bit_base + 4))
      }
      act_int4 := nibble.asSInt.resize(8)
    }
  }

  // INT8 激活: 从低64-bit提取第 colCnt 个 INT8
  val act_int8 = SInt(8 bits)
  act_int8 := S(0, 8 bits)
  for (c <- 0 until 8) {
    when(colCnt === c) {
      act_int8 := io.activations((c * 8 + 7) downto (c * 8)).asSInt
    }
  }

  // FP16 激活: 从128-bit提取第 colCnt 个 FP16
  val act_fp16 = Bits(16 bits)
  act_fp16 := B(0, 16 bits)
  for (c <- 0 until 8) {
    when(colCnt === c) {
      act_fp16 := io.activations((c * 16 + 15) downto (c * 16))
    }
  }

  // 选择激活元素 (INT 模式用 act_int)
  val act_int = SInt(8 bits)
  act_int := Mux(lat_mode === MODE_W4A8, act_int8, act_int4)

  // =========================================================================
  // INT32 -> FP16 转换 (CLZ 分治法优化)
  // =========================================================================
  def clz4(x: UInt): UInt = {
    // x 是 4-bit 输入, 返回前导零个数 (0-4)
    // 用 when-elsewhen 链代替 switch 避免赋值重叠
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

  def int32ToFp16(x: SInt): Bits = {
    val result = Bits(16 bits)
    val is_neg  = x.msb
    val abs_val = Mux(is_neg, (-x).asUInt, x.asUInt)

    when (x === 0) {
      result := B(0, 16 bits)
    } .otherwise {
      val lz = clz32(abs_val)

      // FP16 指数 = (31 - lz) + 15 (bias) = 46 - lz
      // 但我们需要检查是否溢出 FP16 范围 (exp >= 31 即值 >= 65536)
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
  // Dequant 结果: int32_to_fp16(accum[i]) * scale[i]
  // =========================================================================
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
    is (State.IDLE) {
      busy_reg := False
      when (io.start) {
        // 锁存输入
        lat_mode    := io.mode
        lat_accum   := io.accum
        lat_outmode := io.output_mode
        kRemain     := io.kCount

        // 非累加模式: 清零
        when (!io.accum) {
          for (i <- 0 until 8) {
            accum_int(i) := S(0)
            accum_fp(i)  := B(0, 16 bits)
          }
        }

        rowCnt   := 0
        state    := State.LOAD_WEIGHT
        busy_reg := True
      }
    }

    is (State.LOAD_WEIGHT) {
      busy_reg := True
      // 每周期加载 1 行权重到 PE 阵列
      // weightData (低128-bit of io.weights) 包含当前行的权重
      for (col <- 0 until 8) {
        when (lat_mode === MODE_FP16) {
          // FP16: 128-bit = 8 个 FP16
          pe_weight_fp(rowCnt)(col) := io.weights((col * 16 + 15) downto (col * 16))
        } .otherwise {
          // INT4: 低 32-bit = 8 个 INT4
          pe_weight_int(rowCnt)(col) := extractInt4FromRow(io.weights, col)
        }
      }

      when (rowCnt === 7) {
        rowCnt := 0
        colCnt := 0
        state  := State.COMPUTE
      } .otherwise {
        rowCnt := rowCnt + 1
      }
    }

    is (State.COMPUTE) {
      busy_reg := True
      // 每周期: 1 个激活元素 × 所有行的对应列权重 -> 累加
      for (row <- 0 until 8) {
        when (lat_mode === MODE_FP16) {
          // FP16: accumFp[row] += pe_weight_fp[row][colCnt] * activation_fp16
          val prod = Fp16Ops.fp16_mul(pe_weight_fp(row)(colCnt), act_fp16)
          accum_fp(row) := Fp16Ops.fp16_add(accum_fp(row), prod)
        } .otherwise {
          // INT: accumInt[row] += pe_weight_int[row][colCnt] * activation_int
          val w = pe_weight_int(row)(colCnt).resize(32)
          val a = act_int.resize(32)
          accum_int(row) := accum_int(row) + (w * a).resize(32)
        }
      }

      when (colCnt === 7) {
        colCnt := 0
        // 检查是否还有 k 迭代
        when (kRemain > 0) {
          kRemain := kRemain - 1
          rowCnt  := 0
          state   := State.LOAD_WEIGHT
        } .otherwise {
          when (lat_outmode) {
            state := State.DEQUANT
          } .otherwise {
            state := State.DONE
          }
        }
      } .otherwise {
        colCnt := colCnt + 1
      }
    }

    is (State.DEQUANT) {
      busy_reg := True
      // 锁存 dequant 结果
      for (i <- 0 until 8) {
        result_fp16_reg(i) := dequant_fp16(i)
      }
      state := State.DONE
    }

    is (State.DONE) {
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
      state    := State.IDLE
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
