# RT-FULL-12b: ReduceUnit FP32 输入/输出支持

## 概述

为 ReduceUnit 添加 FP32 元素输入读取（inputFp32）和 FP32 标量结果写回 L1（outputFp32ToL1）功能。解除 attention score 累积（seq_len > 1）对 FP32 精度的阻塞。

## 动机

attention Q·K 点积在 seq_len > 1 时产生多个 FP32 中间结果，需要 REDUCE SUM 汇总。当前 ReduceUnit 仅支持 FP16 输入 + 可选 FP32 累积（fp32_accum），无法从 L1 读取 FP32 元素，也无法将 FP32 结果写回 L1。Sequencer 和编译器已预留 imm[8]（inputFp32）和 imm[9]（outputFp32ToL1）编码位，Python sim 已完整实现。

## 方案选择

采用**方案 A: ReduceUnit 扩展 + PlluUnit FSM 扩展**。保持 ReduceUnit 单周期纯组合逻辑语义不变，新增 FP32 运算树和端口。PlluUnit FSM 新增 READ_HI 和 WRITE_BACK 状态。

弃选方案 B（分拍处理，破坏单周期语义）和方案 C（FP32→FP16 转换再送入，丧失精度）。

## 修改范围

### 1. ReduceUnit.scala — 新增 FP32 路径

#### 1.1 新增端口

```
inputFp32    : in  Bool       -- FP32 输入模式
outputFp32   : in  Bool       -- FP32 输出模式
in_data_hi   : in  Bits(128)  -- FP32 元素 4-7 (inputFp32=1 时有效)
result_fp32  : out Bits(32)   -- FP32 标量结果 (outputFp32=1 时有效)
```

#### 1.2 FP32 输入解包

inputFp32=0 (现有): `in_data[127:0]` → 8×FP16, `fp16_to_fp32` 转换后供 fp32_accum 使用。

inputFp32=1: 直接从 `in_data[127:0]` 提取 4×FP32 (elem 0-3), `in_data_hi[127:0]` 提取 4×FP32 (elem 4-7)。不经过 `fp16_to_fp32` 转换。

```scala
val fp32Elems = Vec(Bits(32 bits), 8)
for (i <- 0 until 4) {
  fp32Elems(i)     := Mux(io.inputFp32, io.in_data((i*32+31) downto (i*32)),     sumElems32(i))
  fp32Elems(i + 4) := Mux(io.inputFp32, io.in_data_hi((i*32+31) downto (i*32)), sumElems32(i + 4))
}
```

**注意**: 当 `inputFp32=1` 时，`fp32_accum` 标志冗余（输入已是 FP32，SUM 始终用 FP32 算术）。`fp32_accum` 在此情况下被忽略，与 Python sim 行为一致（reduce.py: `if (fp32_accum or input_fp32)`）。

#### 1.3 SUM FP32 路径

现有 `sumElems32` + `fp32_add` 树改为使用 `fp32Elems` 作为统一输入源（inputFp32 时直接 FP32，否则 fp16_to_fp32 转换后的值）。运算逻辑不变。掩码元素替换为 FP32 零 `0x00000000`。

#### 1.4 MAX/MIN FP32 树（新增）

结构与现有 FP16 MAX/MIN 树完全对称：
- 3 级归约: 8→4→2→1
- 比较函数: `Fp16Ops.fp32_gt` (已存在于 Fp16Ops.scala:480)
- 无效元素填充: FP32 负无穷 `0xFF800000` / FP32 正无穷 `0x7F800000`
- 输出: `maxValFinal_fp32` (32 bits) + `maxIdxFinal_fp32` (3 bits)
- 同理 `minValFinal_fp32` + `minIdxFinal_fp32`

#### 1.5 ARGMAX/ARGMIN FP32

同 MAX/MIN FP32 树，额外追踪 index。index 值为整数，不需要 FP32 表示。

#### 1.6 PREFIX_SUM FP32 输入路径

现有 FP32 PREFIX_SUM 路径（`prefixVals_fp32`）的输入源从 `sumElems32`（fp16_to_fp32 转换）切换为 `fp32Elems`（统一输入源）。

**PREFIX_SUM + outputFp32 组合**: PREFIX_SUM 结果通过反馈总线（`prefix_out`, 128 bits）输出，始终为 FP16 格式。`outputFp32` 标志对 PREFIX_SUM **不生效**——PREFIX_SUM 不写 L1，不走 WRITE_BACK 路径。这是设计限制，与编译器使用方式一致（编译器不对 PREFIX_SUM 设置 outputFp32ToL1）。

#### 1.7 输出多路选择

```
outputFp32=0 (现有):
  result[15:0] = FP16 value (SUM 经 fp32_to_fp16 截断, MAX/MIN 直接 FP16)
  result[31:16] = index (ARGMAX/ARGMIN)

outputFp32=1:
  result_fp32[31:0] = FP32 标量值 (SUM/MAX/MIN)
  result[31:16] = index (ARGMAX/ARGMIN, 不受 outputFp32 影响)
```

**ARGMAX/ARGMIN + outputFp32ToL1**: 语义上无意义（index 是整数不需要 FP32 L1 写回）。RTL 不禁止此组合但不推荐使用。如果触发，WRITE_BACK 会将 FP32 MAX/MIN 值写入 L1（非 index）。

#### 1.8 寄存器输出 (result_fp32)

`result_fp32` 经 1 级输出寄存器（与现有 `resultReg` 同步），在 `io.start` 时锁存：

```scala
val resultFp32Reg = Reg(Bits(32 bits)) init(0)
when(io.start) {
  // ... 现有 resultReg 逻辑 ...
  resultFp32Reg := Mux(io.op === 0, sumResult_fp32,    // SUM
                   Mux(io.op === 1, maxValFinal_fp32,   // MAX
                   Mux(io.op === 2, minValFinal_fp32,   // MIN
                   Mux(io.op === 3, maxValFinal_fp32,   // ARGMAX (value 部分)
                   Mux(io.op === 4, minValFinal_fp32,   // ARGMIN (value 部分)
                                    B(0, 32 bits))))))  // PREFIX_SUM (不使用)
}
io.result_fp32 := resultFp32Reg
```

### 2. PlluUnit.scala — ReduceState FSM 扩展

#### 2.1 新增 FSM 状态

```
现有: IDLE, READ, COMPUTE
新增: IDLE, READ, READ_HI, COMPUTE, WRITE_BACK
```

完整状态转换表：

| inputFp32 | outputFp32ToL1 | 路径 |
|-----------|----------------|------|
| 0 | 0 | IDLE → READ → COMPUTE → IDLE (现有) |
| 1 | 0 | IDLE → READ → READ_HI → COMPUTE → IDLE |
| 0 | 1 | IDLE → READ → COMPUTE → WRITE_BACK → IDLE |
| 1 | 1 | IDLE → READ → READ_HI → COMPUTE → WRITE_BACK → IDLE |

#### 2.2 新增寄存器

```scala
val reduceInputFp32Reg      = Reg(Bool()) init(False)
val reduceOutputFp32ToL1Reg = Reg(Bool()) init(False)
val reduceInputHiReg        = Reg(Bits(128 bits)) init(0)
val reduceResultFp32Reg     = Reg(Bits(32 bits)) init(0)
val reduceWritebackDone     = Reg(Bool()) init(False)
```

Dispatch 时锁存 + 清除 writebackDone:

```scala
when(seq.io.reduce.start) {
  reduceSrcAddrReg        := seq.io.reduce.srcAddr
  reduceOpReg             := seq.io.reduce.op
  reduceLengthReg         := seq.io.reduce.length
  reduceFp32AccumReg      := seq.io.reduce.fp32Accum
  reduceInputFp32Reg      := seq.io.reduce.inputFp32       // 新增
  reduceOutputFp32ToL1Reg := seq.io.reduce.outputFp32ToL1  // 新增
  reduceWritebackDone     := False                         // 清除上次残留
  reduceState := ReduceState.READ
}
```

#### 2.3 新增 grant 信号

```scala
val reduceReadHiGrantPrev = RegNext(
  (reduceState === ReduceState.READ_HI) && l1Sram.io.macGrant
) init(False)
```

#### 2.4 FSM 状态逻辑（完整）

```scala
switch(reduceState) {
  is(ReduceState.IDLE) { }

  is(ReduceState.READ) {
    when(reduceReadGrantPrev) {
      reduceInputReg := l1Sram.io.macRdData
      when(reduceInputFp32Reg) {
        reduceState := ReduceState.READ_HI       // FP32: 需要第 2 个 word
      } otherwise {
        reduceStartPulse := True
        reduceState := ReduceState.COMPUTE
      }
    }
  }

  is(ReduceState.READ_HI) {
    when(reduceReadHiGrantPrev) {
      reduceInputHiReg := l1Sram.io.macRdData
      reduceStartPulse := True
      reduceState := ReduceState.COMPUTE
    }
  }

  is(ReduceState.COMPUTE) {
    when(reduceUnit.io.done) {
      reduceResultFp32Reg := reduceUnit.io.result_fp32
      when(reduceOutputFp32ToL1Reg) {
        reduceState := ReduceState.WRITE_BACK
      } otherwise {
        reduceState := ReduceState.IDLE
      }
    }
  }

  is(ReduceState.WRITE_BACK) {
    // 写完成检测: seqGrant 生效后 1 拍完成
    when(reduceWrGrantPrev) {
      reduceWritebackDone := True
      reduceState := ReduceState.IDLE
    }
  }
}
```

#### 2.5 L1 读请求扩展

现有 `macRdReq` OR 链 (PlluUnit.scala ~line 766) 需添加 READ_HI:

```scala
l1Sram.io.macRdReq := ... ||
  (reduceState === ReduceState.READ) ||
  (reduceState === ReduceState.READ_HI) ||  // 新增
  ...
```

L1 读地址覆盖 (PlluUnit.scala ~line 810):

```scala
when(reduceState === ReduceState.READ) {
  l1Sram.io.macRdAddr := reduceSrcAddrReg.resize(cfg.l1AddrWidth)
}
when(reduceState === ReduceState.READ_HI) {
  // L1 按字节寻址，每 word 16 字节，第 2 个 word = srcAddr + 16
  l1Sram.io.macRdAddr := (reduceSrcAddrReg + 16).resize(cfg.l1AddrWidth)
}
```

#### 2.6 L1 写路径集成（WRITE_BACK）

参考现有 LUT WRITE 的写入模式，需要以下集成:

**写使能信号**:
```scala
val reduceWrActive = (reduceState === ReduceState.WRITE_BACK)
```

**加入 seqWrVec OR 链** (~line 1058):
```scala
l1Sram.io.seqWrVec := ... || reduceWrActive || ...
```

**写地址/数据覆盖**（加入现有 `.elsewhen` 优先级链）:
```scala
.elsewhen(reduceWrActive) {
  l1Sram.io.seqWrAddr := reduceSrcAddrReg.resize(cfg.l1AddrWidth)
  l1Sram.io.seqWrData := reduceResultFp32Reg.resize(128)  // FP32 在低 32-bit, 高 96-bit = 0
}
```

**写完成检测**:
```scala
val reduceWrGrantPrev = RegNext(reduceWrActive && l1Sram.io.seqGrant) init(False)
```

优先级: 放在 lutWrWordActive 之后，与其他写操作互斥（REDUCE WRITE_BACK 状态时其他写操作不活跃）。

#### 2.7 done 信号与 Sequencer 寄存器写回

```scala
// done 信号: outputFp32ToL1 时延迟到 WRITE_BACK 完成
seq.io.reduce.done := Mux(reduceOutputFp32ToL1Reg, reduceWritebackDone, reduceUnit.io.done)
```

**Sequencer 寄存器写回抑制**: 当 `outputFp32ToL1=1` 时，结果在 L1 中而非寄存器。需要一种机制告知 Sequencer 不写 regfile。

方案: 在 ReduceInterface 新增 `skipRegWrite` 信号（out Bool），Sequencer 在 stallWait=7 解除时检查此信号:

```scala
// SeqInterfaces.scala — ReduceInterface 新增:
val skipRegWrite = in Bool()

// PlluUnit.scala:
seq.io.reduce.skipRegWrite := reduceOutputFp32ToL1Reg

// Sequencer.scala — reduce done 处理 (~line 510):
when(io.reduce.done && !io.reduce.skipRegWrite) {
  // 写 regfile（现有逻辑）
}
```

这确保 `outputFp32ToL1=1` 时 Sequencer 不写垃圾值到寄存器，与 Python sim 行为一致（返回 None）。

### 3. Python sim 对齐修复

**sim/pllu.py `_on_reduce_op`** (lines 243-245): 当前写 32 字节（8×FP32）到 L1。RTL WRITE_BACK 写 16 字节（1 个 L1 word）。需修改 Python sim 使两者一致:

```python
# 修改前: 写 32 字节
vec = np.zeros(8, dtype=np.float32)
vec[0] = np.float32(value)
self.l1.write_block(src_addr, vec.tobytes())

# 修改后: 写 16 字节 (1 word, 4×FP32, lane0=value, lanes 1-3=0)
vec = np.zeros(4, dtype=np.float32)
vec[0] = np.float32(value)
self.l1.write_block(src_addr, vec.tobytes())
```

### 4. hardware_spec.md 更新

更新 REDUCE_OP 指令文档，补充 imm[8] 和 imm[9] 的定义:

```
imm[7]   = fp32_accum      — FP32 累积模式 (SUM/PREFIX_SUM)
imm[8]   = inputFp32       — FP32 输入模式 (从 L1 读 8×FP32 = 2 words)
imm[9]   = outputFp32ToL1  — FP32 标量写回 L1[srcAddr]
```

### 5. 不需要修改的模块

- **Sequencer.scala**: imm[8]/imm[9] 解码已完成（仅需添加 skipRegWrite 检查）
- **编译器**: _encode_reduce_imm 已支持 input_fp32/output_fp32_to_l1

## 测试计划

### cocotb 单元测试 (test_pllu_unit.py)

| 测试 | inputFp32 | outputFp32 | 操作 | 验证点 |
|------|-----------|------------|------|--------|
| test_reduce_sum_fp32_in_fp32_out | 1 | 1 | SUM | L1 写回 FP32 标量正确 |
| test_reduce_max_fp32_in_fp32_out | 1 | 1 | MAX | L1 写回 FP32 最大值正确 |
| test_reduce_min_fp32_in_fp32_out | 1 | 1 | MIN | L1 写回 FP32 最小值正确 |
| test_reduce_argmax_fp32_in | 1 | 0 | ARGMAX | 寄存器中 index+FP16 value 正确 |
| test_reduce_prefix_sum_fp32_in | 1 | 0 | PREFIX_SUM | 反馈总线输出 FP16 前缀和正确 |
| test_reduce_sum_fp32_in_fp16_out | 1 | 0 | SUM | 寄存器中 FP16 结果正确 |
| test_reduce_max_fp32_in_fp16_out | 1 | 0 | MAX | 寄存器中 FP16 结果正确 |
| test_reduce_sum_fp16_in_fp32_out | 0 | 1 | SUM | L1 写回 FP32 标量正确 (fp32_accum 路径) |

### 回归测试

- `pytest sim/test/ -v`: 全量 Python sim 无回退
- `python scripts/run_cocotb_all.py`: RTL cocotb 全量 PASS

## 风险与约束

- **面积**: FP32 MAX/MIN 树为纯组合逻辑（fp32_gt 比较器 ×7 × 2 树），面积增量可控
- **时序**: 单周期组合路径加深（8-elem FP32 比较树 3 级），28nm 500MHz 下应可满足（FP32 比较比 FP32 加法简单）
- **L1 仲裁**: READ_HI 和 WRITE_BACK 新增 L1 访问请求，需正确参与优先级仲裁。与其他写操作状态互斥，不增加仲裁复杂度
- **PREFIX_SUM + outputFp32**: 不支持（设计限制），PREFIX_SUM 始终通过反馈总线输出 FP16
