# PLLU-T1 开发指南

> 本文档指导Claude Code进行全部代码开发。配合《09_硬件规格冻结文档》使用。
> 09定义"造什么"，本文档定义"怎么造"。

---

## 1. 项目概述

PLLU-T1是一颗AI推理加速芯片。64个可编程处理单元(PLLU)通过8×8 Mesh互联，配合4颗LPDDR5 DRAM，通过GbE连接Host PC。PC端Python运行tokenizer/API/Web UI，芯片端RV32 bare-metal运行推理调度和采样。

本项目的代码包括四部分：
1. **Python功能仿真器** — ISA的可执行规范，RTL的golden reference
2. **SpinalHDL RTL** — 芯片硬件描述
3. **cocotb测试** — RTL功能验证
4. **Host Runtime** — PC端Python推理栈

---

## 2. 项目目录结构

```
pllu-chip/
├── docs/
│   ├── hardware_spec.md          # 09_硬件规格冻结文档(唯一技术规范)
│   └── dev_guide.md              # 本文档
├── sim/                           # Python功能仿真器
│   ├── __init__.py
│   ├── isa.py                    # ISA定义: opcode枚举, 编解码, 反汇编
│   ├── sequencer.py              # Sequencer仿真: PC, 寄存器, 流水线, 循环
│   ├── mac.py                    # MAC 8×8脉动阵列: W4A4/W4A8/FP16, dequant
│   ├── vec.py                    # VEC ALU 8-lane: 16种操作
│   ├── lut.py                    # LUT 256条目: 加载, 查表, 插值
│   ├── reduce.py                 # Reduce: sum/max/argmax/prefix_scan
│   ├── priority_queue.py         # 优先队列: top-k (k≤8)
│   ├── feedback.py               # 反馈总线: 4:4 mux路由
│   ├── l1_sram.py                # L1 64KB: 双缓冲, 时隙调度模型
│   ├── l2_sram.py                # L2 8MB: 32-bank, 空间划分
│   ├── dma.py                    # DMA: 基地址+偏移, 方向, 队列
│   ├── message.py                # 消息接口: 路由表, 发送/接收buffer
│   ├── barrier.py                # Barrier: 树形归约, mask分组
│   ├── pllu.py                   # 单PLLU集成: 连接所有子模块
│   ├── tile.py                   # 完整Tile: 64 PLLU + Mesh + L2 + DMA
│   ├── assembler.py              # 微程序汇编器: 助记符→32-bit编码
│   ├── disassembler.py           # 反汇编器: 32-bit→助记符(调试用)
│   └── test/
│       ├── test_isa.py           # ISA编解码测试
│       ├── test_mac.py           # MAC各精度模式正确性
│       ├── test_vec.py           # VEC所有操作码
│       ├── test_lut.py           # LUT精度(GELU/SiLU/Sigmoid)
│       ├── test_reduce.py        # Reduce各模式+多轮归约
│       ├── test_sequencer.py     # 指令执行+循环+分支+同步
│       ├── test_dma.py           # DMA传输+双缓冲
│       ├── test_gemm.py          # 完整GEMM微程序
│       ├── test_attention.py     # 单头attention(含online softmax)
│       ├── test_layernorm.py     # LayerNorm(含L2全局归约)
│       ├── test_ffn.py           # FFN(含L2 all-gather)
│       ├── test_transformer.py   # 完整单层Transformer
│       └── test_e2e.py           # 端到端: 多层推理 vs llama.cpp参考
├── rtl/                           # SpinalHDL RTL (Phase 1)
│   ├── build.sbt                 # Scala/SpinalHDL构建配置
│   ├── src/main/scala/pllu/
│   │   ├── Config.scala          # 参数化配置(NUM_PLLU, L1_SIZE等)
│   │   ├── PlluUnit.scala        # 单PLLU顶层
│   │   ├── Sequencer.scala       # Sequencer RTL
│   │   ├── MacArray.scala        # MAC 8×8脉动阵列
│   │   ├── VecAlu.scala          # VEC ALU
│   │   ├── LutUnit.scala         # LUT
│   │   ├── ReduceUnit.scala      # Reduce
│   │   ├── FeedbackMux.scala     # 反馈总线
│   │   ├── L1Sram.scala          # L1 SRAM + 时隙调度
│   │   ├── L2Sram.scala          # L2 SRAM
│   │   ├── MsgInterface.scala    # 消息接口
│   │   ├── BarrierTree.scala     # Barrier
│   │   ├── DmaController.scala   # DMA
│   │   ├── DebugUnit.scala       # 调试+计数器
│   │   ├── PriorityQueue.scala   # top-k队列
│   │   ├── MeshInterconnect.scala # Mesh互联
│   │   ├── PlluCluster.scala     # 64 PLLU集群
│   │   ├── AxiInterconnect.scala # AXI总线
│   │   ├── PlluTileTop.scala     # 芯片顶层
│   │   └── cdc/                  # CDC标准模块
│   │       ├── AsyncFifo.scala
│   │       ├── Sync2FF.scala
│   │       ├── HandshakeSync.scala
│   │       └── PulseSync.scala
│   └── src/test/scala/pllu/      # SpinalHDL单元测试
├── test/                          # cocotb集成测试 (Phase 1-2)
│   ├── cocotb_tests/
│   │   ├── test_mac_array.py
│   │   ├── test_sequencer.py
│   │   ├── test_pllu_unit.py
│   │   ├── test_dma.py
│   │   ├── test_tile_top.py
│   │   └── test_e2e_inference.py
│   └── Makefile                   # Verilator仿真配置
├── firmware/                      # RISC-V固件 (Phase 2)
│   ├── src/
│   │   ├── main.c                # 主循环
│   │   ├── init.c                # 启动初始化(DRAM/lwIP/DHCP)
│   │   ├── inference.c           # 推理调度(加载微程序/启动PLLU/采样)
│   │   ├── sampling.c            # top-k采样(从L2读logits)
│   │   ├── protocol.c            # Host通信协议解析
│   │   ├── dma_mgr.c             # DMA管理(基地址配置/参数表填充)
│   │   ├── sd_load.c             # microSD模型加载
│   │   ├── watchdog.c            # 看门狗+PLLU活跃检测
│   │   ├── error.c               # 错误处理
│   │   └── gdbserver.c           # GDB stub(TCP:3333)
│   ├── include/
│   │   ├── mmio.h                # MMIO寄存器地址定义(对应spec §5)
│   │   ├── pllu_regs.h           # PLLU控制寄存器
│   │   └── protocol.h            # 协议消息类型定义
│   ├── linker.ld                  # 链接脚本(内存布局)
│   └── Makefile                   # RISC-V交叉编译
├── host/                          # Host PC Runtime (Phase 2-3)
│   ├── pllu_runtime/
│   │   ├── __init__.py
│   │   ├── discovery.py          # Tile发现(UDP广播)
│   │   ├── tile_client.py        # Tile TCP通信
│   │   ├── tokenizer.py          # Tokenizer封装
│   │   ├── sampler.py            # 备用PC端采样(调试用)
│   │   ├── model_manager.py      # 模型下载/转换/部署
│   │   ├── cluster.py            # 多Tile集群管理
│   │   ├── scheduler.py          # 推理调度(PP/EP分配)
│   │   └── api_server.py         # FastAPI OpenAI兼容API
│   ├── web_ui/                    # React SPA (最简)
│   ├── tools/
│   │   ├── pllu_debug.py         # 交互式调试CLI
│   │   ├── pllu_trace.py         # 推理trace分析
│   │   ├── pllu_compare.py       # vs llama.cpp精度对比
│   │   ├── gguf_to_pllu.py       # GGUF→.pllu格式转换
│   │   └── benchmark.py          # 性能基准测试
│   └── setup.py
├── fpga/                          # FPGA验证 (Phase 2)
│   ├── constraints/               # 引脚约束/时钟约束
│   ├── scripts/                   # Vivado TCL脚本
│   └── README.md
└── README.md
```

---

## 3. 技术栈

```
仿真器:      Python 3.10+, numpy, pytest
RTL:         Scala 2.12, SpinalHDL 1.10+, sbt
RTL仿真:     Verilator (C++, 开源, cycle-accurate)
Testbench:   cocotb (Python驱动Verilator)
波形:        GTKWave
固件:        C, riscv32-unknown-elf-gcc
Host:        Python 3.10+, FastAPI, React
FPGA:        Vivado 2024.x (Xilinx, 免费WebPack)
版本控制:    Git
CI:          GitHub Actions (pytest + Verilator regression)
```

---

## 4. 开发顺序和验收标准

### Phase 0: 仿真器 (第1-2周)

**开发顺序 — 每一步都必须通过测试后再进入下一步：**

```
Step 1: isa.py + assembler.py + test_isa.py
  验收: 35条指令编码/解码往返一致, 汇编"LOAD_IMM R1, 42"→0x04100002A→反汇编回原文

Step 2: sequencer.py + test_sequencer.py
  验收: NOP/LOAD_IMM/MOVE/ADD_R/BRANCH_IF/LOOP正确执行
        3级嵌套循环(10×5×3=150次)计数正确
        HALT停止, WAIT_DONE挂起

Step 3: mac.py + test_mac.py  
  验收: 8×8 W4A4矩阵乘 = numpy参考值(INT32累加)
        W4A8模式正确
        FP16模式 vs numpy.float16差异<1ULP
        dequant: INT32×FP16 scale → FP16结果正确

Step 4: vec.py + test_vec.py
  验收: 16种操作码各3个测试用例, 含边界值(overflow/zero/negative)
        GATHER/SCATTER索引正确
        SCALE广播乘正确

Step 5: lut.py + test_lut.py
  验收: 加载GELU/SiLU/Sigmoid表 → 查表+线性插值
        vs numpy实现的最大绝对误差 < 2^-10 (FP16精度)

Step 6: reduce.py + priority_queue.py + test_reduce.py
  验收: SUM/MAX/ARGMAX对8个随机值正确
        PREFIX_SUM正确
        多轮归约(256个值做全局ARGMAX): 正确的索引和值
        优先队列: push 100个值, pop得到top-8, 排序正确

Step 7: feedback.py + l1_sram.py + dma.py
  验收: SET_ROUTE配置后数据正确路由
        L1双缓冲: SWAP_BUFFER后地址映射正确切换
        DMA: 模拟DRAM→L1传输, 数据一致

Step 8: message.py + barrier.py
  验收: 消息发送/接收/路由表匹配
        WAIT_MSG挂起直到匹配消息到达
        Barrier: 64个"完成"信号全到达后释放

Step 9: pllu.py (单PLLU集成)
  验收: 手写GEMM微程序(8×8矩阵乘) → 结果正确
        手写activation微程序(LUT查GELU) → 结果正确

Step 10: tile.py + test_gemm.py + test_attention.py + test_transformer.py
  验收: 64 PLLU协作完成:
    - GEMM [4096×4096]×[4096×1] → 结果vs numpy余弦相似度>0.99
    - 单头attention(含online softmax, KV Cache) → 正确
    - LayerNorm(含L2全局归约) → 正确
    - 完整单层Transformer → vs llama.cpp余弦相似度>0.99
```

### Phase 1: RTL (月3-7)

**每个模块的开发流程：仿真器先行→RTL实现→cocotb对比**

```
月3: MacArray.scala + VecAlu.scala + LutUnit.scala + ReduceUnit.scala
  cocotb: 用仿真器生成输入/参考输出 → 驱动RTL → 对比

月4: Sequencer.scala + FeedbackMux.scala + MsgInterface.scala
  cocotb: 执行相同微程序 → RTL输出 vs 仿真器输出逐周期对比

月5: L1Sram.scala(含时隙调度) + DmaController.scala + BarrierTree.scala
  cocotb: DMA传输+双缓冲切换, barrier同步

月6: 集成RV32(VexRiscv) + AxiInterconnect + GbE(LiteEth) + SD
  cocotb: RISC-V启动→MMIO读写→PLLU控制

月7: PlluTileTop.scala + 全芯片cocotb回归测试
  验收: 仿真器的所有test case在RTL上也通过
```

### Phase 2: FPGA (月7-10)

```
月7-8: 8 PLLU配置上FPGA(Alinx AXU15EG), DDR4集成
月9:   GbE通信, Host Runtime基础版
月10:  端到端demo: Qwen-0.5B推理, 浏览器对话

验收: 
  Qwen-0.5B decode ≥ 30 tok/s (DDR4 ~10GB/s)
  生成文本有意义(非乱码)
  浏览器可访问Web UI对话
```

---

## 5. 关键设计约束 (编码时必须遵守)

### 5.1 CDC规则
- **所有跨时钟域信号只通过4种标准模块穿越**: async_fifo, sync_2ff, handshake_sync, pulse_sync
- **禁止直接连线穿越时钟域**
- 时钟域: clk_core(500MHz), clk_dram(PHY驱动), clk_io(125MHz)

### 5.2 L1 SRAM访问规则
- **单端口, 固定时隙调度**: 周期0,4=MAC读激活; 周期1,2=MAC读权重; 周期3,5,6=DMA; 周期7=调试
- 双缓冲: active_buf XOR addr[15], 计算和DMA永远不访问同一半区
- 参数表: Buffer A最高512B(0x7E00-0x7FFF)预留给层参数

### 5.3 消息接口约束
- **最大payload 256B, 仅用于控制信号**
- 大数据(hidden state/激活值/权重)通过L2共享或DMA
- MoE dispatch/combine通过L2, 不通过消息

### 5.4 微程序约束
- 指令RAM 256条, 单层Transformer约236条, 余量20条
- 32层通过LOOP复用同一段代码(不展开)
- PLLU ID通过第0条指令的LOAD_IMM立即数传入
- KV Cache写入: 仅pllu_id%4==0的PLLU执行(GQA 4:1)

### 5.5 采样路径
- logits通过DMA从DRAM搬到L2 logits缓冲区(0x7F0000-0x7FFFFF)
- RISC-V通过AXI从L2(0x2000_0000+0x7F0000)逐个读logit做top-k
- 不拷贝到RISC-V SRAM(放不下)

### 5.6 参数化
- 所有硬件参数通过Config对象传递, 不硬编码
- FPGA版: NUM_PLLU=8, L1=32KB, L2=256KB, DDR4
- ASIC版: NUM_PLLU=64, L1=64KB, L2=8MB, LPDDR5

---

## 6. 测试策略

```
三层验证:
  Layer 1: Python仿真器内部测试 (pytest)
    覆盖: ISA正确性, 每个计算单元, 微程序级
    标准: 100% ISA指令覆盖, vs numpy参考值

  Layer 2: cocotb RTL测试 (Verilator)
    覆盖: 每个Scala模块的功能
    方法: 仿真器生成输入+参考输出 → 驱动RTL → 逐周期对比
    标准: 代码覆盖率>95%, RTL输出 == 仿真器输出

  Layer 3: FPGA端到端 (真实硬件)
    覆盖: 完整推理
    标准: 生成token与llama.cpp一致(或在top-5内)

交叉验证:
  仿真器 vs RTL: 相同微程序, 相同输入 → 输出必须bit-exact
  仿真器 vs llama.cpp: 逐层余弦相似度>0.99
```

---

## 7. IP和外部依赖

```
开源IP (直接使用):
  VexRiscv    — RISC-V RV32IMC核心 (SpinalHDL, MIT)
  LiteDRAM    — DRAM控制器 (Migen→Verilog, BSD)
  LiteEth     — GbE MAC (Migen→Verilog, BSD)

  集成方式: LiteDRAM/LiteEth用Migen生成Verilog, 作为黑盒在SpinalHDL中实例化

需授权IP (ASIC阶段):
  LPDDR5 PHY  — foundry或第三方 ($50-150K)
  PLL         — foundry PDK附带或$10-20K

FPGA阶段替代:
  DRAM: Vivado DDR4 MIG IP (免费)
  GbE: Vivado AXI Ethernet IP 或 LiteEth
```

---

## 8. .pllu模型文件格式

```
文件结构:
  Header (256B):
    magic[4]        = "PLLU"
    version[2]      = 0x0001
    model_name[64]  = UTF-8字符串
    num_layers[2]   = 层数
    hidden_dim[2]   = 隐藏维度
    num_heads[2]    = Q头数
    num_kv_heads[2] = KV头数
    head_dim[2]     = 头维度
    ffn_dim[4]      = FFN中间维度
    vocab_size[4]   = 词表大小
    quant_type[1]   = 0=W4A4, 1=W4A8, 2=FP16
    num_experts[2]  = MoE专家数(Dense=0)
    top_k_experts[1]= 激活专家数
    padding[...]    = 填充到256B
    
  Microprogram Section:
    num_programs[2]
    per program:
      type[1]       = 0=dense_layer, 1=moe_layer, 2=embedding, 3=lm_head
      length[2]     = 指令数
      instructions[length×4B]
  
  Weight Section:
    per layer:
      layer_type[1]
      per weight_block:
        name_len[1], name[N]   = "q_proj", "k_proj", etc.
        shape[2×ndim]          = 维度
        scale_type[1]          = 0=per-tensor, 1=per-channel, 2=per-block-32
        scales[N×2B]           = FP16 scale值
        data[N×0.5B/1B/2B]    = 量化后权重, 4KB对齐
```

---

## 9. 常用参考

```
性能目标 (单Tile, 87GB/s, 500MHz):
  Llama 1B decode:  140 tok/s
  Llama 8B decode:  22 tok/s
  Llama 8B TTFT(512): ~486ms (W4A4)

FPGA性能目标 (8 PLLU, DDR4 ~10GB/s):
  Qwen 0.5B decode: ~40 tok/s

硬件资源:
  芯片面积: ~40.8 mm²
  PLLU门数: ~15.5mm² / 64 = ~0.24mm² / PLLU ≈ 240K gates/PLLU (含SRAM)
  Sequencer: ~13K gates
  MAC+dequant: ~5K gates
  调试: ~600 gates
  总PLLU逻辑(无SRAM): ~20K gates
```

---

*本文档配合hardware_spec.md使用。两份文档是Claude Code开发的全部输入。*
