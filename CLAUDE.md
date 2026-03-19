# PLLU-T1 AI推理加速芯片项目

## 项目简介

PLLU-T1是一颗28nm AI推理加速芯片。64个可编程处理单元(PLLU)通过8×8 Mesh互联，配合4颗LPDDR5-6400 DRAM(87GB/s)，通过GbE连接Host PC进行LLM推理。

当前阶段：**Phase 0 — Python功能仿真器开发**

## 关键文档

- `docs/hardware_spec.md` — **硬件规格冻结文档**（唯一技术规范，812行）。ISA编码、模块接口、寄存器映射、时钟域、数据流全部在此。任何编码问题先查此文档。
- `docs/dev_guide.md` — **开发指南**（开发方法，396行）。目录结构、开发顺序、验收标准、设计约束。

## 当前任务：Python功能仿真器

按 `docs/dev_guide.md` §4 Phase 0 的 Step 1-10 顺序开发。每一步必须通过测试后再进入下一步。

### 开发顺序

```
Step 1:  sim/isa.py + sim/assembler.py + sim/disassembler.py + sim/test/test_isa.py
Step 2:  sim/sequencer.py + sim/test/test_sequencer.py
Step 3:  sim/mac.py + sim/test/test_mac.py
Step 4:  sim/vec.py + sim/test/test_vec.py
Step 5:  sim/lut.py + sim/test/test_lut.py
Step 6:  sim/reduce.py + sim/priority_queue.py + sim/test/test_reduce.py
Step 7:  sim/feedback.py + sim/l1_sram.py + sim/dma.py + 相关测试
Step 8:  sim/message.py + sim/barrier.py + 相关测试
Step 9:  sim/pllu.py (单PLLU集成) + sim/test/test_gemm.py
Step 10: sim/tile.py + sim/test/test_attention.py + test_layernorm.py + test_transformer.py
```

### 验收标准

- ISA：35条指令编解码往返一致
- MAC：W4A4/W4A8/FP16三种模式 vs numpy参考值bit-exact
- 完整Transformer层：vs llama.cpp参考余弦相似度 > 0.99
- 所有测试用 `pytest sim/test/` 运行

## 技术栈

- Python 3.10+, numpy, pytest
- 后续阶段: SpinalHDL (Scala), Verilator, cocotb

## 架构速览

```
芯片: 64 PLLUs (8×8 Mesh) + 8MB L2 SRAM + 4颗LPDDR5 + GbE + RV32IMC
时钟: 500MHz | 功耗: 5.8W | 面积: ~40mm² | 封装: FCBGA-400

每PLLU内部:
  Sequencer (35条指令, 256条IRAM, 16×16-bit寄存器)
  → MAC Array (8×8脉动阵列, W4A4/W4A8/FP16, 含dequant+权重双缓冲)
  → VEC ALU (8-lane, 16种操作)
  → LUT (256条目, 插值)
  → Reduce (sum/max/argmax/prefix_scan)
  ↑——— 反馈总线 4:4 mux 128-bit ———↑
  L1 SRAM: 64KB 单端口 8-bank 双缓冲 固定时隙调度
  消息接口: 4端口邻居直连, 仅控制信号(<256B), 大数据走L2
```

## 关键设计约束

1. **ISA**: 32-bit固定宽度, 6-bit opcode, 16个16-bit寄存器, 14-bit立即数
2. **DMA地址**: 16-bit偏移 × 16 + 32-bit基地址寄存器(RISC-V MMIO配置)
3. **MAC输出**: INT32累加 → dequant(×FP16 scale) → FP16输出
4. **L1 SRAM**: 单端口, 固定8周期时隙轮转(MAC读/权重读/DMA写/调试)
5. **双缓冲**: addr[15] XOR active_buf, 计算和DMA永远不同半区
6. **消息接口**: 最大256B, 仅控制信号。大数据通过L2共享。
7. **KV Cache写入**: 仅 pllu_id % 4 == 0 的PLLU写(GQA 4:1)
8. **采样**: logits DMA到L2, RISC-V从L2(AXI 0x2000_0000)读取做top-k
9. **层循环**: PLLUs自主执行32层(参数表在L1 0x7E00-0x7FFF), 不需RISC-V层间介入

## 运行测试

```bash
cd pllu-chip
pip install -e ".[dev]"
pytest sim/test/ -v
```
