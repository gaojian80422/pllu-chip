# Phase 1 Sub5 顶层集成 — 发现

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
