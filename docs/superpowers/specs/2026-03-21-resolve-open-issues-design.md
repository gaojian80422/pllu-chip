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

### 影响文件

| 文件 | 改动 |
|------|------|
| `rtl/src/main/scala/pllu/ReduceUnit.scala` | 删除 fp16Add，改用 Fp16Ops.fp16_add |
| `test/cocotb_tests/test_reduce_unit.py` | 移除精度跳过注释，启用 SUM/PREFIX_SUM bit-exact 验证 |

### 验收标准

- cocotb SUM/PREFIX_SUM 与 Python numpy float16 参考值 bit-exact 匹配
- 全量回归 PASS

---

## 2. DMA Controller 超时机制

### 问题

DmaController TRANSFER 状态等待 grant 信号推进。若 grant 持续为 0（DRAM 不响应、L1 时隙满、L2 仲裁未分配），FSM 永久卡死，无自动退出机制。

### 方案

#### 新增硬件

- 超时计数器：20-bit 宽度，@500MHz 最大 ~2ms
- MMIO 寄存器 `DMA_TIMEOUT`（地址 0x8000502C），RISC-V 可写入超时周期数，0=禁用
- `error_status` 寄存器（MMIO 可读），bit0=timeout

#### 状态机改动

- TRANSFER 状态：每周期若 grant 未到，超时计数器递减
- grant 到来时计数器重载（每次成功传输一拍都重置）
- 计数器到 0 时：放弃当前传输 → 置 timeout_error → 回 DONE → 正常触发 done 中断
- 固件读 error_status 区分正常完成 vs 超时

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

- 删除 `dramAxiAdapter` stub
- AxiInterconnect slave2（0x40000000-0x7FFFFFFF）直连 LiteDRAM BlackBox 的 AXI4 32-bit 接口
- AxiLite4 是 AXI4 子集（burst=1），无需协议转换器

#### 与 DMA 共存

- DMA Controller：128-bit 专用端口（DramPort），物理隔离
- RISC-V：AXI 32-bit 端口（LiteDRAM BlackBox）
- 两条通路独立，实际芯片由 LiteDRAM 内部仲裁

#### 平台适配

- PlluSimTop：使用 litedram_core.v 行为模型（1KB）
- PlluFpgaTop：替换为 FPGA DDR4 MIG IP
- PlluAsicTop：替换为 LPDDR5 PHY + 控制器

### 影响文件

| 文件 | 改动 |
|------|------|
| `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` | 删除 stub，连接 LiteDRAM |
| `rtl/src/main/scala/pllu/soc/PlluSimTop.scala` | LiteDRAM 例化 + 连线 |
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

- PlluSocCore：例化 TempAlert，连接 GpioCtrl → TempAlert → 中断 bit4
- Watchdog 移到 bit5
- 新增 MMIO 寄存器 `TEMP_THRESHOLD`

#### 文档同步

- hardware_spec.md：更新中断映射表，新增 bit5=Watchdog 描述
- mmio.h：新增 TEMP_THRESHOLD 地址宏 + 更新中断位定义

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

## PROGRESS.md 更新

修复完成后更新：
- 删除 4 条待解决问题
- 已完成列表新增一行摘要
