# Phase 1 Sub5 顶层集成 + Phase 1.5 RTL加固 — 发现

## F1: Sequencer复位态是idle而非halted

**现象**: PlluUnit冒烟测试预期复位后halted=1，实际halted=0（idle态）。Sequencer复位后`running=0, haltedReg=0`，处于既未运行也未halt的idle态。只有执行HALT指令后haltedReg才置1。

**影响**: GlobalCtrl轮询PLLU完成状态时，不能用halted=1判断"PLLU已完成"，需要区分idle和halted。或者firmware需要先发start再轮询halted。

**处理**: cocotb测试已适配。firmware层面start+轮询halted的流程不受影响（start后Sequencer开始运行，执行到HALT后halted=1）。

## F2: SpinalHDL嵌套Vec的ASSIGNMENT OVERLAP

**现象**: MeshInterconnect第一版用"先默认值循环全赋0，再连线覆盖"的方式，触发SpinalHDL `ASSIGNMENT OVERLAP` 编译错误——对同一信号的多次赋值被检测为重叠。

**解决**: 改为"两遍单向赋值"：先遍历所有内部边（南北+东西）逐信号精确赋值一次，再单独循环赋边界端口。每个信号精确赋值一次，无重叠。

**结论**: SpinalHDL对嵌套Vec(Vec(...))的多次赋值检查更严格。最佳实践是不用"默认值+覆盖"模式，而是确保每个信号恰好赋值一次。

## F3: FeedbackMux组合环路需RegNext打断

**现象**: PlluUnit中VecAlu/ReduceUnit是纯组合逻辑。FeedbackMux输出直接连回这些单元输入会形成组合环路（A.out → mux → A.in → A.out）。

**解决**: FeedbackMux 4个输出端加RegNext寄存器，增加1拍延迟但打断环路。这对功能正确性无影响（Sequencer按指令顺序驱动，不依赖单周期反馈）。

## F4: DmaRequestArbiter的位宽截断陷阱

**现象**: round-robin指针rrPtr溢出判断中，`U(numPllus=4, arbBits+1=3 bits).resize(arbBits=2)` 截断为 `2'b00`，导致比较条件永远为真，rrPtr始终被重置为0，round-robin失效。

**解决**: 用`arbBits+1`位宽的`nextPtrWide`与`U(numPllus, arbBits+1 bits)`直接比较，无截断。

**教训**: SpinalHDL的`.resize()`是静默截断，不会警告。涉及溢出判断时必须用足够宽的中间变量。

## F5: PlluTileTop AXI地址宽度适配

**现象**: AxiInterconnect输出32-bit地址，但各外设AXI端口地址宽度不同（GlobalCtrl=8, InterruptCtrl=4, PlluDebugBridge=14等）。直接连接会位宽不匹配编译失败。

**解决**: 编写`connectAxiWithAddrResize()`辅助函数，自动裁剪高位地址。32-bit写通道/读通道地址直接取低N位连到外设。

## F6: AXI→L2Sram适配需要手写状态机

**现象**: L2Sram的rvPort是裸信号接口（req/wr/addr/wrData/rdData/grant），不是AXI接口。AxiInterconnect slave1输出的AXI请求需要适配。

**解决**: 在PlluTileTop内手写小型状态机，将AXI读写请求转换为L2的rvPort信号。写：AXI AW+W → rvReq=1,rvWr=1 → 等grant → B响应。读：AXI AR → rvReq=1,rvWr=0 → 等grant → R响应（注意128-bit→32-bit数据提取）。

## F7: cocotb上升沿检测与信号赋值时序

**现象**: DmaRequestArbiter使用outDone上升沿检测推进rrPtr。cocotb在`RisingEdge`后立即赋值（同一delta cycle），该值在下一个posedge才被寄存器采样。若在`FallingEdge`后赋值outDone=1，下一个posedge采样时outDone与outDonePrev同时为1，上升沿检测失效。

**解决**: 在RisingEdge后赋值（标准cocotb驱动时序），确保信号变化被正确采样为上升沿。

## F8: Sequencer无实际stall机制 — DMA_WAIT/BARRIER/WAIT_DONE仅发单周期信号

**现象**: PlluUnit微程序驱动测试发现，DMA_WAIT/BARRIER/WAIT_DONE指令在Sequencer中只产生单周期脉冲信号，不会挂起PC等待done。Sequencer继续取指执行下一条指令。

**影响**: 当前Sequencer是"fire-and-forget"模型——发出请求后立即继续。这与Python仿真器的行为（阻塞等待done）不同。对于实际推理workload，如果微程序依赖DMA完成才能继续计算，需要在微程序中用LOAD_IMM+BRANCH_IF轮询状态寄存器，或在PlluUnit层加硬件stall逻辑。

**处理**: 当前cocotb测试已适配此行为。实际firmware/微程序设计时需要注意。

## F9: BMC含大Mem模块的memory_map技巧

**现象**: PlluUnit含L1Sram（64KB Mem）+ IRAM（256×32-bit Mem）+ MsgFifo Mem，直接BMC在step 1即超时（SMT求解器在Mem数组上爆炸）。

**解决**: 在.sby的`[script]`中加`memory_map`命令，将Mem内容映射为无约束的任意序列值，SMT求解器只关注控制逻辑。再配合`setundef -anyseq -undriven`消除未驱动信号。PlluUnit(depth=10)从超时降到41秒PASS。

**与Sub3方法论的差异**: Sub3的策略是"创建不含Mem的轻量包装器"。Sub5发现`memory_map`命令可以直接在原始Verilog上使用，无需额外包装器，更简洁。

## F10: cocotb层次路径预加载RISC-V固件

**现象**: PlluTileTop集成测试需要RISC-V固件，但编译riscv-gcc工具链依赖复杂。

**解决**: 通过cocotb层次路径`dut.riscvSram_1.mem0~mem3`直接写入内存内容（4个byte-lane SRAM），在复位期间完成固件预加载。手写RISC-V机器码（如`lui`+`sw`+`j`）绕过编译器依赖。

**端到端验证路径**: 手写机器码 → RiscvSram → VexRiscv取指 → AXI Interconnect → MmioDecoder → GpioCtrl → io_led，完整覆盖SoC数据通路，仅12个周期即可观察到LED变化。

## F11: MAC_CONFIG ISA编码字段偏移与代码不一致（评审C3）

**现象**: hardware_spec定义MAC_CONFIG imm[3:2]=累加模式, imm[4]=输出模式。但Sequencer代码用imm[2]作accum, imm[3]作outputMode，偏移了1位。

**修复**: `accum := d.imm(3 downto 2).orR`, `outputMode := d.imm(4)`。

**教训**: ISA编码表的位域定义必须与RTL decode逻辑逐位核对。spec review可以捕捉这类问题。

## F12: FeedbackMux config被默认值每周期清零（评审S3）

**现象**: Sequencer的`config.routeVal`只在SET_ROUTE指令执行周期有值，其余周期被默认值覆盖为0。FeedbackMux每个非SET_ROUTE周期路由配置变回全0（所有mux选mac_out）。

**修复**: PlluUnit中增加寄存器锁存路由配置。

**教训**: SpinalHDL默认值+when覆盖模式下，脉冲信号（只持续1周期）不能直接连到需要持续值的端口。凡是"配置类"信号，都需要寄存器锁存。

## F13: 数据路径简化残留 — 已修复

评审发现3个数据路径简化问题，全部已修复：

### F13a: VecAlu双操作数分离
- **问题**: a_data和b_data都连fbVecIn，两个操作数永远相同
- **修复**: a_data连反馈总线（来自上一个计算单元输出），b_data改连L1 macRdData（128-bit MAC读端口数据）
- **效果**: VEC二元运算（ADD/SUB/MUL）可使用不同操作数

### F13b: LUT range动态配置
- **问题**: range_min/max/inv硬连0，LUT归一化失效
- **修复**: 添加3个锁存寄存器，SET_LUT时从L1 macRdData低48位提取range_min(16)/range_max(16)/range_inv(16)
- **默认值**: range_min=-8.0, range_max=+8.0, range_inv=0.0625（与GELU表一致）

### F13c: MAC权重分时读取拼接
- **问题**: 256-bit权重由128-bit重复拼接，上下半权重相同
- **修复**: L1 MAC读地址根据slotCounter选择——slot 1读权重低半(weightAddr)，slot 2读权重高半(weightAddr+16)。用RegNext追踪readSync 1拍延迟，在正确时机锁存weightLow/weightHigh，最终拼接为256-bit
- **关键**: 利用L1Sram暴露的slotCounter(3 bits)输出区分时隙
