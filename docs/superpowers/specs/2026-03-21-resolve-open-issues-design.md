# 未解决问题修复设计

## 概述

修复 PROGRESS.md 中 4 个未解决问题，涵盖 ReduceUnit FP16 精度、DMA 超时机制、RISC-V DRAM 接入、中断映射修正。

## 修改清单

| # | 问题 | 方案 | 优先级 |
|---|------|------|--------|
| 1 | ReduceUnit fp16Add 简化版 | 升级为 Fp16Ops.fp16_add | P2 |
| 2 | DMA Controller 无超时 | 硬件超时计数器 + MMIO 可配 | P2 |
| 3 | RISC-V DRAM stub | 接入 LiteDRAM BlackBox | P2 |
| 4 | 中断 bit4 冲突 | bit4=TempAlert, bit5=Watchdog | P3 |

---

## 1. ReduceUnit FP16 加法器升级

### 问题

ReduceUnit 内有一个私有 `fp16Add` 函数（~85行），是简化版 FP16 加法器：不处理 NaN/Inf 传播、无舍入。VecAlu 使用的 `Fp16Ops.fp16_add` 是完整版。两者不一致，且 cocotb 测试跳过了 SUM/PREFIX_SUM 的精度验证。

### 方案

- 删除 `ReduceUnit.scala` 内私有 `fp16Add` 函数
- SUM 树形归约（3级 8→4→2→1）改为调用 `Fp16Ops.fp16_add`
- PREFIX_SUM 级联累加（8步）改为调用 `Fp16Ops.fp16_add`
- 归约结构不变，仅替换加法函数

### 风险：面积/时序

替换后共 14 个 `Fp16Ops.fp16_add` 实例（SUM 7 + PREFIX_SUM 7），每个比简化版约多 2x 门数。当前为单周期组合逻辑（`io.done := io.start`）。实现时需验证 500MHz 下组合路径是否收敛，若不收敛则需改为 2-3 周期流水线（影响 Sequencer stall 逻辑）。

### 影响文件

| 文件 | 改动 |
|------|------|
| `rtl/src/main/scala/pllu/ReduceUnit.scala` | 删除 fp16Add，改用 Fp16Ops.fp16_add |
| `test/cocotb_tests/test_reduce_unit.py` | 移除精度跳过注释，启用 SUM/PREFIX_SUM bit-exact 验证 |

### 验收标准

- cocotb SUM/PREFIX_SUM 与 Python numpy float16 参考值在 1% 相对容差内匹配（树形归约 vs 线性累加因加法顺序不同，不可能 bit-exact）
- 全量回归 PASS

---

## 2. DMA Controller 超时机制

### 问题

DmaController TRANSFER 状态等待 grant 信号推进。若 grant 持续为 0（DRAM 不响应、L1 时隙满、L2 仲裁未分配），FSM 永久卡死，无自动退出机制。

### 方案

#### 新增硬件

- 超时计数器：20-bit 宽度，@500MHz 最大 ~2ms
- MMIO 寄存器 `DMA_TIMEOUT`（地址 0x8000502C，即 DMA 页 +0x02C），RISC-V 可写入超时周期数，0=禁用
- 超时错误复用现有 `DMA_ERROR` 寄存器（地址 0x80005004，即 +0x004）：新增 bit0=timeout_error（现有 bit 位不冲突）

#### dmaAxiSlave 适配器改动

当前 `dmaAxiSlave`（PlluSocCore.scala）仅用 `addr[3:2]` 解码 3 个基地址寄存器。需扩展解码范围：
- 写 +0x020/+0x024/+0x028：现有基地址寄存器（不变）
- 写 +0x02C：DMA_TIMEOUT 寄存器（新增）
- 读 +0x000：DMA_STATUS（现有 busy 信号）
- 读 +0x004：DMA_ERROR（新增 bit0=timeout_error）

改用 `addr[5:2]` 或完整偏移解码替代现有 `addr[3:2]`。

#### 状态机改动

- TRANSFER 状态：每周期若 grant 未到（无论读侧还是写侧），超时计数器递减
- 任何 grant 到来（dramGrant/l2Grant/l1Grant）时计数器重载——即任何推进 readPhase 的 grant 都算"前进"
- 计数器到 0 时：放弃当前传输 → 置 timeout_error → 回 DONE → 正常触发 done 中断
- 固件读 DMA_ERROR bit0 区分正常完成 vs 超时

#### 接口变化

- 新增输入：`io.timeoutCfg`（UInt(20 bits)），来自 MMIO
- 新增输出：`io.timeoutError`（Bool），可选连接调试计数器

### 影响文件

| 文件 | 改动 |
|------|------|
| `rtl/src/main/scala/pllu/DmaController.scala` | 超时计数器 + FSM 改动 + error_status |
| `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` | DMA_TIMEOUT / error_status MMIO 寄存器连线 |
| `firmware/include/mmio.h` | 新增 DMA_TIMEOUT / DMA_ERROR_STATUS 地址宏 |
| `test/cocotb_tests/test_dma_controller.py` | 新增超时测试 |
| `test/formal/dma_fsm.sby` | 补充 liveness 断言 |

### 验收标准

- cocotb：grant=0 时超时后 FSM 回 IDLE + error 标志置位
- cocotb：正常传输不触发超时
- cocotb：timeout=0 时超时禁用
- 形式验证：超时启用时 TRANSFER 状态有界退出
- 全量回归 PASS

---

## 3. RISC-V DRAM 接入 LiteDRAM

### 问题

PlluSocCore 的 `dramAxiAdapter` 是 stub（读返回0、写返回OKAY）。RISC-V 无法真正访问 DRAM。logits 采样走 L2 不受影响，但固件加载、未来扩展需要 DRAM 通路。Phase 2 FPGA 验证也依赖此通路。

### 方案

#### 架构改动

PlluSocCore 当前有两条 DRAM 相关通路：
1. `io.dram`（DramPort，128-bit req/grant 自定义协议）— DMA Controller 专用
2. `dramAxiAdapter`（内部 stub）— AxiInterconnect slave2 的 RISC-V DRAM 访问

改动方案：
- 删除 `dramAxiAdapter` stub
- PlluSocCore 新增外部端口 `io.rvDramAxi`（master AxiLite4，32-bit），将 AxiInterconnect slave2 直接引出
- 平台层（PlluSimTop/FpgaTop/AsicTop）负责连接 `io.rvDramAxi` 到实际 DRAM 控制器

#### 信号连接

LiteDramBlackBox 已有简化的 AXI4 接口（仅 aw/w/b/ar/r 通道，无 burst/id 信号），与 AxiLite4 信号兼容，可直接连线：
- `rvDramAxi.aw.valid/ready/addr` → `litedram.axi_awvalid/awready/awaddr`
- `rvDramAxi.w.valid/ready/data/strb` → `litedram.axi_wvalid/wready/wdata/wstrb`
- `rvDramAxi.b.valid/ready` → `litedram.axi_bvalid/bready`
- `rvDramAxi.ar.valid/ready/addr` → `litedram.axi_arvalid/arready/araddr`
- `rvDramAxi.r.valid/ready/data` → `litedram.axi_rvalid/rready/rdata`

注意：此直连仅适用于 LiteDramBlackBox 这种简化接口。完整 AXI4 控制器需要 AxiLite4-to-AXI4 桥接。

#### 与 DMA 共存

- DMA Controller：128-bit 专用端口 `io.dram`（DramPort，req/grant 协议），**不经过 LiteDRAM BlackBox**
- RISC-V：32-bit AXI 端口 `io.rvDramAxi` → LiteDRAM BlackBox
- 仿真中 DMA 的 `io.dram` 由 cocotb 测试环境驱动（现有方式不变）
- 实际芯片中两者都连接 DRAM 控制器（由控制器内部仲裁）

#### 平台适配

- PlluSimTop：例化 LiteDramBlackBox，连接 `socCore.io.rvDramAxi`
- PlluFpgaTop：替换为 FPGA DDR4 MIG IP（AXI4 接口需桥接）
- PlluAsicTop：替换为 LPDDR5 PHY + 控制器

### 影响文件

| 文件 | 改动 |
|------|------|
| `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` | 删除 stub，新增 `io.rvDramAxi` 外部端口 |
| `rtl/src/main/scala/pllu/platform/PlluSimTop.scala` | 例化 LiteDramBlackBox + 连线 rvDramAxi |
| `test/cocotb_tests/test_sim_top.py` | 新增 RISC-V DRAM 读写测试 |

### 验收标准

- cocotb：RISC-V 通过 AXI 写 DRAM → 读回一致
- cocotb：RISC-V 读 DRAM 与 DMA 传输不互相阻塞
- 现有 LiteDRAM 测试继续 PASS
- 全量回归 PASS

---

## 4. 中断映射修正 + TempAlert 模块

### 问题

hardware_spec.md 定义 bit4=温度告警，RTL 实际连的是 Watchdog 超时。无硬件温度阈值检测模块。

### 方案

#### 中断映射调整

| Bit | 修正前 | 修正后 |
|-----|--------|--------|
| 0-3 | DMA/GbE_rx/GbE_tx/SD | 不变 |
| 4 | Watchdog（与 Spec 冲突） | TempAlert（对齐 Spec） |
| 5 | False（保留） | Watchdog 超时 |
| 6-7 | Timer/PLLU异常 | 不变 |

#### 新增 TempAlert 模块（~40行）

```
文件: rtl/src/main/scala/pllu/soc/TempAlert.scala

输入: temp_adc   UInt(16 bits)  来自 GpioCtrl
输入: threshold  UInt(16 bits)  MMIO 可配，默认 85°C ADC 值
输出: alert      Bool           temp_adc >= threshold 时拉高
```

#### SoC 集成

- PlluSocCore：例化 TempAlert，输入接 `gpioCtrl.io.temp_out`（fan-out，现有 `globalCtrl.io.temperature` 连接保留），输出接中断 bit4
- Watchdog 移到 bit5
- 新增 MMIO 寄存器 `TEMP_THRESHOLD`：GlobalCtrl +0x38（绝对地址 0x80000038），默认值 = 85°C 对应 ADC 值

#### 文档同步

- hardware_spec.md 第556行：bit5 从"保留"变更为"Watchdog超时"（这是 Spec 扩展，bit4=温度告警已与 Spec 一致无需改动）
- mmio.h：新增 TEMP_THRESHOLD 地址宏（0x80000038）+ 更新中断位定义注释

### 影响文件

| 文件 | 改动 |
|------|------|
| `rtl/src/main/scala/pllu/soc/TempAlert.scala` | 新增模块 |
| `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` | TempAlert 例化 + 中断 Cat 调整 |
| `rtl/src/main/scala/pllu/soc/GlobalCtrl.scala` | 新增 TEMP_THRESHOLD 寄存器 |
| `docs/hardware_spec.md` | 中断映射表更新 |
| `firmware/include/mmio.h` | 新增地址宏 + 注释更新 |
| `test/cocotb_tests/test_temp_alert.py` | TempAlert 独立测试 |
| `test/cocotb_tests/test_interrupt_ctrl.py` | 更新 bit4/bit5 验证 |

### 验收标准

- cocotb：temp_adc 超过阈值 → bit4 中断触发
- cocotb：temp_adc 低于阈值 → bit4 不触发
- cocotb：Watchdog 超时 → bit5 中断触发
- cocotb：阈值寄存器 MMIO 读写正确
- 现有 InterruptCtrl / Watchdog 测试继续 PASS
- 全量回归 PASS

---

## 实现顺序

问题 #1、#2、#3、#4 中有 3 个都改动 PlluSocCore.scala。建议按以下顺序实现以减少冲突：

1. **#1 ReduceUnit FP16 升级** — 独立文件，无依赖
2. **#4 中断映射 + TempAlert** — PlluSocCore 小改（Cat 语句 + TempAlert 例化）
3. **#2 DMA 超时机制** — PlluSocCore 中等改（dmaAxiSlave 适配器扩展）
4. **#3 RISC-V DRAM 接入** — PlluSocCore 最大改（删 stub + 新增 io.rvDramAxi）+ PlluSimTop 改动

每步完成后运行全量回归，确保增量可靠。

## PROGRESS.md 更新

修复完成后更新：
- 删除 4 条待解决问题
- 已完成列表新增一行摘要
