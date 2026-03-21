# 全工程 Simplify 审查发现

## 审查范围

~32K行源码(Python sim + Scala RTL), 排除archive和生成的Verilog。
三个并行审查Agent: 代码复用 / 代码质量 / 效率。

## 已修复

### F1 Python sim缺少L2_LOAD_V/L2_STORE_V (HIGH — 功能缺陷)

ISA 0x06/0x07已在isa.py和RTL Sequencer.scala中实现，但sim/sequencer.py的_execute()没有对应分支，会触发error_illegal_inst。同时sim/test/test_sequencer.py的保留指令测试仍用0x06。

**修复**: sequencer.py添加L2_LOAD_V/L2_STORE_V处理 + pllu.py添加_on_l2_load_v/_on_l2_store_v回调 + 测试改用0x3E。

### F2 测试工具函数重复~20次 (HIGH — 复用)

cosine_similarity(7x), numpy_silu(4x), softmax_fp32(3x), numpy_layernorm(3x)在7个测试文件中各自定义。

**修复**: 新建sim/test/test_utils.py, 7个文件改为import。

### F3 INT4解包逻辑重复 (MEDIUM — 复用)

pllu.py中_unpack_int4_weights和_unpack_int4_activations有90%相同代码，仅reshape shape不同。

**修复**: 合并为_unpack_int4(data, shape)静态方法。

### F4 热路径numpy开销 (MEDIUM — 性能)

- _write_reg()每次创建numpy数组做16-bit截断 → 改为纯Python整数运算
- 寄存器文件/IRAM用numpy数组存储, 每次读写涉及numpy标量转换 → 改为Python list
- L1 read_word/write_word用np.frombuffer/np.array → 改为直接字节操作

### F5 Tile默认DRAM 256MB (MEDIUM — 内存)

大多数测试只用几KB DRAM，但默认分配256MB bytearray。

**修复**: 默认值从256MB降为1MB。

## 已记录未修复 (P2)

### F6 RTL ctrStallMsg/ctrStallBar死计数器

PlluUnit.scala中声明并通过debug端口暴露，但从未被写入（所有stall周期计入ctrStallDma）。需要根据stallWait值区分stall原因。

### F7 DmaRequestArbiter/PlluL2Bridge round-robin重复 (~100行Scala)

完全相同的仲裁核心: rrPtr, last-writer-wins遍历, winId锁存, 上升沿检测, 指针更新。仅payload信号不同。可提取泛型RoundRobinArbiter[T]。

### F8 AxiInterconnect/MmioDecoder AXI-Lite crossbar重复 (~160行Scala)

写通道状态机(IDLE/WAIT_B)和读通道状态机(IDLE/WAIT_R)几乎逐行相同，仅地址解码不同。可提取参数化AxiLiteCrossbar。

### F9 PlluTileTop AXI-Lite slave adapter重复4次

l2AxiAdapter/dramAxiAdapter/dmaAxiSlave/axiLiteStub都实现相同的AXI-Lite写通道握手。

### F10 6个外设的AXI-Lite写检测样板代码重复

Timer/Interrupt/GlobalCtrl/SD/SPI/UART各自提取axiWValid/axiWReady并构造writeTo条件。

### F11 cocotb test reset_dut()重复~34次

各测试文件各自实现reset逻辑，核心模式(clock启动+reset置位+N周期+释放)相同。

### F12 FeedbackBus实例化但未参与数据路径

pllu.py创建self.feedback并绑定set_route回调，但无计算回调使用feedback.get_input()/set_output()。

### F13 L1/L2 SRAM read_block/write_block缺少越界检查

L1静默返回短数组，L2静默wrap。check_bounds存在但未被自动调用。

### F14 Sequencer回调缺失时静默跳过

关键操作(MAC_START/DMA_REQ等)未注册回调时静默不执行，可能掩盖集成错误。
