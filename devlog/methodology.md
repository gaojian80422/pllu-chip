# 方法论洞见

## 形式验证含 SRAM 模块的策略

**问题**: 含 SpinalHDL `Mem` 的模块（即使 1KB）会导致 z3 SMT 模型膨胀，step 0 即超时。

**方案**: 分离控制逻辑和数据路径。为 grant 互斥、FSM 活性等纯控制断言，创建不含 Mem 的等价轻量 Verilog 包装器单独做 BMC。数据路径正确性通过 cocotb 对比 Python 黄金参考验证。

**适用**: L1Sram、DmaController 等含大存储的模块。

## SpinalHDL 形式验证生成

`GenerationFlags.formal { ... }` 在 SpinalHDL 1.12.0 + Scala App trait 下会 NPE。正确方式是 `SpinalConfig(...).includeFormal`，断言仍用 `GenerationFlags.formal { assert(...) }` 编写。形式验证模块必须包含 `assumeInitial(clockDomain.isResetActive)`。

## cocotb readSync 采样时序

SpinalHDL `mem.readSync(addr)` 在 posedge 采样地址。cocotb 中**同周期 FallingEdge** 数据即稳定可采样，不必等下一个 RisingEdge。测试不能假设 SRAM reset 后内容为零。

## 流水线延迟计数

N 级移位寄存器 + 1 级输入 latch = N+1 周期总延迟。BarrierTree 规格要求 6 周期，实现为 5 级 shift + 1 级 arrived latch。初版错用 6 级导致 7 周期，cocotb 精确时序测试发现并修正。

## sim/asic 双配置 Verilog 生成

cocotb 测试用 sim 配置（小存储/少 PLLU）避免仿真过慢。在 GenerateVerilog.scala 中同时生成 ASIC 和 sim 配置，sim 版用 `.setDefinitionName("XxxSim")` 区分模块名。cocotb TOPLEVEL 指向 sim 版。

## AxiLite4 手写vs工厂模式选择

AxiLite4SlaveFactory 适合固定地址寄存器映射（InterruptCtrl、GlobalCtrl等）。但对于全地址透传（PlluDebugBridge）或总线互联（AxiInterconnect），需手写AXI状态机。判断标准：地址空间是否静态可枚举。

## 黑盒IP行为模型

外部IP（LiteDRAM/LiteEth）在RTL阶段用Verilog行为模型替代。行为模型只需实现AXI协议握手+基本功能（内存读写/MMIO寄存器），放在`external/*/build/`目录。cocotb通过`VERILOG_SOURCES=`覆盖默认路径。

## VexRiscv集成：cpu.rework{}模式

VexRiscv plugin在build()阶段创建IO端口。总线转换（`iBus.toAxi4ReadOnly()`等）必须在`cpu.rework{}`块内执行，先`setAsDirectionLess()`解除原方向再转换。从父组件直接调用会触发HIERARCHY VIOLATION。中断端口（`externalInterruptArray`/`timerInterrupt`）保持原方向，从父组件通过plugin引用直接驱动。

## AXI4→AxiLite4降级策略

VexRiscv只能转为AXI4 full，但slave都是AxiLite4。用纯组合Axi4ToAxiLite4 adapter剥离id/burst/len等信号（0延迟）。关键：Axi4Config中将不需要的字段设为false（`useId=false, useBurst=false`等），使生成的Verilog极简。VexRiscv Simple plugins不发burst，降级安全。

## 总线仲裁器组合环路

VexRiscv内部`dBus.ready → pipeline hazard → iBus.cmd.valid`可与仲裁器的公平性逻辑形成组合环路。解决：在IBus AR通道加`m2sPipe()`寄存valid/payload，增加1拍取指延迟但打断环路。

## 形式验证中 past() 的 reset 守卫

SpinalHDL `past()` 内部寄存器不受reset控制。凡是 `past(io.xxx)` 的断言，需加 `!past(clockDomain.isResetActive)` 守卫，否则reset释放后第一周期会触发假失败。这是SpinalHDL形式验证的通用陷阱。

## 大规模SoC的子代理驱动开发

18个模块的SoC集成适合subagent-driven-development：每个模块派遣独立子代理实现+测试+提交，主代理只做协调和审查。关键经验：(1)前几个模块积累的API发现（reset信号名、factory API限制）需传递给后续子代理；(2)简单模块用haiku/sonnet，复杂集成模块（RiscvSubsystem）用opus；(3)spec审查可并行后台运行。

## 顶层集成的自底向上策略

Sub5（6个顶层模块）验证了自底向上集成的有效性：先PlluUnit（最复杂，13子模块连线）→再MeshInterconnect（最简单，纯连线）→PlluCluster→PlluTileTop。每层编译通过后再往上走，bug定位容易。关键经验：(1)骨架代码先跑通编译，精确信号连线在编译报错指引下迭代修正；(2)独立辅助模块（DmaRequestArbiter/MmioDecoder）可与主路径并行开发；(3)PlluTileTop（16子模块）仅靠编译驱动就能完成大部分连线工作。

## SpinalHDL嵌套Vec的赋值纪律

`Vec(Vec(...), N)` 的信号不能用"默认值+覆盖"模式（会触发ASSIGNMENT OVERLAP），必须确保每个信号恰好赋值一次。最佳做法：先遍历所有有效连接赋值，再单独处理边界/默认情况。这与标准`when/otherwise`模式不同。

## FeedbackMux组合环路打断

纯组合计算单元（VecAlu/ReduceUnit）的输出经FeedbackMux路由回自身输入会形成组合环。在mux输出端加RegNext（1拍延迟）打断。对Sequencer顺序执行模型无功能影响，但需在形式验证中考虑这1拍延迟。

## 位宽截断的隐式风险

SpinalHDL的`.resize(N)`对UInt是静默截断高位，不产生警告。在rrPtr溢出判断、地址比较等场景极易出错。最佳实践：溢出比较用`arbBits+1`位中间变量，或显式用`when(x >= U(max))`避免截断。

## BMC memory_map替代轻量包装器

Sub3方法论建议"为含Mem模块创建不含Mem的轻量包装器做BMC"。Sub5发现SymbiYosys的`memory_map`命令可直接在原始Verilog上将Mem映射为无约束任意值，配合`setundef -anyseq -undriven`，无需额外包装器。PlluUnit(含L1+IRAM+MsgFifo)从超时降到41秒PASS。推荐优先用`memory_map`，仅在需要精确约束Mem内容时才建包装器。

## cocotb层次路径预加载固件

顶层集成测试需要RISC-V固件但不想依赖交叉编译器时，可通过cocotb层次路径（如`dut.riscvSram_1.mem0`）直接写入SRAM。手写少量RISC-V机器码（`lui`/`sw`/`j`等3-4条指令）足以验证端到端数据通路。12个周期即可观察到GPIO/LED变化，仿真极快。

## 脉冲信号vs持续信号的锁存纪律

SpinalHDL的默认值+when覆盖模式下，Sequencer的config类输出（如routeVal、precVal）只在对应指令执行的1个周期有值，其余周期被默认值覆盖为0。如果下游模块需要持续的配置值，必须在集成层（PlluUnit）用寄存器锁存脉冲信号。判断标准：信号语义是"事件通知"（脉冲即可）还是"状态配置"（需要持续）。

## 代码评审驱动的质量闭环

在RTL模块实现+测试后，dispatch代码评审子代理可以发现编译和cocotb无法捕获的问题：ISA编码位偏移（C3）、寄存器未清零（C1）、数据路径语义错误（I1/I2）。建议在每个Sub完成后做一轮评审，而非等到最后。评审的ROI很高——本次评审9个修复中有3个是Critical级别。

## 全工程Simplify的Agent三路并行审查

三个Agent分别负责代码复用/代码质量/效率审查，对同一代码库并行扫描。优势：(1)各Agent聚焦自己的维度不遗漏，效率审查不会被质量问题分散注意力；(2)交叉验证——round-robin重复同时被复用和质量Agent发现；(3)总耗时约7分钟（最慢Agent决定），而非20分钟串行。经验：审查Agent应只做research，修复交给主线程统一做——避免三个Agent同时改文件冲突。

## 功能仿真与RTL的ISA同步纪律

L2_LOAD_V/L2_STORE_V在isa.py和RTL都已实现，但Python sequencer漏了。根因：新增ISA时只更新了isa.py的枚举和RTL的SeqDecode，忘了sequencer.py的_execute()。checklist应包括：isa.py枚举 → sequencer.py分支 → pllu.py回调 → RTL SeqDecode → cocotb测试。5个触点缺一不可。

## 热路径中避免numpy标量操作

numpy的array/frombuffer/view对批量数据有优势，但对单标量操作（寄存器读写、L1单词读写）开销反而比纯Python大：每次创建临时数组+类型转换。判断标准：操作的数据量 < 16字节时，纯Python int/bytes操作更快。批量操作（read_block/write_block）保留numpy。

## 批量问题修复的实现排序策略

多个问题都涉及同一核心文件（如 PlluSocCore.scala）时，按改动量递增排序实现：先改独立文件→再做小改动→最后大改动。每步全量回归。好处：(1)早期 commit 不被后续改动污染，git bisect 定位容易；(2)如果大改动失败，前几步的成果已经安全入库。本次 4 个问题排序：ReduceUnit(独立) → TempAlert(小改SoC) → DMA超时(中改SoC) → DRAM接入(大改SoC)。

## 设计文档+计划的多轮审查 ROI

写完 spec 和 plan 后，派遣审查子代理发现了 **15 个问题**（spec 7 + plan 8），其中 6 个是 Critical（会导致编译失败或运行时错误）。修复成本：几分钟文档编辑。如果这些问题留到实现阶段才发现，每个至少要 10-20 分钟调试。审查的 ROI 约 10x。

关键 Critical 举例：
- LiteDramBlackBox mapClockDomain double-drive（sbt 全量失败）
- UInt→Bits 类型不匹配（elaboration 失败）
- 基地址写解码位切片遗漏 0x28（静默功能丢失）
- cocotb 函数参数名错误（Python TypeError）

## 6 维度并行全仓库审查

6 个 Agent 各专注一个维度（计算RTL/控制RTL/存储SoC RTL/Python sim/测试覆盖/外设RTL）并行审查。发现 60+ 问题，其中 P0×4。优势：(1) 每个 Agent 上下文集中，审查深度远超单人全量扫描；(2) 总耗时约 5 分钟（最慢 Agent 决定），6 个 Agent 串行需 30+ 分钟；(3) 交叉验证——readSync 时序问题被 3 个不同 Agent（存储/SoC/控制）独立发现，确认是系统性问题而非孤立 bug。关键经验：为每个 Agent 提供硬件规格文档作为对照基准，并要求按 P0-P3 分级报告，便于后续按优先级分批修复。

## 单写端口 RegFile 的双寄存器写入

ARGMAX/ARGMIN 需要写两个寄存器（R[dst]=index, R[dst+1]=value），但 RegFile 只有单写端口。解决方案：延迟写+pipeline bubble。第一周期正常写回 R[dst]，同时锁存第二个值到 pending 寄存器并用 `flushNext` 插入 bubble；第二周期（bubble 期间）pending 触发写 R[dst+1]，不与任何指令冲突。这比增加双写端口（面积翻倍）或修改 ReduceUnit 接口（改动面大）成本低得多，且 ARGMAX 在推理中调用极低频。

## readSync 审查清单

全仓库审查发现 5 个模块有 readSync 1 周期延迟遗忘问题。建议新增 SpinalHDL 编码规范：凡使用 `readSync` 的模块，在 grant/done 信号设计时必须确认数据可用时机。检查清单：(1) grant 同周期是否捕获数据？如果是，需要 WAIT_DATA 状态；(2) done 信号是否在数据可用之前发出？如果是，需要延迟 1 拍。

## L1多端口数据路径的时隙利用

PlluUnit集成中，多个计算单元需要通过L1 SRAM读取不同数据。L1是单端口+8周期时隙调度，不同slot分配给不同请求者。关键技巧：
- MAC权重256-bit需要两个slot读取（slot 1读低128-bit，slot 2读高128-bit），用slotCounter区分并锁存拼接
- VecAlu的a_data来自反馈总线（上一计算单元输出），b_data来自L1 macRdData（MAC读端口），避免了需要两个L1读周期
- LUT range参数在SET_LUT时一次性从L1读取并锁存到寄存器，后续查表无需再访问L1
- 设计原则：配置数据锁存一次、流式数据用反馈总线或时隙复用

## 审查→验证→修复的三阶段误报过滤

全仓库审查V2中，审查agent发现44项问题，但经5个验证agent逐一读源码确认后排除8项误报（18%误报率）。关键模式：

**SpinalHDL语义误判**: 审查agent按Scala运行时语义判断，但SpinalHDL的switch/is生成硬件MUX（所有分支并行综合），不是Scala match/case的短路求值。C6(UartCtrl RX死代码)因此被误判。**对策**: RTL审查必须注明是基于SpinalHDL硬件语义还是Scala语义。

**多级保护机制**: 审查agent只看单一信号判断为bug，但追踪完整信号链后发现有其他保护机制。I14(Crossbar双接受)被wPendingSlave保护，I12(WAIT_DONE mask)被最后赋值语义保护。**对策**: 判断"是否有bug"必须追踪到最终硬件行为，不能在中间环节停止分析。

**TODO vs Bug**: C5(AsicTop DRAM stub)确实违反AXI协议，但注释明确标注TODO。**对策**: 审查报告应区分"未完成功能"和"已完成但有缺陷"。

**三阶段流程ROI**: 审查(5min)→验证(5min)→修复(30min) vs 直接修复44项(~2h)。验证阶段排除8项节省~30min修复时间，同时避免引入不必要的改动。

## 按严重性分批修复的递减风险策略

38项修复按P0→P1→P2→P3→Minor分3批实施，每批验收后再进下一批。优势:

1. **最高风险修复最先落地**: P0(DMA参数/dstRowBase)影响数据正确性，必须优先
2. **回归风险递减**: 第1批改核心逻辑（Sequencer/DMA/L2），第2批改配置/注释/删除，第3批改文档/测试组织——后批不太可能破坏前批
3. **可提前停止**: 如果时间不够，第1批完成已覆盖所有P0+P1，系统功能正确性有保障
4. **并行实施**: 同批内sim和RTL可并行派遣子代理（不同文件无冲突）

实测: 第1批10项(sim 3+RTL 7)并行完成, 第2+3批并行完成, 总计15 commits。

## FPGA前测试增强的分层验证策略

**策略**: 先修"假绿"（RTL有隐藏问题但定向测试通不出来）→再补"测不到"（随机验证找设计者没想到的场景）→最后建"度量体系"（覆盖率证明够了）。

**随机验证的约束策略**: 不用纯随机，用约束随机(constrained random)。ISA测试只生成合法opcode范围内的指令，DMA只生成16B对齐的合法地址。纯随机会浪费大量时间在被早期检查拦截的非法输入上。

**种子管理**: 用 `hashlib.sha256(test_node_id)` 而非 `hash()` 生成种子。Python的 `hash()` 受 `PYTHONHASHSEED` 影响不可复现。种子空间用 `% 2**32` 而非 `% 10000` 避免碰撞。

**worktree并行开发**: 多个独立测试文件（各创建新文件，不修改共享代码）可用 `isolation: worktree` 并行实施。完成后 `git checkout <branch> -- <file>` cherry-pick 回主分支。比串行快3-4倍。

**覆盖率的两个维度**: 功能覆盖（测了哪些场景，用 CoverageCollector 的 bin 计数）和代码覆盖（走过哪些代码路径，用 pytest-cov）。功能覆盖是"发现"工具，代码覆盖是"证明"工具，两者互补。

## CLZ分治法共享提取模式

当同一算法有简单版(V1: 32级when链)和优化版(V2: CLZ分治)共存时，正确做法是提取到共享库(Fp16Ops)而非删除简单版:
1. 共享库保证一处修改全局生效
2. V1/V2选择由配置参数控制，不影响功能
3. 如果优化版有bug，可通过配置回退到简单版（虽然面积差但功能正确）

## ParamTable 偏移变更的连锁反应

修改 ParamTableLayout 中的 KV_K_HEAD_OFFSET 等偏移 (如从 0xC4 → 0xC6) 看似只影响地址计算，实则有隐蔽连锁效应：
1. LOAD_L1 imm 值变化 (98 → 99)
2. 子程序体签名因 imm 差异变为"不一致" → 提取跳过
3. 程序从 1564 条膨胀到 7334 条，行为可能不等价

**教训**: 修改硬件布局常量前，检查它是否影响子程序提取的签名一致性。如果会，先修复子程序签名比较逻辑（忽略 imm 差异），再做布局变更。

## LUT L1 数据格式双端同步

sim `_on_set_lut` 升级 range 解析格式 (FP16→FP32) 时，必须同步更新推理驱动 `make_lut_l1_data` 的写入格式。两者是生产者-消费者关系，任何一端格式变更必须两端同步。

**检查清单**: L1 数据生产者 (run_inference.py, prepare_pllu_l1) ↔ L1 数据消费者 (sim/pllu.py, sim/sequencer.py)。

## 宽动态范围函数不要直接上线性 LUT

`rsqrt` 这类跨多个数量级的函数，即使输入范围“被覆盖”，也不能直接用单张线性 `x` 域 LUT（例如 `[1e-5, 100]`）。当运行时输入集中在小值段时，前几个 bin 会过宽，线性插值会严重失真。

更稳健的做法是先做**指数归一化**，把输入映射到窄 mantissa 域（如 FP16 的 `[1, 4)`），只对该域建 LUT，再把指数按函数规则补回。`reciprocal` 和 `rsqrt` 都适合这个模式。

## 子程序签名冲突的拆分策略

同一个子程序名（`sub.id`）下的多个区域，必须有**完全相同的指令签名**才能被提取。当不同调用路径（如 LayerNorm 的 mean 阶段 vs RMS 阶段）使用不同的 L1 布局但复用同一 `sub.id` 时，签名必然不匹配。

**修复原则**: 给不同布局的调用路径分配不同的 `sub.id`，而不是在提取 pass 里忽略 `imm` 差异——因为 `imm` 通常编码 L1 地址，错误合并会导致数据访问错位。

## E2E 二分法的四象限验证

调查 E2E 回归时，必须测试所有四种组合：

| | 旧运行时 | 新运行时 |
|---|---|---|
| **旧编译** | 基准 | 隔离运行时问题 |
| **新编译** | 隔离编译问题 | 当前状态 |

如果"旧编译+旧运行时"正确而其他组合失败，说明编译和运行时都有变化。不能只测对角线就下结论。

## 独立测试 vs 全 Pipeline 的差异

LayerNorm 独立测试 cos=0.99，但全 pipeline cos=-0.04。差异来源：
- 独立测试：手动设置 R5=0, 无 GEMMs, 无 attention, 无双缓冲交互
- 全 pipeline：init 序列、GEMM 后寄存器状态、DMA 双缓冲、子程序提取
  
**教训**: 单元测试通过不代表集成正确。对编译器 lowering 的改动，需要同时跑单元测试 + E2E 推理验证。建立 CI 级别的 E2E 回归测试（固定模型+固定输入→期望 token）是最有效的守门员。

## Spec 一致性自动化先行

深度验证第一步(Phase 0.5)是自动对比 spec 与 RTL/sim，投入最小收益最大。本次发现 Timer 时钟域矛盾和 TEMP_THRESHOLD 缺失——如果不先检查，后续数百个测试的 expected value 可能基于错误假设。脚本 `scripts/check_spec_consistency.py` 可持续回归运行。

## Python 参考模型补 RTL 测试盲区

sim 层没有 AXI/中断/外设模型时，创建 Python 参考模型（AxiInterconnect 地址解码、MmioDecoder 页选择、L1 时隙调度、L2 仲裁优先级）对标 RTL 逻辑。优势: (1) 模型代码即文档，比读 RTL 更易理解；(2) 可以做穷举测试（16 page 全覆盖、10K 周期公平性），RTL cocotb 太慢；(3) 模型与 RTL 不一致时，两边都可能有 bug，互相验证。

## Mutation testing 量化测试有效性

17 个突变体（MAC 符号翻转、VEC 操作码错映射、LUT 去 clamp、Reduce 错索引、Sequencer PC 不 wrap、DMA 错地址）全部被测试捕获。这证明测试不只是"跑过"，而是真正验证了行为正确性。建议每轮新增测试后跑 mutation testing 确认新测试的检测能力。

## 编译器约束提前暴露

LOAD_IMM 14-bit 有符号立即数无法编码 0x7E00（参数表高地址），需要 LOAD_IMM + SHL_R 两条指令。消息 length 4-bit 限制最大 240B 而非 256B。这些都是编译器微程序生成时必须知道的约束——深度验证阶段发现比编译器实现时踩坑要高效得多。

## 深度验证的并行 Agent 策略

13 个 Phase 共 ~85 个 Step，单线程执行需要数十小时。实际采用双 Agent 并行（按模块独立性分组），每 Phase 约 10-15 分钟完成。关键: (1) 计算单元(MAC/VEC/LUT/Reduce)和控制单元(Sequencer/ISA)完全独立，可并行；(2) 互联(Mesh/Barrier)和DMA完全独立，可并行；(3) 共享文件(conftest.py/pllu.py)不改动，只新增 *_extended.py 文件避免冲突。

## MLIR 编译器的文本 IR Pass 策略

MLIR Python bindings 在 Python 3.10 + Ubuntu 24.04 环境下不可用。务实选择: 所有 Pass 操作 IR 文本（正则解析+文本重组），通过 pybind11 自建的 `pllu_mlir_ext` 做 roundtrip 验证。性能不是瓶颈（IRAM 256 条指令级别），开发速度比 C++ pass 快 5-10x。后续可渐进替换为 C++ pass。

## 双缓冲 alias 的 probe 必须看对 logical half

像 `src2_future_half` 这类 lowering，并不是简单把数据写到计算侧 `slot=X`，后面也从同一个 logical slot 读回来；真正的读取点通常是 `_dma_visible_slot(X)`。如果 probe 只盯计算侧地址（例如 `0x1000`），很容易误判“副本没写进去”或“乘法读到了脏数据”。调试双缓冲 L1 时，必须先确认 **当前指令读的是 compute half 还是 DMA-visible half**，再决定读哪个 logical 地址。

## 深层防溢出不能靠全层固定 prescale

`RMSNorm` 深层 `x*x` 确实会因为 FP16 溢出而先炸，但把输入统一固定缩小（如 `/8`、`/16`、`/32`）会明显伤到本来已经对齐的早层精度。判断标准不是“warning 消失了没有”，而是“早层 `layer0/layer1` 是否仍保持高 cosine”。更稳妥的策略是：先看运行时幅值（最好是 `max(abs(x))`），只在高风险层启用 prescale；低幅值层保持原始高精度路径。

## Peephole 的固定点迭代与规则排序

优化规则有链式触发关系（常量折叠产生 2 的幂 → 触发 MUL→SHL 强度削减），需多轮迭代直到无变化。规则排序影响收敛速度: 先做"产生新信息"的规则（常量折叠），再做"消费信息"的规则（强度削减）。通常 2-3 轮收敛，上限 10 轮。

## 编译器 4 轮硬件约束审查的收益递减

4 轮子代理审查（硬件约束 → 微程序模板 → RTL差异 → 前端算法）产出 61 项约束。第 1 轮 31 项（核心），第 2 轮 18 项（RTL差异），第 3 轮 12 项（ISA编码），第 4 轮 12 项（前端算法）。第 4 轮的发现集中在编译器前端层面而非硬件约束，标志着硬件约束覆盖已充分。建议: 2-3 轮审查即可，第 4 轮仅在前端设计不明确时需要。

## Shim-First 增量迁移策略

大规模 API 迁移（7 个 Pass 从文本处理到 MLIR API）的安全路径：先建 shim 基础设施（Module↔text 转换器），让 Pipeline 内部以 Module 流转但旧 Pass 通过 shim 包装调用。然后逐个 Pass 添加 `_module` 变体并移除 shim。每步都产出可测试的工作 Pipeline。

关键原则：
- **分析 Pass 先行**: 只读 Pass（regalloc/verify）迁移零风险，复用全部旧逻辑，可快速验证 Module 基础设施
- **中间数据格式兼容**: 新函数构造与旧解析器相同格式的中间数据，旧分析函数直接复用无需修改
- **构建新 Module 而非就地修改**: 变换 Pass 遍历旧 Module 收集 op 列表→变换→构建新 Module，避免迭代器失效
- **旧函数保留不删**: 旧文本函数供现有测试继续使用，清理统一在最后一步

实测：7 个 Pass + Pipeline 迁移在 1 个会话内完成，18 个提交，每步 Pipeline 测试全绿。

## 环境验证先于实现的门控策略

MLIR Pass 重构依赖 mlir-wheels 与自定义 Dialect ABI 兼容。在写任何实现代码前，用 5 个验证测试确认环境可行（import、parse、属性读取、op 构建、ABI 共存）。Step 0 门控通过后才开始 Step 1 实现。如果门控失败，有明确的备选路径（从源码构建 LLVM）。这避免了"实现一半发现环境不行"的浪费。

## Python wrapper 类替代 C++ dialect extension 的务实选择

原设计用 `AddMLIRPython.cmake` 构建注册式 Python dialect（类型安全 op 类由 TableGen 生成）。实际发现纯 Python wrapper 类可提供等效接口:
- `NopOp.build()` 内部调用 `Operation.create("pllu_low.nop", ...)`
- `NopOp.isa(op)` 检查 `str(op.name) == "pllu_low.nop"`
- `LoadImmOp.dst(op)` 读 `IntegerAttr(op.attributes["dst"]).value`

零 C++ 编译依赖，42+20 个 op 全覆盖，测试 34/34 通过。代价是 op 在 IR 文本中必须用 generic assembly 格式（双引号包裹），但对编译器功能无影响。

## RTL V1→V2 升级时测试 harness 同步

MacArrayV2 从 V1 的单周期计算改为多周期流水线（LOAD_WEIGHT 8 cycles + 双缓冲），但测试 harness 未同步更新。导致 11/14 测试输出全零而长期未发现（3 个通过的测试用了宽松断言）。教训：RTL 接口变更时，检查清单应包括：(1) 测试 harness 的时序驱动是否匹配新 FSM；(2) 所有测试的断言是否足够严格——宽松断言会掩盖根本性问题。

## 跨 Python 版本统一的验证策略

将 sim + compiler + cocotb 从 Python 3.10 迁移到 3.12 统一 venv 前，必须三层全量验证：(1) pytest sim/test/ — 1359 pass；(2) pytest compiler/tests/pytest/ — 448 pass；(3) cocotb 双仿真器全量 — 348 pass。三层结果与 3.10 baseline 逐模块对比，确认零 regression 后才切换。批量 cocotb 脚本用 Python（非 bash）避免 zsh/bash 兼容问题。后续从 3.12 切到 3.11（torch-mlir 需要）同样流程，零 regression。

## torch-mlir 集成: 诊断先于修复

面对 Qwen 单层 19 个未匹配 op，正确做法是先**诊断分类**再修复，而非逐个猜测。一次诊断运行（打印所有未匹配 op 的 body_ops 特征）发现 19 个 op 分为 3 类：14 精度转换 + 3 预计算 + 2 一元运算。全部通过 passthrough 或简单 matcher 解决，无需复杂的注意力 pattern 识别。**未匹配 op 的数量不代表复杂度。**

## E2E 集成: 从"能跑"到"正确"的距离比想象中远

编译器产出的微程序能在仿真器中执行并 HALT，但输出正确需要:
1. 数据初始化（LUT 表、权重、寄存器）必须由推理驱动预加载
2. L1 slot 分配必须匹配硬件约束（32KB 双缓冲）
3. MAC 分块必须适配实际维度（k > L1 容量时需分块循环）

这三点都是**编译器代码生成**的职责，不应由推理驱动绕过。临时绕过可以验证全链路，但最终必须在 lowering pass 中正确生成。教训：先用 workaround 跑通全链路验证架构，再回头修编译器。

## E2E 权重路径调试先做 marker 验证

怀疑 DRAM 权重打包顺序或参数表偏移错误时，不要先跑整层 qwen。先构造一个“每个 tensor 用不同常数填充”的单层权重，验证 `_pack_pllu_dram_weights()` 打包后的第一个 tile 是否真的对应预期投影（如 `q_proj` 而不是 `down_proj`）。这个方法几百毫秒就能定位“导出顺序”和“运行时消费顺序”是否错位，再决定是否值得跑 1 分钟级别的 E2E 调试。

## 小参数布局优先放前缀，别放 packed layer 尾部

Qwen 每个 PLLU/每层的 packed 权重已经接近 16-bit offset 上限。把 `gamma` 这类小参数追加到 packed layer 尾部后，参数表里的 offset 会超过 `32767`，`LOAD_L1` 读进 16-bit 寄存器后变成负数，DMA 再按负偏移去 DRAM 取数，表面看像“打包错位”，本质上是**寄存器符号范围溢出**。经验：需要频繁随机访问、且体积很小的参数（`gamma`、未来的 bias slice 等），优先放在 per-PLLU packed layer 前缀；大矩阵再顺延放后面。验证时别只看 DRAM 原始字节，要单步到 **DMA-side L1 buffer** 确认真正搬到片上的是谁。

## 单层 wrapper trace 不能丢原始 model config

真实 HuggingFace 模型往往不会直接拿整模型去 trace，而是先包一层 `QwenLayerWrapper(decoder_layer, rotary_emb)` 这种单层 wrapper。这个 wrapper 如果不把外层 `model.config` 透传进去，importer 就拿不到 `num_heads / num_kv_heads / hidden_dim / num_pllus`，很多 matcher 不会报错，只会**静默退化**成默认路径。例如这次 `bias_add` 在单测里是 `896,64`，到真实 compile 路径却变成了 `896,1`。经验：凡是为了 trace 简化 forward 签名而新包一层 module，都要显式检查 `config` / 关键元数据有没有一起挂进去。

## `SET_LUT` 错地址不会崩，只会静默装载“假 LUT”

如果 `SET_LUT` 的源寄存器指到的是普通数据区（例如 `L1[0x0000]` 的输出缓冲），仿真器不会报错，只会把那里的前两个 FP16 当 `range_min/range_max`，继续把后面的 embedding/output 数据当 LUT table 读进去。由于这些值通常不是全零，也不会触发预加载 LUT fallback，于是表面现象像“rsqrt/exp 数学不对”，本质上其实是**LUT 地址错了**。经验：遇到 `LUT_EXEC` 输出明显不可能的值（如负 `rsqrt`）时，先单步看 `SET_LUT` 实际读取的是哪块 L1，而不是先怀疑 LUT 插值公式。

## 先用离线回放切分责任，再决定改哪一层

当多层网络里出现“layer2 以后越来越坏”的现象时，不要直接猜 attention、FFN、residual 哪个错。更稳的方法是：

1. 先抓 PLLU 的中间量，如 `pre_o`、`hidden_after_attn`、`normed2`
2. 把这些 PLLU 中间量喂回 CPU 对应的后续子层，离线重算后半段
3. 比较“离线重算结果”和“PLLU 实际结果”是否一致

判断规则：

- 若离线重算几乎完全复现 PLLU，说明**当前层之后的逻辑是对的**，根因在更上游
- 若离线重算无法复现 PLLU，说明问题就在当前子层本身

这次 TinyLlama raw prompt 的真正收口，就是靠这条方法把问题从 FFN gate/mul 一路前推回 `token0 / layer0` 的 RMSNorm 标量路径。

## 标量误差若近似全局同比例，优先怀疑 scalar path 而不是 vector path

遇到 hidden 已经偏、但 cosine 还不算太差时，先别急着怀疑某个 shard 或某个投影权重。更有效的是直接看：

- `pllu_value / cpu_value` 在大幅值维度上的分布

如果观察到：

- 中位数稳定在某个常数附近
- 方差很小
- 误差分布跨 PLLU / 跨维度都很一致

那更像是：

> **一个全局标量因子错了**

典型来源包括：

- RMSNorm / LayerNorm 的 `rsqrt` 标量
- softmax 的 `sum_exp` reciprocal
- 温度 / scale 常量补偿

这次 TinyLlama `token0 / layer0 / normed1` 的比值几乎恒定在 `~0.4759`，正是靠这个特征把注意力从 q/k/v 数据流转回到 `normalized rsqrt` 标量路径。

## 任何 FP16 bit-manip 标量算法，都要显式检查 subnormal 域

对 FP16 标量做“拆 exponent / mantissa 再补指数”的算法时，不能默认输入一定是 normal。正规的检查顺序应当是：

1. 先估算真实运行时标量是否可能落到 `subnormal`（`E == 0`）区间
2. 若可能，单独设计 subnormal 分支，不能沿用 normal 的指数补偿公式
3. 用真实模型统计值而不是人工构造常数去验证

这次 `TinyLlama token0 / layer0` 的 `sum(x^2) * sum_prescale + eps_adjust` 只有 `~7.5e-06`，已经是 FP16 subnormal。旧 `normalized rsqrt` 逻辑默认 `E >= 1`，于是整体 `rsqrt` 因子被系统性压错。经验：**小模型/短 prompt 不一定更安全，反而更容易把统计量压进 subnormal 域。**

## 小参数 DMA 到 scratch 后，计算侧不能直接读同一个 logical addr

L1 双缓冲下，`DMA_REQ dst=addr` 实际写的是 DMA 侧 half；下一条 `VEC_OP src2=addr` 若还用同一个 logical addr，读到的是计算侧 half 的**旧 scratch**。这类 bug 不会报错，只会表现成“bias/gamma 明明 DMA 了但数值像没乘上”。经验：凡是 `bias/gamma/小常量` 这类 DMA 后立刻被 `VEC_OP` 消费的路径，都要显式检查 **DMA 写入 logical addr** 和 **计算读取 logical addr** 是否映射到同一物理地址。

## 若 distributed GEMM 输出精确匹配 `raw_x @ W`，先查 full input broadcast 有没有刷新

在 tensor-parallel 输出切分路径里，如果前一个 non-GEMM（如 `RMSNorm`）已经在每个 PLLU 的本地 shard 上算对了，但下一个 GEMM 输出却精确等于 `raw embedding @ W`（而不是 `norm(x) @ W`），高概率不是 GEMM/pack 本身错，而是 **`InputLoadOp` 仍从旧的 `L2 input_base` 读取 stale full input**。经验：遇到这类现象，不要先怀疑 MAC 数学，先对比三组量：

1. `sim_gemm_output`
2. `raw_x @ W`
3. `updated_x @ W`

## SwapBuffer 必须成对：RoPE 插入的教训

在已有数据流中插入需要 SwapBuffer 的新操作（如 RoPE）时，**必须确保 SwapBuffer 成对**，否则 active_buf 偏移会让后续所有操作从错误半区读数据。

K 路径正确: InputLoad → Swap → RoPE → Swap → DmaStore（2 swap, net=0）
Q 路径错误: InputLoad → Swap → RoPE → Q@K^T（1 swap, net=+1）→ 残差/FFN 全错

本 bug 的隐蔽性：
- **Layer 0-6 不报错**: prepare_pllu_l1 向双半区写入相同数据，前几层 DMA 半区残留偶然接近正确值
- **Layer 7 才 NaN**: 半区数据完全发散，Q·K 溢出 → softmax(Inf-Inf) → NaN
- **NaN 掩盖精度问题**: 修复 NaN 后发现 cos_sim=0.37（buffer 偏移导致残差读错），需要二次修复

检查清单：凡在 lowering 中插入 SwapBuffer，必须数 **所有可能执行路径** 上的 swap 总数是否偶数。

## FP32 累加是 attention 正确性必需

实验: 关闭 `ATTENTION_FP32_ACCUM` 后 Layer 0 cos_sim 从 0.999997 降到 0.537。
原因: FP16 11-bit 尾数在 8 次加法累加中逐步截断，64 元素点积的精度损失约 46%。
结论: 对 head_dim=64 的 attention，FP32 中间累加不是可选精度优化，而是功能正确性要求。

## L1 write_block trace 定位 NaN 来源

当 VEC/MAC/REDUCE 的 callback instrument 都未捕获 NaN 时，最终手段是 monkey-patch `l1.write_block`，检查每次写入是否包含 NaN。注意 FP32 数据（32 字节写入）不能按 FP16 解读，否则会产生误报。按写入大小区分: 16 字节 = FP16 VEC slot，32 字节 = FP32 VEC slot。

如果 1≈2 而明显不等于 3，说明问题在 **non-GEMM → full replica refresh**，不是在 GEMM。

## 验证 full-input refresh 要看 `InputLoad` 和 pre-bias GEMM，不要只看层尾输出

层尾输出离 refresh 点太远，中间还会经过 bias、softmax、残差等很多步骤。若只看最终 layer output，refresh 明明已经修好，也会被后段 bug“淹没”。经验：验证 distributed GEMM 的输入刷新时，优先钉两个最近断点：

1. `InputLoadOp` DMA 完成后，L1 激活缓冲是否等于预期 refreshed broadcast
2. 第一段 GEMM 的 **pre-bias** 输出是否等于 `refreshed_broadcast @ W`

如果这两点成立，就说明 refresh plumbing 已经通了；后面的偏差要往更后段找。

## 线性 rsqrt LUT 若范围太宽，喂 `mean(x^2)` 会把小 shard 挤到表头

线性 LUT 在 `[1e-5, 100]` 这类超宽范围上，前几个 table entry 的跨度极大。对小 shard 而言，即便 `mean(x^2)` 本身是正确的，经过缩放后如果仍只有 `0.2~0.5`，插值就会主要发生在 `table[0]` 和 `table[1]` 之间，输出能直接从期望的 `~1.8` 炸到 `99`。经验：如果最终目标是 `1/sqrt(mean+eps)`，可以等价改写成：

- LUT 输入：`scale * (sum + eps * local_dim)`
- LUT 后乘回：`sqrt(scale * local_dim)`

这样数学不变，但 LUT 输入整体放大 `local_dim` 倍，能显著避开表头退化区。

## `load_imm` 常量传播若复用同一寄存器，必须显式失效旧 `imm→reg` 映射

做 peephole 时，很多人会同时维护两张表：

- `reg -> 当前常量`
- `imm -> 当前持有该常量的寄存器`

陷阱在于：如果同一个寄存器后来又装入了**另一个常量**，只更新前者不更新后者，就会留下 stale `imm->reg`。后面再次看到旧常量时，优化器会误以为“这个寄存器里还留着旧值”，把真实 `load_imm` 错换成 `move dst, dst` 之类的 no-op。经验：凡是对 `load_imm` 做去重/共用寄存器优化，只要 `dst` 改值，就必须先撤销它对旧常量的反向映射。

## 复合 pattern 只吞 tail、不保 live-range，往往比完全不匹配更危险

attention 这类子图通常不是线性单链，而是 `q/k/v` 多路并行、后面再汇合。如果 matcher 只识别了后半段（例如 `qk-softmax-value`），却没有一起把前面的多路 live-range 编进 IR，lowering 时就会把本来不同的张量都塌到“当前工作缓冲”上。表面上看是“pattern 成功匹配了”，实际上生成的 IR 反而比完全 fallback 更隐蔽、更难查。经验：对有分叉/汇合的数据流，验证一个 composite matcher 时，不仅要看它有没有识别到 tail，还要逐项确认：

- 进入 composite 前需要同时活着的张量，是否仍有独立物化位置
- 插入的 DMA/store/load 是否真的引用了不同源，而不是同一个当前缓冲
- 后续通用 pass（如 dma insertion）是否还能把它误当普通单流 op 再包一层

## Python 仿真器性能: numpy 批量化是关键

逐元素 Python 循环的 FP16 MAC（k=896×8 lane = 7168 次乘加）耗时 >5 分钟/token。改用 numpy.matmul 批量计算后 ~5 秒/token（100x 加速）。仿真器瓶颈是 Python 循环开销不是算法复杂度。对于大 K 值操作，优先用 numpy 向量化。

## 工具局限性：换工具而非在错误层级绕过

**事件**: torch-mlir 自动分解 SDPA 为 linalg 原语，无法保留。第一反应是"在 linalg 层拼回 attention 子图"——这正是之前否定过的反向拼凑。正确做法是不把 attention 送进 torch-mlir，而是分组件 trace：Linear/norm 走 torch-mlir（擅长），attention 控制流由 frontend 直接生成（model config 已有语义）。

**原则**: 当工具 X 不支持功能 Y 时，不要在 X 的输出层绕过，而是退一步问：Y 必须经过 X 吗？通常答案是"不必须"。

## 新增抽象前先检查现有抽象

**事件**: 头脑风暴 attention 编译路径时，先设计了两种新的 config 格式（projection_config / data_rules），随后发现现有 model config + frontend 已有信息完全够用，不需要任何新配置。

**根因**: 遇到新需求时本能反应是"加新东西"，没有先问"现有的东西够不够"。这和创建 AttentionScoreOp 是同一种思维陷阱。

**检查清单**: 提出任何新抽象（Op、config 格式、pass、数据结构）前，必须先回答：
1. 现有抽象能否直接覆盖？
2. 现有抽象 + 小幅扩展能否覆盖？
3. 只有两个都不行时，才引入新抽象。

## 编译器后端禁止语义耦合：通用标注替代专用 Op

**事件**: Qwen attention 路径设计中创建了 `AttentionScoreOp`、`AttentionApplyOp`、`KvCacheStoreOp` 三个专用 Op，然后计划在 linalg pattern matcher 中"反向识别 attention 子图"来生成这些 Op。这是设计上的重大失误——在信息最少的底层做最难的语义识别。

**根因**: 混淆了"硬件执行什么"和"这是什么算法"。Attention matmul 和 Linear matmul 对硬件来说是同一个操作（MAC），区别只在数据来源（L2 vs DRAM）和循环方式（动态 vs 静态）。

**正确做法**: 编译器后端只关心 op 类型 + 通用标注（data_source、dynamic_dim），不关心 op 属于哪个算法。语义知识（"这是 attention"）留在前端/模型配置层，通过标注传递给后端。

**判断标准**: 如果一个新 Op 的命名包含算法名（如 AttentionXxx），很可能是在后端做了不该做的语义识别。正确的抽象应该是通用能力（如 GemmOp + data_source=l2 + dynamic_dim=k）。

**适用范围**: 所有编译器 Pass（tile_analysis → tile_expansion → l1_allocation → dma_insertion → op_lowering）。前端（torch-mlir importer、ONNX importer）可以有模型特定逻辑。

## PyTorch 前端的标准做法：整层 trace + 图模式匹配重建语义

**事件**: torch-mlir 将 SDPA 分解为 linalg 原语。最初方案是"组件化 trace"——把模型拆开，各组件独立 trace，frontend 拼装。讨论后发现这是"反向拼凑"，换模型需要改代码。

**标准做法**: 整个 decoder layer 一次性送入 torch-mlir，SDPA 分解为 `batch_matmul → scale → softmax → batch_matmul`。在 `linalg_to_pllu_high` pattern matcher 中用**三重验证**识别此模式：(1) op 类型: `linalg.batch_matmul`(3D) vs `linalg.matmul`(2D)；(2) 结构: bmm+scale+softmax+bmm 四元组合；(3) model_config 形状: batch_dim=num_heads, K/N 维=head_dim。

**为什么通用**: 所有 attention 变体（MHA/GQA/MQA）分解后的 linalg 模式相同（都是 bmm+softmax+bmm），差异仅在 tensor shape。换模型不改 pattern matcher 代码。

**行业参照**: TVM(FuseOps)、XLA(HLO pattern)、torch.compile(Inductor) 均采用分解后图模式匹配。

## RISC-V+PLLU 的地址计算分工

**问题**: KV cache L2 地址需要运行时计算 `pos × head_dim × 2`，但 PLLU ISA 没有整数乘法指令。

**方案**: RISC-V 有完整 32-bit 算术，每 token 已在运行（embedding+sampling）。让 RISC-V 预计算地址偏移写入 PLLU 寄存器（R10/R11），PLLU 微程序只做 LOAD_L1 + ADD_R + DMA_REQ。

**原则**: 编译时能确定的参数（head_offset per PLLU）→ 参数表。运行时变化的值（position offset）→ RISC-V per-token 写寄存器。微程序不做乘法，只做加法和查表。

**16-bit 溢出解决**: KV cache 跨 24 层共 6MB，单寄存器最大寻址 1MB。用 `DMA_BASE[base_sel]`（32-bit，由 RISC-V MMIO 设）+ 寄存器偏移（16-bit）组合。RISC-V 每层更新 DMA_BASE_KV，PLLU 微程序内只用 16-bit 偏移（单层内 ≤ 16K units，fit）。

## 小 N 的 per-PLLU tiling 不能 floor 到 0

当 `tile_analysis(num_pllus=...)` 用 `n // num_pllus` 估 per-PLLU 输出行数时，像 attention score 这种 `n=1` 的 gemm 会直接得到 `0`。后面再进 `tile_expansion`，就会出现：

- `tile.m_tiles = 0`
- `m_symbolic` 单 tile 仍被错误展开成 `m_size=8`

这类 bug 很隐蔽，因为程序还能跑，但数值会莫名其妙地“像是算过，又完全不对”。经验：只要逻辑语义上这个 op 仍然存在，就必须把 per-PLLU 最小工作集 **clamp 到 1**，不能让 tiling 层把它消成 0。

## 通用数据搬运不要依赖“某个全局寄存器一直没被别人改”

这次 `o_proj` 前输入再次丢失，不是因为 barrier/refresh 本身坏了，而是因为普通 `InputLoadOp` 默认把 `R10` 当“L2 input base”，但别的 lowering（KV load/store、M-loop stride 等）也会合法地复用同一个寄存器。结果就是：

- 局部优化都各自看起来合理
- 合在一起后，后段 DMA 从错误地址读数据

经验：像 `input_load` 这类通用搬运 op，应该在 lowering 里**显式加载自己的 base/offset 到 scratch**，而不是假设某个长生命周期寄存器还保持着上一个 pass 想象中的值。

## 地址计算分工要服从“谁最不容易破坏全局约定”，而不是教条地固定在 RISC-V 或微程序一边

前面曾总结过“运行时地址偏移交给 RISC-V 预计算”。这次实践表明，这个原则不能机械套用。只要：

- 微程序已有现成能力（例如 `MUL_R`）
- 把计算下放到微程序能减少跨层共享寄存器约定

那么像 `position * KV_WRITE_SIZE` 这种小型地址运算，直接在 lowering 中展开成：

- `LOAD_L1 write_size`
- `MUL_R position, write_size`
- `ADD_R head_offset, pos_offset`

反而比依赖运行时预先塞 `R10/R11` 更稳。真正该优化的是**跨组件约定的脆弱性**，不是执着于“这一步一定只能在哪一层做”。

## “绝对 L2 偏移”必须显式编码成 `L2_DIRECT`，不要偷用某个碰巧为 0 的 DMA base

`InputLoadOp(l2_offset=...)` 这种接口从语义上讲就是“读绝对 L2 偏移”。如果 lowering 里仍把它编码成 `base_sel=0`，只是因为某个测试场景下 `DMA_BASE_WEIGHT` 恰好为 0 才能工作，那么它迟早会在真实程序里被层间权重基址、KV 基址等状态污染。经验：只要 high-level 接口提供的是**绝对地址/偏移**，lowering 就必须把这个语义显式落成 `L2_DIRECT` 或等价形式，不能借“当前某个 base reg 刚好是 0”来偷省编码位。

## 验证 tail 是否正确前，先验证“进入 tail 的当前缓冲”到底是谁

这次 attention 调试里，一个关键误区是太早盯着：

- dynamic gemm 内部 DMA
- softmax LUT
- `o_proj`

但真正更早的错误是：进入 `qk-softmax-value` tail 时，当前 `R5/L1[0x0000]` 已经既不是 `Q`，也不是 `K`。一旦这里错了，tail 内部再局部修多少寄存器/地址都只是在放大错误输入。经验：对任何“tail-only matcher”，第一条探针都应该放在**tail 第一条计算指令前**，先回答：

1. 当前工作缓冲里到底是哪一路张量？
2. 它和参考的 cosine/数值范围是否合理？
3. 如果不是，问题就在 tail 之前，别在 tail 里继续打转。

## 投影顺序如果已经是 weight packing / `proj_idx` ABI，就不能靠“重排 Gemm 顺序”修 live-range

这次 attention broad matcher 的一个关键约束是：`q/k/v/o/gate/up/down` 的 Gemm 顺序并不只是“编译器内部遍历顺序”，它已经直接决定了：

- `proj_idx`
- 参数表里的 `WEIGHT_OFFSET_BASE` / `STEP_UNITS_BASE`
- 运行时 per-PLLU 权重打包顺序

所以当问题表现为“`Q` 在进入 attention tail 前被 `K/V` 覆盖”时，最自然的想法虽然是把高层顺序改成：

- 先 `K/V`
- 最后 `Q`

但这会立刻把整个权重 ABI 一起改掉。经验：如果某个 op 顺序已经被下游 ABI 观察到，就不要把“修 live-range”和“重排 ABI”混成一个改动；更稳的做法是：

- 保持 Gemm 顺序不变
- 显式引入临时物化（这次是 per-PLLU `DMA_BASE_ACT` 临时区）
- 用数据搬运解决 live-range，而不是偷偷改编译顺序

## 某个 phase 如果规格里已经声明“只有一部分 PLLU 活跃”，那 runtime packing / tiling / 参数表 也必须一起切到这套分布

这次 broad matcher 之后，attention compile gate 虽然已经打通，但数值复测暴露出一个更高层的规律：如果规格明确写了

- attention 阶段只有 `num_heads` 个 PLLU 活跃

那么只在 compile 侧修 matcher、DMA、live-range 还远远不够。只要 runtime 仍然按：

- `64` 路 hidden shard 切权重
- `64` 路 hidden shard 切 bias
- `64` 路 hidden shard 生成本地输出

那后面的 attention 专用算子就会出现“单个 PLLU 手里只有 `14` 维 local shard，却马上被拿去当 `64` 维 head tensor 用”的矛盾。

经验：这种问题的修法不能再停留在某个 lowering 函数里，而要把下面几层一起切到同一套 phase-specific 分布假设：

- active PLLU 调度
- 权重/偏置打包
- 参数表
- tiling
- 后续数据搬运

否则你会看到一串看似独立的表象：

- `kv_store` size 不对
- `head_offset` 没法只用一个全局 slot 表达
- `q_temp` size 和 `qk k=64` 对不上

但这些其实都只是同一个更上游分布假设错位的不同症状。

## symbolic gemm 只把 K 维变成动态循环，并不等于它已经支持“完整输出维度”

这轮 attention 调试里，一个很容易掉进去的误区是：

- `qk` 跑起来了
- `K/V cache` 也对了
- 就下意识以为 `score @ V` 的 dynamic gemm 也该是对的

但这次单步 probe 说明并不是这样。当前 symbolic gemm 路径里：

- `tile_analysis`/`tile_expansion` 还能给你一个 `m_size`
- 但 `_lower_dynamic_gemm()` 实际只围绕动态 `k`/`m` 上界生成 DMA+MAC 循环
- 并不会真正消费“我要产出完整 `64` 维 head 输出”这件事

结果就是程序表面上“跑通”了：

- `Q` 对
- `K/V cache` 对

但真正的 head 输出只有前面一小段非零，后面全是零。

经验：对任何把静态 gemm 改成 symbolic gemm 的路径，验证不能只停在：

- 指令有没有生成
- DMA 有没有走对
- cache 有没有写对

还必须显式检查：

- **输出向量是不是完整维度**
- 而不是只算出了一个 local shard / 单个 MAC tile

## `reduce -> lut_exec / vec` 之间如果流的是标量，必须先把标量 materialize 回 L1

这轮把 `score@V` 修通之后，attention concat 仍不对，继续探才发现 softmax lowering 里还有一个很隐蔽但本质性的语义错位：

- `REDUCE_OP` 的结果在寄存器里
- `LUT_EXEC` / `VEC_OP` 读的是 L1 向量

如果把 `R6=sum/max` 直接拿去喂：

- `LUT_EXEC`
- `VEC SUB`
- `VEC MUL`

那其实是在把“寄存器数值”误当作 “L1 地址” 或 “向量地址” 使用。

这次 softmax 的正确修法是：

- `reduce_max` 后先把 max 标量写回 scratch，并显式铺成 8-lane vector
- `x - max` 再做 `exp`
- `reduce_sum` 后把 sum 标量写回 scratch lane0
- reciprocal 只对 lane0 做 LUT
- 最后用 `VEC SCALE` 做标量广播归一化

经验：只要看到链路形如

- `reduce -> lut_exec`
- `reduce -> vec`

就必须先问一句：

- **这个标量到底已经落回 L1 了吗？**

如果没有，后面即使“指令数对了”“LUT 也调用了”，数值也很可能只是碰巧没有立刻炸掉。

## runtime 常量不要放在易失寄存器里

像 per-PLLU output base 这类“整个程序期间都要反复取用”的 runtime 常量，不应长期寄存在 `R13-R15` 这类会被硬件 loop 自动占用的寄存器里。更稳妥的做法是写入参数表或 DMA base，并在需要时显式重装。判断标准：只要一个值需要跨多个 loop/phase 存活，就默认它不该依赖通用寄存器初值。

## 归约范围变大时，LUT 预缩放必须按聚合倍数回调

把 RMSNorm 从 local `sum(x²)` 改成 global `sum(x²)` 时，不能直接沿用原来的 LUT 预缩放常数；否则输入会放大 `num_pllus` 倍，直接顶到 LUT 上界，数值看起来“方向对了但整体被统一放大”。稳妥公式是：如果原 local 方案用 `scale=S`，改成跨 `N` 个 shard 的 global sum 后，应先用 `scale=S/N`，再保持 `post_lut_factor = sqrt(scale * hidden_dim)`。这样能在不改 LUT 表范围的前提下，保持输入量级与原 local 路径一致。

## 字符串排序 vs 数字排序：多层模型的经典陷阱

对包含数字编号的 state_dict key 做 `sorted()` 时，字符串排序会把 `layer.10` 排到 `layer.2` 前面（因为 `"1" < "2"`）。导出和读取两端如果用了不同排序假设（导出用字符串排序，读取用数字下标），就会层权重错位。检查方法：对超过 10 层的模型，验证 `weights.bin` 中第 2 层的 gamma 是否与 HF 参考一致。修复：在排序前先把 key 解析成 `(int(layer_num), param_name)` 元组再排序。

## 逐层 cos 对比是定位深层 bug 的高效手段

当错误从某一层开始出现时，可用逐层 hidden state cos 对比 HF 参考快速定位断点。但要注意：对 attention 模型需要正确实现层间 PC 重置和 DMA base 更新。常见陷阱是第一次 `tile.run()` 跑完整个程序就 HALT，后续调用直接返回。

## "精度问题"可能是逻辑 bug 伪装的

当输出和参考不同时，直觉是"FP16 精度不够"，但应先排除逻辑错误。判断方法：
1. **单层 cos_sim 陡降**（0.9998→0.845）= 逻辑 bug，不是精度累积
2. **MAC 输出量级差 100 万倍**（1e-4 vs 150）= 输入数据或配置错误
3. **升级精度（VEC FP32、精确函数替代 LUT）不改善** = 不是精度问题

实际案例：attention score 接近零不是因为 FP16 截断，而是 MAC 的 Q/K 输入数据有问题（地址覆盖或 DMA 偏移错误）。花了数小时升级精度（MAC FP32、Reduce FP32、VEC FP32）最终发现是 lowering 逻辑 bug。

教训：**先对比中间值量级再改精度。** `scores ≈ 0` vs `scores ≈ 150` 一目了然不是精度问题。

## peephole pass 是隐形 bug 工厂

peephole 优化器逐 op 遍历重建 IR 时容易丢失信息：
1. **遗漏属性字段**: `_extract_op_list` 只提取 dst/src1/src2/imm，LOAD_IMM16 的 imm16 被丢弃 → 所有 16-bit 常量归零
2. **常量折叠破坏循环**: `ADD R15, R15, R4` 被折叠为 `LOAD_IMM R15, 1`（因为首次 R15=0），循环计数器永远为 1
3. **新增 ISA 指令必查 peephole**: 任何新增指令（特别是非标准编码）都要检查 peephole 的属性遍历、_WRITE_MNEMONICS 集合

## L1 双缓冲是所有 DMA↔计算交互的第一检查项

DMA 写入和计算读取访问 L1 的**不同物理半区**。任何从 DMA 加载数据后直接用 VEC/MAC 读取的代码路径都必须处理双缓冲：
- 方案 A: `SWAP_BUFFER` 切换半区（但会影响所有 L1 数据的可见性）
- 方案 B: `_dma_visible_slot(slot)` 计算 slot ^ 0x800，从计算侧读 DMA 物理位置（推荐）

**典型漏洞模式**: DMA_REQ → DMA_WAIT → MAC_START/VEC_OP，中间无半区切换。MAC/VEC 读到的是旧数据。

正确参考: `_lower_attention_value_head_local` (score*V) 用 `_dma_visible_slot` 解决。

## attention pattern matching 吞掉的 op 必须在 lowering 补回

`linalg_to_pllu_high` 的 pattern matching 会消费多个 MLIR op（如 bmm + scale + softmax + bmm），但某些被消费的 op 的语义（如 ÷sqrt(head_dim)）不会自动出现在生成的 PlluHigh op 中。

**检查方法**: 对每个被 `i += 1` 跳过的 op，确认其语义是否在下游 lowering 中体现。如果是 "可选 scale"，不能简单跳过——必须在生成的指令中补上等效计算。

## FP16 score 向量的 lane 清零

当 VEC slot 只有部分 lane 被动态填充（如 Q*K^T 的 R2+1 个 score），未填充的 lane 必须显式清零。原因：下游操作（如 score*V）可能遍历全部 8 lane，未清零的 lane 保留旧数据会污染结果。

## 同架构模型复用编译产物

model.pllu（微程序+RoPE表）和 layer_params.bin（参数表）只依赖模型架构（hidden_dim/num_heads等），不依赖权重值。同架构不同权重的模型（如 base vs Instruct）可以只重新导出 weights.bin/embed.npy/lm_head.npy/final_norm.npy，跳过整个编译流程。验证方法：对比两个模型的 config 关键字段全部相同。

## 长序列 attention 调试必须使用真实 causal CPU 参考

对长 prompt / chat prompt 的 decoder layer 做手工重放时，不能直接调用：

```python
layer.self_attn(..., attention_mask=None)
```

这会丢掉 causal mask，得到的中间值即使“看起来合理”，也不能作为真实对照。更稳妥的做法是：

1. 先用 `model(..., attention_mask=..., output_hidden_states=True)` 取得**真实 layer 输入 hidden**
2. 如果需要拆 layer 内部子步骤，再从这个真实 layer 输入出发手算 `q/k/v`、softmax、context

经验：只要是 `seq_len > 1` 的 attention 调试，CPU 参考的第一原则不是“能手算”，而是“不能丢掉真实 mask 路径”。

## per-PLLU packed 权重超过 16-bit DMA offset 窗口时，要切双 DMA window

当单层单 PLLU 的 packed 权重超过参数表 `16-bit offset × 16B` 能表达的约 1MB 窗口时，最后几个投影（典型如 `down_proj`）会直接回绕到前面的权重区。这个问题不会表现成“立即数超范围”，而是表现成：

- MAC 输入激活正确
- MAC 权重块形状/量级也“像是真的”
- 但实际读到的是另一个投影（例如 `q_proj`）的权重

更稳妥的通用方案是：

1. 编译期为静态投影规划多个 `weight window`
2. 参数表里的 `weight_offset` 改存**相对所属 window 的偏移**
3. 运行时用不同 `DMA_BASE` 指向各 window 起点
4. 原本占用该 `DMA_BASE` 的临时数据路径（例如 attention head buffer）迁移到 `L2_DIRECT` 绝对地址

经验：一旦 packed layer 接近 1MB，不要再尝试“压缩一下 offset”或“赌不会刚好回绕”，而是尽早把 window 机制做成正式能力。

## autoregressive 生成循环中 decode 阶段记录的是 current_token

decode 阶段的 `current_token`（= 上一步 prefill/decode 预测的 next_token）才是"本步实际生成的 token"。而本步执行后得到的 `next_token` 属于下一个待生成 token。如果 `append(next_token)` 则输出序列整体偏移一个位置。逐位置 top-1 对比不会暴露此 bug，只有端到端序列对比才能发现。

## RTL FP32 模式: 先排查再实现，区分数据通路模型差异

仿真器的数据通路模型（所有操作直接读写 L1）和 RTL 的数据通路模型（feedback bus + L1 分工）是根本不同的。实现 FP32 模式前必须先理解这个差异：仿真器中 VEC 直接读写 L1；RTL 中 VEC a_data 来自 feedback bus，结果也走 feedback bus。FP32 的 256-bit 数据无法走 128-bit feedback bus，必须新增 L1 多周期读写路径。这个差异如果不理解清楚就动手，会导致方案返工。

## SpinalHDL 中 stallWait 等状态枚举的语义要准确理解

RTL 中名为 "stallWait" 的信号可能是类型枚举而不是计数器。修改前必须追踪其定义和使用方式（3-bit 枚举 vs 周期计数器完全不同的处理方式）。试图把 30 赋给 3-bit 信号会触发 WIDTH MISMATCH，但更重要的是语义错误——应该保持类型值不变，通过延迟 done 信号来控制 stall 持续时间。

## SpinalHDL val 前向引用导致运行时 NPE

SpinalHDL (Scala) 中 `val x = RegNext(...)` 如果在使用处之后才定义，编译不报错但运行时 NPE（Java null reference）。修复方法：把定义移到首次使用之前。遇到 SpinalHDL elaboration 阶段 NPE，优先检查前向引用。

## cocotb X/Z 位安全处理

Icarus Verilog 仿真中，信号在状态转换点（如 start 后第一周期）可能包含 X 位。直接 `int(dut.signal.value)` 会抛出 ValueError。标准做法：定义 `safe_to_unsigned(logic_array)` 工具函数，逐位解析字符串表示，X/Z 视为 0。所有 cocotb 随机测试必须使用此函数读取结果。

## 树形归约 vs 线性归约容差设计

FP16 树形归约 (RTL 硬件) 和线性归约 (numpy) 因加法顺序不同，当输入值范围大（如 [-100, 100]）且发生部分相消时，误差可达输入量级的 10-25%。cocotb 比较容差应按 `max(|ref| * 0.25, absolute_floor)` 设计，其中 absolute_floor 与输入值范围量级匹配。对于 [-100, 100] 输入，floor 设为 100.0 是合理的。

## RTL 端口升级后 cocotb 同步检查

当 SpinalHDL RTL 端口宽度变更（如 FP16 16-bit → FP32 32-bit），cocotb 测试中的 bit-packing 函数必须同步更新。cocotb 对较窄值写入较宽端口只是零扩展，不会报错，但产生的 FP32 bit pattern 完全错误。关键信号：在 cocotb 测试文件头部注释中记录端口宽度，RTL 变更时可 grep 核对。

## ISA 立即数范围验证策略

PLLU ISA 的 LOAD_IMM 使用 14-bit 符号扩展立即数，有效范围 [-8192, 8191]。cocotb 测试中需要大值时，有三种策略：(1) LOAD_IMM16（如果 RTL 支持）；(2) 多步构造：LOAD_IMM 小值 → SHL → ADD 拼接；(3) 循环累加。写测试前先确认 ISA 中指令在 RTL 中的实现状态，避免用未实现指令。

## DMA 2D 测试前置条件

DMA 2D 传输继承上一次 1D 传输的锁存地址（latchedDramAddr, latchedL1Addr），不从 io_srcOffset 重新计算。cocotb 测试 2D DMA 时必须：(1) 先完成一次 1D DMA_REQ 来初始化锁存地址；(2) 然后发 io_req2d。直接测 2D 会用到未定义的锁存值，导致地址错误。

## 逐 barrier 精度诊断法

**问题**: 仿真器 E2E 输出 cosine=0.94 vs CPU，但 numpy FP16 全链 cosine=1.0，误差源不明。

**方法**: 在 tile.run() 的每个 barrier 释放时捕获中间向量（monkey-patch `_refresh_input_broadcast`/`_remap_attention_projection`/`_concat_attention_outputs`），逐步与 CPU FP32 参考对比 cosine。误差起源定位到两个相邻 barrier 之间的具体操作。

**效果**: 快速锁定 down projection（K_tiles=2 的唯一投影）为误差源。后续 MAC trace 确认权重加载错误，最终定位到寄存器冲突。

**关键教训**: 编译器 lowering 的寄存器分配 bug 可以伪装成"FP16 精度不足"。逐 barrier 诊断能区分"数学精度"和"数据错误"——前者表现为全局均匀退化，后者表现为特定操作的突变。

## 编译器寄存器冲突的诊断模式

**症状**: MAC 计算结果 accum vs ref cos=1.0（MAC 本身正确），但 accum vs expected cos<1.0（与原始权重不匹配）。

**含义**: MAC 收到了错误的数据。追踪 MAC trace 中的权重来源，与 DRAM 中各投影的打包权重逐一比对（cosine 匹配），可精确定位哪个 K-tile 的权重来自错误地址。

**根因模式**: 多个 lowering pass 共享同一寄存器（如 R12 被 InputLoad 和 DmaPrefetch 同时使用），中间被覆盖。仅在特定 K-tiling 配置（K_tiles≥2）下触发。

## L1 SRAM 双缓冲测试可见性规则

L1 SRAM 使用双缓冲 (addr[15] XOR active_buf)：DMA 写入非活跃缓冲区，MAC/Seq 从活跃缓冲区读取。cocotb 测试中 DMA→MAC 路径必须插入 swap。DMA→DMA 路径（同缓冲区）可直接读回验证。Debug 端口的缓冲区选择行为需要额外确认。

## 自由运行计数器的测试方法

时隙计数器 (slotCounter) 是自由运行的 mod-8 计数器，复位后起始值不确定。测试应验证相邻周期递增关系 `(slot[i]+1)%8 == slot[i+1]`，而非假设从 0 开始。同理适用于任何自由运行的时序信号。

## 默认值静默降级 — num_pllus=1 教训

当 wrapper model 不暴露原始 config 时，frontend 的 `num_pllus` 默认值 1 导致每个 PLLU 处理完整维度（7334 条指令 vs 正确的 1131 条）。编译不报错、测试不失败、只有 E2E 推理输出错误。**教训**: 关键参数默认值不应该静默降级，应该在编译时发出警告或要求显式传入。

## 隔离实验定位精度问题

当多个模型/架构失败时，设计控制变量实验：固定模型改 prompt 长度、固定 prompt 改模型。结果显示 Qwen 8-token 长 prompt 正确 (排除 prompt 长度假设)，SmolLM2 1-token 仍错 (确认为架构/模型问题)。**关键**: 先隔离，再深挖。

## RMSNorm prescale 范围必须覆盖完整 FP16

RMSNorm x² 计算需要 prescale 防止 FP16 溢出。不同模型的中间层值差异巨大 (Qwen max=1664, SmolLM2 max=25840)。prescale 级数必须覆盖到 sqrt(FP16_MAX)≈256 倍。初始 4 级 (max prescale=16) 只够 Qwen，扩展到 9 级 (max=256) 后覆盖完整 FP16 范围。

## E2E 回归测试基础设施

在 `test_e2e_model_regression.py` 中，每个模型的 E2E 测试: compile_hf(tmp_path) → PLLU generate → CPU reference → token 对比。关键设计: (1) 使用 tmp_path 保证无缓存 (2) 用 `@pytest.mark.e2e` 与日常快速测试分离 (3) 元测试 `test_all_compiler_tests_pass` 需 `-m "not e2e"` 排除。

## 多组件 deadlock — 先扫描相邻层再形成 hypothesis

"表层受害者"未必是根因位置。step 63 首个假设是 BarrierTree 语义有 race (因为
PLLU 0 单独通过 barrier), 但 Phase 1 加仪表 dump 全 64 个 PLLU 状态 + 相邻
组件 (L2Bridge.arb, L2Sram.plluGrant) 后, 真相是 63 个 PLLU 根本没进 barrier,
而是卡在前一条 `L2_STORE_V` 等 L2 done。**在多组件系统 deadlock 中, 下 hypothesis 前
先 dump 当前层的 ±1 组件状态, 避免被第一层表象锁定思路。**

## Verilator 仿真速度: OPT_FAST 默认 -Os 是陷阱

Verilator 的 g++ 编译默认 `OPT_FAST=-Os` (优化二进制大小), 对运行时速度不是最优。
对 64-PLLU fullSim 这类大设计, 覆盖为 `-O2` 可以让 g++ 做更激进内联/循环优化:
```makefile
BUILD_ARGS += OPT_FAST=-O2 OPT_SLOW=-O0
```
此外 `--threads` 对高耦合度设计反而更慢 (同步开销 > 并行收益), 单线程 + -O2 g++
通常是最稳定的选择。`-O3` Verilator 源码级优化对 `--public-flat-rw` 场景收益有限
(signal 无法被优化掉)。

## cocotb 高性能主循环: 事件驱动 + ClockCycles 批量推进

per-cycle `await RisingEdge(clk)` + `tick()` 的 Python 开销在大设计下可观。改造:
1. 主循环用 `await ClockCycles(clk, N)` 批量推进, 一次唤醒代替 N 次
2. barrier / 状态监听用独立协程 `while True: await RisingEdge(sig); ...`,
   只在信号变化时醒来, 其余时间不占 Python 开销

这个架构在 64-PLLU fullSim 上约 1.3x 加速, 比想象的小 — 因为真实瓶颈已经
转到 Verilator C++ 执行; 但事件驱动架构本身更清晰可维护, 对小/中设计收益更大。

## cocotb XMR 命名稳定性: 优先模块路径而非扁平信号名

SpinalHDL 生成 Verilog 时会给实例加数字后缀 (`l1Sram_4`, `lutUnit_3` 等), 这些
后缀来自全局命名计数器, 随源码改动 (添加/删除组件) 而位移。cocotb 测试中
硬编码这类扁平信号名 (如 `pllu.l1Sram_4_io_macGrant`) 在任何 Scala 重构后都
会 break。推荐写法:
- 用模块路径: `pllu.l1Sram.io_macGrant` — SpinalHDL 内部模块名稳定
- 或通过 `getattr` + 版本探测, 在 import 时绑定实际名字
Step 63 删除 `PlluL2Bridge` 中的 `RoundRobinArbiter` 使 `l1Sram_4` 变成 `l1Sram`,
全局替换 29 处才恢复 tiny-4 RTL 回归。

## 通用 Arbiter 的 done 语义: 脉冲 vs level 要显式记录

`RoundRobinArbiter` 的 `winId` 仅在 `!io.done` 时锁存, `rrPtr` 仅在 `doneRise` 时
前进 — 这两者都**隐含 `io.done` 是单周期脉冲**的假设。被两个使用者共享时:
`DmaRequestArbiter` (outDone 是 DmaController 的 1-cycle 脉冲) 正常工作;
`PlluL2Bridge` (done 源自 L2Sram 的组合 level grant) 卡死 — winId 锁在首个
获胜者, grant 路由到错误 PLLU。**修复: 不扩展通用组件, 而是在使用端 (Bridge)
直接用组合 selId 路由, 不引入 winId**, 保留 DmaRequestArbiter 的语义不变。
**启示**: 通用仲裁器文档要显式注明 done 的时序假设 (脉冲 or level),
使用方要核对匹配。

## RT-SIM-1 dual-buffer parity 系列 bug — 锁定方法论

64-PLLU 系统 + 双缓冲 (compute/DMA 半区 XOR active_buf) 协议, attention 路径
跨 InputLoad / DmaStoreResult / SwapBuffer / RoPE 多步, 任一步 active_buf parity
错位都让数据写到 / 读到错半区. 这种 bug 在 single-token 时不显 (single-token
softmax weight=1.0 让 attention output ≈ V single, K cache 错也不显), 必须
multi-token prefill 暴露.

**调试模式**:
1. 先 sim 多 token + HF reference 比对 final logits cos / strict argmax
2. 用 `output_hidden_states=True` 抓 HF per-layer hidden, 找第一个 cos 跳水的 layer
3. 直接 dump KV cache vs HF `past_key_values` 锁定 K/V 写入是否对
4. cycle-tick + monkey-patch trace `active_buf` 在关键 PC 的值
5. 静态审 helper / inline 路径 SwapBuffer 配对, 发现两路径不同步 (Pythia
   parallel residual 用 `_emit_attention_full_ops`, llama sequential residual
   用 inline 分支, 二者 V/K SwapBuffer 添加/删除必须对称同步)

**fix pattern**: K 路径与 V 路径有不对称的 RoPE / Swap 配对.
- V InputLoad 之后**加** SwapBuffer (Step 136/140) — V 无 RoPE, 需补充 swap 让
  KV-store 内部 SWAP 后 DMA 读到 InputLoad 写的半区
- K RoPE 之后**删** SwapBuffer (Step 141) — K RoPE 已让 buffer parity 正确, 多
  一个 swap 让 KV-store DMA 读错半区

K/V 二路径修复方向相反, 但根因相同 (DMA buffer parity vs KV-store 内部 SWAP 配对).

## Helper 与 Inline 双路径必须对称同步

`compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` 同一 attention
lowering 在两个分支:
- `_emit_attention_full_ops` (helper, parallel_residual / Pythia 路径)
- inline `if op_type == "attention_full"` (sequential residual / Llama / Qwen 路径)

Step 136 V SwapBuffer 修复只在 helper, Step 140 才发现 inline 同步 missing.
**结论**: 重复的 lowering 序列应该 refactor 出 single helper, inline 直接调用.
当前 inline 路径有特殊处理 (sequential residual elementwise add), 但 attention
内部的 K/V/Q/RoPE/store 序列应共用 helper. 防止此后再加修复时漏掉一边.

## "single-token cos=1.0 是假象" 教训

调试 attention 时 single-token 验证不充分:
- single-token softmax weight=1.0, attention output ≈ V single, K cache 内容不
  影响输出
- single-token 通过 ≠ multi-token 通过

**必测**: 至少 5-token prompt prefill + final logits strict argmax match HF.
Step 136 测 single-token cos=0.999 误以为 RT-SIM-1 完整修复, 后来 Step 139 发现
multi-token 才 0.78 cos, Step 141 才完整闭环.
