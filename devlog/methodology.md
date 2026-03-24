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
