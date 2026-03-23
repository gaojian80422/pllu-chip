# E2E 推理全链路发现

## 日期: 2026-03-23

## 概述

首次实现 prompt → tokenize → compile → assemble → simulate → sample → detokenize 全链路。
Tiny 模型（hidden=64）和 Qwen2.5-0.5B（hidden=896）均能运行，但 Qwen 输出无意义（lowering 代码生成问题）。

## 关键发现

### F1: torch-mlir 对真实模型的支持比预期好

Qwen2.5-0.5B 完整 decoder layer 可成功 trace（59MB linalg IR）。
关键技巧: 用 QwenLayerWrapper 将 rotary_emb 内化，简化接口为只接受 hidden_states。
SDPA 需通过 decomposition_table 分解，attn_implementation="eager" 不够。

### F2: GQA attention 的 19 个未匹配 op 本质简单

诊断后发现不是复杂的注意力 pattern，而是:
- 14 个精度转换（arith.truncf/extf，FP32↔FP16）
- 3 个预计算（math.cos/sin/fpowi，RoPE 相关）
- 2 个一元运算（arith.negf）

全部通过 passthrough 或简单 matcher 解决。**不需要复杂的注意力 pattern 识别。**

### F3: 微程序组装器设计正确

单层 77 条指令 → 组装后 81 条（LOOP_START + body + BARRIER + SWAP_BUFFER + LOOP_END + HALT）。
远在 IRAM 256 限制内。layer_loop 在仿真器中正确执行 24 层循环。

### F4: LUT/MAC 寄存器复用是编译器代码生成的设计缺陷

R9 同时用于 SET_LUT 表地址和 MAC_START 输入地址。MAC 写回结果到 L1[R9*16] 破坏 LUT 头部数据。
**根因: lowering.py 的 L1 slot 分配策略过于简单，所有操作共用固定地址。**
临时绕过: 推理驱动预加载 LUT 表到 PLLU，SET_LUT 读到无效数据时回退到预加载表。

### F5: MAC numpy 批量优化效果惊人

原始 FP16 MAC（Python 逐元素循环，k=896×8 lane）: >5 分钟/token。
优化后（numpy.matmul，float32 累加）: ~5 秒/token。**约 100x 加速。**
这说明 Python 仿真器的瓶颈是循环开销，不是算法复杂度。

### F6: L1 OOB 是普遍问题而非边界情况

MAC k_count=896 需要 112KB 权重数据，但 L1 只有 32KB 每半区。
这不是特殊情况——任何 hidden_dim > 256 的真实模型都会遇到。
**lowering 必须生成 K 维分块循环，这是核心代码生成问题。**

### F7: 权重分片逻辑简单但必要

64 PLLU tensor parallel: 每个 PLLU 按 output_dim 分行。
Q/O proj: [14, 896], K/V: [2, 896], FFN gate/up: [76, 896]。
当前由推理驱动 Python 做分片，最终应由编译器/加载器在 DMA 层面处理。

### F8: RoPE 表大小需要限制

Qwen max_position_embeddings=32768，RoPE 表 = 2×32768×64×2B = 8MB，超出 L2 的 512KB RoPE 区域。
限制 max_seq_len=2048 后表大小 512KB，刚好适配。对 demo 足够（几十个 token）。
生产环境可能需要流式加载或更大 L2 RoPE 区域。

## 影响

lowering pass 是从"能跑"到"正确输出"的最后一环。需要重新设计:
1. K 维分块: 每次 DMA K_tile 块权重到 L1，多次 MAC_START 累加
2. M 维分块: ceil(local_dim/8) 次 MAC 调用
3. L1 slot 分配: 不同投影不同地址，或分时复用
4. DMA 流水: 权重 DMA 与 MAC 计算重叠（双缓冲的真正用途）
