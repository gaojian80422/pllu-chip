package pllu

import spinal.core._

/** 256条目 FP16 查找表 + 线性插值 (3级流水线, 3拍延迟(P0+RAM readSync+P1))
  *
  * 功能:
  *   - 256×16-bit RAM 存储 FP16 查找表
  *   - 范围配置: range_min, range_max, range_inv (FP16)
  *   - 归一化: normalized = clamp((x - range_min) * inv_range, 0, 1)
  *   - 线性插值: result = base*(1-frac) + next*frac
  *   - 边界 clamp: x < range_min → table[0], x > range_max → table[255]
  *
  * 流水线 (3拍延迟: P0+RAM readSync+P1):
  *   CYC0 (exec_en): fp16_sub + fp16_mul(diff*inv_range) + clamp
  *                   → 锁存 normalized + below/above 到 P0 寄存器
  *   CYC1 (p0_valid): fp16_mul(norm*255) + 地址提取 + frac→FP16
  *                   → readSync 地址驱动 → 锁存 frac_fp/clamped 到 P1 寄存器
  *   CYC2 (p1_valid): readSync 数据返回 + 组合插值 → exec_done 有效
  *
  * 时序优化说明:
  *   原2级流水线的CYC0包含 fp16_sub + fp16_mul×2 (串联), 组合链过长。
  *   重构后CYC0: fp16_sub + fp16_mul (归一化), CYC1: fp16_mul (×255) + 地址提取。
  *   两个FP16乘法被分到不同周期, 缓解500MHz时序压力。
  *
  * 范围配置:
  *   load_en && load_addr==0 时锁存 range_min/range_max/range_inv
  *   range_inv = FP16(1.0/(range_max-range_min)), 由软件预计算
  */
case class LutUnit(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 表加载
    val load_en    = in  Bool()
    val load_addr  = in  UInt(8 bits)
    val load_data  = in  Bits(16 bits)

    // 范围配置 (load_en && load_addr==0 时锁存)
    val range_min  = in  Bits(16 bits)   // FP16
    val range_max  = in  Bits(16 bits)   // FP16
    val range_inv  = in  Bits(16 bits)   // FP16, 1/(max-min)

    // 执行
    val exec_en    = in  Bool()
    val exec_in    = in  Bits(16 bits)   // FP16 输入

    // 输出 (exec_en 后 3 拍有效)
    val exec_done  = out Bool()
    val exec_out   = out Bits(16 bits)   // FP16 输出
  }

  // =========================================================================
  // 256×16-bit 同步 RAM
  // =========================================================================
  val ramMem = Mem(Bits(16 bits), 256)

  when (io.load_en) {
    ramMem.write(io.load_addr, io.load_data)
  }

  // =========================================================================
  // 范围寄存器
  // =========================================================================
  val reg_rmin = Reg(Bits(16 bits)) init B"16'hC800"  // FP16(-8.0)
  val reg_rmax = Reg(Bits(16 bits)) init B"16'h4800"  // FP16(+8.0)
  val reg_rinv = Reg(Bits(16 bits)) init B"16'h2C00"  // FP16(1/16=0.0625)

  when (io.load_en && (io.load_addr === 0)) {
    reg_rmin := io.range_min
    reg_rmax := io.range_max
    reg_rinv := io.range_inv
  }

  // =========================================================================
  // FP16 常数
  // =========================================================================
  val FP16_255  = B"16'h5BF8"  // 255.0
  val FP16_ONE  = B"16'h3C00"  // 1.0
  val FP16_ZERO = B"16'h0000"  // 0.0

  // =========================================================================
  // CYC0 — 组合逻辑: fp16_sub + 边界检测 + 归一化 (fp16_mul×1)
  // 组合链: fp16_sub + fp16_mul(diff*inv_range) + clamp mux
  // =========================================================================

  // 1. diff = exec_in - range_min
  val c0_diff  = Fp16Ops.fp16_sub(io.exec_in, reg_rmin)

  // 2. 边界检测
  val c0_below = Fp16Ops.fp16_gt(reg_rmin, io.exec_in)
  val c0_above = Fp16Ops.fp16_gt(io.exec_in, reg_rmax)

  // 3. normalized = clamp(diff * inv_range, 0, 1)
  val c0_norm_raw = Fp16Ops.fp16_mul(c0_diff, reg_rinv)
  val c0_norm = Bits(16 bits)
  when (c0_below) {
    c0_norm := FP16_ZERO
  } .elsewhen (c0_above) {
    c0_norm := FP16_ONE
  } .otherwise {
    c0_norm := c0_norm_raw
  }

  // =========================================================================
  // P0 寄存器 (CYC0 → CYC1): 锁存 normalized 和边界标志
  // =========================================================================
  val p0_valid = Reg(Bool()) init False
  val p0_norm  = Reg(Bits(16 bits)) init B(0, 16 bits)
  val p0_above = Reg(Bool()) init False
  val p0_clamped = Reg(Bool()) init False

  p0_valid := io.exec_en
  when (io.exec_en) {
    p0_norm    := c0_norm
    p0_above   := c0_above
    p0_clamped := (c0_below || c0_above)
  }

  // =========================================================================
  // CYC1 — 组合逻辑: fp16_mul(norm*255) + 地址提取 + frac→FP16
  // 使用 P0 寄存器输出
  // =========================================================================

  // mapped = normalized * 255.0 → 值在 [0, 255]
  val c1_mapped = Fp16Ops.fp16_mul(p0_norm, FP16_255)

  // =========================================================================
  // 从 FP16 提取 8-bit 整数地址 (idx) 和 8-bit 定点小数 (frac)
  // =========================================================================

  val c1_exp_u  = c1_mapped(14 downto 10).asUInt   // 5-bit exp
  val c1_man_u  = c1_mapped(9 downto 0).asUInt
  val c1_sign_b = c1_mapped(15)
  val c1_full   = (U(1, 1 bits) @@ c1_man_u)       // 11-bit 1.mantissa

  val c1_idx  = UInt(8 bits)
  val c1_frac = UInt(8 bits)
  c1_idx  := 0
  c1_frac := 0

  when (c1_sign_b || (c1_exp_u === 0)) {
    c1_idx  := 0
    c1_frac := 0
  } .elsewhen (c1_exp_u >= 23) {
    c1_idx  := 255
    c1_frac := 0
  } .elsewhen (c1_exp_u < 15) {
    c1_idx := 0
    val shift_neg = (U(17, 5 bits) - c1_exp_u).resize(5)
    when (shift_neg <= 3)  { c1_frac := c1_full(10 downto 3) }
    .elsewhen (shift_neg === 4)  { c1_frac := (c1_full(10 downto 4) @@ U(0, 1 bits)).resized }
    .elsewhen (shift_neg === 5)  { c1_frac := (c1_full(10 downto 5) @@ U(0, 2 bits)).resized }
    .elsewhen (shift_neg === 6)  { c1_frac := (c1_full(10 downto 6) @@ U(0, 3 bits)).resized }
    .elsewhen (shift_neg === 7)  { c1_frac := (c1_full(10 downto 7) @@ U(0, 4 bits)).resized }
    .elsewhen (shift_neg === 8)  { c1_frac := (c1_full(10 downto 8) @@ U(0, 5 bits)).resized }
    .elsewhen (shift_neg === 9)  { c1_frac := (c1_full(10 downto 9) @@ U(0, 6 bits)).resized }
    .elsewhen (shift_neg === 10) { c1_frac := (c1_full(10 downto 10) @@ U(0, 7 bits)).resized }
    .otherwise                   { c1_frac := 0 }
  } .otherwise {
    val shift_pos = (c1_exp_u - U(15, 5 bits)).resize(5)
    when (shift_pos === 0) {
      c1_idx  := 1
      c1_frac := c1_full(9 downto 2)
    } .elsewhen (shift_pos === 1) {
      c1_idx  := c1_full(10 downto 9).resized
      c1_frac := c1_full(8 downto 1)
    } .elsewhen (shift_pos === 2) {
      c1_idx  := c1_full(10 downto 8).resized
      c1_frac := c1_full(7 downto 0)
    } .elsewhen (shift_pos === 3) {
      c1_idx  := c1_full(10 downto 7).resized
      c1_frac := (c1_full(6 downto 0) @@ U(0, 1 bits)).resized
    } .elsewhen (shift_pos === 4) {
      c1_idx  := c1_full(10 downto 6).resized
      c1_frac := (c1_full(5 downto 0) @@ U(0, 2 bits)).resized
    } .elsewhen (shift_pos === 5) {
      c1_idx  := c1_full(10 downto 5).resized
      c1_frac := (c1_full(4 downto 0) @@ U(0, 3 bits)).resized
    } .elsewhen (shift_pos === 6) {
      c1_idx  := c1_full(10 downto 4).resized
      c1_frac := (c1_full(3 downto 0) @@ U(0, 4 bits)).resized
    } .otherwise {
      c1_idx  := c1_full(10 downto 3).resized
      c1_frac := (c1_full(2 downto 0) @@ U(0, 5 bits)).resized
    }
  }

  val c1_base_addr = Mux(p0_above, U(255, 8 bits),
                       Mux(c1_idx > U(254, 8 bits), U(254, 8 bits), c1_idx))
  val c1_next_addr = Mux(p0_above, U(255, 8 bits), c1_base_addr + 1)

  // 8-bit 定点小数 → FP16
  val c1_frac_fp = Bits(16 bits)
  when (c1_frac === 0) {
    c1_frac_fp := FP16_ZERO
  } .otherwise {
    val msb = UInt(3 bits)
    msb := 0
    when      (c1_frac(7)) { msb := 7 }
    .elsewhen (c1_frac(6)) { msb := 6 }
    .elsewhen (c1_frac(5)) { msb := 5 }
    .elsewhen (c1_frac(4)) { msb := 4 }
    .elsewhen (c1_frac(3)) { msb := 3 }
    .elsewhen (c1_frac(2)) { msb := 2 }
    .elsewhen (c1_frac(1)) { msb := 1 }
    .otherwise             { msb := 0 }

    val fp_exp  = (msb.resize(5) + U(7, 5 bits)).resize(5)
    val man10   = UInt(10 bits)
    when      (msb === 7) { man10 := (c1_frac(6 downto 0) @@ U(0, 3 bits)).resized }
    .elsewhen (msb === 6) { man10 := (c1_frac(5 downto 0) @@ U(0, 4 bits)).resized }
    .elsewhen (msb === 5) { man10 := (c1_frac(4 downto 0) @@ U(0, 5 bits)).resized }
    .elsewhen (msb === 4) { man10 := (c1_frac(3 downto 0) @@ U(0, 6 bits)).resized }
    .elsewhen (msb === 3) { man10 := (c1_frac(2 downto 0) @@ U(0, 7 bits)).resized }
    .elsewhen (msb === 2) { man10 := (c1_frac(1 downto 0) @@ U(0, 8 bits)).resized }
    .elsewhen (msb === 1) { man10 := (c1_frac(0 downto 0) @@ U(0, 9 bits)).resized }
    .otherwise            { man10 := 0 }

    c1_frac_fp := B"1'b0" ## fp_exp.asBits ## man10.asBits
  }

  // =========================================================================
  // RAM 同步读 (地址在 CYC1 持续驱动, 不使用 enable 门控)
  // readSync 无 enable: 每拍都读, 地址始终由 P0 寄存器驱动
  // 地址在 CYC1 驱动, 数据在 CYC2 返回
  // =========================================================================
  val r2_base = ramMem.readSync(c1_base_addr)
  val r2_next = ramMem.readSync(c1_next_addr)

  // =========================================================================
  // P1 寄存器 (CYC1 → CYC2): 锁存 frac_fp 和 clamped
  // =========================================================================
  val p1_valid   = Reg(Bool()) init False
  val p1_frac_fp = Reg(Bits(16 bits)) init B(0, 16 bits)
  val p1_clamped = Reg(Bool()) init False

  p1_valid   := p0_valid
  p1_frac_fp := c1_frac_fp
  p1_clamped := p0_clamped

  // =========================================================================
  // CYC2 — 组合逻辑: 线性插值
  //   result = base*(1-frac) + next*frac
  // =========================================================================
  val c2_one_m_frac = Fp16Ops.fp16_sub(FP16_ONE, p1_frac_fp)
  val c2_term0      = Fp16Ops.fp16_mul(r2_base, c2_one_m_frac)
  val c2_term1      = Fp16Ops.fp16_mul(r2_next, p1_frac_fp)
  val c2_interp     = Fp16Ops.fp16_add(c2_term0, c2_term1)

  // 边界: clamped 时直接输出 r2_base
  val c2_out = Mux(p1_clamped, r2_base, c2_interp)

  // =========================================================================
  // 输出
  // =========================================================================
  io.exec_done := p1_valid
  io.exec_out  := c2_out

  // =========================================================================
  // 形式验证断言
  // =========================================================================
  GenerationFlags.formal {
    assumeInitial(clockDomain.isResetActive)

    // RAM 互锁: load_en 和 exec_en 不能同时有效
    assert(!(io.load_en && io.exec_en), "LUT: load_en and exec_en must not be asserted simultaneously")
  }
}
