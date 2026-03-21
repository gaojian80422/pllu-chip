# PLLU-T1 全仓库审查修复设计

## 概述

基于全仓库 4 维审查（Python仿真 / RTL / 测试覆盖 / 架构一致性）发现的 33 项问题的全量修复设计。

按代码域分解为 3 个子 Spec，可独立执行、可并行：

| 子Spec | 范围 | 项数 |
|--------|------|------|
| Spec 1: Python仿真层 | sim/*.py 修复 + 测试补齐 | 13 |
| Spec 2: RTL计算+控制 | 计算单元 + Sequencer RTL | 9 |
| Spec 3: RTL SoC+平台 | SoC集成 + FPGA/ASIC平台 | 11 |

**跨域依赖**：
- P0-1 (lane_mask): RTL修复(Spec 2 R1)后，Python仿真(Spec 1)已正确无需改动，但需确保测试覆盖
- DMA_REQ_2D: Python修复(Spec 1 F4)与RTL 2D DMA(Spec 3 S8)需采用相同的"继承DMA_REQ配置"语义。**统一语义：DMA_REQ_2D 的 direction/base_sel 继承上一次 DMA_REQ 的配置，imm[13:7] 保留且必须为0。** Python sim 删除 `(imm >> 10) & 0x3` 和 `(imm >> 12) & 0x3` 的提取，改为从 `self.dma` 实例读取上次 DMA_REQ 存储的 direction/base_sel。RTL DmaController 同样从上一次 DMA_REQ 的锁存寄存器读取。hardware_spec.md 更新 DMA_REQ_2D 说明。
- MAC重构(Spec 2 R5): Python仿真器的 mac.py 已正确支持 k_count 循环，RTL改动不影响Python层

**本次修复范围外**（PROGRESS.md 中记录但故意不在本次修复的问题）：
- SD 控制器响应/数据传输 (P1) — 属于 FPGA 启动流程，需要真实 SD 卡硬件验证
- PQ k 编码 (P1) — 需要实际推理场景验证后决定
- ReduceUnit 时序优化 — ReduceUnit 的组合深度（树形归约）远小于 VecAlu，500MHz 下风险较低，留待综合报告确认

**规格变更声明**：本次修复涉及 hardware_spec.md（标注 v2.0-FREEZE）的以下变更：
- VecAlu 延迟 1→2 周期
- LutUnit 延迟 2→3 周期
- MacArray 接口和时序（脉动阵列，含权重双缓冲、k_count 驱动序列）
- DMA_REQ_2D 编码说明（direction/base_sel 继承语义）
- DMA_REQ_2D 助记符格式：从 `DMA_REQ_2D src1,src2,imm` 更正为 `DMA_REQ_2D dst,src1,src2,imm`（dst=dstStride）
- DMA_STATUS 位布局（bit[16]=busy, bit[15:0]=pending_count）
- alive_counter 语义明确为"活跃周期计数"（非 stall 周期），区别于 ctr_cycles（总非 halt 周期）
这些变更符合 CLAUDE.md 中"如需修改，必须在本文档中先更新，然后同步到代码"的流程。更新 hardware_spec.md 版本号为 v2.1。

---

## Spec 1: Python仿真层修复 + 测试补齐

### F1. Sequencer PC 环绕

**文件**: `sim/sequencer.py`
**问题**: BRANCH/BRANCH_IF 后 PC 超出 [0, 256) 时直接停止，规格要求 wrap@256
**修复**: 在 `step()` 方法取指前添加 `self.pc %= self.IRAM_SIZE`

### F2. L1 SRAM 边界保护

**文件**: `sim/l1_sram.py`
**问题**: `read_block`/`write_block` 当 phys+size > SIZE 时 numpy 静默截断
**修复**: 在 `read_block`/`write_block` 入口添加 `assert phys + size <= self.SIZE`。`read_word` 同理检查 `phys + 1 < SIZE`。

### F3. L2 SRAM 边界保护

**文件**: `sim/l2_sram.py`
**问题**: 与 F2 同类
**修复**: 添加 `assert addr + size <= self.SIZE`

### F4. DMA_REQ_2D 保留位问题

**文件**: `sim/pllu.py`, `docs/hardware_spec.md`
**问题**: 从规格声明的保留位 `imm[13:7]` 提取 base_sel/direction，与规格"imm[13:7]=保留(必须为0)"矛盾
**修复**:
1. 删除 `_on_dma_req_2d` 中的 `base_sel = (imm >> 10) & 0x3` 和 `direction = (imm >> 12) & 0x3`
2. 改为从 `self.dma` 实例读取上次 `DMA_REQ` 存储的 `direction` 和 `base_sel`：
   ```python
   def _on_dma_req_2d(self, dst, src1, src2, imm):
       num_rows = imm & 0x7F
       # 继承上一次 DMA_REQ 的 direction 和 base_sel
       direction = self.dma.last_direction
       base_sel = self.dma.last_base_sel
       ...
   ```
3. 在 `_on_dma_req` 中增加 `self.dma.last_direction = direction` 和 `self.dma.last_base_sel = base_sel` 保存
4. DMA 类 `__init__` 中初始化 `self.last_direction = DmaDirection.DRAM_TO_L1` 和 `self.last_base_sel = 0`
5. 同步更新 hardware_spec.md DMA_REQ_2D 说明："direction/base_sel 继承上一次 DMA_REQ 的配置"

### F5. CAST_F16_I4 写回类型错误

**文件**: `sim/pllu.py`
**问题**: `_on_vec_op` 无条件将结果转 `np.float16` 再写回 L1
**修复**: 根据 VEC opcode 判断输出类型：
- CAST_F16_I4: 结果是 int8，按原始 bytes 写回
- CAST_I4_F16: 结果是 float16，正常写回
- 其余操作: 转 float16 写回（现有行为）

### F6. REDUCE_OP length 上界限制

**文件**: `sim/pllu.py`
**问题**: length > 8 时读取超出 8-lane 限制
**修复**: `count = min(max(1, length), 8) if length > 0 else 8`

### F7. MAC FP16 中间累加精度对齐

**文件**: `sim/mac.py`
**问题**: numpy `@` 运算隐式升到 float32，硬件逐步 FP16 累加
**修复**: 在 FP16 模式 `compute()` 中，用逐 k 步向量化 FP16 累加替代一次性矩阵乘法：
```python
# 向量化逐步累加：对 k 维循环，每步做 element-wise 乘法后截断到 FP16
for j in range(cols):
    prod = (w[:, j].astype(np.float16) * np.float16(a[j])).astype(np.float16)
    accum = (accum + prod).astype(np.float16)
```
此方案保持 numpy 向量化（行级操作），性能比纯 Python 三重循环快约 10x，同时确保每步截断到 FP16 匹配硬件行为。

### F8. 小修复合集

**F8a. VEC SCATTER 冲突检测** (`sim/vec.py`)
- SCATTER 操作时检测索引数组中的重复值
- 重复时输出 `warnings.warn()` 日志

**F8b. Tile barrier 健壮性** (`sim/tile.py`)
- barrier 自动重置逻辑增加超时保护
- 若 barrier 已释放但超过 1000 周期仍未完成 resume，强制 reset 并输出警告

**F8c. DMA 变量名语义修正** (`sim/dma.py`)
- `transfer()` 方法参数从 `src_offset, dst_addr` 重命名为 `read_offset, write_offset`
- 函数内部注释说明按方向的含义

### T1. test_l2_store_v

**文件**: `sim/test/test_pllu.py` 新增测试
- 通过微程序执行 L2_STORE_V 指令
- 向 L1 写入已知数据，执行 L2_STORE_V 写到 L2 指定地址
- 验证 L2 中数据与 L1 源数据一致
- 覆盖：不同 L2 地址偏移、边界对齐

### T2. test_dma_wait

**文件**: `sim/test/test_sequencer.py` 新增测试
- 执行 DMA_WAIT 指令后验证：
  - 不挂死（step() 返回正常）
  - PC 正常推进
  - 寄存器状态不变

### T3. test_set_prec

**文件**: `sim/test/test_pllu.py` 新增测试
- SET_PREC 设置全局精度为 W4A8
- 后续 MAC_START 不显式指定精度
- 验证 MAC 使用 W4A8 模式计算
- 再次 SET_PREC 切回 W4A4，验证生效

### T4. test_argmin 补充

**文件**: `sim/test/test_reduce.py` 新增 2 个测试
- `test_argmin_tie_returns_first`: 多个相同最小值时返回第一个索引
- `test_argmin_random_vs_numpy`: 随机 FP16 数据 vs `np.argmin` 参考

### T5. Transformer cos_sim 阈值调整

**文件**: `sim/test/test_transformer.py`
- F7 修复 MAC FP16 精度后，纯参考 cos_sim 应自然提升
- 将阈值从 0.90 提升到 0.95
- 添加注释区分"仿真级 > 0.99"和"纯参考级 > 0.95"两个标准
- 若 F7 修复后仍不满足 0.95，将阈值降低到实际可达值（但不低于 0.92），并在 devlog 中记录精度损失分析，标注为 P2 问题

---

## Spec 2: RTL 计算+控制层

### R1. VEC_OP lane_mask 8-bit 修复

**文件**: `rtl/src/main/scala/pllu/Sequencer.scala` 第 527 行
**修复**: `io.vec.laneMask := d.imm(11 downto 4).asBits`
一行改动。

### R2. ARGMAX/ARGMIN bubble 写冲突修复

**文件**: `rtl/src/main/scala/pllu/Sequencer.scala` 第 464-476 行
**问题**: `argWritePending` 在 bubble 后的第一条有效指令周期执行，劫持该指令的寄存器写端口

**修复方案**:
将 `argWritePending` 处理移到 execute 块之外，与 `running/deValid/flushNext` 平级。在 flush 周期（`flushNext` 清除时）完成 R[dst+1] 写回：

```scala
// 在 execute 块外部，独立于 deValid/flushNext
when(argWritePending) {
  regFile.io.writeEn   := True
  regFile.io.writeAddr := argWriteDst
  regFile.io.writeData := argWriteData
  argWritePending      := False
}
```

**时序分析**：

ARGMAX/ARGMIN 执行时序：
```
Cycle N:   REDUCE_OP(ARGMAX) 执行 → regWrite R[dst]=index → flushNext:=True → argWritePending:=True
Cycle N+1: flushNext=True → execute 块不执行 → deValid:=True, flushNext:=False
           此时 argWritePending=True, 但 execute 块未执行 → 写端口空闲
           → argWritePending 写 R[dst+1]=value → argWritePending:=False
Cycle N+2: deValid=True, flushNext=False → 正常执行下一条指令
           argWritePending=False → 下一条指令的写端口不受干扰
```

关键不变量：
- `argWritePending` 仅在 `flushNext=True` 的同一周期被设置
- 在 `flushNext` 清除的周期（N+1），execute 块的条件 `deValid && !flushNext` 为假（因为 cycle N+1 开始时 flushNext 仍为 True，在该周期末才被清为 False），所以写端口确定空闲
- argWritePending 的处理代码放在 execute 块之后（SpinalHDL 最后赋值生效），确保优先级
- 如果 argWritePending 在非 flush 周期意外被触发（不应发生），它仍然会覆盖 execute 块的写——这是安全的兜底，但不应依赖此行为

**验证方法**：通过 cocotb 测试：ARGMAX 后紧接 LOAD_IMM 指令，验证 LOAD_IMM 的写结果不被吞掉

### R3. VecAlu 2 级流水线

**文件**: `rtl/src/main/scala/pllu/VecAlu.scala`

重构为 2 级流水线：

```
S0 (Cycle 0): 锁存输入 → 执行 FP16 运算（ADD/SUB/MUL/MAX/MIN/ABS/NEG/CLAMP/SCALE/CAST/GATHER/SCATTER/SELECT）
S1 (Cycle 1): 锁存运算结果 → lane_mask 应用 → NaN 处理 → 输出
```

**实现细节**:
- 新增 FSM: `IDLE → S0 → S1 → IDLE`
- S0: `io.start` 触发，锁存 `opcode/inputA/inputB/laneMask` 到寄存器，所有 FP16 运算在此周期执行（组合逻辑输出到 `s0_result` 线网）
- S1: 锁存 `s0_result` 到 `s1_result` 寄存器，应用 lane_mask，NaN 置换，输出 `io.result := s1_result`，拉高 `io.done`
- `io.busy`: S0 或 S1 期间为高

**Sequencer 适配**:
- VEC_OP 执行后进入 stall 状态等待 `io.vec.done`（与 MAC 相同模式）
- 当前 Sequencer 的 VEC_OP 处理如果假设单周期完成（直接读结果），需改为 `stallWait` 模式

**Spec 更新**: hardware_spec.md VecAlu 延迟从 "1 周期" 更新为 "2 周期"

### R4. LutUnit 3 级流水线

**文件**: `rtl/src/main/scala/pllu/LutUnit.scala`

重构为 3 级流水线：

```
Cycle 0: fp16_sub(input, range_min) → 锁存差值 diff
Cycle 1: fp16_mul(diff, inv_range) → fp16_mul(normalized, U(255)) → 地址提取 → readSync 发起
Cycle 2: readSync 返回 → 插值计算(frac * (table[idx+1] - table[idx]) + table[idx]) → 输出
```

**实现细节**:
- FSM: `IDLE → CYC0 → CYC1 → CYC2 → IDLE`
- 各级之间用寄存器打断组合路径
- `io.done` 在 CYC2 结束时拉高

**Spec 更新**: hardware_spec.md LUT 延迟从 "2 周期" 更新为 "3 周期"

### R5. MacArray 8×8 脉动阵列重构

**文件**: `rtl/src/main/scala/pllu/MacArray.scala`

这是最大的单项改动。完全重写 MacArray。

#### 架构

```
              ┌──────────────────────────────┐
              │       MacArray 8×8           │
              │                              │
weightData ──►│  [Weight Buf A] [Weight Buf B]│  ← 权重双缓冲
              │       ↕ swap                 │
              │  ┌─PE00─PE01─...─PE07─┐      │
inputData  ──►│  │PE10─PE11─...─PE17 │      │  ← 激活逐行流入
              │  │...                 │      │
              │  └─PE70─PE71─...─PE77─┘      │
              │       ↓                      │
              │  [INT32 Accum] or [FP16 Accum]│
              │       ↓                      │
              │  [Dequant ×8 parallel]       │
              ├──────────────────────────────┤
              │  result(8×FP16)    done      │
              └──────────────────────────────┘
```

#### PE (Processing Element) 设计

每个 PE 包含：
- `weightReg`: 权重寄存器（INT4/INT8/FP16，按精度模式解释）
- `accumInt`: INT32 累加器（W4A4/W4A8 模式）
- `accumFp`: FP16 累加器（FP16 模式）
- 组合逻辑：`乘法(weight × activation) → 加法(product + accum)`

#### FSM

```
IDLE ──[start]──► LOAD_WEIGHT (8 cycles, 每周期加载 1 行权重)
                      │
                      ▼
                  COMPUTE (8 cycles, 每周期输入 1 个激活元素)
                      │
                  ┌───┴───┐
                  │kRemain│
                  │> 0?   │
                  ├─yes───► LOAD_WEIGHT (加载下一个 k 块权重)
                  │        （双缓冲时可在 COMPUTE 期间预加载）
                  └─no────► DEQUANT (1 cycle, 8 路并行)
                                │
                                ▼
                              DONE (输出 8×FP16 结果)
                                │
                                ▼
                              IDLE
```

#### 权重双缓冲

- 2 组 8×8 权重寄存器（bufA / bufB）
- `activeBuf` 标志指示当前 COMPUTE 使用哪组
- COMPUTE 期间，若 `kRemaining > 1`，可同时加载下一组权重到 shadow buffer
- COMPUTE 完成后 swap `activeBuf`
- 实现：`weightLoad` 信号控制写入 shadow buffer，与 COMPUTE 的读 active buffer 不冲突

#### 接口变化

```scala
case class MacArrayIo(cfg: PlluConfig) extends Bundle {
  // 控制
  val start      = in Bool()
  val done       = out Bool()
  val busy       = out Bool()
  val precision  = in Bits(2 bits)   // 00=W4A4, 01=W4A8, 10=FP16
  val accum      = in Bool()         // True=续累加
  val kCount     = in UInt(14 bits)  // k 迭代次数 (新增, 与ISA imm字段一致)
  // 数据
  val weightData = in Bits(128 bits) // 每周期 1 行权重 (8×INT4/INT8/FP16)
  val weightWr   = in Bool()         // 权重写使能 (新增)
  val inputData  = in Bits(128 bits) // 每周期 8 个激活元素
  val scaleData  = in Bits(128 bits) // 8×FP16 dequant scales
  val result     = out Bits(128 bits)// 8×FP16 输出
}
```

#### INT4/INT8 权重解包

权重打包格式（与现有实现一致）：
- **W4A4**: 128-bit = 32 个 INT4 值。每个 PE 行需要 8 个 INT4 权重，一行 = 32-bit。每周期加载 128-bit 可填充 4 行 PE。但为简化控制，仍按每周期 1 行加载：取 `weightData[31:0]` 的 8 个 INT4（每 4-bit 一个，符号扩展到 8-bit）
- **W4A8**: 128-bit = 16 个 INT8 值或 32 个 INT4 值（混合）。权重仍为 INT4，激活为 INT8。权重解包同 W4A4。
- **FP16**: 128-bit = 8 个 FP16 值。每周期 1 行直接映射到 8 个 PE。

解包逻辑在 `LOAD_WEIGHT` 状态中执行，复用现有 MacArray 的 `unpackInt4` 辅助函数。

#### L1 时隙适配

现有 L1 时隙调度（8 周期轮转）：MAC 可用时隙为 0/1/2/4（4 个/8 周期）。
脉动阵列的 LOAD_WEIGHT 需要连续 8 周期加载权重，与 4/8 时隙不匹配。

**解决方案**：MAC 内部增加权重缓冲寄存器。在 `LOAD_WEIGHT` 阶段，MAC 通过 4 个 L1 MAC 时隙读取 4 行权重，每次读 128-bit 缓存到内部寄存器。然后在非 MAC 时隙（1-2 个额外周期）从缓冲中加载到 PE 阵列。总共 LOAD_WEIGHT 需要 2 个完整时隙轮转（16 周期）加载 8 行权重。

这比理想的 8 周期慢，但避免了修改 L1 时隙调度（影响范围太大）。后续可优化为在 COMPUTE 期间预加载（权重双缓冲隐藏延迟）。

#### kCount 位宽

`kCount` 保持 `UInt(14 bits)`，与 ISA 编码中 MAC_START 的 imm 字段一致，不做位宽缩减。理由：
- hardware_spec.md 定义 `mac_k_count` 为 14-bit，保持一致避免规格变更
- k=2048（LLM 常见隐藏维度）对应 kCount=256，8-bit 的 0-255 范围刚好覆盖不了
- 14-bit 支持 k 最大 131072（远超需求但不增加关键路径面积，仅是 PE 外部的 1 个计数器）

#### int32ToFp16 CLZ 优化

替换 32 级 when-elsewhen 链：
```scala
// 分治 CLZ: 32-bit → 2×16-bit → 4×8-bit
def clz32(x: UInt): UInt = {
  val upper16 = x(31 downto 16)
  val lower16 = x(15 downto 0)
  val upperZero = upper16 === 0
  val sel = Mux(upperZero, lower16, upper16)
  // 继续分治到 8-bit, 4-bit, 2-bit
  val clz16 = clz16Impl(sel)
  Mux(upperZero, U(16) + clz16, clz16)
}
```
后接桶形移位器 `x << clzResult` 提取尾数 + 舍入位。

#### Sequencer MAC 驱动序列适配

Sequencer 的 MAC_START 处理需要适配新接口：
1. 发出 `mac.start` + `mac.kCount` + `mac.precision`
2. 权重加载：Sequencer 不直接驱动 `weightData`，而是 L1 SRAM 的 MAC 时隙直接连接到 `mac.weightData`
3. MAC 内部 FSM 通过 L1 时隙读取权重和激活
4. `mac.done` 完成后 Sequencer 解除 stall

### R6. 性能计数器区分

**文件**: `rtl/src/main/scala/pllu/PlluUnit.scala` 第 405-426 行

**修复**:
- 从 Sequencer 新增导出 `io.stalled: Bool` 信号（内部 `isStalled` 信号直接导出）
- `ctrCycles`: `when(!seq.io.halted) { ctrCycles := ctrCycles + 1 }` — 不变
- `ctrAlive`: `when(!seq.io.halted && !seq.io.stalled) { ctrAlive := ctrAlive + 1 }` — 仅计有效执行周期

### R7. MsgInterface RX FIFO 深度可配

**文件**: `rtl/src/main/scala/pllu/MsgInterface.scala`

**修复**:
- RX FIFO 深度从硬编码 8 改为参数 `cfg.rxFifoDepth`
- `PlluConfig` 新增 `rxFifoDepth: Int = 8` 参数
- ASIC 配置设为 16，FPGA/sim 保持 8
- 新增 `io.rxFifoAlmostFull: Bool` 输出（当 count >= depth - 2 时为高），用于上层流控

### R8. PlluUnit stop 机制完善

**文件**: `rtl/src/main/scala/pllu/Sequencer.scala`, `rtl/src/main/scala/pllu/PlluUnit.scala`

**Sequencer 新增**:
- `io.stop: Bool` 输入端口
- 当 `io.stop` 拉高时，在当前指令完成后（非立即中断）进入 `STOPPED` 状态
- `STOPPED` 状态：PC 不推进，不取新指令，`io.halted` 为 True
- 通过 `io.start` 从 `STOPPED` 恢复运行

**PlluUnit 连接**:
- `seq.io.stop := io.stop`
- 清除 PlluUnit 中的 `debugHalt` workaround

### R9. ReduceUnit 时序验证与可选流水线

**文件**: `rtl/src/main/scala/pllu/ReduceUnit.scala`
**背景**: PROGRESS.md 将 VecAlu/Reduce/LUT 时序并列为待解决问题。VecAlu(R3)和LUT(R4)已加流水线，ReduceUnit 需评估。
**分析**: ReduceUnit 使用树形归约（3级 FP16 比较/加法），组合深度约为 `3 × fp16_add_delay`，显著低于 VecAlu 的 `8 × fp16_mul_delay`。500MHz 下风险较低。
**行动**:
1. 在 Verilog 生成后对 ReduceUnit 做综合时序评估（通过 Vivado elaborate 或 yosys stat）
2. 若关键路径超过 2ns，增加 1 级流水线（在树形归约第 2 级和第 3 级之间插入寄存器）
3. 若满足时序则保持现状
4. 无论结果如何，在 devlog 记录评估结论

---

## Spec 3: RTL SoC+平台层

### S1. DMA_STATUS 寄存器位布局修正

**文件**: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` 第 327 行
**修复**: `rData := B(0, 15 bits) ## dmaController.io.busy.asBits ## dmaController.io.queueCnt.asBits.resize(16)`
即 bit[16]=busy，bit[15:0]=pending_count，bit[31:17]=0。

### S2. L2 AXI 适配器支持完整 128-bit 访问

**文件**: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` 第 104-212 行

**修复**: 基于地址低位 `addr[3:2]` 选择 128-bit 中的哪个 32-bit 片段。

**读路径**:
```scala
val wordSel = rvAddr(3 downto 2)
val rdData128 = l2Sram.io.rvRdData  // 128-bit
val rdData32 = wordSel.mux(
  0 -> rdData128(31 downto 0),
  1 -> rdData128(63 downto 32),
  2 -> rdData128(95 downto 64),
  3 -> rdData128(127 downto 96)
)
```

**写路径**:
```scala
val wrData128 = B(0, 128 bits)
val wrMask = B(0, 16 bits)
switch(wordSel) {
  is(0) { wrData128(31 downto 0) := rvWrData; wrMask(3 downto 0).setAll() }
  is(1) { wrData128(63 downto 32) := rvWrData; wrMask(7 downto 4).setAll() }
  is(2) { wrData128(95 downto 64) := rvWrData; wrMask(11 downto 8).setAll() }
  is(3) { wrData128(127 downto 96) := rvWrData; wrMask(15 downto 12).setAll() }
}
```

**L2Sram 接口扩展**: 新增 `io.wrMask: Bits(16 bits)` 端口，每 bit 控制 1 byte 的写使能。

### S3. FPGA IRAM 深度配置

**文件**: `rtl/src/main/scala/pllu/Config.scala` 第 36 行
**修复**: `PlluConfig.fpga` 中显式设置 `iramDepth = 128`。

### S4. AxiInterconnect 无效地址 DECERR 响应

**文件**: `rtl/src/main/scala/pllu/soc/AxiInterconnect.scala`

**修复**: 在 `AxiLiteCrossbar` 基类中添加 default slave：
- 当 `sel === numSlaves` 时，激活内置 default slave
- Default slave 自动完成 AXI 握手，返回 `RESP=DECERR(2'b11)`
- 读数据返回 `0xDEADBEEF`（便于调试）
- 写操作直接丢弃数据

### S5. AsyncFifo 真正双时钟域实现

**文件**: `rtl/src/main/scala/pllu/cdc/AsyncFifo.scala`

**重构为标准异步 FIFO**:

```
写域 (pushCd)                          读域 (popCd)
┌────────────────┐                    ┌────────────────┐
│ wrPtr (binary) │                    │ rdPtr (binary) │
│      ↓         │                    │      ↓         │
│ wrPtrGray ─────┼──► 2FF sync ──────┼─► rdSyncWrGray │
│                │                    │                │
│ wrSyncRdGray ◄─┼──── 2FF sync ◄────┼── rdPtrGray    │
│      ↓         │                    │      ↓         │
│ full = (wrGray │                    │ empty = (rdGray│
│  == rdSync     │                    │  == wrSync)    │
│  ^ top2bits)   │                    │                │
└────────────────┘                    └────────────────┘
         │                                    │
         └──────── Dual-port Mem ─────────────┘
              (write: pushCd, read: popCd)
```

**参数化**:
- `pushCd: ClockDomain` — 写时钟域
- `popCd: ClockDomain` — 读时钟域
- 当 `pushCd === popCd` 时退化为同步 FIFO（优化面积）

**接口不变**: `push/pop/full/empty/count`

### S6. CDC 约束标注 + SDC 生成工具

**文件**: `rtl/src/main/scala/pllu/cdc/HandshakeSync.scala`, `rtl/src/main/scala/pllu/soc/AxiCdcBridge.scala`

**标注完整性检查**:
- HandshakeSync: `srcHold → dstDataReg` 路径添加 `crossClockDomain` tag
- AxiCdcBridge: 检查所有 5 个通道（AW/W/B/AR/R）的数据捕获路径都有 tag
- AsyncFifo（S5重构后）: Gray 码指针同步路径添加 tag

**SdcConstraints 工具** (新文件 `rtl/src/main/scala/pllu/SdcConstraints.scala`):
- 在 Verilog 生成后自动扫描 SpinalHDL 的 crossClockDomain 报告
- 输出 `rtl/gen/constraints.sdc`（通用 SDC）和 `rtl/gen/constraints.xdc`（Xilinx XDC）
- 内容：`set_false_path` 用于异步 FIFO 的 Gray 码指针，`set_max_delay` 用于握手协议的数据路径

### S7. L2Sram 32-bank 并行仲裁

**文件**: `rtl/src/main/scala/pllu/L2Sram.scala`

**架构**:

```
Request ──► BankRouter ──► Bank 0  (Mem(2048, 128-bit), 256KB)
            (addr[17:13]) ► Bank 1
                          ► ...
                          ► Bank 31

每个 Bank:
  ┌─────────────────────────┐
  │ BankArbiter             │
  │  (DMA > PLLU > RV)      │
  │  ↓                      │
  │ Mem(2048, Bits(128 bits))│
  │  + wrMask(16 bits)      │
  └─────────────────────────┘
```

**设计要点**:
- 32 个 bank，每个 256KB = 2048 × 128-bit（ASIC 默认）
- Bank 选择公式（参数化）：`bankIdx = addr[log2(bankSize)-1+log2(nBanks) : log2(bankSize)]`
  - ASIC (8MB, 32 bank): bankSize=256KB=2^18, bankIdx = `addr[22:18]`（但 L2 总大小 8MB=2^23, 地址空间为 23-bit，bank内偏移 18-bit → bankIdx = `addr[22:18]`）
  - FPGA (2MB, 8 bank): bankSize=256KB=2^18, bankIdx = `addr[20:18]`
  - 简化表达：`bankIdx = (addr >> log2(bankSizeBytes)) % nBanks`
  - 注意：地址是 128-bit word 地址（每 word 16 bytes），所以实际 byte 地址 = word_addr × 16。bank 选择基于 byte 地址。
- 每个 bank 包含独立仲裁器（复用 `RoundRobinArbiter` 或现有优先级仲裁）
- 不同 bank 可同周期并发访问
- 同一 bank 的多个请求按优先级仲裁（DMA > PLLU > RV），每周期每 bank 服务 1 个请求
- 写使能：每 bank 支持 `wrMask(16 bits)`（配合 S2）

**端口**: 保持现有多端口接口不变。BankRouter 层将每个请求按地址分发到对应 bank。

**参数化**: bank 数量通过 `cfg.l2Banks` 配置，默认 32（ASIC），FPGA 可设为 8。

### S8. DmaController 2D DMA 支持

**文件**: `rtl/src/main/scala/pllu/DmaController.scala`

**2D DMA 参数**:
- `numRows: UInt(7 bits)` — 行数（从 imm[6:0] 解码）
- `rowLength: UInt(16 bits)` — 每行传输字节数
- `srcStride: UInt(16 bits)` — 源地址行间步长
- `dstStride: UInt(16 bits)` — 目标地址行间步长
- direction/base_sel: 继承上一次 DMA_REQ 的配置

**参数传递方案**（注意：寄存器为 16-bit，不能用单寄存器存 32-bit 值）：
- `imm[6:0]` = numRows
- `R[src1]` = rowLength（16-bit，最大 64KB/行）
- `R[src2]` = srcStride（16-bit，源行间步长，× 16 得字节地址偏移）
- `R[dst]` = dstStride（16-bit，目标行间步长，× 16 得字节地址偏移）
- 基地址：继承上一次 DMA_REQ 的 src/dst 地址作为 2D 传输的起始地址

注：stride 使用与 DMA_REQ 相同的 16-bit 偏移 × 16 地址粒度（hardware_spec.md 约束 2），因此最大步长 = 65535 × 16 = 1MB，足够覆盖 L1(64KB) 和 L2(8MB) 的行间距。

**FSM 扩展**:
```
IDLE ──[req2d]──► SETUP_2D ──► ROW_TRANSFER ──[row done]──► ROW_CHECK
                                     ▲                          │
                                     │     rows_remaining > 0   │
                                     └──────────────────────────┘
                                                                │ rows_remaining == 0
                                                                ▼
                                                              DONE
```

- `SETUP_2D`: 锁存 2D 参数（numRows, rowLength, srcStride, dstStride），rowCounter = 0，baseSrc/baseDst 从上一次 DMA_REQ 的锁存地址读取
- `ROW_TRANSFER`: 生成当前行的 1D 描述符（src = baseSrc + rowCounter × srcStride, dst = baseDst + rowCounter × dstStride, length = rowLength），推入描述符队列
- `ROW_CHECK`: rowCounter++，若 < numRows 回到 ROW_TRANSFER

**Sequencer 连接**:
- DMA_REQ_2D 指令格式：`DMA_REQ_2D dst,src1,src2,imm`
  - `imm[6:0]` = numRows
  - `R[src1]` = rowLength
  - `R[src2]` = srcStride
  - `R[dst]` = dstStride
  - direction/base_sel/起始地址 继承上一次 DMA_REQ 的配置

### S9. PlluFpgaTop 实现

**文件**: `rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala`（重写）

#### 模块结构

```
PlluFpgaTop
├── PLL/MMCM BlackBox
│   ├── clk_core = 100MHz
│   ├── clk_io   = 25MHz
│   └── clk_dram = 200MHz
├── ResetSync (每个时钟域独立)
│   ├── rstCore_n
│   ├── rstIo_n
│   └── rstDram_n
├── PlluSocCore (PlluConfig.fpga)
│   ├── 8 PLLUs, 2×4 mesh
│   ├── iramDepth = 128
│   ├── L1 = 32KB, L2 = 2MB
│   └── 无 perfCtr
├── LiteDRAM Controller
│   ├── AXI4 ↔ PlluSocCore.io.dram
│   └── DDR4 PHY pins ↔ io.ddr4
├── UART
│   ├── AxiCdcBridge (core → io 域)
│   └── TX/RX pins ↔ io.uart
├── LED (8-bit) ↔ GPIO
└── JTAG Debug (可选, 通过 cfg.hasDebug)
```

#### PLL/MMCM BlackBox

```scala
class FpgaPll extends BlackBox {
  val io = new Bundle {
    val clk_in   = in Bool()     // 200MHz 板载晶振
    val rst_n    = in Bool()
    val clk_core = out Bool()    // 100MHz
    val clk_io   = out Bool()    // 25MHz
    val clk_dram = out Bool()    // 200MHz (DDR4 PHY)
    val locked   = out Bool()
  }
}
```
实际 PLL 通过 Vivado IP 生成，SpinalHDL 中作为 BlackBox 例化。

#### 复位同步

每个时钟域独立的 2FF 复位同步器：
```scala
def resetSync(clk: Bool, rstIn: Bool): Bool = {
  val cd = ClockDomain(clk, rstIn)
  val area = new ClockingArea(cd) {
    val sync = BufferCC(False, init = True)  // 2FF 同步
  }
  area.sync
}
```
复位释放条件：PLL locked && 外部 rst_n

#### UART CDC

启用 PlluSocCore 中已存在的 AxiCdcBridge（当前被 tie-off），连接到 clk_io 域的 UART：
- 取消 tie-off 代码
- UartCtrl 例化在 clk_io 域（波特率分频基于 25MHz）
- AxiCdcBridge 桥接 core 域 AXI ↔ io 域 AXI

#### 物理接口

```scala
case class PlluFpgaIo() extends Bundle {
  val clk_200m = in Bool()       // 板载晶振
  val rst_n    = in Bool()       // 按钮复位
  val ddr4     = master(Ddr4Io())// DDR4 引脚
  val uart_tx  = out Bool()
  val uart_rx  = in Bool()
  val led      = out Bits(8 bits)
  val jtag     = ifGen(cfg.hasDebug)(JtagIo())
}
```

#### PlluAsicTop 骨架

同步创建 `PlluAsicTop.scala` 基本骨架：
- 时钟方案：外部 PLL 提供 500MHz(core)/125MHz(io)/800MHz(dram)
- LPDDR5 PHY 接口：作为 `master(Lpddr5Io())` 暴露
- Pad ring / DFT / 电源域：仅声明为 TODO 注释，不实现
- 用途：作为后续 ASIC 后端工作的起点

---

## 文档同步更新

以下文档需要同步更新：

1. **hardware_spec.md**:
   - DMA_REQ_2D 编码说明（direction/base_sel 继承 DMA_REQ）
   - VecAlu 延迟 1→2 周期
   - LutUnit 延迟 2→3 周期
   - MacArray 接口和时序（脉动阵列描述）
   - DMA_STATUS 位布局确认
   - FPGA 配置参数确认

2. **PROGRESS.md**: 更新当前状态

---

## 验收标准

### Spec 1 (Python仿真层)
- 所有现有 303 个测试继续 PASS
- 新增 ≥ 7 个测试（T1-T5，含 T4 的 2 个）全部 PASS
- Transformer 纯参考 cos_sim ≥ 0.95

### Spec 2 (RTL计算+控制)
- `sbt run` Verilog 生成成功
- 现有 cocotb 测试继续 PASS（mac_array/vec_alu/lut_unit/reduce_unit/sequencer 等）
- 新增 cocotb 测试验证：VecAlu 2周期延迟、LUT 3周期延迟、MAC 脉动k循环、ARGMAX后紧接LOAD_IMM不丢写
- 形式验证（SymbiYosys）继续 PASS
- MacArrayV1 回退验证：macVersion=1 配置下 Verilog 生成成功且基本 MAC cocotb 测试 PASS

### Spec 3 (SoC+平台)
- Verilog 生成成功（含 PlluFpgaTop/PlluAsicTop）
- PlluSimTop cocotb 测试继续 PASS
- DMA_STATUS 读取测试验证正确位布局
- L2 AXI 适配器测试验证 4 个 32-bit 片段正确读写
- AsyncFifo 形式验证 PASS

### 全局
- 无新增编译错误，无新增 Python deprecation 警告
- hardware_spec.md 与代码实现一致（版本号更新为 v2.1）
- PROGRESS.md 更新

---

## 风险与回退方案

### R5 MAC 脉动阵列重构（高风险）

**风险**: 芯片最核心的计算单元完全重写，影响面极大
**回退方案**: 保留现有 MacArray 重命名为 `MacArrayV1`，新实现命名为 `MacArrayV2`。通过 `PlluConfig.macVersion: Int = 2` 参数切换。若 V2 验证不通过，可一行配置回退到 V1。
**测试策略**: 现有 69 个 MAC cocotb 测试全部适配到 V2 接口，V1 保留但不主动维护。

### S7 L2 32-bank 并行（中高风险）

**风险**: 从全局单端口到 32-bank 是架构级变更
**回退方案**: 参数化 `cfg.l2Banks`，设为 1 时退化为现有全局单端口仲裁（功能等价）
**渐进策略**: 先实现 2-bank 版本验证接口正确性，再扩展到 8-bank（FPGA）和 32-bank（ASIC）

### S9 PlluFpgaTop（中风险）

**风险**: 依赖 Vivado IP（PLL/MMCM, LiteDRAM），无法在纯 SpinalHDL 环境中完整验证
**缓解**: 增加 `PlluFpgaTopSim` 配置——用固定分频器替代 PLL BlackBox，用 LiteDRAM 仿真模型替代真实 MIG，支持在不依赖 Vivado 的环境下做 cocotb 冒烟测试
