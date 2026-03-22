# 深度验证总计划 — 编译器(MLIR) + 全面验证

> 日期: 2026-03-22
> 状态: 设计文档
> 前置: FPGA前测试覆盖增强完成 (504 sim + 367 RTL + 12 BMC, 覆盖率97%)

## 概述

在进入 FPGA 硬件验证之前，继续在仿真层面做全面深度验证。目标：通过更多测试和审查暴露隐藏问题，同时启动编译器开发作为"测试倍增器"。

**组织方式**: 方案 C — 编译器驱动 + 验证交织。编译器输出自动变成新的验证向量，与独立验证项互相促进。

**总规模**: 1 个编译器大任务 + 13 个验证 Phase，共 ~85 个验证项

## 范围与排除项

**本计划范围**: 仿真层面的全面深度验证 + MLIR 编译器开发

**有意排除(属于 FPGA/ASIC 后续阶段)**:
- FPGA PlluFpgaTop 实际综合/布局/上板
- DDR4 MIG IP 真实接入
- 网表验证/LEC/门级仿真
- 物理后端(时序收敛、布线)

## 依赖关系

```
Phase 0 (编译器) ─────────────────────┐ (并行推进)
                                      ↓
Phase 0.5 (Spec一致性) ──→ Phase 1 (数据通路) ──→ Phase 3 (互联/DMA)
                      └──→ Phase 2 (存储系统)  ──→     ↓
                                                  Phase 4 (AXI/外设/GbE)
                                                       ↓
Phase 1 ──→ Phase 7.5 (sim/RTL等价性，随Phase同步做)
                                                       ↓
                                              Phase 5 (端到端) ←── Phase 0 输出
                                                       ↓
                                              Phase 6 (RISC-V固件) ←── Phase 4
                                                       ↓
                                              Phase 7 (压力测试)
                                                       ↓
                                              Phase 8 (形式+安全) ←── Phase 3,4
                                                       ↓
                                              Phase 9 (Debug+可靠性)
                                                       ↓
                                  Phase 10 (测试基础设施) | Phase 11 (物理预估) | Phase 12 (DFT)
```

**硬依赖**: Phase 0.5 必须先于 Phase 1-4; Phase 4 先于 Phase 6; Phase 0 输出先于 Step 5.6/12.4
**软依赖**: Phase 1-4 可部分并行; Phase 7-9 推荐顺序但不强制
**贯穿执行**: sim/RTL 等价性对比随每个 Phase 同步进行(不等到 Phase 7)

## 与已有测试资产的关系

已有 504 sim + 367 RTL + 12 BMC 测试。每个 Step 标注:
- **新增**: 全新测试，现有套件无覆盖
- **增强**: 在已有测试基础上补充边界/异常用例
- **确认**: 已有测试可能已覆盖，需确认并补充

---

## Phase 0: 编译器核心实现 (MLIR)

**状态**: 大任务占位 — 待独立头脑风暴细化

**概要**: 基于 MLIR 的编译器，支持 ONNX 和 PyTorch 双前端。

```
ONNX ──→ onnx-mlir ──→ MLIR(tosa/linalg)
                              ↓
PyTorch → torch-mlir ──→ MLIR(tosa/linalg)
                              ↓
                  PLLU Dialect (自定义)
                              ↓
                  优化 passes (tiling/fusion/调度)
                              ↓
                  PLLU ISA Dialect (1:1指令)
                              ↓
                          .pllu 二进制
```

**已有基础**:
- ISA 42条指令完整定义 (`sim/isa.py`)
- .pllu 文件格式 + 加载器 (`sim/loader.py`)
- ONNX 算子→PLLU 映射表 (`docs/hardware_spec.md` §18, 36个LLM算子)
- 微程序模板库 (GEMM/Attention/FFN/LayerNorm/Transformer 均已仿真验证)
- 汇编器/反汇编器 (`sim/assembler.py`, `sim/disassembler.py`)

**待独立讨论**:
- MLIR 技术路线 (C++ 原生 vs Python bindings)
- PLLU Dialect 设计
- 优化 pass 策略
- 前端集成方式
- 编译器输出验证策略

**依赖**: 无（与验证并行推进）
**被依赖**: Phase 5 Step 5.6 和 Phase 12 Step 12.4（编译器输出作为测试输入）

---

## Phase 0.5: Spec 一致性快检

**目标**: 在所有功能验证之前，自动化确认 RTL 实现与 spec 完全一致。这是投入最小、收益最大的检查——如果 spec 与 RTL 不一致，后续测试的 expected value 可能基于错误假设。

**退出标准**: 所有自动对比零差异，或差异已确认并修复。

### Step 0.5.1: 寄存器映射自动对比 [新增]

- 从 hardware_spec.md 提取所有 MMIO 地址/字段定义
- 自动扫描 RTL MmioDecoder 实现
- 逐条对比: 地址、字段宽度、读写属性、复位值
- 输出差异报告
- **验收**: 零差异，或差异已确认为文档/RTL待修项

### Step 0.5.2: ISA 编码表自动对比 [新增]

- 从 hardware_spec.md 提取 42 条指令编码格式
- 自动对比 sim/isa.py 和 RTL SeqDecode 的实际实现
- 检查: opcode 值、字段位置、字段宽度、指令名称
- **验收**: 三方(spec/sim/RTL)完全一致

### Step 0.5.3: 参数配置一致性 [新增]

- hardware_spec.md §14 ASIC/FPGA 参数表
- 对比 Config.scala 中 AsicConfig/FpgaConfig 的实际值
- 检查: NUM_PLLU, MESH, L1_SIZE, L2_SIZE, L2_BANKS 等
- **验收**: 所有参数匹配

---

## Phase 1: 数据通路 + ISA 精度验证

**目标**: 验证每个计算单元在极端输入下的数值正确性，以及 Sequencer 对所有指令的处理完整性。

**退出标准**: 所有计算单元极端输入用例通过; ISA 42条指令全覆盖; sim/RTL 核心计算模块等价确认。

### Step 1.1: MAC 数值边界 [增强]

- W4A4/W4A8/FP16 三种模式的极端值组合
- 全零权重/激活、最大正/负值、溢出累加
- INT32 累加器边界: 接近 ±2^31 时的行为
- 逐 bit 对比 numpy 参考值
- **验收**: 每种模式 ≥20 个边界用例全部 bit-exact

### Step 1.2: VEC ALU 全操作×全边界 [增强]

- 14 种有效操作 + 2 个保留操作码(0011/1111 安全拒绝验证) × FP16 特殊值(±0, ±inf, NaN, denormal)
- IEEE 754 合规性检查: NaN 传播、inf 算术、有符号零
- denormal 处理策略验证: flush-to-zero 或真正支持(确认芯片策略并验证一致性)
- 饱和/截断行为
- 8-lane 并行结果一致性
- **验收**: 14×6=84 种有效组合全部通过; 2 个保留操作码安全拒绝

### Step 1.3: LUT 插值边界行为 [增强]

- range_min/range_max 边界处的插值精度
- 超出范围的 clamp 行为验证
- 不同激活函数切换: GELU → SiLU → exp → reciprocal
- 256 条目 LUT 的最大插值误差量化
- **验收**: 所有激活函数在有效范围内绝对误差 < 2^-10，相对误差 < 1%

### Step 1.4: Reduce 大规模归约溢出 [增强]

- 按 spec 编码顺序: SUM(000)/MAX(001)/MIN(010)/ARGMAX(011)/ARGMIN(100)/PREFIX_SUM(101)/CUSTOM(110) 全 7 种模式(CUSTOM 当前未实现，应验证其安全拒绝; 保留码 111 同样验证拒绝)
- sum: INT32 累加接近溢出时的行为
- max/argmax: 全相同值时的确定性(最低 lane index 赢)
- prefix_scan: 长链(8-lane 满载)正确性
- 空输入/单元素输入的边界
- **验收**: 每种模式 ≥10 个边界用例; CUSTOM 模式安全拒绝

### Step 1.5: Dequant 精度链 [增强]

- MAC INT32 累加 → ×FP16 scale → FP16 输出 完整链
- scale 极端值(极大/极小/subnormal)对输出的影响
- 多次 dequant 的误差累积(模拟多层推理)
- 与 numpy float32 参考的偏差统计
- **验收**: 单次 dequant 误差 < 1 ULP; 32层累积 max relative error < 5% 或 cosine similarity > 0.95

### Step 1.6: 非法指令处理 [增强]

- 随机 32-bit 值喂给 SeqDecode，验证所有非法 opcode 被拒绝
- 非法指令不改变任何寄存器/状态机状态
- 状态机不卡死，可继续执行后续合法指令
- error_status 寄存器 illegal_inst 位正确置位
- Fuzzing: ≥1000 个随机指令
- **验收**: 零误接受、零状态污染、零卡死; error_status 正确

### Step 1.7: 循环嵌套极限 [增强]

- SeqLoopStack 最大嵌套 3 级(R13/R14/R15)
- 嵌套循环边界: count=0(跳过)、count=1(执行一次)、count=0xFFFF(最大)
- 循环计数器 R13-R15 的正确递增/终止
- 第 4 级嵌套尝试: 验证错误处理(不崩溃)
- **验收**: 3 级嵌套全组合正确; 第 4 级安全拒绝

### Step 1.8: 分支/跳转覆盖 [增强]

- BRANCH_IF: 所有条件(EQ/NE/LT/GE 等)的 taken/not-taken
- 跳转目标: PC=0、PC=max(255)、自跳转(死循环检测)
- BRANCH 无条件跳转到所有有效地址; 无效地址的错误处理
- CMP_R 后紧跟 BRANCH_IF 的流水线行为
- **验收**: 条件×方向全覆盖; 无效目标安全处理

### Step 1.9: 寄存器约定验证 [增强]

- R0=0: 写入任意值后读回仍为 0
- R1=pllu_id: 执行中尝试写入不生效(硬件约束验证)
- R2=current_position: RISC-V MMIO 更新时序，PLLU 何时可见(精确到拍)
- R13-R15 作为循环计数器时与通用使用的互斥
- **验收**: 所有约定在硬件行为中严格成立

### Step 1.10: sim/RTL 等价性 — 计算单元 [新增]

- 逐模块对比: MAC、VEC ALU、LUT、Reduce、Dequant
- 相同输入 → Python sim 和 RTL(cocotb) 输出 bit-exact 对比
- 重点关注: 舍入模式差异、边界条件差异
- 差异即 bug(sim 或 RTL 至少一个错误)
- **验收**: 5 个核心计算模块 sim/RTL 输出完全一致

---

## Phase 2: 存储系统验证

**目标**: 深度测试 L1/L2 存储系统的所有访问模式。

**退出标准**: 所有 bank/时隙/双缓冲组合正确; L2 仲裁公平且无饥饿。

### Step 2.1: L1 bank conflict 穷举 [增强]

- 8-bank 固定时隙轮转: MAC读/权重读/DMA写/调试 的调度表
- 同一周期两个请求命中同一 bank 的处理
- 时隙违规(在非授权时隙访问)的行为
- 所有 8 个 bank × 所有时隙组合
- **验收**: 无数据损坏、时隙调度正确

### Step 2.2: 双缓冲 addr[15] XOR 验证 [增强]

- active_buf=0 和 active_buf=1 时地址映射正确
- SWAP_BUFFER 指令执行后立即验证地址翻转
- 计算侧和 DMA 侧确实在不同半区
- 切换瞬间的数据完整性(无撕裂)
- **验收**: 全部切换场景零数据损坏

### Step 2.3: L2 多端口仲裁公平性 [增强]

- 8 PLLU(FPGA配置)同时请求 L2 同一 bank
- PriorityQueue 排序正确性
- 长期运行(≥10000 周期)下无饥饿: max服务次数/min服务次数 < 1.2
- 不同优先级混合场景
- **验收**: 公平性比率 < 1.2; 零饥饿

### Step 2.4: L2 容量边界 [增强]

- FPGA 256KB / ASIC 8MB 边界地址读写
- 地址 = 最后一个有效字节的读写
- 地址越界(boundary+1)的行为: 应返回错误响应
- 地址 wrap-around 测试
- **验收**: 边界正确、越界返回错误响应

### Step 2.5: L2 ECC 机制验证 [新增]

- L2 SRAM ECC 单 bit 纠错功能验证
- L2 SRAM ECC 双 bit 检测 → error_status[l2_ecc_double] 触发
- ECC 注入: 故意写入带错误的数据，验证检测/纠正
- 如 L2 ECC 未实现: 记录为 P2 设计债务，并确认 error_status 位行为
- **验收**: 单 bit 纠错正确; 双 bit 检测触发 error_status

### Step 2.6: IRAM 加载路径验证 [新增]

- RISC-V 通过 MMIO 写入 IRAM(ASIC 256/FPGA 128 × 32-bit)到每个 PLLU
- 写入后读回对比: 全部 256 条目逐条验证
- 并发写入: 同时向多个 PLLU 加载 IRAM
- 加载中启动 PLLU 的行为(应禁止或队列等待)
- 部分加载(只写前 N 条)的行为
- **验收**: IRAM 加载完整性 100%; 并发安全; 两种 IRAM 深度(128/256)均验证

---

## Phase 3: 互联 + DMA 验证

**目标**: 验证 Mesh 网络、消息系统、Barrier 同步和 DMA 子系统的正确性。

**退出标准**: 所有通信模式正确; 零死锁; DMA 全地址范围正确。

### Step 3.1: Mesh 全对全通信 [增强]

- 2×4 Mesh(FPGA配置) 中任意两个 PLLU 点对点消息
- 所有 28 种(8选2)通信对的正确性
- 多跳路由路径验证
- 同时多对通信的互不干扰
- **验收**: 所有通信对正确、无串扰

### Step 3.2: 消息 256B 上限 [新增]

- 恰好 256B 的消息: 完整接收
- 超过 256B: 截断? 错误? 拒绝? (明确行为)
- 零长度消息: 空消息传递
- 消息边界对齐(1B/2B/4B/.../256B 递增)
- **验收**: 256B 以内正确; 超限行为明确且安全

### Step 3.3: Mesh 拥塞/死锁 [新增]

- 所有 8 个 PLLU 同时向同一目标发消息(星形聚集)
- 环形依赖: PLLU0→1, 1→2, ..., 7→0 同时发送
- 全对全广播风暴
- 验证: 所有消息在 10000 周期内送达(有界活性)
- **验收**: 所有拥塞场景 10000 周期内收敛; 零死锁

### Step 3.4: Barrier 部分/全局 [增强]

- 全局 Barrier: 所有 8 个 PLLU 参与
- 部分 Barrier: 掩码指定子集 PLLU(各种组合)
- Barrier 超时: 一个 PLLU 不到达时 → error_status[barrier_timeout] 置位
- 嵌套 Barrier(如果支持)
- 快速连续 Barrier(刚完成立即再发)
- **验收**: 所有掩码组合正确同步; 超时触发 error_status

### Step 3.5: 2D DMA stride 模式 [增强]

- 正常 2D 传输: 各种 stride × width × height 组合
- stride=0: 同一行重复读取?
- stride < width: 重叠区域行为
- stride > buffer size: 跨越 L1 边界 → error_status[dma_bounds] 检测
- 源/目标部分重叠
- **验收**: 标准模式正确; 越界触发 error_status

### Step 3.6: DMA 地址计算全路径 [增强]

- 16-bit offset × 16 + 32-bit base 的全范围
- offset=0 和 offset=0xFFFF 边界
- base 寄存器由 RISC-V MMIO 配置的时序
- L1/L2/DRAM 三种目标地址空间切换(baseSel)
- **验收**: 地址计算全范围正确

### Step 3.7: DMA 并发请求仲裁 [增强]

- 多个 PLLU 同时发 DMA 请求
- DmaRequestArbiter Round-Robin 公平性
- 极端: 所有 8 个 PLLU 同时请求同一 L2 区域
- **验收**: 公平性(max/min服务次数 < 1.3); 无丢请求、无重复服务

### Step 3.8: DMA 传输中断/恢复 [新增]

- DMA 进行中收到系统复位
- 复位后 DMA 状态清理(不留残余事务)
- DMA_WAIT 超时行为
- 传输完成标志(done)的可靠性
- **验收**: 中断后状态干净; 恢复后可正常传输

---

## Phase 4: AXI 协议 + SoC 外设 + GbE 验证

**目标**: 严格验证 AXI 协议合规、所有 SoC 外设和 GbE 通信接口的正确性。

**退出标准**: 所有 AXI 端口零协议违规; 所有外设行为与 spec 一致; GbE 基础收发正确。

### Step 4.1: AXI4 协议合规性 [新增]

- 所有 AXI 主/从端口添加协议断言
- VALID/READY 握手规则: VALID 不得因 READY 为低而撤回
- Burst 对齐: 4KB 边界不跨越
- Response 与请求配对
- Write strobe 合法性
- **验收**: 所有端口零协议违规

### Step 4.2: AXI4 ordering 规则 [新增]

- 同 ID 事务顺序保证
- 不同 ID 可乱序返回
- Outstanding 事务上限测试(发出多个未完成请求)
- Write→Read 同地址的顺序依赖
- **验收**: ordering 规则严格遵守

### Step 4.3: AXI4-Lite MMIO 合规 [新增]

- 所有外设 AXI-Lite 端口严格检查
- 无 burst(AWLEN/ARLEN 必须=0)
- 固定大小(4B)
- 无 exclusive access
- **验收**: 所有 MMIO 端口合规

### Step 4.4: AXI 互联死锁 [新增]

- 多主多从同时跨端口访问
- 循环依赖场景: Master0→Slave1, Master1→Slave0 同时
- 互联内部 buffer 满时的行为
- 长时间高负载压力(≥50000 周期)
- **验收**: 零死锁; 所有事务在有界时间内完成

### Step 4.5: MMIO 地址空间动态验证 [增强]

- 非法地址访问返回 DECERR 或固定值
- 相邻寄存器无串扰(写 A 不影响 B)
- 只读寄存器写入确实无效
- 所有 error_status 5 个错误位的触发与清除: illegal_inst、dma_bounds、route_fail、l2_ecc_double、barrier_timeout
- **验收**: 全部地址空间行为与 spec 一致; error_status 5 位全覆盖

### Step 4.6: 中断优先级编码 [增强]

- 8 源中断同时触发: 最高优先级先服务
- 嵌套中断: 高优先级打断低优先级处理
- 中断清除(clear-on-read)时序
- 中断风暴: 快速连续触发
- 边沿触发 vs 电平触发行为
- **验收**: 优先级仲裁正确; 无中断丢失

### Step 4.7: Watchdog 全流程 [增强]

- 正常喂狗: 定时器不溢出
- 超时(spec: 1秒): 触发系统复位
- 复位后系统重新初始化 → 恢复正常运行
- 极短/极长超时周期
- **验收**: 完整 喂狗→超时→复位→恢复 链路验证

### Step 4.8: Timer 精度 + 计数器溢出 [增强]

- 定时器计数精度(实际时钟域需先确认: spec 有 500MHz/125MHz 两种说法，Phase 0.5 应捕获此不一致)
- 溢出(最大值→0) wrap-around 行为
- 中断触发延迟: 从计数器到达到中断信号 ≤ 2 拍
- 多 timer 通道独立性
- Watchdog 计数器溢出触发复位
- Loop counter R13-R15: 16-bit 0xFFFF 边界
- **验收**: 计数精确; 中断延迟 ≤ 2 拍; 所有计数器溢出行为正确

### Step 4.9: UART 协议边界 [增强]

- 波特率分频精度: 100MHz/115200 的余数处理
- 帧错误注入: 停止位缺失、起始位错误
- FIFO 满时继续接收: 溢出标志 + 丢弃策略明确
- 连续发送/接收的吞吐量
- **验收**: 协议合规; 错误处理正确

### Step 4.10: SPI Flash 控制器验证 [新增]

- SPI 时序合规: CPOL/CPHA 模式
- 读写正确性: 全地址范围
- 启动镜像加载完整性: 连续读取 N KB 数据对比
- 错误处理: 总线超时、数据校验
- **验收**: SPI 协议合规; 启动镜像加载 100% 正确

### Step 4.11: 温度告警链路 [增强]

- 阈值穿越检测: 从低→高、从高→低
- 中断触发 → RISC-V 响应
- 多阈值级别: >85°C 降低活跃 PLLU 数, >100°C 关闭所有 PLLU
- 抖动(在阈值附近反复穿越)不导致中断风暴
- 完整闭环: 告警→中断→RISC-V 读温度→执行降频/停机→验证 PLLU 状态变化
- **验收**: 告警链路端到端正确; 温度保护策略执行验证; 抖动抑制有效

### Step 4.12: 性能计数器准确性 [新增]

- 需在 ASIC 配置(HAS_PERF_CTR=1)下验证; FPGA 配置(HAS_PERF_CTR=0)下验证寄存器读取返回 0
- 5 个 32-bit 性能计数器: ctr_cycles, ctr_mac, ctr_stall_dma, ctr_stall_msg, ctr_stall_barrier
- 精确验证: MAC 活跃周期数 = ctr_mac 读数
- 精确验证: DMA 等待周期数 = ctr_stall_dma 读数
- alive_counter 机制: RISC-V 每 10ms 采样活跃计数的完整链路
- 计数器溢出后继续计数(wrap-around)
- **验收**: 所有 5 个计数器读数与实际周期数偏差 ≤ 1; alive_counter 采样正确

### Step 4.13: GbE MAC 验证 [新增]

- LiteEth 帧收发: 标准以太网帧构造、发送、接收、校验
- RGMII 时序: 125MHz 域的数据采样
- CDC 验证: clk_core ↔ clk_io(125MHz) 跨域数据完整性(FPGA: 100↔125MHz; ASIC: 500↔125MHz)
- lwIP 协议栈基础: ARP/ICMP/TCP 基本功能(仿真层面)
- Host-Tile 协议: hardware_spec.md §12 定义的 TCP/UDP 命令帧格式
- 反压: 接收端满时的处理
- **验收**: 帧收发正确; CDC 无数据损坏; Host-Tile 命令帧解析正确

### Step 4.14: 电源状态切换验证 [新增]

- 4 种电源状态: FULL_SPEED / STANDARD / LOW_POWER / DEEP_IDLE
- 状态切换: 所有 4 种状态之间的合法切换路径全覆盖(4×3=12 种有向切换)
- PLLU 门控: LOW_POWER 下部分 PLLU 停止，计算结果不受影响
- DRAM 自刷新: DEEP_IDLE 下 DRAM 进入自刷新模式
- 恢复: 从 DEEP_IDLE 恢复后系统状态完整
- **验收**: 所有状态切换正确; 恢复后系统功能正常

---

## Phase 5: 端到端推理 + 模型特定验证

**目标**: 验证完整推理流程和模型特定机制的正确性。

**退出标准**: 单层 cosine > 0.99; 多层 cosine > 0.95; 100 token 连续生成稳定。

### Step 5.1: 功能场景补全 — 单层精度 [增强]

- 单层 Attention+FFN 端到端: 从输入 token embedding 到输出 logits
- 结果 vs numpy 参考值的余弦相似度
- 不同 hidden_dim/num_heads 配置
- **验收**: 单层 cosine > 0.99

### Step 5.2: 多层连续执行 [增强]

- 多层(4层/8层)连续执行精度
- 结果 vs numpy 参考值
- **验收**: 8 层 cosine > 0.95

### Step 5.3: 多 token 推理循环 [增强]

- RISC-V 每 token 更新 R2=current_position
- PLLU 执行 → 结果回采(logits DMA 到 L2)
- RISC-V 从 L2 读 logits → top-k 采样 → 下一 token
- Prefill(多 token 并行) → Decode(逐 token) 模式切换正确性
- 连续 100+ token 生成的稳定性
- **验收**: 100 token 无卡死、无状态残留; Prefill→Decode 切换正确

### Step 5.4: KV Cache 选择性写入 [增强]

- GQA 4:1 — 只有 pllu_id % 4 == 0 的 PLLU 写 KV Cache
- 其余 PLLU 确实不写(监控 L2 写端口)
- KV Cache 地址随 position 递增的正确性
- 多 head 的 KV 分布验证
- **验收**: 仅合法 PLLU 写入; 地址序列正确

### Step 5.5: 32 层自主循环机制 [增强]

- 参数表(L1 0x7E00-0x7FFF)正确加载每层参数
- LOOP_START 31 ... LOOP_END 循环执行(重点: 循环机制而非精度)
- 层间状态隔离: 上一层的中间值不残留到下一层
- 参数表切换正确性
- **验收**: 32 层执行结果与逐层单独执行一致

### Step 5.6: RoPE sin/cos 预计算表 [增强]

- L2 加载 512KB 表(编译器/工具生成)
- PLLU 用 R2(current_position)算 L2 偏移
- 取回的 cos/sin 值与 Python 参考一致
- 不同 head_dim 和 max_seq_len 配置
- **验收**: 偏移计算正确; 数值 bit-exact

### Step 5.7: 多模型切换/热加载 [新增]

- 旧模型推理完成 → 清理状态 → 加载新模型权重和微程序 → 新模型推理
- 验证: 旧模型状态完全清除，不影响新模型
- 部分重加载(只换权重不换微程序)
- **验收**: 模型切换后推理结果与冷启动一致

---

## Phase 6: RISC-V 固件协同验证

**目标**: 验证 RISC-V 子系统与 PLLU 阵列的协同工作。

**退出标准**: 固件驱动的完整推理流程正确; Boot 全链路通过。

### Step 6.1: 固件协同验证 [增强]

- C 固件在 RISC-V 上运行完整 boot + 配置 + 推理触发流程
- MMIO 写入 PLLU 配置寄存器的时序
- 中断驱动: PLLU 完成 → 中断 → RISC-V 读结果
- 多 PLLU 协调: RISC-V 广播配置 → 等待所有 PLLU barrier → 收集结果
- **验收**: 固件驱动的完整推理流程正确

### Step 6.2: Boot 序列全路径 [增强]

- SPI Flash 读取(模拟) → 固件加载到 RISC-V SRAM
- DRAM 初始化(LiteDramBlackBox 行为模型)
- PLLU 配置: pllu_id 写入、IRAM 加载、参数表加载
- 推理启动: 第一条指令执行
- **前置**: Phase 4 Step 4.10 (SPI Flash) 通过
- **验收**: 从上电到第一条 PLLU 指令执行的完整链路

### Step 6.3: RISC-V MMIO 寄存器运行时行为 [增强]

- 所有可配置寄存器的 read-after-write 一致性(动态时序验证)
- 只读寄存器(status/id)写入后值不变
- Write-1-to-clear 寄存器的行为
- 寄存器复位值验证
- 并发: RISC-V 写寄存器同时 PLLU 在运行
- **验收**: 所有寄存器行为与 spec 一致

---

## Phase 7: 压力测试 + 集成审查

**目标**: 通过极端条件和跨模块审查发现隐藏问题。

**退出标准**: 系统在所有极端条件下不崩溃可恢复; 所有接口不一致项已修复。

### Step 7.1: 边界/异常压力测试 [新增]

- FIFO 满/空反压: MsgFifo、AsyncFifo 在满载时的行为
- DMA 超时恢复: 强制 DMA 目标不响应 → 超时 → 系统恢复
- 中断风暴: 高频率连续中断对系统稳定性的影响
- Watchdog 触发后的系统恢复
- 所有模块同时满载的极限压力
- **验收**: 系统在所有极端条件下不崩溃、可恢复

### Step 7.2: 反压传播链 [新增]

- 从输出端(L1 写回)施加反压
- 验证整条流水线 MAC→VEC→LUT→Reduce→Feedback 正确暂停
- 反压期间不丢数据、不重复数据
- 反压释放后恢复正常流动
- 多级嵌套反压(两处同时施加)
- **验收**: 零数据丢失; 零数据重复

### Step 7.3: 数据模式敏感 [新增]

- 全 0x0000 通过所有数据通路
- 全 0xFFFF 通过所有数据通路
- 棋盘格 0xAAAA/0x5555
- Walking-one (0x0001, 0x0002, 0x0004, ...)
- 用于检测: stuck-at fault、短路、信号串扰
- **验收**: 所有模式通过; 输出与预期一致

### Step 7.4: 跨模块集成审查 [新增]

- 重新审视所有模块间接口的假设一致性
- 检查: 数据宽度、握手协议、时序假设、背压处理
- 特别关注"缝隙"区域: 两个模块都没测到的交界行为
- 文档化每个接口的隐含假设
- **验收**: 所有接口假设显式记录; 发现的不一致项全部修复并回归通过

---

## Phase 8: 形式验证 + 安全 + 鲁棒

**目标**: 用形式方法和故障注入发现仿真难以覆盖的深层问题。

**退出标准**: 扩展模块全 PASS; liveness 属性全 PASS; 所有越界安全处理。

### Step 8.1: 形式验证扩展 [增强]

- 当前 12 个模块 BMC 已 PASS
- 扩展到更多模块: AxiInterconnect、PlluL2Bridge、DmaRequestArbiter
- 增加属性深度: 从 25-30 拍提升到 50+ 拍
- 新增属性类别: 数据完整性(写入的数据必须能正确读回)
- **验收**: 扩展模块全 PASS; 新属性全 PASS

### Step 8.2: Liveness 属性 [新增]

- DMA 请求必定最终完成(无限等待检测)
- Sequencer 不会永久卡在某条指令(progress guarantee)
- Barrier 等待必定最终释放(假设所有参与者最终到达)
- AXI 事务必定最终得到响应
- **验收**: 所有 liveness 属性在 ≤100 拍有界深度内 PASS

### Step 8.3: 反例驱动覆盖 [新增]

- 分析形式验证未覆盖的状态空间
- 从形式工具的 counterexample 中提取场景
- 转化为可重复的回归测试
- 补充到 cocotb 测试套件
- **验收**: 至少 5 个新回归测试来源于形式反例

### Step 8.4: 未授权 MMIO 访问 [新增]

- 非特权地址访问返回错误响应
- 不会触发意外副作用(不改变状态)
- 非法地址写入不损坏相邻寄存器
- 地址解码器的全地址空间扫描
- **验收**: 所有非法访问安全处理

### Step 8.5: Debug 安全评估 [新增]

- 评估当前 debug 接口是否有锁定机制
- 如无: 记录为 P2 设计债务(生产模式需 debug lock)
- 如有: 验证锁定后 debug 接口不可访问
- **验收**: 安全评估报告完成; 如有机制则验证通过

### Step 8.6: 内存越界保护 [新增]

- DMA 目标地址超出合法 L1 范围: 不写到其他 PLLU 的 L1
- L2 地址越界: 不写到 MMIO 空间
- DRAM 地址越界: 不超出分配区域
- error_status[dma_bounds] 正确触发
- **验收**: 所有越界被捕获; 零跨域污染

### Step 8.7: 故障注入/鲁棒性 [新增]

- AXI 错误响应注入: SLVERR/DECERR 在各从端口
- DRAM 超时模拟: 响应延迟极大或不响应
- 时钟抖动(在 CDC 边界): 异步 FIFO 在极端时钟比下的行为
- 数据位翻转注入(bit flip): 看系统是否能检测
- **验收**: 错误响应被正确传播; 超时有恢复机制

### Step 8.8: 复位传播 [新增]

- 异步复位 → 各时钟域同步释放
- 复位释放顺序: clk_core → clk_io → clk_dram 的依赖
- 部分模块复位不影响其他模块(如果支持)
- 复位中 DMA/AXI 事务的清理
- 复位后所有寄存器/状态机回到初始值
- **验收**: 复位传播正确; 复位后状态干净

---

## Phase 9: Debug + 可靠性

**目标**: 验证调试基础设施和系统长期运行的可靠性。

**退出标准**: Debug 全功能正确; 1000 token 长跑稳定; 所有 FSM 无死角。

### Step 9.1: Debug Bridge 全状态读写 [增强]

- 通过 PlluDebugBridge 读写所有 PLLU 内部寄存器
- 读写 IRAM 内容(256×32-bit)
- 读写 L1 SRAM 内容(选定地址)
- 读取运行时状态: PC、当前指令、FSM 状态
- **验收**: 所有可观测状态通过 debug 接口正确访问

### Step 9.2: 单步调试 [增强]

- Sequencer 单步模式: 执行一条指令后暂停
- 断点设置: 在指定 PC 处暂停
- 继续运行: 从暂停处恢复
- 单步期间寄存器/内存状态的一致性
- **验收**: 单步/断点/继续 全流程正确

### Step 9.3: 运行时 trace [增强]

- 指令 trace 输出: PC、opcode、寄存器值
- trace buffer 的正确性(FIFO 溢出不丢关键信息)
- trace 开启/关闭对正常执行的影响(不改变时序)
- trace 数据用于离线调试分析
- **验收**: trace 数据与实际执行一致

### Step 9.4: 状态机死角 [新增]

- 列举所有 FSM(Sequencer、DMA、AXI、MAC 等)
- 检查不可达状态的 default 分支处理
- 注入非法状态值(形式验证或仿真)验证恢复
- 确保无 lockup 状态
- **验收**: 所有 FSM 无死角; default 分支安全

### Step 9.5: 连续推理 1000+ token [增强]

- 长时间运行: 连续生成 1000 个 token
- 监控: FIFO 级别不渐涨、内存使用稳定、性能不退化
- 检测: 寄存器残留、状态泄漏、计数器异常
- 定期检查点: 每 100 token 验证系统状态一致性
- **验收**: 1000 token 无异常; 系统状态稳定

---

## Phase 10: 测试基础设施

**目标**: 建立持续回归能力，提升测试质量度量。

**退出标准**: CI 可用; 可达代码覆盖率 > 99%; 突变体杀死率 > 90%。

### Step 10.1: 功能覆盖率模型 [新增]

- 定义关键功能覆盖点:
  - ISA: 42 个 opcode 全覆盖
  - DMA: direction(4方向) × baseSel(3基地址) 组合覆盖
  - MAC: mode(W4A4/W4A8/FP16) × scale 范围覆盖
  - 中断: 8 源 × 优先级 × 嵌套 组合覆盖
  - Mesh: 源→目标 全对覆盖
- 收集功能覆盖率数据
- **验收**: 功能覆盖率模型定义完成; 关键交叉覆盖 > 95%

### Step 10.2: Mutation testing [新增]

- 工具: 自动在 RTL 注入微小错误(翻转条件、改变常量、删除赋值)
- 运行现有测试套件，统计"被杀死"的突变体比例
- 低杀死率的突变体 → 测试覆盖盲区 → 补充测试
- **验收**: 突变体杀死率 > 90%

### Step 10.3: 覆盖率空洞分析 [增强]

- 当前 97% 覆盖率，分析剩余 3% 具体是哪些行/分支/FSM状态
- 对每个空洞判断: 不可达(标记 exclude)? 还是测试缺失?
- 为测试缺失的空洞编写定向测试
- **验收**: 可达代码覆盖率 > 99%; 不可达代码已标注

### Step 10.4: CI 回归流水线 [新增]

- 自动化运行所有测试(sim + RTL + BMC)
- 结果报告: PASS/FAIL + 覆盖率 + 性能指标
- 增量测试: 只运行与变更相关的测试子集(加速)
- 通知机制: 失败时报警
- **验收**: CI 可用; 全量回归 < 30 分钟

---

## Phase 11: 物理预估

**目标**: 为 FPGA/ASIC 做物理层面预估，提前发现资源/功耗/时钟问题。

**退出标准**: 资源利用率 < 80%; 功耗初步估算完成; CDC 动态验证通过。

### Step 11.1: VCD 功耗分析 [新增]

- 典型 workload 仿真生成 VCD 波形
- 使用功耗估算工具分析 switching activity
- 分模块功耗分解: MAC 占比、存储占比、互联占比
- 与 spec 5.8W 功耗目标对比
- **验收**: 初步功耗估算完成; 无严重超标

### Step 11.2: 时钟门控效果 [新增]

- idle 状态下各模块时钟 toggle 率
- 与 active 状态对比: 门控应大幅降低 idle toggle
- 识别缺少时钟门控的模块
- **验收**: idle toggle 率 < active 的 20%; 关键模块有门控

### Step 11.3: FPGA 资源预估 [新增]

- Vivado 综合(不需要 FPGA 板子，只需工具)
- 8-PLLU 配置的 LUT/FF/BRAM/DSP 使用量
- 与 AXU15EG 容量(~500K LUT)对比
- 识别资源瓶颈模块
- **验收**: 资源利用率 < 80%; 无瓶颈

### Step 11.4: CDC 深度验证 [增强]

- 当前 CDC 是静态检查，扩展到动态仿真
- 异步 FIFO 在极端时钟比(例如 100MHz:125MHz)下的行为
- 亚稳态注入: 在 CDC 边界制造极端时序
- 多 bit 跨域信号的 Gray code 正确性
- **验收**: 所有 CDC 路径动态验证通过

### Step 11.5: 参数化配置扫描 [增强]

- FPGA配置(8 PLLU/32KB L1/256KB L2)完整测试
- ASIC配置(64 PLLU/64KB L1/8MB L2)关键路径测试
- 极端配置: 1 PLLU(最小)、参数边界值
- 验证参数化代码的通用性
- **验收**: 至少 3 种配置全部通过

### Step 11.6: 确定性验证 [新增]

- 相同输入多次运行，输出完全一致
- 排除仿真中的竞争条件(race condition)
- 不同仿真器(Verilator vs Icarus)结果对比
- **验收**: 10 次运行结果完全一致

---

## Phase 12: DFT 准备 + 编译器集成验证

**目标**: 为流片做可测试性设计准备; 编译器完成后做集成验证。

**退出标准**: 零 combinational loop; 零非预期 latch; 编译器输出仿真 cosine > 0.99。

### Step 12.1: SRAM BIST 模式 [新增]

- L1/L2/IRAM 的 March 算法自测试(如已设计)
- 如未设计: 评估是否需要为流片添加，输出评估报告
- 测试覆盖: stuck-at-0, stuck-at-1, 耦合故障
- **验收**: BIST(如有)功能正确; 如无则评估报告完成

### Step 12.2: Scan chain 友好性 [新增]

- RTL 中检查 combinational loop
- 检查 multi-driver(多个驱动源)
- 检查 latch(非预期的锁存器)
- 这些都是 ATPG/scan 插入的障碍
- **验收**: 零 combinational loop; 零非预期 latch

### Step 12.3: 路由失败错误验证 [新增]

- error_status[route_fail] 触发条件验证
- 消息路由到不存在的目标 PLLU
- 路由表配置错误时的行为
- **验收**: route_fail 正确触发; 错误不传播

### Step 12.4: 编译器输出仿真验证 [新增]

**前置依赖**: Phase 0 编译器完成后启用

- 编译器生成的 .pllu 微程序通过仿真器验证
- 单算子: MatMul/LayerNorm/Softmax 等逐个验证
- 完整 Transformer 层: 编译器输出 → 仿真 → vs llama.cpp 参考
- 多算子衔接: MatMul→GELU→LayerNorm→MatMul 数据流
- **验收**: 编译器输出的仿真结果与参考 cosine > 0.99

---

## 执行原则

1. **逐 Step 推进**: 每完成一个 Step 即审查结果、修复发现的 bug
2. **发现即记录**: 重要发现立即写入 devlog/findings/
3. **问题分级**: 按 P0-P3 分级处理(见 CLAUDE.md 问题管理)
4. **sim/RTL 等价性贯穿**: 每个 Phase 完成时同步做对应模块的 sim/RTL 对比，不攒到最后
5. **编译器交织**: Phase 0 编译器完成后，Phase 5.6/12.4 可使用编译器输出增强测试
6. **PROGRESS 更新**: 每个 Phase 完成后更新 PROGRESS.md

## 退出标准

### Phase 级退出标准
每个 Phase 内所有 Step 验收标准通过，且:
- 发现的 P0/P1 问题全部修复
- P2 问题记录到 PROGRESS.md 待解决
- sim/RTL 等价性对比完成(对应模块)

### 整体退出标准
- 所有 Phase 通过
- 可达代码覆盖率 > 99%
- 功能覆盖率关键交叉 > 95%
- 突变体杀死率 > 90%
- 1000 token 长跑稳定
- 零已知 P0/P1 问题
- 编译器输出端到端 cosine > 0.99(编译器完成后)

## 预期产出

- ~85 个验证项(新增+增强)
- 编译器核心(MLIR，独立设计后实施)
- Spec 一致性自动化工具
- 功能覆盖率模型
- CI 回归流水线
- 功耗/资源预估报告
- DFT 评估报告
