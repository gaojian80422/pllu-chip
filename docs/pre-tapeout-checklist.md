# PLLU-T1 流片前 Checklist
> 目的：给 PLLU-T1 从当前 RTL 阶段走到 FPGA 原型、再到真实芯片流片前 signoff 的完整检查清单。
>
> 文档定位：
> - 这是项目级 checklist，不是单次开发任务计划
> - 用于跟踪“还缺什么”
> - 重点标出当前仓库尚未覆盖或覆盖不足的环节
> - 已经完成项不要删除
---
## 0. 当前项目状态快照
### 已完成/已有基础
- [x] 硬件规格冻结：`docs/hardware_spec.md`
- [x] Python golden model / 仿真器
- [x] RTL 主体：PLLU、Cluster、SoC 主体、DMA、L2、调试、外设骨架
- [x] cocotb RTL 功能验证
- [x] 部分形式验证（BMC）
- [x] CDC 设计规则已在 hardware_spec 中定义（4 种标准同步模块）
- [ ] lint/CDC 工具实际运行并产出报告
- [x] FPGA 缩配版参数定义：`8 PLLU, L1=32KB, L2=256KB, DDR4`
- [x] 已明确 FPGA Phase 2 目标：`AXU15EG`
### 当前重点缺口总览
> 详细排序与说明见 §17。
- [x] ~~GbE / SD / SPI 在顶层是 stub~~ → SocCore 层已连接真实控制器，stub 仅在仿真层
- [x] ~~SoC 三层分层~~ → PlluSocCore + PlluFpgaTop(骨架) + PlluAsicTop(骨架) 已建立
---
## 1. 规格与架构冻结
### 1.1 规格冻结
- [x] ISA、寄存器、地址映射冻结
- [x] PLLU/L1/L2/DMA/Barrier/消息接口规格冻结
- [x] FPGA 缩配参数定义
- [ ] 明确哪些规格是“ASIC only”
- [ ] 明确哪些规格允许 FPGA 阶段降配
- [ ] 明确所有对外接口在 FPGA 与 ASIC 上的差异表
### 1.2 架构一致性
- [x] Python 模型与硬件规格大体一致
- [ ] 建立“规格 -> RTL -> 测试”的可追踪矩阵
- [ ] 每条 ISA/寄存器/中断源/错误位都有对应测试编号
- [ ] 所有保留 opcode / 保留寄存器行为显式定义
### 1.3 风险项管理
- [ ] 对”流片前必须关闭”的 blocker 建立单独列表（合并到 §16 signoff 清单）
---
## 2. Golden Model 与软件参考链路
### 2.1 Python Golden Model
- [x] ISA 编解码参考模型
- [x] 算子级参考实现
- [x] 微程序级行为参考
- [x] 部分端到端 Transformer 验证
- [ ] 所有 FPGA/ASIC 差异参数都能在 golden model 中切换
- [ ] 所有异常路径在 golden model 中有明确定义
- [ ] 为随机回归提供 reference oracle 接口
### 2.2 软件参考对齐
- [x] 与 `numpy`/`llama.cpp` 有对比目标
- [ ] 建立固定输入集的回归基线
- [ ] 建立跨版本误差门限策略
- [ ] 对 token 级输出、层级输出、关键中间张量分别验收
---
## 3. RTL 设计质量
### 3.1 RTL 完整性
- [x] 主功能模块基本齐备
- [ ] 所有 TODO/简化路径收敛
- [ ] 所有 stub 明确列出并分类：
  - [ ] 可接受 FPGA stub
  - [ ] 不可接受流片 stub
- [ ] 所有“简化实现”标注是否允许带到 FPGA
- [ ] 所有“简化实现”标注是否绝不允许进入 ASIC
### 3.2 当前已知需要重点检查的 RTL 项
- [x] ~~`PlluTileTop` 中真实外设接入~~ → PlluSocCore 已连接 SD/SPI 控制器 MMIO+物理端口，GbE 暴露为 AxiLite 预留接口
- [x] ~~`GbE/SD/SPI` 仍是 stub~~ → SocCore 层已接入真实控制器，stub 仅在 SimTop 仿真层
- [ ] L2/DRAM/板级 top 的真实时钟域组织未落地
- [ ] 所有 debug/perf counter 的真实使用价值复核
- [ ] RISC-V DRAM 访问路径真实化（当前 dramAxiAdapter 读返回 0/写丢弃，启动链路断裂）
- [ ] 中断映射 RTL vs spec 一致性确认（RTL bit4=Watchdog vs spec bit4=温度告警）
- [x] ~~SoC 顶层混合”核心逻辑”和”平台相关逻辑”~~ → 已完成三层分离
- [x] 提炼分层：
  - [x] `PlluSocCore` — 已完成
  - [ ] `PlluFpgaTop` — 注释占位，待实现
  - [ ] `PlluAsicTop` — 注释占位，待实现
### 3.3 已知 RTL 简化/临时实现追踪

| 模块 | 简化描述 | FPGA? | ASIC? |
|------|---------|-------|-------|
| ReduceUnit | SUM/PREFIX_SUM 用简化 FP16 加法（不处理 subnormal/inf/nan） | 可接受 | 否 |
| MacArray | 非脉动阵列，单行计算 | 可接受 | 需评估 |
| PriorityQueue | FP16 比较简化为 16-bit 无符号比较 | 可接受 | 需评估 |
| L2Sram | 全局单端口仲裁（不做 bank 级并行） | 可接受 | 需评估 |
| DmaController | req2d 为 Phase 1 reserved | 可接受 | 否 |
| PlluSocCore | RISC-V DRAM 访问为 stub（读返回 0/写丢弃） | 需修复 | 否 |
| PlluSocCore | UART 运行在 core 时钟域，不经 CDC 桥 | 需评估 | 否 |
| PlluSocCore | 温度 ADC 固定为 0 | 可接受 | 否 |
| SpiFlashCtrl | 简化实现（CPHA=0 only） | 可接受 | 需评估 |
| ReduceUnit | CUSTOM 操作码（opcode 110）未实现 | — | 否 |

### 3.4 可综合性与风格
- [ ] 无隐式锁存器
- [ ] 无未驱动/多驱动信号
- [ ] 无依赖仿真器行为的写法
- [ ] 所有跨模块接口时序定义清楚
- [ ] reset 策略统一
- [ ] 时钟使能策略统一
- [ ] 所有 inferred RAM/ROM 的映射可控
---
## 4. 单元/子系统验证
### 4.1 定向功能验证
- [x] cocotb 已覆盖大量模块
- [ ] 所有模块都有“正常路径 + 边界路径 + 错误路径”三类测试
- [ ] 所有 MMIO 寄存器均有读写测试
- [ ] 所有中断源均有触发/清除测试
- [ ] 所有错误位均有置位/清除测试
- [ ] 所有 stall/resume 路径均有测试
### 4.2 随机验证
- [ ] **[重点缺口] 尚未建立系统随机验证体系**
- [ ] ISA 随机指令流测试
- [ ] DMA 随机长度/对齐/方向/拥塞测试
- [ ] Barrier/消息随机竞争测试
- [ ] AXI/MMIO 随机握手延迟测试
- [ ] L2 冲突/仲裁随机压测
- [ ] 异常注入测试
### 4.3 回归体系
- [x] 已有 pytest/cocotb/BMC 回归基础
- [ ] 建立分层回归标签：
  - [ ] smoke
  - [ ] nightly
  - [ ] long-run
  - [ ] pre-release
- [ ] 失败用例自动收集波形/日志
- [ ] 固定随机种子与可复现机制
- [ ] 回归 dashboard 或最少回归汇总脚本
---
## 5. 形式验证
### 5.1 当前基础
- [x] 已对部分关键模块做 BMC
- [ ] 从 BMC 扩展到更系统的 property set
- [ ] 对重要属性区分：
  - [ ] safety
  - [ ] liveness
  - [ ] protocol
  - [ ] data integrity
### 5.2 必须补齐的形式属性
- [ ] Sequencer：
  - [ ] 无死锁
  - [ ] PC 不越界
  - [ ] stall 终将释放的条件明确
  - [ ] loop stack 不溢出/不下溢
- [ ] DMA：
  - [ ] 请求不丢失
  - [ ] 完成脉冲与请求一一对应
  - [ ] 队列不溢出/不下溢
- [ ] L1/L2：
  - [ ] 不会产生非法双写/冲突授权
  - [ ] 双缓冲半区隔离恒成立
  - [ ] 仲裁公平性/至少无永久饥饿
- [ ] Barrier：
  - [ ] mask 生效正确
  - [ ] timeout 行为正确
- [ ] MMIO/AXI：
  - [ ] handshake 完整
  - [ ] 读写响应不悬挂
- [ ] CDC 包装模块：
  - [ ] pulse/handshake/async_fifo 正确性
### 5.3 形式验证流程
- [ ] property 分类整理成独立文档
- [ ] 每个模块形式验证覆盖范围登记
- [ ] 证明深度/约束假设显式记录
- [ ] 所有 assume 保持最小化，避免自欺
---
## 6. Lint / CDC / RDC / 静态检查
### 6.1 Lint
- [x] 有基础 lint 意识
- [ ] 建立固定 lint 工具与版本
- [ ] 建立 lint clean 标准
- [ ] 所有 waiver 有书面理由
- [ ] 区分：
  - [ ] 必须修
  - [ ] 可 waiver
  - [ ] 风格项
### 6.2 CDC
- [ ] **[重点缺口] 完整 CDC signoff 尚未建立**
- [ ] 明确所有时钟域：
  - [ ] `clk_core`
  - [ ] `clk_io`
  - [ ] `clk_dram`
  - [ ] 真实板级 PHY 时钟域
- [ ] 列出全部跨域路径
- [ ] 每条路径有唯一同步策略
- [ ] CDC 工具报告全量审查
- [ ] 所有跨域 reset 和跨域中断明确处理
### 6.3 RDC
- [ ] **[重点缺口] RDC 基本未系统化**
- [ ] 明确所有 reset domain
- [ ] 异步复位释放顺序定义
- [ ] reset 去毛刺/同步策略定义
- [ ] reset crossing 报告闭环
---
## 7. 覆盖率
### 7.1 功能覆盖
- [ ] **[重点缺口] 尚未建立**
- [ ] ISA opcode 覆盖
- [ ] stall type 覆盖
- [ ] DMA direction/baseSel/长度区间覆盖
- [ ] 中断源覆盖
- [ ] 错误位覆盖
- [ ] 外设寄存器访问覆盖
- [ ] 边界条件覆盖
### 7.2 代码覆盖
- [ ] 行覆盖
- [ ] 分支覆盖
- [ ] toggle 覆盖
- [ ] FSM 状态覆盖
- [ ] 对未覆盖区域做理由归档
---
## 8. SoC 级验证
### 8.1 SoC 功能路径
- [ ] RISC-V 启动
- [ ] MMIO 访问所有外设
- [ ] 加载微程序到 PLLU
- [ ] PLLU 启停/错误/调试
- [ ] DMA 搬运 DRAM/L2/L1
- [ ] L2 直接访问路径
- [ ] 中断触发与服务
- [ ] Watchdog 行为
- [ ] Timer 行为
- [ ] Debug bridge 行为
### 8.2 长程序/真实 workload
- [ ] **[重点缺口] 完整 SoC 长 workload 验证不足**
- [ ] 跑最小可用推理 workload
- [ ] 跑多层微程序循环
- [ ] 长时间稳定性测试
- [ ] 多 token 连续执行
- [ ] 异常恢复场景
- [ ] 背压/拥塞场景
### 8.3 固件联调
- [ ] Boot ROM / bootloader 方案明确
- [ ] 固件下载路径明确
- [ ] 固件初始化时序明确
- [ ] 错误上报/日志路径明确
- [ ] 超时处理策略明确
---
## 9. FPGA 原型验证
### 9.1 FPGA 平台规划
- [x] 已有目标：`AXU15EG`
- [ ] 板级外设映射表
- [ ] 时钟/复位/约束文件
- [ ] DDR4 IP 集成方案
- [ ] UART/ETH/LED/Button 联调方案
- [ ] bitstream 下载/回归流程
### 9.2 板级集成
- [ ] **[重点缺口] FPGA 板级 top / wrapper 未完成**
- [ ] `PlluFpgaTop` 定义
- [ ] `xdc`/时钟约束
- [ ] DDR4 MIG 或等效 IP 接入
- [ ] 板载 UART 接入
- [ ] 板载 GPIO/LED/按键接入
- [ ] 板载 ETH 接入
- [ ] SD/Flash 走 PL 还是 PS 的最终决策
### 9.3 当前最关键板级缺项
- [x] ~~GbE 当前仍是 stub~~ → SocCore 暴露 AxiLite 预留接口，上板时接真实 IP
- [x] ~~SD 当前仍是 stub~~ → SdController 已连接到 MMIO+物理端口
- [x] ~~SPI Flash 当前仍是 stub~~ → SpiFlashCtrl 已连接到 MMIO+物理端口
- [ ] **[重点缺口] 真实 DDR4 适配尚未完成**
- [ ] **[重点缺口] 外设时钟域隔离和 CDC 未按真实板级闭环**
### 9.4 FPGA 验证内容
- [ ] 烧写 bitstream 成功
- [ ] 串口日志正常
- [ ] RISC-V 启动正常
- [ ] MMIO 可达
- [ ] 单 PLLU 工作
- [ ] 多 PLLU 工作
- [ ] DMA + L2 + DRAM 路径跑通
- [ ] 真实 workload 输出符合预期
- [ ] 长时间运行稳定
- [ ] 时序闭合并保留余量
---
## 10. 可综合实现与门级验证
### 10.1 逻辑综合
- [ ] 固定综合工具和版本
- [ ] 关键约束文件收敛
- [ ] 综合 QoR 基线建立
- [ ] 面积/时序/功耗初估记录
### 10.2 网表验证
- [ ] **[重点缺口] 尚未建立**
- [ ] RTL vs 综合后网表等价性检查（LEC）
- [ ] 综合后门级仿真
- [ ] 带 SDF 门级仿真
- [ ] 关键启动序列门级验证
- [ ] X-prop / reset 初始化问题检查
---
## 11. DFT / 可测试性
### 11.1 DFT 规划
- [ ] **[重点缺口] 基本未开始**
- [ ] Scan 策略
- [ ] MBIST 策略
- [ ] JTAG / TAP 规划
- [ ] boundary scan 需求
- [ ] debug/测试模式隔离
### 11.2 存储测试
- [ ] L1 SRAM MBIST
- [ ] L2 SRAM MBIST
- [ ] RISC-V SRAM MBIST
- [ ] repair/冗余策略（如需要）
### 11.3 DFT 验证
- [ ] scan 插入后等价性检查
- [ ] scan pattern 可达性验证
- [ ] test mode reset/clock 策略验证
---
## 12. ASIC 顶层集成
### 12.1 Asic Top 分层
- [x] ~~分层尚未定义~~ → 三层架构已建立
- [x] `PlluSocCore` — 已完成
- [ ] `PlluAsicTop` — 注释占位，待实现
- [ ] pad ring
- [ ] PLL / clock mux / reset tree
- [ ] 外部 PHY/宏集成
### 12.2 宏/IP 集成
- [ ] SRAM compiler 宏替换方案
- [ ] PLL 宏接入
- [ ] DDR PHY / controller 方案
- [ ] GbE PHY/MAC 边界方案
- [ ] SD / SPI / UART pad 方案
- [ ] JTAG / DFT IO 方案
- [ ] 温度/传感器/OTP/efuse 需求确认
### 12.3 ESD 保护策略
- [ ] ESD 保护方案选择（diode/SCR/rail clamp，按 IO 标准分别确认）
- [ ] CDM/HBM 目标等级定义
- [ ] ESD 电流路径分析（特别是 LPDDR5 高速 IO）
- [ ] Latch-up 防护策略

### 12.4 IP 集成验证
- [ ] SRAM compiler 宏功能验证（timing model、power model）
- [ ] PLL 锁定行为验证（lock time、jitter、失锁检测）
- [ ] DDR PHY 训练序列验证
- [ ] 第三方 IP integration checklist（errata 确认、配置参数审查）
- [ ] IP 与顶层 CDC 边界正确性

### 12.5 封装验证（FCBGA-400）
- [ ] Bonding diagram / bump map 审查
- [ ] Substrate 设计（电源/地平面完整性）
- [ ] Package-level 寄生参数提取与时序 derating
- [ ] 封装热阻 theta-JA/theta-JC 验证（5.8W 下结温估算）
- [ ] Package-board co-simulation

### 12.6 物理可实现性前置检查
- [ ] 宏块数量与布局可行性
- [ ] 时钟树可行性
- [ ] IO 数量与封装匹配
- [ ] 电源域/电压域定义
- [ ] pad 电平标准定义
---
## 13. 后端实现与物理 signoff
### 13.1 Floorplan / PnR
- [ ] 宏块 floorplan
- [ ] 时钟树规划
- [ ] 拥塞评估
- [ ] ECO 策略
### 13.2 时序 signoff
- [ ] **[重点缺口] 尚未开始**
- [ ] MMMC 约束
- [ ] setup/hold 全角收敛
- [ ] false path / multicycle path 审查
- [ ] CDC 异步路径约束正确
- [ ] IO timing 约束正确
- [ ] PVT corner 定义表（TT/SS/FF/SF/FS × 温度 × 电压，28nm 至少 5-7 个 signoff corner）
- [ ] 低温/高温启动验证
- [ ] Voltage droop / dynamic voltage 场景
### 13.3 电源完整性
- [ ] **[重点缺口] 尚未开始**
- [ ] 功耗估算
- [ ] IR drop
- [ ] EM
- [ ] 热分析
- [ ] 峰值工作负载电源完整性评估
- [ ] Decoupling capacitor 规划（on-die + package + board 三级）
- [ ] Rush/inrush current 分析（64 PLLU 同时启动场景）
- [ ] POR 电路设计验证
- [ ] 电源域上电/掉电排序验证（3.3V→1.8V→1.1V→0.9V）
- [ ] 多电压域 level shifter 策略
### 13.4 可靠性
- [ ] HTOL（High Temperature Operating Life）测试计划
- [ ] NBTI/PBTI 老化分析
- [ ] EM 寿命计算规则确认
### 13.5 物理 signoff
- [ ] **[重点缺口] 尚未开始**
- [ ] DRC
- [ ] LVS
- [ ] ERC
- [ ] antenna
- [ ] filler / metal fill
- [ ] ESD 规则检查
---
## 14. 软件、启动链路与系统验证
### 14.1 启动链路
- [ ] **[重点缺口] 真实链路未闭环**
- [ ] Boot ROM 方案
- [ ] SPI Flash / SD / UART / 网口加载路径
- [ ] 固件升级方式
- [ ] 故障恢复方式
- [ ] 安全启动需求（如有）
### 14.2 驱动与运行时
- [ ] Host runtime 协议稳定
- [ ] 固件 MMIO 驱动层稳定
- [ ] 异常上报路径稳定
- [ ] 性能计数器读取与解释正确
- [ ] 版本兼容策略明确
### 14.3 系统级 E2E
- [ ] 模型加载
- [ ] 微程序加载
- [ ] token 推理
- [ ] 长序列推理
- [ ] 错误场景回退
- [ ] 断电/复位恢复场景
---
## 15. 文档、配置管理与可复现性
### 15.1 文档
- [x] 规格文档存在
- [ ] 流片前签核文档目录结构建立
- [ ] 顶层接口文档
- [ ] 时钟/复位文档
- [ ] CDC/RDC 设计约束文档
- [ ] DFT 方案文档
- [ ] 板级 bring-up 文档
- [ ] 回片 bring-up 文档
### 15.2 配置管理
- [ ] RTL freeze 标签
- [ ] 验证环境 freeze 标签
- [ ] 约束文件 freeze 标签
- [ ] 流片前 release checklist
- [ ] 第三方 IP 版本锁定
- [ ] EDA 工具版本锁定
### 15.3 可复现性
- [ ] 一键回归入口
- [ ] 一键生成 FPGA bitstream
- [ ] 一键导出综合报告
- [ ] 一键整理验证证据
---
## 16. 流片前最终 signoff 清单
### 16.1 前端 signoff
- [ ] 规格冻结签字
- [ ] RTL freeze
- [ ] 回归全绿
- [ ] 形式验证通过
- [ ] Lint clean / waiver 审核完成
- [ ] CDC/RDC signoff
- [ ] 覆盖率达到标准
- [ ] FPGA 原型通过关键 workload
### 16.2 后端 signoff
- [ ] 网表等价通过
- [ ] STA signoff
- [ ] DFT signoff
- [ ] 功耗 signoff
- [ ] 物理 signoff
- [ ] GDS review 通过
### 16.3 量产/回片准备
- [ ] bring-up 手册
- [ ] 测试程序
- [ ] 量产测试向量
- [ ] 板卡/探针/供电/时钟准备
- [ ] 风险回滚方案
---
## 17. 对 PLLU-T1 当前最优先缺口
> 以下是当前最该优先推进的环节，优先级高于新增功能。
1. [ ] **完成 FPGA PlluFpgaTop 实现**（当前仅有注释占位文件）
2. [ ] **完成 DDR4 真实接入方案**
3. [ ] **修复 RISC-V DRAM 访问 stub**（当前读返回 0/写丢弃，启动链路断裂）
4. [ ] **建立完整 SoC 级长 workload 回归**
5. [ ] **建立覆盖率体系**
6. [ ] **建立完整 CDC/RDC signoff 流程**
7. [ ] **做综合后网表验证 / LEC / 门级仿真**
8. [ ] **启动 DFT 规划（至少 scan/MBIST/JTAG 方案）**
9. [ ] **开始 ASIC 顶层和物理实现约束前置定义**
10. [ ] **电源完整性规划**（4 电压域 + 5.8W + 64 PLLU 同时启动的 decap/inrush/POR）
### 已关闭缺口
- [x] ~~把 `GbE / SD / SPI` 从 stub 变成真实可接入方案~~ → SocCore 层已完成
- [x] ~~明确 `PlluSocCore / PlluFpgaTop / PlluAsicTop` 分层~~ → 已完成
---
## 18. 非 blocker 但建议尽早规划的事项
- [ ] 功耗建模与热点分析
- [ ] 错误注入测试框架
- [ ] 性能基准与回归趋势图
- [ ] 多板/多芯片扩展路径预研
- [ ] 安全/调试权限策略（若产品化）
- [ ] 量产测试可观测性规划
---
## 19. 退出标准
### 可进入 FPGA Phase 2 的最低标准
- [ ] 关键模块 RTL/cocotb/BMC 全绿
- [ ] 板级 top 存在且可综合
- [ ] UART + DDR4 + 单 PLLU 跑通
- [ ] 基础 SoC 启动成功
### 可进入“准流片”阶段的最低标准
- [ ] 8 PLLU FPGA 原型 workload 跑通
- [ ] SoC 级长回归稳定
- [ ] CDC/RDC/lint/覆盖率闭环
- [ ] 网表等价和门级验证闭环
- [ ] ASIC top + DFT + 后端输入完整
### 可 tapeout 的最低标准
- [ ] 前端 signoff 完成
- [ ] 后端 signoff 完成
- [ ] 流片评审通过
- [ ] 回片 bring-up 预案就绪