package pllu

import spinal.core._

/** 256条目 FP16 查找表 + 线性插值 (时序逻辑, 1拍延迟)
  *
  * 功能:
  *   - 256×16-bit RAM 存储 FP16 查找表
  *   - 范围配置: range_min, range_max, range_inv (FP16)
  *   - 归一化: normalized = clamp((x - range_min) * inv_range, 0, 1)
  *   - 线性插值: result = base*(1-frac) + next*frac
  *   - 边界 clamp: x < range_min → table[0], x > range_max → table[255]
  *
  * 流水线 (1拍延迟):
  *   Cycle 0 (exec_en): 组合计算归一化+地址+frac → readSync 发地址 → 锁存 frac/clamped
  *   Cycle 1:           RAM 数据就绪 + 组合插值 → exec_done 有效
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

    // 输出 (exec_en 后 1 拍有效)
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
  // Cycle 0 — 组合逻辑: 归一化 + 地址提取
  // =========================================================================

  // 1. diff = exec_in - range_min
  val c0_diff = Fp16Ops.fp16_sub(io.exec_in, reg_rmin)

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

  // 4. mapped = normalized * 255.0 → 值在 [0, 255]
  val c0_mapped = Fp16Ops.fp16_mul(c0_norm, FP16_255)

  // =========================================================================
  // 从 FP16 提取 8-bit 整数地址 (idx) 和 8-bit 定点小数 (frac)
  //
  // FP16 mapped: sign[15], exp[14:10] (bias=15), man[9:0]
  // 带隐含位: full[10:0] = {1, man[9:0]}
  // 实际值 = full * 2^(exp-15-10)
  //
  // 对 mapped ∈ [0, 255]:
  //   shift = exp - 15 ∈ [-15, 7] (0对应值[1,2), 7对应[128,256))
  //
  // 整数地址:
  //   shift<0:  idx=0 (值<1)
  //   shift=0:  idx=1 (full[10]=1, 值[1,2))
  //   shift=s∈[1,7]: idx = full[10:10-s] = full >> (10-s)
  //
  // 小数8-bit (代表 0~255/256):
  //   为 full 中整数位之后的低 8 位 (左移填零到 8-bit)
  //   shift<0:  整个 full 是小数, 取 full >> (2-shift) 的高8位
  //   shift=0:  frac = full[9:2]
  //   shift=s:  frac = full[(9-s):max(0,(2-s))] 左移对齐到8-bit
  //
  // 用 UInt 移位实现, 避免有符号 switch 的问题
  // =========================================================================

  val c0_exp_u  = c0_mapped(14 downto 10).asUInt   // 5-bit exp
  val c0_man_u  = c0_mapped(9 downto 0).asUInt
  val c0_sign_b = c0_mapped(15)
  val c0_full   = (U(1, 1 bits) @@ c0_man_u)       // 11-bit 1.mantissa

  // shift_u = c0_exp_u (我们需要 shift = exp-15, 但为了无符号处理, 比较 exp 与 15)
  // exp < 15: shift<0 (值<1)
  // exp = 15: shift=0 (值在[1,2))
  // exp > 15: shift>0

  val c0_idx  = UInt(8 bits)
  val c0_frac = UInt(8 bits)
  c0_idx  := 0
  c0_frac := 0

  // 负数或零 (mapped 不应为负, 但防御性处理)
  when (c0_sign_b || (c0_exp_u === 0)) {
    c0_idx  := 0
    c0_frac := 0
  } .elsewhen (c0_exp_u >= 23) {
    // exp >= 23 → shift >= 8 → 值 >= 256 → clamp
    c0_idx  := 255
    c0_frac := 0
  } .elsewhen (c0_exp_u < 15) {
    // shift < 0 (值 < 1.0)
    // frac = (full * 2^(exp-15)) 高8位
    // = full >> (15-exp + 2) = full >> (17-exp)
    // exp ∈ [1,14] → shift_neg = 17-exp ∈ [3, 16]
    c0_idx := 0
    val shift_neg = (U(17, 5 bits) - c0_exp_u).resize(5)  // 3~16
    when (shift_neg <= 3)  { c0_frac := c0_full(10 downto 3) }
    .elsewhen (shift_neg === 4)  { c0_frac := (c0_full(10 downto 4) @@ U(0, 1 bits)).resized }
    .elsewhen (shift_neg === 5)  { c0_frac := (c0_full(10 downto 5) @@ U(0, 2 bits)).resized }
    .elsewhen (shift_neg === 6)  { c0_frac := (c0_full(10 downto 6) @@ U(0, 3 bits)).resized }
    .elsewhen (shift_neg === 7)  { c0_frac := (c0_full(10 downto 7) @@ U(0, 4 bits)).resized }
    .elsewhen (shift_neg === 8)  { c0_frac := (c0_full(10 downto 8) @@ U(0, 5 bits)).resized }
    .elsewhen (shift_neg === 9)  { c0_frac := (c0_full(10 downto 9) @@ U(0, 6 bits)).resized }
    .elsewhen (shift_neg === 10) { c0_frac := (c0_full(10 downto 10) @@ U(0, 7 bits)).resized }
    .otherwise                   { c0_frac := 0 }
  } .otherwise {
    // exp ∈ [15, 22] → shift = exp-15 ∈ [0, 7]
    val shift_pos = (c0_exp_u - U(15, 5 bits)).resize(5)  // 0~7
    when (shift_pos === 0) {
      // 值 [1,2): idx=1, frac=full[9:2]
      c0_idx  := 1
      c0_frac := c0_full(9 downto 2)
    } .elsewhen (shift_pos === 1) {
      c0_idx  := c0_full(10 downto 9).resized
      c0_frac := c0_full(8 downto 1)
    } .elsewhen (shift_pos === 2) {
      c0_idx  := c0_full(10 downto 8).resized
      c0_frac := c0_full(7 downto 0)
    } .elsewhen (shift_pos === 3) {
      c0_idx  := c0_full(10 downto 7).resized
      c0_frac := (c0_full(6 downto 0) @@ U(0, 1 bits)).resized
    } .elsewhen (shift_pos === 4) {
      c0_idx  := c0_full(10 downto 6).resized
      c0_frac := (c0_full(5 downto 0) @@ U(0, 2 bits)).resized
    } .elsewhen (shift_pos === 5) {
      c0_idx  := c0_full(10 downto 5).resized
      c0_frac := (c0_full(4 downto 0) @@ U(0, 3 bits)).resized
    } .elsewhen (shift_pos === 6) {
      c0_idx  := c0_full(10 downto 4).resized
      c0_frac := (c0_full(3 downto 0) @@ U(0, 4 bits)).resized
    } .otherwise {
      // shift_pos === 7
      c0_idx  := c0_full(10 downto 3).resized
      c0_frac := (c0_full(2 downto 0) @@ U(0, 5 bits)).resized
    }
  }

  // base 地址:
  //   above_max → 255 (读 table[255] 用于 clamp 输出)
  //   否则不超过 254 (保证 next=base+1 ≤ 255)
  val c0_base_addr = Mux(c0_above, U(255, 8 bits),
                       Mux(c0_idx > U(254, 8 bits), U(254, 8 bits), c0_idx))
  val c0_next_addr = Mux(c0_above, U(255, 8 bits), c0_base_addr + 1)

  // =========================================================================
  // 8-bit 定点小数 → FP16
  // frac_int ∈ [0,255] 代表 frac_int/256 ∈ [0, 255/256)
  // =========================================================================
  val c0_frac_fp = Bits(16 bits)
  when (c0_frac === 0) {
    c0_frac_fp := FP16_ZERO
  } .otherwise {
    // 找最高位 msb
    val msb = UInt(3 bits)
    msb := 0
    when      (c0_frac(7)) { msb := 7 }
    .elsewhen (c0_frac(6)) { msb := 6 }
    .elsewhen (c0_frac(5)) { msb := 5 }
    .elsewhen (c0_frac(4)) { msb := 4 }
    .elsewhen (c0_frac(3)) { msb := 3 }
    .elsewhen (c0_frac(2)) { msb := 2 }
    .elsewhen (c0_frac(1)) { msb := 1 }
    .otherwise             { msb := 0 }

    // 值 = frac/256 = 1.xxx * 2^(msb-8), FP16 exp = msb+7
    val fp_exp  = (msb.resize(5) + U(7, 5 bits)).resize(5)
    val man10   = UInt(10 bits)
    when      (msb === 7) { man10 := (c0_frac(6 downto 0) @@ U(0, 3 bits)).resized }
    .elsewhen (msb === 6) { man10 := (c0_frac(5 downto 0) @@ U(0, 4 bits)).resized }
    .elsewhen (msb === 5) { man10 := (c0_frac(4 downto 0) @@ U(0, 5 bits)).resized }
    .elsewhen (msb === 4) { man10 := (c0_frac(3 downto 0) @@ U(0, 6 bits)).resized }
    .elsewhen (msb === 3) { man10 := (c0_frac(2 downto 0) @@ U(0, 7 bits)).resized }
    .elsewhen (msb === 2) { man10 := (c0_frac(1 downto 0) @@ U(0, 8 bits)).resized }
    .elsewhen (msb === 1) { man10 := (c0_frac(0 downto 0) @@ U(0, 9 bits)).resized }
    .otherwise            { man10 := 0 }

    c0_frac_fp := B"1'b0" ## fp_exp.asBits ## man10.asBits
  }

  // =========================================================================
  // RAM 同步读 (地址在 Cycle 0 发出, 数据在 Cycle 1 返回)
  // =========================================================================
  val r1_base = ramMem.readSync(c0_base_addr, enable = io.exec_en)
  val r1_next = ramMem.readSync(c0_next_addr, enable = io.exec_en)

  // =========================================================================
  // Pipeline 寄存器 (Cycle 0 → Cycle 1)
  // =========================================================================
  val r1_valid   = Reg(Bool()) init False
  val r1_frac_fp = Reg(Bits(16 bits)) init B(0, 16 bits)
  val r1_clamped = Reg(Bool()) init False

  when (io.exec_en) {
    r1_valid   := True
    r1_frac_fp := c0_frac_fp
    r1_clamped := (c0_below || c0_above)
  } .otherwise {
    r1_valid := False
  }

  // =========================================================================
  // Cycle 1 — 组合逻辑: 线性插值
  //   result = base*(1-frac) + next*frac
  // =========================================================================
  val c1_one_m_frac = Fp16Ops.fp16_sub(FP16_ONE, r1_frac_fp)
  val c1_term0      = Fp16Ops.fp16_mul(r1_base, c1_one_m_frac)
  val c1_term1      = Fp16Ops.fp16_mul(r1_next, r1_frac_fp)
  val c1_interp     = Fp16Ops.fp16_add(c1_term0, c1_term1)

  // 边界: clamped 时直接输出 r1_base
  val c1_out = Mux(r1_clamped, r1_base, c1_interp)

  // =========================================================================
  // 输出
  // =========================================================================
  io.exec_done := r1_valid
  io.exec_out  := c1_out
}
