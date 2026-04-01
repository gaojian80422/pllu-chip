# PLLU-T1 验证加固 + 编译器完善路线图

> 长期路线图：从当前状态到 FPGA 原型前，覆盖验证基础设施（B1-B5）全部 + 编译器功能补全/更多模型（C1/C4）。
> B 优先 C 穿插，采用基础设施先行、逐层叠加策略。

## 当前状态

- 2855 sim+compiler 测试通过
- 362 RTL cocotb 测试通过（11 轮，45 模块全覆盖）
- Fused Attention (Online Softmax) 支持任意长度序列
- E2E: Qwen2.5-0.5B-Instruct CPU vs PLLU 完全一致
- 仿真器性能 15.8x 加速，~24s/token
- 编译器 MLIR 前端 + lowering pipeline 基本完成

## 路线图概览

```
Phase 1: 回归基础设施 + 覆盖率框架 (B5 + B2)
    ↓
Phase 2: 随机验证体系 (B1)
    ↓
Phase 3: 编译器功能补全 + 更多模型 (C4 + C1)
    ↓
Phase 4: 形式验证扩展 (B4)
    ↓
Phase 5: CDC/RDC Signoff (B3)
    ↓
Phase 6: 收敛与 FPGA 前验证闭环
```

---

## Phase 1：回归基础设施 + 覆盖率框架（B5 + B2）

### 目标

为后续所有验证工作建立度量和运行基础。

### 现有基础

项目已有以下基础设施，本 Phase 在此基础上扩展和系统化：
- `scripts/run_regression.sh`：已有回归入口脚本
- `conftest.py` 中已有 `CoverageCollector` 类、`CoverageTargets` 定义、`rng` fixture（带种子控制和复现）
- 已有 `smoke` 和 `nightly` pytest marker 在部分测试中使用

### 1a. 回归体系（B5）

**分层标签系统**：系统化已有标签，补齐缺失标签，统一到全部测试。

| 标签 | 范围 | 运行时机 | 预期耗时 |
|------|------|---------|---------|
| `smoke` | 核心功能快速冒烟（~200 测试） | 每次提交前 | <2 min |
| `nightly` | 全量 sim + compiler + cocotb | 每日 | ~30 min |
| `long-run` | E2E 推理 + 长序列 + 压力测试 | 每周/里程碑 | 数小时 |
| `pre-release` | 全量 + 随机种子矩阵 + 覆盖率收集 | 发版前 | 半天+ |

**实现方式**：
- pytest marker（`@pytest.mark.smoke` 等），cocotb 测试同理
- 入口脚本 `scripts/run_regression.py`，支持 `--level smoke/nightly/long-run/pre-release`
- 失败自动收集：pytest 插件收集失败用例的日志、随机种子、波形路径，输出到 `regression_results/`
- 回归摘要报告：每次运行生成 JSON + 文本摘要（通过/失败/跳过/耗时/覆盖率）

### 1b. 覆盖率框架（B2）

**功能覆盖**（Python coverage model）：
- 定义覆盖点类（`CoverPoint` / `CoverCross`），可在测试中采样
- 核心覆盖组：ISA opcode × 操作数类型、DMA 方向/长度/对齐区间、stall 类型、中断源、错误位、外设寄存器访问
- 覆盖率数据库：每次运行合并到统一 `.coverage_db/`，支持跨多次运行累计
- 覆盖率报告生成：按模块/覆盖组输出命中率

**代码覆盖**（RTL 侧）：
- Verilator `--coverage` 编译选项，收集行/分支/toggle 覆盖
- cocotb 测试运行后自动合并覆盖率数据
- 覆盖率门限：初始不设硬门槛，先建立基线，后续逐步收紧

### 退出标准

- 回归脚本可一键运行 4 级回归
- 失败用例自动收集可工作
- 功能覆盖框架就绪，至少 ISA opcode 覆盖组可采样
- RTL 代码覆盖可收集和报告

---

## Phase 2：随机验证体系（B1）

### 目标

基于 Phase 1 的回归框架和覆盖率体系，建立系统化的随机测试生成与运行能力。

### 现有基础

项目已有 7 个随机测试文件：
- `test_isa_random.py`、`test_dma_random.py`、`test_l2_random.py`、`test_vec_random.py`、`test_lut_random.py`、`test_barrier_random.py`、`test_mac_random.py`
- `conftest.py` 中 `rng` fixture 已支持种子控制和复现

本 Phase 将这些测试升级为约束随机框架，增加覆盖率驱动和更多测试域。

### 2a. 随机验证框架

**约束随机引擎**（Python 实现，扩展现有 `rng` fixture）：
- `RandomGen` 基类：支持约束定义、权重分布、种子控制、可复现
- 每个生成器产出可序列化的测试激励（JSON/binary），可脱离生成器独立回放
- 与 Phase 1 覆盖率框架集成：运行时采样覆盖点，覆盖率驱动自动调整权重（coverage-driven random）

### 2b. 核心随机测试域

| 域 | 随机化维度 | 覆盖目标 |
|----|-----------|---------|
| **ISA 指令流** | opcode × 操作数 × 寄存器 × 立即数、合法/非法序列、循环嵌套深度 | 44 条指令全覆盖，边界立即数，非法 opcode 行为 |
| **DMA** | 长度(1~max) × 对齐(0/4/8/16) × 方向(L1↔L2/L2↔DRAM) × 并发数 | 长度区间、对齐组合、背压场景 |
| **Barrier/消息** | mask 模式 × PLLU 数量 × 消息大小 × 发送时序 | 竞争条件、超时、部分 mask |
| **AXI/MMIO** | 随机握手延迟(0~N cycle) × burst 类型 × 地址范围 | 协议合规、背压容忍、超时 |
| **L2 仲裁** | 并发请求数 × 地址冲突率 × 请求类型混合 | 冲突仲裁、公平性、无饥饿 |
| **异常注入** | ECC 错误 × 看门狗超时 × 非法访问 × 温度告警 | 错误检测、错误上报、恢复路径 |

### 2c. 运行模式

- **快速随机**：固定 100 轮 × 短序列，标记为 `nightly`，每次回归自动跑
- **深度随机**：1000+ 轮 × 长序列，标记为 `long-run`，覆盖率驱动迭代
- **定向随机**：针对特定模块的集中随机，用于新功能验证或 bug 复现域探索

### 2d. 与覆盖率闭环

- 每轮随机运行后合并覆盖率数据
- 覆盖率报告标出未命中的覆盖点 → 反馈调整随机权重或补充定向测试
- 目标：ISA opcode 100%、DMA 维度组合 >90%、中断/错误位 100%

### 退出标准

- 6 个随机测试域全部有生成器且可运行
- 快速随机纳入 nightly 回归
- 深度随机累计运行 10000+ 轮，覆盖率达到目标阈值（发现的 bug 数量作为附带指标记录，不作为硬性门槛）
- 覆盖率与随机生成器形成闭环

---

## Phase 3：编译器功能补全 + 更多模型（C4 + C1）

### 目标

补齐编译器缺失的算子和边界处理，扩展模型支持范围，为后续验证提供更丰富的真实 workload。

### 3a. 编译器功能补全（C4）

**算子补齐审计**：
- 对照 ONNX opset 23+ 的 36 个 LLM 算子清单，逐一确认编译器覆盖状态
- 识别缺失/部分实现的算子，按模型依赖优先级排序

**预计需补齐的方向**（具体待审计确认）：
- 量化相关：动态量化、混合精度路径的完整处理
- 控制流：更复杂的条件分支、动态形状处理
- 边界情况：极端维度（M/K/N=1）、非对齐 tile、溢出保护
- 错误处理：编译期可诊断的错误给出清晰报告，不 silent fail

**lowering pipeline 健壮性**：
- 对现有 pass 补充边界输入测试（零维、超大维、符号维度边界）
- DMA insertion 对非标准 layout 的处理
- 寄存器分配在压力场景下的溢出处理

### 3b. 更多模型支持（C1）

**扩展策略**：按架构差异递增，每个模型走完整 E2E 验证。

| 优先级 | 模型 | 选择理由 | 关键差异点 |
|--------|------|---------|-----------|
| 1 | Llama-3.2-1B | 最主流架构，GQA，RoPE 变体 | GQA head 比例不同、RoPE theta 不同 |
| 2 | Gemma-2-2B | Sliding window attention + logit soft-capping | 新 attention 变体 |
| 3 | Mistral-7B（仅编译验证） | 更大规模，多 PLLU 调度压力 | 滑动窗口、规模扩展 |
| 4 | 多模态 ViT 前端 | 零硬件改动支持 | Patch Embedding = MatMul，验证模板复用 |

**每个模型的验证流程**：
1. ONNX 导出 → 编译器前端 ingest → 检查算子覆盖
2. 编译到 .pllu 微程序 → 仿真器运行
3. CPU 参考输出 vs PLLU 输出对比，余弦相似度 > 0.99
4. 发现的缺失算子/边界问题反馈到 C4 补齐

### 3c. 与验证的协同

- 新模型产生的微程序作为 Phase 2 随机验证的真实 workload seed
- 编译器新功能的 lowering 输出纳入 Phase 1 回归体系
- 新算子对应的 RTL 路径纳入覆盖率采样

### 退出标准

- 算子审计完成，缺失算子补齐或有明确的 not-needed 理由
- Llama-3.2-1B E2E 对比通过（余弦相似度 > 0.99）
- 至少 2 个额外模型架构编译 + 仿真通过
- 编译器边界测试覆盖所有已知边界情况

---

## Phase 4：形式验证扩展（B4）

### 目标

从现有 BMC 基础扩展到系统化的属性集，覆盖安全性、活性、协议、数据完整性四类属性。

### 4a. 属性分类体系

| 类别 | 含义 | 示例 |
|------|------|------|
| **Safety** | "坏事永远不会发生" | L1 双缓冲半区隔离恒成立、PC 不越界 |
| **Liveness** | "好事最终会发生" | stall 终将释放、DMA 请求终将完成 |
| **Protocol** | 接口协议合规 | AXI handshake 完整、MMIO 响应不悬挂 |
| **Data Integrity** | 数据路径正确 | DMA 搬运不丢不重、MAC 累加不溢出截断 |

### 4b. 按模块的属性清单

**Sequencer（高优先级）**：
- Safety：PC ∈ [0, IRAM_SIZE)、loop stack depth ∈ [0, MAX_DEPTH]、非法 opcode 触发 trap
- Liveness：stall 状态在有限周期内释放（需定义 bound）
- Data Integrity：寄存器写入值与指令语义一致

**DMA Controller（高优先级）**：
- Safety：队列不溢出/不下溢、不产生越界地址
- Liveness：每个请求在有限周期内产生完成脉冲
- Protocol：AXI burst 长度/大小/地址对齐合规
- Data Integrity：请求不丢失，完成与请求一一对应

**L1/L2 SRAM（高优先级）**：
- Safety：同一周期不产生非法双写、双缓冲 `addr[15] XOR active_buf` 隔离恒成立
- Liveness：仲裁无永久饥饿
- Data Integrity：写入值 == 读出值（无 corruption）

**Barrier（中优先级）**：
- Safety：mask 生效正确——未参与的 PLLU 不被阻塞
- Liveness：timeout 在配置周期数内触发

**MMIO/AXI 互联（中优先级）**：
- Protocol：handshake 完整（valid/ready 不悬挂）、地址解码无重叠/无死区
- Safety：非法地址访问返回错误响应而非挂死

**ReduceUnit（中优先级）**：
- Data Integrity：SUM/PREFIX_SUM 结果在 FP16 精度范围内正确（注意：当前使用简化 FP16 加法，不处理 subnormal/inf/nan）
- Safety：CUSTOM 操作码（opcode 110）触发明确的错误/忽略行为，不产生未定义状态

**CDC 同步模块（中优先级）**：
- Safety：pulse synchronizer 不丢脉冲（在最小间隔约束下）
- Data Integrity：async FIFO 不溢出/不下溢，读出顺序 == 写入顺序

### 4c. 验证方法与工具

- 工具：SymbiYosys（已有基础），SMT solver（z3/boolector）
- BMC 深度策略：安全属性先 BMC 20-50 周期，关键属性尝试无界归纳证明（induction）
- Liveness 属性深度需根据具体属性的理论上界设定（如 DMA 完成可能需要数百周期），不统一使用固定深度
- 对无法在合理深度内 BMC 证明的 liveness 属性，采用 k-induction 或标注为仿真覆盖项
- 所有 `assume` 约束最小化并文档化，避免过度约束导致假通过
- 属性文件组织：`formal/properties/<module>_props.sv`，与 RTL 解耦

### 4d. 属性管理

- 每个模块一个属性登记表：属性名、类别、证明方法、深度、状态（proven/bounded/failed/TODO）
- 汇总到 `formal/coverage_matrix.md`
- 纳入 `pre-release` 回归级别

### 退出标准

- 高优先级模块（Sequencer/DMA/L1/L2）全部 safety + protocol 属性 proven
- liveness 属性至少 bounded proof（BMC 深度根据属性理论上界设定），无法 BMC 的有替代验证方案
- 属性登记表覆盖所有列出的模块
- 所有 assume 有书面合理性说明

---

## Phase 5：CDC/RDC Signoff（B3）

### 目标

梳理全部跨时钟域/跨复位域路径，建立工具化检查流程，达到 FPGA 前的 signoff 标准。

### 5a. 时钟域梳理

当前设计的时钟域：

| 时钟域 | 频率 | 覆盖模块 |
|--------|------|---------|
| `clk_core` | 500MHz | PLLU×64、L2、Sequencer、MAC、VEC、DMA、Barrier |
| `clk_io` | 125MHz | UART、SPI、GPIO、GbE AxiLite |
| `clk_dram` | 待定（DDR PHY） | DRAM controller、L2↔DRAM 桥 |
| `clk_jtag` | 外部 TCK | JTAG/Debug（如有） |

第一步：遍历 RTL，生成完整的时钟域→模块映射表，标注每个模块所属域。

### 5b. 跨域路径清单

对每条跨域路径建立记录：

| 源域 | 目标域 | 信号/总线 | 同步策略 | 验证状态 |
|------|--------|----------|---------|---------|
| clk_core | clk_io | UART MMIO | AxiCdcBridge (async FIFO) | TODO |
| clk_core | clk_dram | DMA→DRAM 请求 | async FIFO | TODO |
| clk_io | clk_core | 中断信号 | 2-FF synchronizer | TODO |
| ... | ... | ... | ... | ... |

hardware_spec.md 已定义 4 种标准同步模块：
- 2-FF synchronizer（单 bit 电平）
- Pulse synchronizer（单 bit 脉冲）
- Handshake synchronizer（多 bit 控制）
- Async FIFO（数据通道）

原则：每条跨域路径必须使用且仅使用这 4 种之一，不允许裸跨域。

### 5c. CDC 检查工具链（分层策略）

**L1: SpinalHDL 编译期检查**：
- 利用 SpinalHDL 内置 `crossClockDomain` 标签系统（RTL 中已在使用）
- 编译期即可检测未标注的跨域信号

**L2: Verilator lint**：
- `--lint-only -Wall` 对生成的 Verilog 做基础静态检查
- 能力有限，作为快速冒烟

**L3: 自定义 CDC 扫描脚本**：
- 扫描生成的 Verilog，检测未经同步模块的跨域信号
- 规则检查：
  - 无裸多 bit 信号跨域（必须走 handshake 或 async FIFO）
  - 无组合逻辑直接驱动的跨域路径
  - 同步模块输入端无 glitch 源（扇入不含组合逻辑）
  - reset 释放经过目标域同步

**L4: 商业工具评估**：
- 如 L1-L3 不足以建立信心，评估商业 CDC 工具（如 Spyglass CDC）
- 决策截止时间：不晚于 Phase 5 中期

### 5d. RDC（跨复位域）

| 复位域 | 类型 | 覆盖范围 |
|--------|------|---------|
| `rst_core` | 异步断言/同步释放 | PLLU、L2、DMA |
| `rst_io` | 异步断言/同步释放 | 外设 |
| `rst_dram` | 随 DDR PHY | DRAM 控制器 |
| `por` | 全局上电复位 | 全芯片 |

**关键检查**：
- 复位释放顺序：`por` → `rst_core` → `rst_io`（核心先就绪，再开放外设）
- 每个异步复位都经过目标时钟域的 reset synchronizer（2-FF）
- 跨复位域信号在源域复位期间的行为明确定义（不产生毛刺/伪请求）

### 5e. Lint Clean

pre-tapeout checklist §6.1 要求建立 lint clean 标准，与 CDC/RDC 一并在本 Phase 完成：
- 工具：Verilator `--lint-only -Wall` 作为基础 lint
- 建立 lint clean 标准：区分必须修/可 waiver/风格项
- 所有 waiver 有书面理由
- lint 检查纳入 nightly 回归

### 5f. Signoff 流程

1. 生成时钟域/复位域映射表
2. 枚举全部跨域路径，填入同步策略
3. 工具跑通全量检查，0 error
4. 所有 waiver 有书面理由
5. 报告存档到 `verification/cdc_rdc/`

### 退出标准

- 时钟域/复位域映射表完整
- 全部跨域路径有同步策略且经工具验证
- 0 unresolved CDC violation
- RDC 复位释放顺序经形式验证或仿真确认
- signoff 报告归档
- Lint clean（0 必须修项）

---

## Phase 6：收敛与 FPGA 前验证闭环

### 目标

将 Phase 1-5 的成果整合，确认达到 pre-tapeout-checklist §19 中"可进入 FPGA Phase 2 的最低标准"。

### 6a. 全量回归绿灯

- `pre-release` 级别回归全绿（sim + compiler + cocotb + 随机 + 形式）
- SoC 级长 workload 验证：多 token 连续执行、长时间稳定性测试、异常恢复场景（pre-tapeout checklist §8.2）
- 所有已知 fail 有 root cause 和修复或 waiver
- 回归结果存档，可追溯到具体 commit

### 6b. 覆盖率达标确认

| 覆盖域 | 门限 | 未达标处理 |
|--------|------|-----------|
| ISA opcode 功能覆盖 | 100% | 必须补测试 |
| DMA 维度组合 | >=90% | 分析未覆盖组合是否为不可达，不可达标注 waiver |
| 中断源/错误位 | 100% | 必须补测试 |
| RTL 行覆盖 | >=90% | 未覆盖区域逐一归档理由（FPGA 前阶段性目标，tapeout 前需更高） |
| RTL 分支覆盖 | >=85% | 同上 |

### 6c. 形式验证 + CDC/RDC 闭环

- Phase 4 属性登记表：高优先级模块全部 safety proven，无 open 项
- Phase 5 CDC/RDC 报告：0 unresolved violation
- 两者报告合并到 signoff 证据包

### 6d. 编译器 + 模型验证矩阵

| 模型 | 编译 | 仿真 | E2E 对比 | 状态 |
|------|------|------|---------|------|
| Qwen2.5-0.5B | OK | OK | 完全一致 | 已完成 |
| Qwen2.5-0.5B-Instruct | OK | OK | 完全一致 | 已完成 |
| Llama-3.2-1B | - | - | - | Phase 3 目标 |
| Gemma-2-2B | - | - | - | Phase 3 目标 |

退出标准：至少 3 个模型 E2E 对比通过（余弦相似度 > 0.99）

### 6e. Signoff 证据包

汇总到 `verification/signoff/` 目录：

```
verification/signoff/
  regression_report.json      # 全量回归结果
  coverage_report.html        # 功能 + 代码覆盖率
  formal_matrix.md            # 属性证明状态
  cdc_rdc_report.md           # CDC/RDC 检查结果
  model_validation_matrix.md  # 编译器 E2E 结果
  open_issues.md              # 遗留问题 + waiver 清单
```

### 6f. 与 FPGA 阶段的衔接

Phase 6 完成后，pre-tapeout-checklist §19 的 FPGA 前置条件状态：

| 条件 | 本路线图覆盖 |
|------|-------------|
| 关键模块 RTL/cocotb/BMC 全绿 | Phase 1-4 覆盖 |
| 板级 top 存在且可综合 | 不在本次范围（属于 FPGA 方向） |
| UART + DDR4 + 单 PLLU 跑通 | 不在本次范围 |
| 基础 SoC 启动成功 | 不在本次范围 |

本路线图聚焦验证 + 编译器，FPGA 板级集成未包含。完成本路线图后，验证基础设施就绪，可以安心推进 FPGA 集成。

---

## Phase 间依赖关系

```
Phase 1 (回归+覆盖率) ──→ Phase 2 (随机验证) ──→ Phase 6 (收敛)
                               ↑ (反馈增强)           ↑
Phase 3 (编译器) ──────────────┘─────────────────────┤
                                                      ↑
Phase 4 (形式验证) ──────────────────────────────────┤
                                                      ↑
Phase 5 (CDC/RDC + Lint) ───────────────────────────┘

Phase 1 是所有后续的前置。
Phase 3 产出的新模型微程序反馈增强 Phase 2 随机验证（非阻塞依赖）。
Phase 2/3/4/5 之间无强阻塞依赖，但按推荐顺序执行效果最佳。
Phase 6 汇总所有成果。
```
