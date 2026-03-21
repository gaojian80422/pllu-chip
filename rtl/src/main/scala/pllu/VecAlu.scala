package pllu

import spinal.core._

/** 8-lane FP16 向量 ALU (2级流水线: S0=运算, S1=锁存+mask+输出)
  *
  * FSM: IDLE → S0 → S1 → IDLE
  *   IDLE: 等待 start
  *   S0:   锁存输入, FP16 运算在此周期执行 (组合逻辑产生 s0_result)
  *   S1:   锁存 s0_result, 应用 lane_mask, 输出 result, 拉高 done
  *
  * 支持 14 种操作 (opcode 3 和 15 保留):
  *   0=ADD, 1=SUB, 2=MUL, 4=MAX, 5=MIN, 6=ABS, 7=NEG
  *   8=SELECT, 9=GATHER, 10=SCATTER, 11=CLAMP
  *   12=CAST_I4_F16, 13=CAST_F16_I4, 14=SCALE
  *
  * 接口:
  *   输入: start, opcode[3:0], lane_mask[7:0], a_data[127:0], b_data[127:0]
  *   输出: done, busy, result[127:0]
  */
case class VecAlu(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start     = in  Bool()
    val opcode    = in  UInt(4 bits)
    val lane_mask = in  Bits(8 bits)
    val a_data    = in  Bits(128 bits)
    val b_data    = in  Bits(128 bits)
    val done      = out Bool()
    val busy      = out Bool()
    val result    = out Bits(128 bits)
  }

  // =========================================================================
  // FSM 状态机
  // =========================================================================
  object State extends SpinalEnum {
    val IDLE, S0, S1 = newElement()
  }
  val state = RegInit(State.IDLE)

  // =========================================================================
  // S0 阶段: 锁存输入到寄存器
  // =========================================================================
  val opcodeReg   = Reg(UInt(4 bits)) init(0)
  val laneMaskReg = Reg(Bits(8 bits)) init(0)
  val inputAReg   = Reg(Bits(128 bits)) init(0)
  val inputBReg   = Reg(Bits(128 bits)) init(0)

  // =========================================================================
  // S1 阶段: 锁存运算结果
  // =========================================================================
  val s1_result = Vec(Reg(Bits(16 bits)) init(0), 8)

  // =========================================================================
  // 以下是 S0 阶段的组合运算逻辑 (必须在 FSM switch 之前定义)
  // 所有运算基于锁存后的寄存器 (opcodeReg, inputAReg, inputBReg) 执行
  // 结果是组合逻辑线网 s0_result, 在 S0 周期被锁存到 s1_result
  // =========================================================================

  // -------------------------------------------------------------------------
  // 将 128-bit 锁存输入拆分为 8 个 16-bit lane
  // -------------------------------------------------------------------------
  val a_lanes = Vec(Bits(16 bits), 8)
  val b_lanes = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    a_lanes(i) := inputAReg((i * 16 + 15) downto (i * 16))
    b_lanes(i) := inputBReg((i * 16 + 15) downto (i * 16))
  }

  // -------------------------------------------------------------------------
  // 每种操作的结果 (per-lane) — 组合逻辑线网
  // -------------------------------------------------------------------------
  val s0_result = Vec(Bits(16 bits), 8)

  // 操作码常量
  val OP_ADD        = U(0, 4 bits)
  val OP_SUB        = U(1, 4 bits)
  val OP_MUL        = U(2, 4 bits)
  val OP_MAX        = U(4, 4 bits)
  val OP_MIN        = U(5, 4 bits)
  val OP_ABS        = U(6, 4 bits)
  val OP_NEG        = U(7, 4 bits)
  val OP_SELECT     = U(8, 4 bits)
  val OP_GATHER     = U(9, 4 bits)
  val OP_SCATTER    = U(10, 4 bits)
  val OP_CLAMP      = U(11, 4 bits)
  val OP_CAST_I4_F  = U(12, 4 bits)
  val OP_CAST_F_I4  = U(13, 4 bits)
  val OP_SCALE      = U(14, 4 bits)

  // -------------------------------------------------------------------------
  // FP16 → 3-bit 索引转换 (用于 GATHER/SCATTER)
  // Python: indices = b.astype(np.int32) % LANES
  // 即先将 FP16 浮点值截断为整数，然后 mod 8
  // 对于 0~7 的 FP16 bit patterns:
  //   0: 0x0000, 1: 0x3C00, 2: 0x4000, 3: 0x4200
  //   4: 0x4400, 5: 0x4500, 6: 0x4600, 7: 0x4700
  // -------------------------------------------------------------------------
  def fp16_to_index3(v: Bits): UInt = {
    val idx = UInt(3 bits)
    val abs_val = v(14 downto 0).asUInt
    val exp = v(14 downto 10).asUInt
    val man = v(9 downto 0).asUInt
    // NaN检测: exp=31且尾数非零
    val isNaN = (exp === 31) && (man =/= 0)
    when(isNaN) {
      idx := 0  // NaN → 安全默认索引0
    }.elsewhen(abs_val < U"15'h3C00") { idx := 0 }      // < 1.0
    .elsewhen (abs_val < U"15'h4000") { idx := 1 }  // < 2.0
    .elsewhen (abs_val < U"15'h4200") { idx := 2 }  // < 3.0
    .elsewhen (abs_val < U"15'h4400") { idx := 3 }  // < 4.0
    .elsewhen (abs_val < U"15'h4500") { idx := 4 }  // < 5.0
    .elsewhen (abs_val < U"15'h4600") { idx := 5 }  // < 6.0
    .elsewhen (abs_val < U"15'h4700") { idx := 6 }  // < 7.0
    .otherwise { idx := 7 }                          // >= 7.0
    idx
  }

  // -------------------------------------------------------------------------
  // GATHER 预计算: result[i] = a[int(b[i]) % 8]
  // -------------------------------------------------------------------------
  val b_indices = Vec(UInt(3 bits), 8)
  for (i <- 0 until 8) {
    b_indices(i) := fp16_to_index3(b_lanes(i))
  }

  val gather_result = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    gather_result(i) := a_lanes(b_indices(i))
  }

  // -------------------------------------------------------------------------
  // SCATTER 预计算: result[int(b[i]) % 8] = a[i], 后写入的覆盖先写入的
  // -------------------------------------------------------------------------
  val scatter_result = Vec(Bits(16 bits), 8)
  for (j <- 0 until 8) {
    scatter_result(j) := B(0, 16 bits)  // 默认 0
    for (i <- 0 until 8) {
      when (b_indices(i) === j) {
        scatter_result(j) := a_lanes(i)
      }
    }
  }

  // -------------------------------------------------------------------------
  // SCALE 预计算: scale_factor = b[0], 对每个 lane 做 a[i] * b[0]
  // -------------------------------------------------------------------------
  val scale_factor = b_lanes(0)
  val scale_result = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    scale_result(i) := Fp16Ops.fp16_mul(a_lanes(i), scale_factor)
  }

  // -------------------------------------------------------------------------
  // CLAMP 预计算: low = b[0], high = b[1], result[i] = clip(a[i], low, high)
  // -------------------------------------------------------------------------
  val clamp_low  = b_lanes(0)
  val clamp_high = b_lanes(1)
  val clamp_result = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    // if a[i] < low → low
    // if a[i] > high → high
    // else → a[i]
    val below = Fp16Ops.fp16_gt(clamp_low, a_lanes(i))
    val above = Fp16Ops.fp16_gt(a_lanes(i), clamp_high)
    when (below) {
      clamp_result(i) := clamp_low
    } .elsewhen (above) {
      clamp_result(i) := clamp_high
    } .otherwise {
      clamp_result(i) := a_lanes(i)
    }
  }

  // -------------------------------------------------------------------------
  // CAST_I4_F16: INT4(-8~7) → FP16
  // a 的低 4 位作为有符号 INT4
  // -------------------------------------------------------------------------
  val cast_i4_f16_result = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    val raw4 = a_lanes(i)(3 downto 0).asUInt  // 低 4 位
    val is_neg = raw4(3)  // bit[3] 是符号位

    // 有符号值: if raw4 >= 8 then raw4 - 16 else raw4
    // 正数 (0~7): sign=0, 转为 FP16
    // 负数 (-8~-1): sign=1, 绝对值 = 16 - raw4
    // 0 → 0x0000
    val abs_val = UInt(4 bits)
    when (is_neg) {
      abs_val := (~raw4 + 1)(3 downto 0)  // -raw4 的低 4 位 = 二进制补码
    } .otherwise {
      abs_val := raw4
    }

    // 将小整数 (0~8) 转为 FP16
    // 0 → 0x0000
    // 1 → 0x3C00 (exp=15, man=0)
    // 2 → 0x4000 (exp=16, man=0)
    // 3 → 0x4200 (exp=16, man=0x200)
    // 4 → 0x4400 (exp=17, man=0)
    // 5 → 0x4500 (exp=17, man=0x100)  -> 实际 0x4500
    // 6 → 0x4600 (exp=17, man=0x200)
    // 7 → 0x4700 (exp=17, man=0x300)
    // 8 → 0x4800 (exp=18, man=0)

    // 用查找表实现
    val fp_val = Bits(15 bits)
    switch (abs_val) {
      is(0)  { fp_val := B"15'h0000" }  // 0.0
      is(1)  { fp_val := B"15'h3C00" }  // 1.0
      is(2)  { fp_val := B"15'h4000" }  // 2.0
      is(3)  { fp_val := B"15'h4200" }  // 3.0
      is(4)  { fp_val := B"15'h4400" }  // 4.0
      is(5)  { fp_val := B"15'h4500" }  // 5.0
      is(6)  { fp_val := B"15'h4600" }  // 6.0
      is(7)  { fp_val := B"15'h4700" }  // 7.0
      default { fp_val := B"15'h4800" } // 8.0
    }

    cast_i4_f16_result(i) := is_neg ## fp_val
  }

  // -------------------------------------------------------------------------
  // CAST_F16_I4: FP16 → INT4(-8~7), 四舍五入后截断
  // 结果存为 FP16 格式的有符号整数（低 4 位有意义）
  // 实际上 Python 仿真返回 int8，但硬件输出仍是 16-bit
  // 我们将截断后的值存为 16-bit，低位保存符号扩展的 4-bit 值
  // -------------------------------------------------------------------------
  val cast_f16_i4_result = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    val a_val = a_lanes(i)
    val a_s = Fp16Ops.sign(a_val)
    val a_e = Fp16Ops.exp(a_val)
    val a_m = Fp16Ops.man(a_val)

    // 将 FP16 转为整数 (近似)
    // 检查是否为零
    val is_zero = Fp16Ops.isZero(a_val)

    // FP16 整数范围: exp >= 15 时有整数部分
    // value = (-1)^s × 2^(exp-15) × (1 + mantissa/1024)
    // 对于小整数 (绝对值 <= 8):
    //   0: exp=0, man=0
    //   1: exp=15, man=0
    //   2: exp=16, man=0
    //   3: exp=16, man=512
    //   4: exp=17, man=0
    //   5: exp=17, man=256
    //   6: exp=17, man=512
    //   7: exp=17, man=768
    //   8: exp=18, man=0

    // 简化: 用 FP16 比较来确定范围
    // 先取绝对值的 bit pattern
    val abs_bits = B(0, 1 bits) ## a_val(14 downto 0)

    // 比较阈值 (mid-points for rounding):
    // -0.5~0.5 → 0, 0.5~1.5 → 1, 1.5~2.5 → 2, ...
    // 阈值: 0.5=0x3800, 1.5=0x3E00, 2.5=0x4100, 3.5=0x4300, 4.5=0x4480,
    //        5.5=0x4580, 6.5=0x4680, 7.5=0x4780

    val int_abs = UInt(4 bits)
    int_abs := 8  // clamp to 8

    // 逆序判断，最后匹配的生效
    when (abs_bits(14 downto 0).asUInt < U"15'h3800") { int_abs := 0 }  // < 0.5
    .elsewhen (abs_bits(14 downto 0).asUInt < U"15'h3E00") { int_abs := 1 }  // < 1.5
    .elsewhen (abs_bits(14 downto 0).asUInt < U"15'h4100") { int_abs := 2 }  // < 2.5
    .elsewhen (abs_bits(14 downto 0).asUInt < U"15'h4300") { int_abs := 3 }  // < 3.5
    .elsewhen (abs_bits(14 downto 0).asUInt < U"15'h4480") { int_abs := 4 }  // < 4.5
    .elsewhen (abs_bits(14 downto 0).asUInt < U"15'h4580") { int_abs := 5 }  // < 5.5
    .elsewhen (abs_bits(14 downto 0).asUInt < U"15'h4680") { int_abs := 6 }  // < 6.5
    .elsewhen (abs_bits(14 downto 0).asUInt < U"15'h4780") { int_abs := 7 }  // < 7.5
    .otherwise { int_abs := 8 }  // >= 7.5

    // Clamp: 正数最大 7，负数最大 8
    val clamped = UInt(4 bits)
    when (a_s) {
      // 负数: clamp to -8 (abs = 8)
      clamped := int_abs.min(U(8, 4 bits))
    } .otherwise {
      // 正数: clamp to 7
      clamped := int_abs.min(U(7, 4 bits))
    }

    // 结果: 4-bit 有符号整数的二进制补码，存入 16-bit
    // 正数: 0sss (直接)
    // 负数: 16 - abs (二进制补码), 然后符号扩展到 16 bit
    val signed_val = SInt(16 bits)
    when (is_zero) {
      signed_val := 0
    } .elsewhen (a_s) {
      signed_val := -(clamped.resize(16).asSInt)
    } .otherwise {
      signed_val := clamped.resize(16).asSInt
    }

    // 以低 8 位存储 (匹配 Python 的 int8 输出)
    cast_f16_i4_result(i) := signed_val.asBits
  }

  // -------------------------------------------------------------------------
  // FP16 ADD/SUB/MUL per-lane
  // -------------------------------------------------------------------------
  val add_result = Vec(Bits(16 bits), 8)
  val sub_result = Vec(Bits(16 bits), 8)
  val mul_result = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    add_result(i) := Fp16Ops.fp16_add(a_lanes(i), b_lanes(i))
    sub_result(i) := Fp16Ops.fp16_sub(a_lanes(i), b_lanes(i))
    mul_result(i) := Fp16Ops.fp16_mul(a_lanes(i), b_lanes(i))
  }

  // -------------------------------------------------------------------------
  // MAX/MIN per-lane
  // -------------------------------------------------------------------------
  val max_result = Vec(Bits(16 bits), 8)
  val min_result = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    max_result(i) := Mux(Fp16Ops.fp16_gt(a_lanes(i), b_lanes(i)), a_lanes(i), b_lanes(i))
    min_result(i) := Mux(Fp16Ops.fp16_gt(b_lanes(i), a_lanes(i)), a_lanes(i), b_lanes(i))
  }

  // -------------------------------------------------------------------------
  // 输出多路选择 (基于 opcodeReg, 选择对应运算结果到 s0_result)
  // -------------------------------------------------------------------------
  for (i <- 0 until 8) {
    s0_result(i) := B(0, 16 bits)  // 默认
  }

  // 所有14种操作并行计算, switch选择其一。综合器可优化未选路径的逻辑。
  switch (opcodeReg) {
    is (OP_ADD) {
      for (i <- 0 until 8) { s0_result(i) := add_result(i) }
    }
    is (OP_SUB) {
      for (i <- 0 until 8) { s0_result(i) := sub_result(i) }
    }
    is (OP_MUL) {
      for (i <- 0 until 8) { s0_result(i) := mul_result(i) }
    }
    is (OP_MAX) {
      for (i <- 0 until 8) { s0_result(i) := max_result(i) }
    }
    is (OP_MIN) {
      for (i <- 0 until 8) { s0_result(i) := min_result(i) }
    }
    is (OP_ABS) {
      for (i <- 0 until 8) {
        s0_result(i) := B(0, 1 bits) ## a_lanes(i)(14 downto 0)  // 清除符号位
      }
    }
    is (OP_NEG) {
      for (i <- 0 until 8) {
        s0_result(i) := (~a_lanes(i)(15)) ## a_lanes(i)(14 downto 0)  // 翻转符号位
      }
    }
    is (OP_SELECT) {
      for (i <- 0 until 8) {
        // result = (b != 0) ? a : 0
        val b_nonzero = (b_lanes(i) =/= B(0, 16 bits))
        s0_result(i) := Mux(b_nonzero, a_lanes(i), B(0, 16 bits))
      }
    }
    is (OP_GATHER) {
      for (i <- 0 until 8) { s0_result(i) := gather_result(i) }
    }
    is (OP_SCATTER) {
      for (i <- 0 until 8) { s0_result(i) := scatter_result(i) }
    }
    is (OP_CLAMP) {
      for (i <- 0 until 8) { s0_result(i) := clamp_result(i) }
    }
    is (OP_CAST_I4_F) {
      for (i <- 0 until 8) { s0_result(i) := cast_i4_f16_result(i) }
    }
    is (OP_CAST_F_I4) {
      for (i <- 0 until 8) { s0_result(i) := cast_f16_i4_result(i) }
    }
    is (OP_SCALE) {
      for (i <- 0 until 8) { s0_result(i) := scale_result(i) }
    }
  }

  // =========================================================================
  // 输出默认值
  // =========================================================================
  io.done   := False
  io.busy   := (state =/= State.IDLE)
  io.result := B(0, 128 bits)

  // =========================================================================
  // FSM 状态转移
  // =========================================================================
  switch(state) {
    is(State.IDLE) {
      when(io.start) {
        // 锁存输入
        opcodeReg   := io.opcode
        laneMaskReg := io.lane_mask
        inputAReg   := io.a_data
        inputBReg   := io.b_data
        state       := State.S0
      }
    }
    is(State.S0) {
      // 运算在此周期通过组合逻辑完成 (结果在 s0_result 线网上)
      // 锁存运算结果到 s1_result 寄存器
      for (i <- 0 until 8) {
        s1_result(i) := s0_result(i)
      }
      state := State.S1
    }
    is(State.S1) {
      // 应用 lane_mask: 被 mask 的 lane 输出 0
      val masked = Vec(Bits(16 bits), 8)
      for (i <- 0 until 8) {
        masked(i) := Mux(laneMaskReg(i), s1_result(i), B(0, 16 bits))
      }
      // 组装 128-bit 输出
      io.result := masked(7) ## masked(6) ## masked(5) ## masked(4) ##
                   masked(3) ## masked(2) ## masked(1) ## masked(0)
      io.done   := True
      state     := State.IDLE
    }
  }
}
