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
│   │   ├── gguf_to_pllu.py       # GGUF→.pllu (Phase 2, 最快落地路径)
│   │   ├── onnx_to_pllu.py       # ONNX→.pllu (Phase 3, 通用路径)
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
  验收: 42条指令编码/解码往返一致, 汇编"LOAD_IMM R1, 42"→编码→反汇编回原文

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
  验收: 实现带范围配置的LUT (range_min, range_max, 256条FP16)
        预置表:
          GELU:       range [-8, 8]
          SiLU:       range [-12, 12]
          Sigmoid:    range [-12, 12]
          Exp:        range [-17, 11]
          Tanh:       range [-4, 4]
          Reciprocal: range [0.001, 1000] (对数间距)
        每种函数: 查表+线性插值 vs numpy, 最大绝对误差 < 2^-10 (FP16精度)
        边界测试: 输入超出range时正确clamp到边界table值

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

### 5.7 多模态(图片/视频)支持
- 硬件和ISA零改动。多模态LLM的Vision Encoder输出是标准token序列。
- Patch Embedding (Conv2D kernel=stride) 等价于MatMul, MAC直接执行。
- ViT Transformer层复用标准微程序模板。
- v1推荐: Host端做图片预处理+Patch Embedding, 传embedding给Tile。
  Tile不感知文本/视觉token区别, 只看到更长的序列。
- 协议扩展: Host端可选新增消息类型传原始patch数据, 或直接在
  INFERENCE_START中传token embedding而非token ID。

### 5.8 多芯片板卡
- PLLU-T1芯片零改动。板载GbE交换芯片($3)实现chip-to-chip互联。
- 板内延迟和外部交换机一样(~140μs, GbE协议栈主导)。
- 固件/Host Runtime不感知同板/跨板, 每颗芯片独立IP。
- v2如加SerDes, 板内通信可加速70×(对4+Tile长prompt Prefill有意义)。

---

## 6. 验证策略

### 6.1 五层验证体系

```
Layer 1: Python仿真器内部测试 (pytest) — Phase 0
  覆盖: ISA正确性, 每个计算单元, 微程序级, 算法级(Transformer)
  标准: 100% ISA指令覆盖, vs numpy参考值
  角色: RTL开发的黄金参考(golden reference)

Layer 2: cocotb RTL功能验证 (Verilator) — Phase 1
  覆盖: 每个SpinalHDL模块的功能正确性
  方法: 仿真器生成输入+参考输出 → 驱动RTL → 结果对比
  标准: RTL输出 == 仿真器输出(bit-exact)

Layer 3: 形式验证 (SymbiYosys) — Phase 1
  覆盖: 控制逻辑的数学正确性证明(仿真无法穷举的状态空间)
  重点模块和验证属性:
    Sequencer FSM:    无死锁, PC不越界(0-255), 循环栈不溢出
    DMA状态机:        队列不溢出/下溢, 传输完成后必回idle
    Barrier树:        所有到达后必释放, 超时必触发error
    L1时隙调度:       8周期轮转无冲突, MAC/DMA永不同时访问同bank
    消息路由:         FIFO不溢出/下溢, 路由失败必置error位
    双缓冲:           active_buf翻转后地址映射正确
  工具: SymbiYosys(开源) + SpinalHDL formal API
  方法: BMC(有界模型检查) + k-induction

Layer 4: 静态分析 (Lint + CDC + RDC) — Phase 1
  4a. Lint检查:
    工具: Verilator --lint-only 或 SpinalHDL内建检查
    捕获: 位宽不匹配, 未驱动信号, 锁存器推断, 未使用端口
  4b. CDC分析 (跨时钟域 — 流片必须):
    时钟域: clk_core(500MHz) ↔ clk_dram(PHY) ↔ clk_io(125MHz)
    规则: 所有跨域信号只走4种标准模块(async_fifo/sync_2ff/handshake/pulse)
    工具: SpinalHDL ClockingArea自动检查 + 人工审查CDC报告
    验证: 每条跨域路径有且仅有一种同步器, 无组合逻辑穿越
  4c. RDC分析 (复位域交叉):
    检查: 异步复位释放顺序, 复位域交叉点同步

Layer 5: FPGA原型验证 (真实硬件) — Phase 2
  覆盖: 系统级集成, 真实时钟和时序
  方法: 8 PLLU配置上FPGA, 跑真实推理工作负载
  标准: 生成token与llama.cpp一致(或在top-5内)
  优势: 比仿真快1000×, 能发现仿真遗漏的集成问题
```

### 6.2 交叉验证矩阵

```
仿真器 vs RTL:       相同微程序+相同输入 → 输出bit-exact (cocotb)
仿真器 vs llama.cpp: 逐层余弦相似度>0.99 (pytest)
RTL vs 形式:         控制逻辑属性无违反 (SymbiYosys)
RTL vs 门级:         综合后仿真 vs RTL仿真结果一致 (后端阶段)
```

### 6.3 验证工具清单

```
Phase 0 (仿真器):
  pytest, numpy                          — 功能测试和参考值

Phase 1 (RTL):
  Verilator                              — RTL仿真引擎(cycle-accurate, 开源)
  cocotb                                 — Python测试驱动框架
  SymbiYosys + yosys-smtbmc              — 形式验证(BMC/k-induction)
  SpinalHDL formal API                   — 内建形式验证支持
  GTKWave                                — 波形查看器
  Verilator --lint-only                  — RTL lint检查

Phase 2 (FPGA+后端):
  Vivado                                 — FPGA综合+布局布线
  门级仿真(Verilator + SDF)              — 带时序标注的功能验证
```

### 6.4 风险等级与验证覆盖

```
致命风险 (必须多层验证覆盖):
  CDC bug (clk_core↔clk_dram)            → Layer 4b(CDC分析) + Layer 3(形式)
  FSM死锁 (Sequencer/DMA/Barrier)        → Layer 3(形式) + Layer 2(cocotb)
  MAC计算精度错误                          → Layer 2(cocotb bit-exact) + Layer 1(numpy)

高风险:
  L1时隙仲裁冲突                           → Layer 3(形式) + Layer 2(cocotb)
  Barrier树不释放/误释放                    → Layer 3(形式)
  DMA地址越界/传输错误                      → Layer 2(cocotb) + Layer 3(断言)

中风险:
  消息路由丢失/乱序                         → Layer 2(约束随机) + Layer 3(FIFO属性)
  双缓冲地址映射错误                        → Layer 2(cocotb) + Layer 1(pytest)

低风险:
  调试单元功能                              → Layer 2(cocotb)
  性能计数器                                → Layer 2(cocotb)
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
    rope_dim[2]       = RoPE维度 (通常=head_dim/2)
    max_seq_len[4]    = 最大序列长度
    padding[...]    = 填充到256B
    
  Microprogram Section:
    num_programs[2]
    per program:
      type[1]       = 0=dense_layer, 1=moe_layer, 2=embedding, 3=lm_head
      length[2]     = 指令数
      instructions[length×4B]
  
  RoPE Table Section:
    cos_table[max_seq_len × rope_dim × 2B]  FP16
    sin_table[max_seq_len × rope_dim × 2B]  FP16
    (由编译工具预计算: cos/sin(pos × freq[i]), freq[i]=1/10000^(2i/head_dim))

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

## 9. 编译器路径

三条路径, 分阶段实现, 输出相同的.pllu文件:

```
Phase 2: GGUF直转 (gguf_to_pllu.py, ~1000行Python)
  输入: llama.cpp量化好的GGUF文件(Q4_K_M/Q4_K_S)
  方法: 读GGUF权重+元数据, 按模型结构(Llama/Qwen/Phi)选择微程序模板
  覆盖: 结构已知的模型(Llama 1-8B, Qwen 0.5-3B, Phi-2/3)
  优点: 最快能跑, 量化已做好, 不依赖ONNX/PyTorch

Phase 3: ONNX编译器 (onnx_to_pllu.py, ~3000行Python)
  输入: ONNX模型文件(推荐opset 23+, 含Attention/RotaryEmbedding高级算子)
  方法: 遍历ONNX图, 每种算子映射到PLLU微程序模板
  覆盖: 任何能导出为ONNX的模型
  优点: 通用; opset23高级算子免去模式匹配
  限制: MoE动态路由需分解为标准算子; INT4量化需编译时处理或GGUF辅助

Phase 4+: MLIR后端 (需团队, 3-6人月)
  输入: torch-mlir或onnx-mlir的Linalg IR
  方法: PLLU MLIR Dialect + 自动tiling/fusion
  优点: 全局优化, 最高性能
  限制: 需要MLIR专业知识和更多人力

三条路径共享:
  .pllu文件格式(§8)
  微程序模板库(sim/中验证过的GEMM/Attention/FFN/LayerNorm模板)
  量化scale格式
```

---

## 10. 常用参考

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
