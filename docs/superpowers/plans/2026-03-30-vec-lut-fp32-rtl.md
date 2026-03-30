# VEC ALU + LUT FP32 RTL 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** RTL 实现 VEC ALU 和 LUT 的 FP32 计算模式，与仿真器/编译器对齐。

**Architecture:** VecAlu 新增 FP32 计算路径（保留 FP16 路径），PlluUnit 新增多周期 L1 读写状态机处理 256-bit FP32 数据。LutUnit 内部插值升级 FP32 精度，范围参数升级 FP32。Sequencer 解码 VEC_OP imm[13:12] 和 LUT_EXEC imm[9:8]。

**Tech Stack:** SpinalHDL (Scala 2.12), sbt, Verilator, cocotb

**Design Spec:** `docs/superpowers/specs/2026-03-29-vec-lut-fp32-design.md`

---

## File Structure

| 文件 | 改动 | 职责 |
|------|------|------|
| `rtl/src/main/scala/pllu/Fp16Ops.scala` | Modify | 新增 fp32_mul, fp32_sub, fp32_gt |
| `rtl/src/main/scala/pllu/SeqInterfaces.scala` | Modify | VecInterface/LutInterface 新增 FP32 端口 |
| `rtl/src/main/scala/pllu/Sequencer.scala` | Modify | VEC_OP/LUT_EXEC 解码 FP32 标志位 |
| `rtl/src/main/scala/pllu/VecAlu.scala` | Modify | 新增 FP32 I/O + FP32 计算路径 |
| `rtl/src/main/scala/pllu/PlluUnit.scala` | Modify | FP32 信号连线 + 多周期 L1 读写状态机 |
| `rtl/src/main/scala/pllu/LutUnit.scala` | Modify | FP32 插值 + FP32 范围参数 + FP32 输出 |
| `docs/hardware_spec.md` | Modify | VEC_OP/LUT_EXEC imm 编码更新 |

---

## Task 1: Fp16Ops FP32 算术扩展

**Files:**
- Modify: `rtl/src/main/scala/pllu/Fp16Ops.scala:700` (文件末尾，`}` 之前追加)

- [ ] **Step 1: 实现 fp32_sub**

在 Fp16Ops object 末尾（`}` 之前）添加：

```scala
  /** FP32 减法: a - b = a + (-b) */
  def fp32_sub(a: Bits, b: Bits): Bits = {
    val neg_b = (~b(31)) ## b(30 downto 0)
    fp32_add(a, neg_b)
  }
```

- [ ] **Step 2: 实现 fp32_gt**

FP32 大于比较，返回 Bool。逻辑与 fp16_gt 相同但字段宽度不同：

```scala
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
      result := True   // positive > negative
    } .elsewhen (a_s && !b_s) {
      result := False  // negative < positive
    } .elsewhen (!a_s) {
      result := (a_mag > b_mag)  // both positive
    } .otherwise {
      result := (a_mag < b_mag)  // both negative: smaller magnitude is larger
    }
    result
  }
```

- [ ] **Step 3: 实现 fp32_mul**

FP32 乘法。24-bit 尾数 × 24-bit = 48-bit 乘积。结构与 fp16_mul 相同但位宽扩展：

```scala
  /** FP32 乘法 (纯组合逻辑) */
  def fp32_mul(a: Bits, b: Bits): Bits = {
    val result = Bits(32 bits)
    val a_sign = fp32_sign(a); val b_sign = fp32_sign(b)
    val a_exp = fp32_exp(a);   val b_exp = fp32_exp(b)
    val a_man = fp32_man(a);   val b_man = fp32_man(b)
    val res_sign = a_sign ^ b_sign

    when (fp32_isNaN(a) || fp32_isNaN(b)) {
      result := B"32'h7FC00000"
    } .elsewhen ((fp32_isInf(a) && fp32_isZero(b)) || (fp32_isZero(a) && fp32_isInf(b))) {
      result := B"32'h7FC00000"
    } .elsewhen (fp32_isInf(a) || fp32_isInf(b)) {
      result := res_sign ## B"8'hFF" ## B(0, 23 bits)
    } .elsewhen (fp32_isZero(a) || fp32_isZero(b)) {
      result := res_sign ## B(0, 31 bits)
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

      val man_plus  = (raw_man.resize(24) + round_bit.asUInt.resize(24))
      val man_carry = man_plus(23)
      val final_exp = (exp_sum + man_carry.asUInt.resize(10).asSInt)
      val final_man = UInt(23 bits)
      when (man_carry) { final_man := 0 }
      .otherwise       { final_man := man_plus(22 downto 0) }

      when (final_exp >= 255) {
        result := res_sign ## B"8'hFF" ## B(0, 23 bits)
      } .elsewhen (final_exp <= 0) {
        result := res_sign ## B(0, 31 bits)
      } .otherwise {
        result := res_sign ## final_exp(7 downto 0).asBits ## final_man.asBits
      }
    }
    result
  }
```

- [ ] **Step 4: 验证编译**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.PlluChipTop"
```

---

## Task 2: SeqInterfaces FP32 端口

**Files:**
- Modify: `rtl/src/main/scala/pllu/SeqInterfaces.scala:20-40`

- [ ] **Step 1: VecInterface 新增 FP32 端口**

在 VecInterface 中 `busy` 之前添加两个信号：

```scala
case class VecInterface(cfg: PlluConfig) extends Bundle {
  val start      = out Bool()
  val opcode     = out UInt(4 bits)
  val laneMask   = out Bits(8 bits)
  val inputFp32  = out Bool()           // 新增: imm[12]
  val outputFp32 = out Bool()           // 新增: imm[13]
  val outAddr    = out UInt(16 bits)
  val aAddr      = out UInt(16 bits)
  val bAddr      = out UInt(16 bits)
  val done       = in  Bool()
  val busy       = in  Bool()
}
```

- [ ] **Step 2: LutInterface 新增 FP32 端口**

在 LutInterface 中 `done` 之前添加：

```scala
case class LutInterface(cfg: PlluConfig) extends Bundle {
  val exec       = out Bool()
  val load       = out Bool()
  val inAddr     = out UInt(16 bits)
  val outAddr    = out UInt(16 bits)
  val count      = out UInt(8 bits)
  val inputFp32  = out Bool()           // 新增: imm[8]
  val outputFp32 = out Bool()           // 新增: imm[9]
  val loadAddr   = out UInt(16 bits)
  val loadCount  = out UInt(8 bits)
  val done       = in  Bool()
}
```

- [ ] **Step 3: 验证编译**

---

## Task 3: Sequencer FP32 解码

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:556-573`

- [ ] **Step 1: VEC_OP 解码 imm[12:13]**

在 `when(d.isVecOp)` 块中添加 FP32 标志提取和动态 stallWait：

```scala
    when(d.isVecOp) {
      io.vec.start      := True
      io.vec.opcode     := d.imm(3 downto 0)
      io.vec.laneMask   := d.imm(11 downto 4).asBits
      io.vec.inputFp32  := d.imm(12)               // 新增
      io.vec.outputFp32 := d.imm(13)               // 新增
      io.vec.outAddr    := (dstVal.asUInt.resize(16) |<< 4).resized
      io.vec.aAddr      := (src1Val.asUInt.resize(16) |<< 4).resized
      io.vec.bAddr      := (src2Val.asUInt.resize(16) |<< 4).resized
      // FP32 模式需要更多周期 (多次 L1 读写)
      when (d.imm(12) || d.imm(13)) {
        stallWait := 30   // FP32: 8(reads) + 3(compute) + 16(writes) + margin
      } .otherwise {
        stallWait := 6    // FP16: 原值不变
      }
    }
```

- [ ] **Step 2: LUT_EXEC 解码 imm[8:9]**

在 `when(d.isLutExec)` 块中添加：

```scala
    when(d.isLutExec) {
      io.lut.exec       := True
      io.lut.outAddr    := (dstVal.asUInt.resize(16) |<< 4).resized
      io.lut.inAddr     := (src1Val.asUInt.resize(16) |<< 4).resized
      io.lut.count      := d.imm(7 downto 0)
      io.lut.inputFp32  := d.imm(8)                // 新增
      io.lut.outputFp32 := d.imm(9)                // 新增
      stallWait         := 7
    }
```

- [ ] **Step 3: 验证编译**

---

## Task 4: VecAlu FP32 计算路径

**Files:**
- Modify: `rtl/src/main/scala/pllu/VecAlu.scala` (重写)

### 设计要点

- 新增 IO: `input_fp32`, `output_fp32`, `a_data_hi[127:0]`, `b_data_hi[127:0]`, `result_hi[127:0]`
- **FP16 模式** (input_fp32=0, output_fp32=0): 走现有 FP16 路径，完全不变
- **FP32 模式** (任一 fp32 标志为 1): 走新 FP32 路径
  - 输入: input_fp32 ? 从 a_data##a_data_hi 拆 8×32-bit : 从 a_data 拆 8×16-bit 后 fp16_to_fp32
  - 计算: 8×FP32 并行 (fp32_add/fp32_sub/fp32_mul/fp32_gt + 位操作)
  - 输出: output_fp32 ? 8×FP32 拼接到 result##result_hi : 8×fp32_to_fp16 拼接到 result
- **FP32 支持的操作**: ADD, SUB, MUL, MAX, MIN, ABS, NEG, SCALE
- **FP32 不支持的操作**: GATHER, SCATTER, SELECT, CLAMP, CAST (编译器不会在 FP32 模式生成这些)

- [ ] **Step 1: 扩展 IO**

```scala
case class VecAlu(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start       = in  Bool()
    val opcode      = in  UInt(4 bits)
    val lane_mask   = in  Bits(8 bits)
    val input_fp32  = in  Bool()        // 新增
    val output_fp32 = in  Bool()        // 新增
    val a_data      = in  Bits(128 bits)
    val b_data      = in  Bits(128 bits)
    val a_data_hi   = in  Bits(128 bits) // 新增: FP32 高 128 位
    val b_data_hi   = in  Bits(128 bits) // 新增: FP32 高 128 位
    val done        = out Bool()
    val busy        = out Bool()
    val result      = out Bits(128 bits)
    val result_hi   = out Bits(128 bits) // 新增: FP32 高 128 位
  }
```

- [ ] **Step 2: FP32 输入解析**

新增锁存寄存器和 FP32 lane 解析：

```scala
  val inputFp32Reg  = Reg(Bool()) init(False)
  val outputFp32Reg = Reg(Bool()) init(False)
  val inputAHiReg   = Reg(Bits(128 bits)) init(0)
  val inputBHiReg   = Reg(Bits(128 bits)) init(0)

  // FP32 lanes: 拼接 lo + hi
  val a32_lanes = Vec(Bits(32 bits), 8)
  val b32_lanes = Vec(Bits(32 bits), 8)
  for (i <- 0 until 4) {
    a32_lanes(i) := inputAReg((i * 32 + 31) downto (i * 32))
    b32_lanes(i) := inputBHiReg(((i-4) * 32 + 31) downto ((i-4) * 32))  // 仅 i>=4
  }
  // 实际: lanes 0-3 from lo, lanes 4-7 from hi
  for (i <- 0 until 4) {
    a32_lanes(i)   := inputAReg((i*32+31) downto (i*32))
    a32_lanes(i+4) := inputAHiReg((i*32+31) downto (i*32))
    b32_lanes(i)   := inputBReg((i*32+31) downto (i*32))
    b32_lanes(i+4) := inputBHiReg((i*32+31) downto (i*32))
  }

  // 当 input_fp32=False 时，从 FP16 upcast
  val a_fp32 = Vec(Bits(32 bits), 8)
  val b_fp32 = Vec(Bits(32 bits), 8)
  for (i <- 0 until 8) {
    when (inputFp32Reg) {
      a_fp32(i) := a32_lanes(i)
      b_fp32(i) := b32_lanes(i)
    } .otherwise {
      a_fp32(i) := Fp16Ops.fp16_to_fp32(a_lanes(i))
      b_fp32(i) := Fp16Ops.fp16_to_fp32(b_lanes(i))
    }
  }
```

- [ ] **Step 3: FP32 计算逻辑**

8 路并行 FP32 运算：

```scala
  val fp32_result = Vec(Bits(32 bits), 8)
  // ADD
  val fp32_add_r = Vec(Bits(32 bits), 8)
  val fp32_sub_r = Vec(Bits(32 bits), 8)
  val fp32_mul_r = Vec(Bits(32 bits), 8)
  val fp32_max_r = Vec(Bits(32 bits), 8)
  val fp32_min_r = Vec(Bits(32 bits), 8)
  val fp32_scale_r = Vec(Bits(32 bits), 8)
  val scale32 = b_fp32(0)
  for (i <- 0 until 8) {
    fp32_add_r(i)   := Fp16Ops.fp32_add(a_fp32(i), b_fp32(i))
    fp32_sub_r(i)   := Fp16Ops.fp32_sub(a_fp32(i), b_fp32(i))
    fp32_mul_r(i)   := Fp16Ops.fp32_mul(a_fp32(i), b_fp32(i))
    fp32_max_r(i)   := Mux(Fp16Ops.fp32_gt(a_fp32(i), b_fp32(i)), a_fp32(i), b_fp32(i))
    fp32_min_r(i)   := Mux(Fp16Ops.fp32_gt(b_fp32(i), a_fp32(i)), a_fp32(i), b_fp32(i))
    fp32_scale_r(i) := Fp16Ops.fp32_mul(a_fp32(i), scale32)
  }

  // FP32 操作选择
  for (i <- 0 until 8) { fp32_result(i) := B(0, 32 bits) }
  switch (opcodeReg) {
    is(OP_ADD)   { for (i <- 0 until 8) fp32_result(i) := fp32_add_r(i) }
    is(OP_SUB)   { for (i <- 0 until 8) fp32_result(i) := fp32_sub_r(i) }
    is(OP_MUL)   { for (i <- 0 until 8) fp32_result(i) := fp32_mul_r(i) }
    is(OP_MAX)   { for (i <- 0 until 8) fp32_result(i) := fp32_max_r(i) }
    is(OP_MIN)   { for (i <- 0 until 8) fp32_result(i) := fp32_min_r(i) }
    is(OP_ABS)   { for (i <- 0 until 8) fp32_result(i) := B(0,1 bits) ## a_fp32(i)(30 downto 0) }
    is(OP_NEG)   { for (i <- 0 until 8) fp32_result(i) := (~a_fp32(i)(31)) ## a_fp32(i)(30 downto 0) }
    is(OP_SCALE) { for (i <- 0 until 8) fp32_result(i) := fp32_scale_r(i) }
  }
```

- [ ] **Step 4: FP32 输出打包 + 状态机 FP32 分支**

输出阶段根据 outputFp32Reg 选择:
- output_fp32=True: 8×FP32 → result_lo[127:0] (lanes 0-3) + result_hi[127:0] (lanes 4-7)
- output_fp32=False: 8×fp32_to_fp16 → result[127:0], result_hi=0

FSM S0 状态根据 fp32 模式选择 s0_result (FP16) 或 s0_fp32_result (FP32)。
FSM S1 状态根据 outputFp32Reg 组装不同宽度输出。

```scala
    is(State.S1) {
      when (outputFp32Reg) {
        // FP32 输出: 8×32-bit, lanes 0-3 到 result, lanes 4-7 到 result_hi
        val fp32_masked = Vec(Bits(32 bits), 8)
        for (i <- 0 until 8) {
          fp32_masked(i) := Mux(laneMaskReg(i), s1_fp32_result(i), B(0, 32 bits))
        }
        io.result    := fp32_masked(3) ## fp32_masked(2) ## fp32_masked(1) ## fp32_masked(0)
        io.result_hi := fp32_masked(7) ## fp32_masked(6) ## fp32_masked(5) ## fp32_masked(4)
      } .elsewhen (inputFp32Reg) {
        // FP32 输入 → FP16 输出: 先截断再 mask
        val fp16_from_fp32 = Vec(Bits(16 bits), 8)
        for (i <- 0 until 8) {
          fp16_from_fp32(i) := Mux(laneMaskReg(i),
            Fp16Ops.fp32_to_fp16(s1_fp32_result(i)), B(0, 16 bits))
        }
        io.result := fp16_from_fp32(7) ## ... ## fp16_from_fp32(0)
        io.result_hi := B(0, 128 bits)
      } .otherwise {
        // 纯 FP16 (现有逻辑)
        // ... 不变 ...
      }
      io.done := True
      state   := State.IDLE
    }
```

- [ ] **Step 5: 验证编译**

---

## Task 5: PlluUnit FP32 数据通路

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala:214-230` (VecAlu 连线区域)

### 设计要点

**问题**: FP32 数据为 256-bit (8×FP32)，L1 端口为 128-bit，需多周期读写。

**解决方案**: 在 PlluUnit 中添加 VEC FP32 状态机，利用 L1 macRd 端口 (slot 0/1/2/4) 和 seqWrVec 端口 (slot 6) 完成多周期数据搬运。

**状态机**:
```
VEC_IDLE → (start && fp32)
  → VF_READ (等一个完整 L1 轮转, 4 次 macRd 读取 a_lo/a_hi/b_lo/b_hi)
  → VF_COMPUTE (等 VecAlu done)
  → VF_WRITE_LO (等 slot 6, 写 result_lo 到 L1)
  → VF_WRITE_HI (等 slot 6, 写 result_hi 到 L1, 仅 output_fp32)
  → VEC_IDLE
```

**L1 读策略 (input_fp32=True)**:
- 覆写 macAddrMux: slot 0→aAddr, slot 1→aAddr+16, slot 2→bAddr, slot 4→bAddr+16
- 利用 macRdData readSync 延迟: slot N 驱动地址, slot N+1 数据可用
- 锁存 4 组 128-bit 数据到 vecA_lo/vecA_hi/vecB_lo/vecB_hi 寄存器

**L1 写策略 (output_fp32=True)**:
- VecAlu done 后，用 seqWrVec 机制写回
- 第一次 slot 6: 写 result[127:0] 到 outAddr
- 第二次 slot 6: 写 result_hi[127:0] 到 outAddr+16

- [ ] **Step 1: 新增 FP32 相关寄存器**

```scala
  // === VEC FP32 状态机 ===
  object VecFp32State extends SpinalEnum {
    val IDLE, READ, COMPUTE, WRITE_LO, WRITE_HI = newElement()
  }
  val vfState = RegInit(VecFp32State.IDLE)

  // FP32 数据锁存
  val vecALo  = Reg(Bits(128 bits)) init(0)
  val vecAHi  = Reg(Bits(128 bits)) init(0)
  val vecBLo  = Reg(Bits(128 bits)) init(0)
  val vecBHi  = Reg(Bits(128 bits)) init(0)
  val vecResultHi = Reg(Bits(128 bits)) init(0)

  // FP32 地址锁存
  val vecFp32OutAddr = Reg(UInt(16 bits)) init(0)
  val vecFp32AAddr   = Reg(UInt(16 bits)) init(0)
  val vecFp32BAddr   = Reg(UInt(16 bits)) init(0)
  val vecFp32InputFp32  = Reg(Bool()) init(False)
  val vecFp32OutputFp32 = Reg(Bool()) init(False)

  // 读取阶段完成标志
  val vecReadDone = Reg(Bool()) init(False)
  // 追踪已锁存的数据
  val vecGotALo = Reg(Bool()) init(False)
  val vecGotAHi = Reg(Bool()) init(False)
  val vecGotBLo = Reg(Bool()) init(False)
  val vecGotBHi = Reg(Bool()) init(False)
```

- [ ] **Step 2: FP32 状态机逻辑**

```scala
  val isFp32Vec = seq.io.vec.inputFp32 || seq.io.vec.outputFp32

  switch(vfState) {
    is(VecFp32State.IDLE) {
      when(seq.io.vec.start && isFp32Vec) {
        vfState := Mux(seq.io.vec.inputFp32, VecFp32State.READ, VecFp32State.COMPUTE)
        vecFp32OutAddr    := seq.io.vec.outAddr
        vecFp32AAddr      := seq.io.vec.aAddr
        vecFp32BAddr      := seq.io.vec.bAddr
        vecFp32InputFp32  := seq.io.vec.inputFp32
        vecFp32OutputFp32 := seq.io.vec.outputFp32
        vecGotALo := False; vecGotAHi := False
        vecGotBLo := False; vecGotBHi := False
      }
    }
    is(VecFp32State.READ) {
      // 等待 4 个数据全部锁存
      when(vecGotALo && vecGotAHi && vecGotBLo && vecGotBHi) {
        vfState := VecFp32State.COMPUTE
      }
    }
    is(VecFp32State.COMPUTE) {
      when(vecAlu.io.done) {
        vecResultHi := vecAlu.io.result_hi
        when(vecFp32OutputFp32) {
          vfState := VecFp32State.WRITE_LO
        } .otherwise {
          // output_fp32=False: 结果已在 feedback bus (FP16)
          // 但仍需写回 L1 (128-bit FP16)
          vfState := VecFp32State.WRITE_LO
        }
      }
    }
    is(VecFp32State.WRITE_LO) {
      when(l1Sram.io.slotCounter === 6 && l1Sram.io.seqGrant) {
        when(vecFp32OutputFp32) {
          vfState := VecFp32State.WRITE_HI
        } .otherwise {
          vfState := VecFp32State.IDLE
        }
      }
    }
    is(VecFp32State.WRITE_HI) {
      when(l1Sram.io.slotCounter === 6 && l1Sram.io.seqGrant) {
        vfState := VecFp32State.IDLE
      }
    }
  }
```

- [ ] **Step 3: macAddrMux 覆写 (FP32 读)**

在 READ 状态，根据 slotCounter 驱动 L1 读地址：

```scala
  // FP32 模式覆写 macAddrMux
  when(vfState === VecFp32State.READ) {
    when(l1Sram.io.slotCounter === 0) {
      macAddrMux := vecFp32AAddr.resize(cfg.l1AddrWidth)
    } .elsewhen(l1Sram.io.slotCounter === 1) {
      macAddrMux := (vecFp32AAddr + 16).resize(cfg.l1AddrWidth)
    } .elsewhen(l1Sram.io.slotCounter === 2) {
      macAddrMux := vecFp32BAddr.resize(cfg.l1AddrWidth)
    } .elsewhen(l1Sram.io.slotCounter === 4) {
      macAddrMux := (vecFp32BAddr + 16).resize(cfg.l1AddrWidth)
    }
  }

  // 数据锁存 (macRdData 在驱动地址的下一拍有效)
  when(vfState === VecFp32State.READ && macGrantPrev) {
    when(slotPrev === 0 && !vecGotALo) { vecALo := l1Sram.io.macRdData; vecGotALo := True }
    when(slotPrev === 1 && !vecGotAHi) { vecAHi := l1Sram.io.macRdData; vecGotAHi := True }
    when(slotPrev === 2 && !vecGotBLo) { vecBLo := l1Sram.io.macRdData; vecGotBLo := True }
    when(slotPrev === 4 && !vecGotBHi) { vecBHi := l1Sram.io.macRdData; vecGotBHi := True }
  }
```

- [ ] **Step 4: VecAlu 连线修改**

```scala
  // === VecAlu 连线 (修改) ===
  val vecStartFp32 = (vfState === VecFp32State.COMPUTE) && !vecAlu.io.busy

  // FP32 模式: start 由状态机控制; FP16 模式: 直连 Sequencer
  vecAlu.io.start       := Mux(isFp32Vec, vecStartFp32, seq.io.vec.start && !isFp32Vec)
  vecAlu.io.opcode      := seq.io.vec.opcode
  vecAlu.io.lane_mask   := seq.io.vec.laneMask
  vecAlu.io.input_fp32  := vecFp32InputFp32
  vecAlu.io.output_fp32 := vecFp32OutputFp32

  // FP32 模式: a_data 从 L1 锁存; FP16 模式: 从 feedback bus
  when(vecFp32InputFp32) {
    vecAlu.io.a_data    := vecALo
    vecAlu.io.a_data_hi := vecAHi
    vecAlu.io.b_data    := vecBLo
    vecAlu.io.b_data_hi := vecBHi
  } .otherwise {
    vecAlu.io.a_data    := fbVecIn
    vecAlu.io.a_data_hi := B(0, 128 bits)
    vecAlu.io.b_data    := l1Sram.io.macRdData
    vecAlu.io.b_data_hi := B(0, 128 bits)
  }
```

- [ ] **Step 5: L1 写回逻辑**

```scala
  // === VEC FP32 L1 写回 ===
  val vecFp32WrReq = Bool()
  val vecFp32WrAddr = UInt(cfg.l1AddrWidth bits)
  val vecFp32WrData = Bits(128 bits)
  vecFp32WrReq  := False
  vecFp32WrAddr := 0
  vecFp32WrData := B(0, 128 bits)

  when(vfState === VecFp32State.WRITE_LO && l1Sram.io.slotCounter === 6) {
    vecFp32WrReq  := True
    vecFp32WrAddr := vecFp32OutAddr.resize(cfg.l1AddrWidth)
    vecFp32WrData := vecAlu.io.result  // 或锁存版本
  }
  when(vfState === VecFp32State.WRITE_HI && l1Sram.io.slotCounter === 6) {
    vecFp32WrReq  := True
    vecFp32WrAddr := (vecFp32OutAddr + 16).resize(cfg.l1AddrWidth)
    vecFp32WrData := vecResultHi
  }

  // 将 VEC FP32 写入合并到 seqWrVec 通道
  // 需要修改 seqWrVec 驱动: VEC FP32 写入 OR Sequencer 写入
  when(vecFp32WrReq) {
    l1Sram.io.seqWrVec    := True
    l1Sram.io.seqAddr     := vecFp32WrAddr
    l1Sram.io.seqWrVecData := vecFp32WrData
  }
```

- [ ] **Step 6: FeedbackMux FP32 兼容**

FP32 模式下，feedback bus 仍输出 128-bit (FP16 截断或 FP32 低半)：
```scala
  feedbackMux.io.vec_out := vecAlu.io.result  // 不变, FP32 时 result 是低 128 位
```

- [ ] **Step 7: 验证编译**

---

## Task 6: LutUnit FP32 内部精度 + 输出

**Files:**
- Modify: `rtl/src/main/scala/pllu/LutUnit.scala`
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala` (LUT 范围参数升级 FP32)

### 设计要点

- 范围参数 (reg_rmin, reg_rmax, reg_rinv) 从 16-bit FP16 升级到 32-bit FP32
- 归一化和插值全链路 FP32: fp32_sub + fp32_mul 替代 fp16_sub + fp16_mul
- 表条目保持 FP16, 插值前 fp16_to_fp32 upcast
- 新增 output_fp32 输出: exec_out 从 16-bit 扩展到 32-bit (或新增 exec_out_fp32)

- [ ] **Step 1: LutUnit IO 扩展**

```scala
  val io = new Bundle {
    // ... 现有端口保持 ...
    // 范围配置升级 FP32
    val range_min_fp32 = in Bits(32 bits)   // FP32 (替代 FP16 range_min)
    val range_max_fp32 = in Bits(32 bits)   // FP32
    val range_inv_fp32 = in Bits(32 bits)   // FP32
    // FP32 输出
    val output_fp32    = in Bool()
    val exec_out_fp32  = out Bits(32 bits)  // FP32 输出
  }
```

- [ ] **Step 2: 内部 FP32 计算路径**

将 CYC0/CYC1/CYC2 的 FP16 运算替换为 FP32：

CYC0:
```scala
  val c0_in_fp32 = Fp16Ops.fp16_to_fp32(io.exec_in)  // FP16 输入 upcast
  val c0_diff  = Fp16Ops.fp32_sub(c0_in_fp32, reg_rmin_fp32)
  val c0_norm_raw = Fp16Ops.fp32_mul(c0_diff, reg_rinv_fp32)
  // clamp 到 [0, 1] 用 FP32 常量
```

CYC1:
```scala
  val FP32_255 = B"32'h437F0000"  // 255.0 in FP32
  val c1_mapped = Fp16Ops.fp32_mul(p0_norm_fp32, FP32_255)
  // 从 FP32 mapped 值提取整数 idx 和 frac (用 FP32 字段提取)
```

CYC2:
```scala
  val r2_base_fp32 = Fp16Ops.fp16_to_fp32(r2_base)  // 表条目 upcast
  val r2_next_fp32 = Fp16Ops.fp16_to_fp32(r2_next)
  val c2_interp = Fp16Ops.fp32_add(
    Fp16Ops.fp32_mul(r2_base_fp32, c2_one_m_frac_fp32),
    Fp16Ops.fp32_mul(r2_next_fp32, p1_frac_fp32))
  // output_fp32 ? 直接输出 FP32 : fp32_to_fp16 截断
```

- [ ] **Step 3: PlluUnit LUT 范围参数升级 FP32**

修改 PlluUnit 中 SET_LUT 加载逻辑，范围参数从 16-bit 改为 32-bit：

```scala
  val lutRangeMinFp32 = Reg(Bits(32 bits)) init(B"32'hC1000000")  // FP32(-8.0)
  val lutRangeMaxFp32 = Reg(Bits(32 bits)) init(B"32'h41000000")  // FP32(+8.0)
  val lutRangeInvFp32 = Reg(Bits(32 bits)) init(B"32'h3D800000")  // FP32(1/16)

  when(seq.io.config.setLut) {
    lutRangeMinFp32 := l1Sram.io.macRdData(31 downto 0)
    lutRangeMaxFp32 := l1Sram.io.macRdData(63 downto 32)
    lutRangeInvFp32 := l1Sram.io.macRdData(95 downto 64)
  }

  lutUnit.io.range_min_fp32 := lutRangeMinFp32
  lutUnit.io.range_max_fp32 := lutRangeMaxFp32
  lutUnit.io.range_inv_fp32 := lutRangeInvFp32
```

**注意**: 这改变了 SET_LUT 数据格式（从 3×FP16=48-bit 到 3×FP32=96-bit）。需要同步修改编译器的 lut_gen.py 打包格式。

- [ ] **Step 4: 验证编译**

---

## Task 7: hardware_spec.md 更新

**Files:**
- Modify: `docs/hardware_spec.md:113-117`

- [ ] **Step 1: 更新 VEC_OP 编码**

```
001010  VEC_OP    dst,src1,src2,imm  VEC: out=L1[R[dst]×16], A=L1[R[src1]×16], B=L1[R[src2]×16]
                              imm[3:0]=操作码(见§3.3), imm[11:4]=lane掩码(8-bit)
                              imm[12]=input_fp32(1=FP32输入从2 slots读取)
                              imm[13]=output_fp32(1=FP32输出写2 slots)
```

- [ ] **Step 2: 更新 LUT_EXEC 编码**

```
001011  LUT_EXEC  dst,src1,imm  LUT查表: 输出L1[R[dst]×16], 输入L1[R[src1]×16]
                              imm[7:0]=count
                              imm[8]=input_fp32(1=FP32输入)
                              imm[9]=output_fp32(1=FP32输出)
```

---

## Task 8: RTL 构建 + 测试

- [ ] **Step 1: SpinalHDL 构建**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.PlluChipTop"
```

确保 Verilog 生成成功。

- [ ] **Step 2: 运行仿真器 pytest**

```bash
cd /root/gaojian/working/pllu-chip
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/ -v
```

确保所有仿真器测试通过（RTL 改动不应影响仿真器）。

- [ ] **Step 3: 运行 cocotb 单模块测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=VecAlu MODULE=test_vec_alu
make SIM=verilator TOPLEVEL=LutUnit MODULE=test_lut_unit
```

---

## 执行顺序

```
Task 1 (Fp16Ops) → Task 2 (SeqInterfaces) → Task 3 (Sequencer)
    → Task 4 (VecAlu) → Task 5 (PlluUnit) → Task 6 (LutUnit)
    → Task 7 (hardware_spec) → Task 8 (构建+测试)
```

Tasks 1-3 简单且独立性强，可并行。Task 4 和 5 是核心，必须顺序。
