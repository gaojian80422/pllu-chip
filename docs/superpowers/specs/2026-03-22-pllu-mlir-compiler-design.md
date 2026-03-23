# PLLU-T1 MLIR 编译器设计文档

> 日期: 2026-03-22
> 状态: 设计文档
> 前置: 深度验证总计划 Phase 0（编译器）
> 关联: hardware_spec.md v2.1, dev_guide.md §9

## 1. 概述

### 1.1 目标

基于 MLIR 框架的全栈编译器，支持三条输入路径（GGUF/ONNX/PyTorch），输出 .pllu 二进制文件和多 Tile 部署包。通过 15 个优化 Pass 实现高性能 LLM 推理代码生成。

### 1.2 设计选择

- **架构**: 方案 A — 全栈 MLIR，两层自定义 Dialect（PlluHigh 算子级 + PlluLow 指令级）
- **实现语言**: 混合 C++/Python（约 20/80），C++ 仅用于 Dialect 定义（TableGen/ODS），其余全部 Python
- **三条输入路径**: GGUF 快速转换（不走 MLIR）+ ONNX（onnx-mlir）+ PyTorch（torch-mlir）
- **工具链版本**: LLVM/MLIR 19.x, ONNX opset 23+, PyTorch 2.6.x, torch-mlir 匹配版本

### 1.3 范围

**包含**:
- GGUF → .pllu 快速转换器
- ONNX/PyTorch → MLIR → PlluHigh → PlluLow → .pllu 全编译管线
- 15 个优化 Pass（算子融合、tiling、DMA 调度、寄存器分配、指令调度等）
- 多 Tile Pipeline Parallel 部署包生成
- 静态验证（7 项检查）
- vs 仿真器自动验证集成

**不包含**:
- FPGA/ASIC 后端综合
- 运行时 JIT 编译
- 训练支持（仅推理）

## 2. 编译管线总览

```
                    ┌─────────────┐
                    │  GGUF 文件   │ (快速路径，不走MLIR)
                    └──────┬──────┘
                           ↓
                    gguf-to-pllu.py (~1000行)
                           ↓
           ┌───────────────┼───────────────┐
           │               ↓               │
┌──────────┴──┐   ┌───────────────┐   ┌────┴────────┐
│  ONNX 模型   │   │ PyTorch 模型  │   │   共享后端   │
└──────┬──────┘   └───────┬───────┘   │             │
       ↓                  ↓           │ weight_pack │
  onnx-mlir          torch-mlir      │ rope_gen    │
       ↓                  ↓           │ pllu_writer │
  ┌────┴──────────────────┴────┐      │ deploy_gen  │
  │     tosa / linalg IR       │      └─────┬───────┘
  └────────────┬───────────────┘            │
               ↓                            │
  ┌────────────────────────────┐            │
  │      PlluHigh Dialect       │           │
  │  (算子级: ~20 ops)          │           │
  └────────────┬───────────────┘            │
               ↓  tiling / fusion /         │
               ↓  buffer alloc / scheduling │
  ┌────────────────────────────┐            │
  │      PlluLow Dialect        │           │
  │  (指令级: 42 ops = ISA)     │           │
  └────────────┬───────────────┘            │
               ↓  regalloc / inst sched /   │
               ↓  peephole / verify         │
  ┌────────────────────────────┐            │
  │       .pllu 二进制          │←───────────┘
  └────────────┬───────────────┘
               ↓
  ┌────────────────────────────┐
  │    Deployment Package       │
  │  (per-tile .pllu + config)  │
  └────────────────────────────┘
```

## 3. PlluHigh Dialect 设计

### 3.1 Op 清单 (~20 ops)

```
=== 计算密集 ===
pllu_high.gemm           通用矩阵乘，含 tiling 参数
pllu_high.attention       完整 Attention（QKV投影+分数+softmax+加权）
pllu_high.ffn             FFN（gate+up+down+activation）
pllu_high.moe_ffn         MoE FFN（router+dispatch+experts+combine）

=== 归一化 ===
pllu_high.layer_norm      LayerNorm（含L2全局归约+Barrier）
pllu_high.rms_norm        RMSNorm（1次归约）

=== 激活函数 ===
pllu_high.softmax         多步Softmax
pllu_high.activation      通用激活（gelu/silu/sigmoid/tanh/exp，attr区分）

=== 逐元素 ===
pllu_high.elementwise     通用逐元素（覆盖全部14种VEC ALU操作，attr区分）
                          算术: add/sub/mul  比较: max/min  一元: abs/neg
                          数据: select/gather/scatter/clamp/scale
                          转换: cast_i4_f16/cast_f16_i4
pllu_high.rope            RoPE旋转位置编码

=== 归约 ===
pllu_high.reduce          归约（sum/max/argmax，含hierarchical展开）
pllu_high.topk            Top-K（PQ硬件队列，k≤8）

=== 数据移动 ===
pllu_high.dma_load        DRAM/L2 → L1
pllu_high.dma_store       L1 → DRAM/L2
pllu_high.all_gather      L2全局收集（DMA+Barrier+DMA）
pllu_high.swap_buffer     双缓冲切换点

=== 控制 ===
pllu_high.barrier         Barrier同步
pllu_high.layer_loop      32层循环容器
pllu_high.cond_branch     条件分支（pllu_id判断）

=== 量化 ===
pllu_high.quantize        FP16 → INT4/INT8
pllu_high.dequantize      INT → FP16（MAC dequant）
```

### 3.2 关键 Op 属性

```mlir
pllu_high.attention {
  num_heads = 32 : i32,
  num_kv_heads = 8 : i32,           // GQA: group_size = 32/8 = 4
  head_dim = 128 : i32,
  max_seq_len = 4096 : i32,
  mode = "decode" : str,             // "decode" | "prefill"
  online_softmax = true : bool,
  kv_write_mask = "pllu_mod_4" : str // GQA写入条件（动态参数化）
} (%q_weight, %k_weight, %v_weight, %o_weight,
   %input, %kv_cache, %rope_cos, %rope_sin)
   -> (%output, %updated_kv_cache)

pllu_high.ffn {
  ffn_dim = 11008 : i32,
  activation = "silu" : str,
  has_gate = true : bool
} (%gate_weight, %up_weight, %down_weight, %input)
   -> (%output)

pllu_high.moe_ffn {
  num_experts = 8 : i32,
  top_k = 2 : i32,
  ffn_dim = 4096 : i32,
  activation = "silu" : str
} (%router_weight, %expert_weights, %input)
   -> (%output)

pllu_high.layer_norm {
  hidden_dim = 4096 : i32,
  eps = 1.0e-5 : f32,
  num_pllus = 64 : i32,
  l2_temp_base = 0x780000 : i32
} (%input, %gamma, %beta) -> (%output)
```

### 3.3 类型系统

```mlir
// 分布式Tensor — 带分布和内存位置信息
!pllu_high.distributed_tensor<64x4096xf16, dist="row_split", num_pllus=64>

// 量化权重
!pllu_high.weight<4096x4096xi4, scale_type="per_channel", scale=tensor<4096xf16>>

// 内存空间标注
#pllu_high.memory_space<"l1">    // L1 64KB
#pllu_high.memory_space<"l2">    // L2 8MB
#pllu_high.memory_space<"dram">  // LPDDR5
```

### 3.4 Lowering 入口: tosa/linalg → PlluHigh

模式匹配优先，通用 lowering 兜底:

1. opset23 Attention op → `pllu_high.attention`（直接映射）
2. opset23 RotaryEmbedding → `pllu_high.rope`
3. MatMul + Bias + Activation pattern → `pllu_high.ffn`（含 gate 检测）
4. ReduceMean + Sub + Pow + ReduceMean + Reciprocal + Mul → `pllu_high.layer_norm`
5. ReduceMax + Exp + ReduceSum + Reciprocal + Mul → `pllu_high.softmax`
6. 通用: `linalg.matmul` → `pllu_high.gemm`，`linalg.generic{add}` → `pllu_high.elementwise{op="add"}`

无法匹配时报错，列出无法 lower 的 op。

## 4. PlluLow Dialect 设计

### 4.1 Op 清单 (42 + 辅助)

1:1 对应 ISA 42 条指令:

```
数据移动 (8): nop, load_imm, load_l1, store_l1, load_l1_v, move, l2_load_v, l2_store_v
计算触发 (8): mac_start, mac_config, vec_op, lut_exec, reduce_op, pq_push, pq_pop, pq_reset
配置     (5): set_route, set_lut, set_prec, config_msg, mac_set_scale
DMA      (4): dma_req, dma_req_2d, swap_buffer, dma_wait
同步     (4): wait_done, wait_msg, barrier, send_msg
控制流   (5): loop_start, loop_end, branch_if, branch, halt
寄存器算术(8): add_r, sub_r, mul_r, shl_r, shr_r, and_r, or_r, cmp_r
```

辅助 Op（不生成机器码，用于分析）:

```
buffer_state       跟踪双缓冲状态
dma_pair_begin/end 标记DMA_REQ+DMA_REQ_2D配对
barrier_region_begin/end  标记Barrier参与区域
```

### 4.2 类型系统

```mlir
!pllu_low.reg                      // 16-bit寄存器 R0-R15
#pllu_low.reg_class<"gpr">        // R3-R12 通用（10个）
#pllu_low.reg_class<"fixed">      // R0(zero) R1(pllu_id) R2(position)
#pllu_low.reg_class<"loop">       // R13-R15 循环计数器
!pllu_low.l1_addr<unit="word">    // ×2B (LOAD_L1/STORE_L1)
!pllu_low.l1_addr<unit="vec">     // ×16B (MAC/DMA/VEC/LUT)
!pllu_low.l2_addr                  // ×16B
!pllu_low.dram_addr                // base_sel + offset×16
```

### 4.3 延迟模型

```
mac_start    → 8 + k_count 周期
vec_op       → 2 周期 (stallWait=6)
lut_exec     → 3 周期 (stallWait=7)
reduce_op    → 1-3 周期 (op相关)
barrier      → 6 周期 (释放延迟)
branch*      → 1 周期 (延迟槽, flushNext)
loop_end     → 1 周期 (flushNext)
l2_load_v    → 2 周期 (read L2 + write L1)
store_l1     → 2 周期 (RMW)
dma_req      → 0 (入队即返回, 异步)
```

### 4.4 资源约束

```
IRAM容量:    256 ops (FPGA: 128)
寄存器:      10 通用 (R3-R12) + 3 循环 (R13-R15)
循环嵌套:    最多 3 级
DMA队列:     最多 32 描述符
PQ容量:      最多 8 元素
分支范围:    ±128 条指令
```

### 4.5 PlluHigh → PlluLow Lowering 要点

```
pllu_high.gemm → 展开为:
  1. DMA 权重 DRAM→L1 (分块)
  2. SWAP_BUFFER
  3. MAC_CONFIG + MAC_SET_SCALE
  4. LOOP: MAC_START (k=K_tile)
  5. SWAP_BUFFER
  6. DMA 结果 L1→L2/DRAM

pllu_high.attention → 展开为:
  1. Q/K/V 投影 (3× gemm展开)
  2. KV Cache 条件写入 (AND_R + CMP_R + BRANCH_IF)
  3. Score = Q·K^T (LOOP over seq_len)
  4. Online softmax (REDUCE MAX + LUT exp + REDUCE SUM + LUT recip + VEC MUL)
  5. Output = softmax·V (MAC)
  6. Output 投影

pllu_high.layer_norm → 展开为:
  1. DMA L1→L2 (每PLLU数据到L2)
  2. BARRIER
  3. DMA L2→L1 (读回全部数据)
  4. Hierarchical REDUCE SUM (多轮, 每轮≤8)
  5. VEC SUB + MUL + ADD

pllu_high.moe_ffn → 展开为:
  1. Router: GEMM(hidden → expert_scores), 所有PLLU参与
  2. Top-K: PQ_RESET(k=2) + LOOP PQ_PUSH(expert_scores) + PQ_POP×2 → R[expert_0], R[expert_1]
  3. Dispatch条件分支:
     AND_R(R_tmp, R1, expert_mask) + CMP_R + BRANCH_IF
     选中expert对应的PLLU执行FFN, 其他HALT
  4. Expert FFN: DMA专家权重(基于R[expert_id]×weight_size动态计算偏移) → gate+up+down MAC + LUT(silu)
  5. DMA expert输出 → L2
  6. BARRIER
  7. Combine: DMA L2→L1(所有expert输出) + VEC MUL(score) + VEC ADD(加权求和)

pllu_high.rope → 展开为:
  1. 计算L2偏移: MUL_R(R_off, R2, rope_dim_reg) // R2=position × rope_dim
  2. DMA L2→L1: cos值(128B) 从 L2[0x700000 + R_off×16]
  3. DMA L2→L1: sin值(128B) 从 L2[0x700000 + rope_table_size/2 + R_off×16]
  4. SWAP_BUFFER
  5. 拆分Q向量: 前半q0, 后半q1
  6. VEC MUL(q0, cos) + VEC MUL(q1, sin) → 旋转前半
  7. VEC MUL(q1, cos) - VEC MUL(q0, sin) → 旋转后半
  8. 合并结果

pllu_high.topk → 展开为:
  1. PQ_RESET(k-1)           // 初始化, imm = k-1
  2. LOOP(N):                // 遍历所有候选
     LOAD_L1_V(score)
     PQ_PUSH(score, index)
  3. LOOP(k):
     PQ_POP → R[dst](value), R[dst+1](index)
     STORE_L1(result)

pllu_high.quantize → 展开为:
  1. VEC SCALE(input, inv_scale)  // 乘以1/scale
  2. VEC CLAMP(-8, 7)             // INT4范围
  3. VEC CAST_F16_I4              // 类型转换

pllu_high.dequantize → 展开为:
  方式1 (MAC内置): MAC_CONFIG(dequant=1) + MAC_SET_SCALE(scales)
  方式2 (VEC显式): VEC CAST_I4_F16 + VEC SCALE(scale_value)
```

## 5. 优化 Pass 管线

### 5.1 管线概览 (5阶段, 15个Pass)

```
阶段 1: tosa/linalg → PlluHigh
  1.1 PatternMatchPass        模式匹配
  1.2 GenericLoweringPass      通用lowering
  1.3 ModelValidationPass      模型参数验证

阶段 2: PlluHigh → PlluHigh (算子级优化)
  2.1 OperatorFusionPass       算子融合
  2.2 PrefillDecodeSpecPass    Prefill/Decode特化
  2.3 DistributionPass         64 PLLU分配 + GQA/MoE
  2.4 MemoryPlanningPass       L1/L2/DRAM三级内存规划

阶段 3: PlluHigh → PlluLow (核心lowering)
  3.1 TilingPass               8×8 MAC分块
  3.2 DmaSchedulingPass        DMA序列 + 双缓冲交织
  3.3 InstructionSelectionPass 算子→ISA指令序列（含完整映射表）

阶段 4: PlluLow → PlluLow (指令级优化)
  4.1 RegisterAllocationPass   10寄存器线性扫描
  4.2 InstructionSchedulingPass 延迟槽 + 流水线
  4.3 PeepholePass             冗余消除

阶段 5: 验证 + 输出
  5.1 StaticVerificationPass   静态正确性检查
  5.2 CodeEmissionPass         ISA编码 + .pllu生成
```

### 5.2 Pass 2.1: OperatorFusionPass

融合规则:

1. **GEMM + Bias + Activation → fused**: MAC + VEC ADD + LUT 在同一双缓冲周期内完成，省一次 SWAP_BUFFER
2. **LayerNorm + GEMM → fused**: 归一化输出留 L1，GEMM 从同一地址读，省一次 DMA 往返
3. **Residual Add + LayerNorm → fused**: VEC ADD 结果直接进入归一化
4. **Softmax 内部融合（始终应用）**: 5 步作为原子序列，中间结果走反馈总线

### 5.3 Pass 2.2: PrefillDecodeSpecPass

生成两个特化版本:

**Decode版** (seq_len=1): Q投影单向量, KV Cache 追加, Score 遍历 cache, ~236 条指令

**Prefill版** (seq_len=N): Q/K/V 批量投影, Score N×N 分块 MAC, seq_len 从 L1 参数表读取 → 作为 LOOP 次数

两版本分别为 prog_type=0 和 prog_type=4。

### 5.4 Pass 2.3: DistributionPass

分配策略:
- hidden_dim=4096, 64 PLLUs → 每 PLLU 持有 64 维
- GEMM: 每 PLLU 持有 (64×4096) 行权重, 本地 MAC 得部分和, L2 all-gather 得全局结果
- GQA: group_size = num_heads / num_kv_heads, 生成 `AND_R(R_tmp, R1, group_size-1)` 条件分支
- MoE: Router(所有PLLU) → PQ top-k(单PLLU) → Dispatch → Expert FFN → Combine

### 5.5 Pass 2.4: MemoryPlanningPass

三级内存分配:

```
DRAM: 权重全量 + KV Cache
L2 (8MB):
  0x000000-0x6FFFFF  权重缓存/MoE专家 (7MB)
  0x700000-0x77FFFF  RoPE表 (512KB)
  0x780000-0x7EFFFF  临时激活区 (448KB)
  0x7F0000-0x7FFFFF  Logits缓冲 (64KB)
L1 (64KB双缓冲, 每半区32KB):
  0x0000-0x03FF  MAC权重区 (1KB)
  0x0400-0x04FF  MAC输入区 (256B)
  0x0500-0x05FF  MAC输出区 (256B)
  0x0600-0x07FF  VEC/LUT工作区 (512B)
  0x0800-0x09FF  LUT表数据 (516B)
  0x0A00-0x7DFF  DMA缓冲区 (~29KB)
  0x7E00-0x7FFF  参数表 (Buffer A固定, 512B, 32层×8B)
```

### 5.6 Pass 3.1: TilingPass

MAC 8×8 weight-stationary:
- M_tiles = ceil(M/8), 跨 64 PLLU 分配
- K_tile 受 L1 容量限制: W4A4 → K_tile=32, FP16 → K_tile=8
- K 对齐到 8 的倍数（MAC 权重预加载要求）

### 5.7 Pass 3.2: DmaSchedulingPass

双缓冲流水线:

```
预加载: DMA权重→BufferB → SWAP
主循环:
  DMA权重(next)→DMA侧   (异步)
  MAC_START(cur)从计算侧  (并行)
  SWAP_BUFFER
尾部: MAC_START(last)
```

约束检查: MAC 权重不跨 0x8000 边界、DMA_REQ_2D 紧跟 DMA_REQ、参数表在 active_buf=0 访问、DMA ≤ 32KB。

### 5.7b Pass 3.3: InstructionSelectionPass

PlluHigh 残留 op → PlluLow ISA 指令序列映射表:

```
PlluHigh op                → PlluLow 指令序列
─────────────────────────────────────────────────────
elementwise{add}           → LOAD_L1_V + LOAD_L1_V + VEC_OP(op=0000, lane_mask=0xFF)
elementwise{sub}           → LOAD_L1_V + LOAD_L1_V + VEC_OP(op=0001)
elementwise{mul}           → LOAD_L1_V + LOAD_L1_V + VEC_OP(op=0010)
elementwise{max}           → LOAD_L1_V + LOAD_L1_V + VEC_OP(op=0100)
elementwise{min}           → LOAD_L1_V + LOAD_L1_V + VEC_OP(op=0101)
elementwise{abs}           → LOAD_L1_V + VEC_OP(op=0110)
elementwise{neg}           → LOAD_L1_V + VEC_OP(op=0111)
elementwise{select}        → LOAD_L1_V×3 + VEC_OP(op=1000)
elementwise{gather}        → LOAD_L1_V×2 + VEC_OP(op=1001)  // 索引必须[0,7]
elementwise{scatter}       → LOAD_L1_V×2 + VEC_OP(op=1010)  // 索引无重复
elementwise{clamp}         → LOAD_L1_V×2 + VEC_OP(op=1011)
elementwise{scale}         → LOAD_L1_V×2 + VEC_OP(op=1110)  // 标量广播乘
elementwise{cast_i4_f16}   → LOAD_L1_V + VEC_OP(op=1100)
elementwise{cast_f16_i4}   → LOAD_L1_V + VEC_OP(op=1101)

activation{gelu}           → SET_LUT(gelu_table) + LUT_EXEC
activation{silu}           → SET_LUT(silu_table) + LUT_EXEC
activation{sigmoid}        → SET_LUT(sigmoid_table) + LUT_EXEC
activation{exp}            → SET_LUT(exp_table) + LUT_EXEC
activation{tanh}           → SET_LUT(tanh_table) + LUT_EXEC
activation{reciprocal}     → SET_LUT(recip_table) + LUT_EXEC  // 用于除法分解

reduce{sum, n≤8}           → REDUCE_OP(op=SUM, len=n)
reduce{sum, n>8}           → 分组 REDUCE_OP(SUM,8)×ceil(n/8) + REDUCE_OP(SUM, 组数)
reduce{max, n≤8}           → REDUCE_OP(op=MAX, len=n)
reduce{argmax}             → REDUCE_OP(op=ARGMAX) // 写R[dst]=index, R[dst+1]=value

softmax (展开为原子序列):
  → REDUCE_OP(MAX) + SET_LUT(exp) + VEC SUB(x,max) + LUT_EXEC(exp)
    + REDUCE_OP(SUM) + SET_LUT(recip) + LUT_EXEC(recip) + VEC MUL

barrier                    → BARRIER(imm=0)  // 全局mask
all_gather                 → DMA_REQ(L1→L2) + BARRIER + DMA_REQ(L2→L1)
layer_loop                 → LOOP_START(31) + ... + LOOP_END
cond_branch{pllu_mod_N}    → AND_R + CMP_R(EQ) + BRANCH_IF + ... + BRANCH
swap_buffer                → SWAP_BUFFER

反馈总线配置:
  MAC→VEC   → SET_ROUTE(routes=[0,1,2,3])  // 默认直通
  VEC→LUT   → SET_ROUTE(routes=[0,1,2,3])
  自定义路由 → SET_ROUTE(imm=编码值)        // 4个源同时配置
```

### 5.8 Pass 4.1: RegisterAllocationPass

线性扫描算法, 10 个通用寄存器 (R3-R12):

特殊约束:
- ARGMAX/ARGMIN: dst ≤ R11（dst+1 不能冲突 R13 循环计数器）
- LOOP_END 后一条指令不能有寄存器写回（单写端口竞争）
- 溢出策略: 将中间值写 L1 指定 slot, 后续 LOAD_L1 读回（代价 2 条指令）

### 5.9 Pass 4.2: InstructionSchedulingPass

- 延迟槽填充: BRANCH/LOOP_END 后插入独立指令或 NOP
- Stall 规避: VEC_OP 后 2 周期、LUT_EXEC 后 3 周期不读输出
- STORE_L1 后 1 周期不能再 STORE 到同一 128-bit word
- IRAM 容量检查: 超 256 则尝试常量折叠/死代码消除, 仍超则报错

### 5.10 Pass 4.3: PeepholePass

6 条优化规则:
1. 重复 LOAD_IMM → MOVE
2. 冗余 MAC_CONFIG 消除
3. 双 SWAP_BUFFER 消除
4. VEC_OP(ADD, x, zero) 识别为拷贝
5. MUL → SHL 强度削减
6. 编译期常量折叠

### 5.11 Pass 5.1: StaticVerificationPass

7 项检查（必须通过）:

| ID | 检查项 | 阈值 |
|----|--------|------|
| V1 | IRAM 容量 | ≤ 256 (FPGA ≤ 128) |
| V2 | 寄存器活跃集 | 峰值 ≤ 10 |
| V3 | 循环嵌套 | ≤ 3 级 |
| V4 | Barrier 可达性 | 所有路径经过同一组 Barrier |
| V5 | DMA 配对完整性 | DMA_REQ_2D 紧邻 DMA_REQ |
| V6 | 地址越界 | MAC 不跨半区、DMA ≤ 32KB、参数表在 buf=0 |
| V7 | 分支范围 | ±128 条 |

5 项警告（不阻塞）:

| ID | 警告项 |
|----|--------|
| W1 | FP16 累加溢出风险 (K>16) |
| W2 | SCATTER 重复索引 |
| W3 | ARGMAX dst > R11 |
| W4 | SEND_MSG 无匹配路由表 |
| W5 | 指令数 > 230 |

## 6. 后端输出

### 6.1 .pllu 文件生成

```
Header (256B):
  magic="PLLU", version=0x0001, 模型元数据

Microprogram Section:
  prog_type: 0=Dense Decode, 1=MoE, 2=Embedding, 3=LM Head, 4=Dense Prefill
  注: prog_type=4 是本设计对 dev_guide.md §8 的正式扩展，实现时需同步更新上游文档
  instructions: 32-bit编码 = opcode[5:0]<<26 | dst[3:0]<<22 | src1[3:0]<<18 | src2[3:0]<<14 | imm[13:0]
  第0条: LOAD_IMM R1, 0x0000 (RISC-V运行时替换为pllu_id)

RoPE Table Section:
  cos_table + sin_table (FP16)
  cos/sin(pos × 1/10000^(2j/head_dim))

Weight Section:
  per layer: name + shape + scale_type + scales(FP16) + data(INT4/INT8/FP16) + 4KB对齐

L1 Parameter Table (嵌入权重区):
  per layer (8B): weight_offset(2B) + kv_offset(2B) + act_offset(2B) + reserved(2B)

LUT Tables (嵌入权重区):
  per function: range_min(2B) + range_max(2B) + table(256×2B)
```

### 6.2 部署包

```
单Tile:
  output/model.pllu + deploy.json

多Tile PP:
  output/
  ├── deploy.json           # 全局编排
  ├── tile_0/model.pllu     # Layer 0~split-1
  ├── tile_1/model.pllu     # Layer split~end
  └── ...
```

### 6.3 deploy.json 格式

```json
{
  "model_name": "llama-7b-w4a4",
  "compiler_version": "pllu-mlir-1.0",
  "target": {
    "num_tiles": 4,
    "pllus_per_tile": 64,
    "l1_size": 65536,
    "l2_size": 8388608
  },
  "distribution": {
    "strategy": "pipeline_parallel",
    "tile_assignments": [
      {"tile_id": 0, "layers": [0, 7],  "pllu_file": "tile_0/model.pllu"},
      {"tile_id": 1, "layers": [8, 15], "pllu_file": "tile_1/model.pllu"},
      {"tile_id": 2, "layers": [16, 23],"pllu_file": "tile_2/model.pllu"},
      {"tile_id": 3, "layers": [24, 31],"pllu_file": "tile_3/model.pllu"}
    ]
  },
  "dram_layout": {
    "weight_base": "0x00000000",
    "kv_base": "0xE0000000",
    "act_base": "0xC0000000"
  },
  "inference": {
    "max_seq_len": 4096,
    "decode_prog_type": 0,
    "prefill_prog_type": 4,
    "quant_type": "w4a4",
    "rope_dim": 64
  },
  "pp_communication": {
    "protocol": "udp",
    "port": 7778,
    "activation_size_bytes": 8192,
    "estimated_latency_us": 140
  }
}
```

### 6.4 PP 切分策略

- 均匀切分（默认）: layers_per_tile = ceil(num_layers / num_tiles)
- 内存均衡: 按权重总量贪心分配
- 延迟均衡: 按每层 cycle 数均衡
- 建议: ≤ 4 Tiles PP（通信成本 ~0.3%/hop 可忽略）

### 6.5 CLI 接口

```bash
pllu-compile --input model.gguf --output model.pllu
pllu-compile --input model.onnx --output output/ --quant w4a4 --max-seq-len 4096
pllu-compile --input model.pt --output output/ --frontend torch --num-tiles 4
pllu-compile --input model.onnx --output output/ --target fpga --dump-mlir high,low --verify-against-sim
```

`--target` 默认值为 `asic`（64 PLLU, IRAM=256, L1=64KB, L2=8MB）。`--target fpga` 切换为 FPGA 配置（8 PLLU, IRAM=128, L1=32KB, L2=256KB）。MemoryPlanningPass 根据 target 自动调整 L2 空间布局。

## 7. 硬件约束汇总

编译器必须遵守的关键硬件约束，按类别汇总（详细分析见头脑风暴记录）:

### 7.1 ISA 与寄存器

- 32-bit 固定宽度指令, 6-bit opcode, 14-bit 立即数（有符号 -8192~8191）
- 16 个 16-bit 寄存器: R0=zero, R1=pllu_id, R2=position, R3-R12=通用(10个), R13-R15=循环计数器
- IRAM 256 条（FPGA 128），单层 Transformer ~236 条
- 循环嵌套最多 3 级, LOOP_START 计数必须为正
- SHR_R 是逻辑右移（非算术）
- REDUCE_OP length 直接编码 1-8（imm[6:3]值即为处理元素数）, PQ_RESET k 编码为 actual-1（imm[2:0]+1=k）
- BRANCH 偏移范围 ±128 条
- ARGMAX/ARGMIN 双寄存器写 R[dst] 和 R[dst+1], dst ≤ R11

### 7.2 流水线与时序

- Sequencer 2 级流水线, BRANCH/LOOP_END 后 1 周期延迟槽 (flushNext)
- VEC_OP 2 周期, LUT_EXEC 3 周期延迟
- STORE_L1 是 RMW 2 周期
- RegFile 单写端口, LOOP_END 后不能有寄存器写
- L2_LOAD_V/L2_STORE_V 自动 stall 2 周期
- MAC 权重预加载隐藏在计算中, K 对齐 8 的倍数最优

### 7.3 存储与双缓冲

- L1 64KB 双缓冲: phys_addr = addr XOR (active_buf << 15)
- MAC 权重地址不能跨 0x8000 边界
- 参数表 0x7E00-0x7FFF 固定在 Buffer A, 不随 SWAP 切换
- L1 8 周期固定时隙: slot0-2,4=MAC, slot3,5=DMA, slot6=Sequencer/DMA(DMA优先), slot7=Debug
- DMA 只能访问 32KB 半区

### 7.4 DMA

- 地址单位 ×16B, 长度单位 ×16B（最大 16KB）
- LOAD_L1/STORE_L1 地址单位 ×2B（不同于其他 ×16B）
- DMA_REQ_2D 继承前一条 DMA_REQ 的 direction/base_sel
- 3 个基地址寄存器: WEIGHT/KV/ACT, base_sel=3 为 L2 直接
- DMA 描述符队列 32 条, readSync 1 拍延迟

### 7.5 同步与通信

- Barrier 6 周期释放延迟, 粘性标志需 reset, 超时 100K 周期
- 所有执行路径必须经过同一组 Barrier（否则死锁）
- Barrier auto-reset 需所有参与者不再 stall
- 消息最大 256B, TX FIFO 深度 4, 满时 PC 回退重试
- RX FIFO 满时静默丢弃
- 路由失败不阻塞但置 error 标志

### 7.6 计算单元

- MAC 8×8 weight-stationary, W4A4/W4A8/FP16 三模式
- MAC_SET_SCALE 在 MAC_START 前加载 8×FP16 scale
- FP16 累加溢出无检测, 直接输出 inf
- Reduce 单次最多 8 元素, 超过需分层级
- SCATTER 重复索引是未定义行为
- PREFIX_SUM 输出超出 length 部分未定义
- CAST_F16_I4 取 FP16 原始位低 4 位
- REDUCE_OP CUSTOM 未在 RTL 实现
- MAC 权重 256-bit 分两周期 L1 读取

### 7.7 编译器前端约束

- Prefill seq_len 可变（1~2048）, 需生成双版本微程序
- GQA group_size 不固定（模型相关）, 编译器动态生成条件分支
- MoE 动态路由: top-k 结果运行时才知道, 需微程序内动态地址计算
- Softmax 中间结果存 L1 指定 slot, >8 元素走 hierarchical reduce
- torch.export 动态 shape 需特化为固定值

## 8. 项目结构

```
compiler/
├── CMakeLists.txt                # MLIR/LLVM链接
├── pyproject.toml                # Python包
├── include/pllu/Dialect/         # C++ TableGen/ODS
│   ├── PlluHigh/PlluHighOps.td
│   └── PlluLow/PlluLowOps.td
├── lib/Dialect/                  # C++ 实现
│   ├── PlluHigh/
│   └── PlluLow/
├── python/pllu_compiler/         # Python主体 (~80%)
│   ├── frontend/                 # 3条输入路径
│   ├── passes/                   # 15个Pass
│   ├── backend/                  # .pllu生成+部署
│   ├── analysis/                 # 延迟/内存/验证
│   └── cli.py
└── tests/
    ├── lit/                      # MLIR FileCheck
    └── pytest/                   # Python集成测试
```

## 9. 依赖版本

| 工具 | 版本 | 用途 | 安装方式 |
|------|------|------|---------|
| LLVM/MLIR | 19.1.1 | Dialect定义, Pass基础设施 | apt: libmlir-19-dev + mlir-19-tools |
| MLIR Python bindings | 22.0.0 (mlir-wheels) | 官方IR/Pass/Dialect Python API | pip: mlir-python-bindings (需Python 3.12+) |
| Python | 3.12.3 | 编译器主要实现语言 | venv: compiler/.venv312/ |
| ONNX | 1.20.1 (opset 25) | 模型格式解析 | pip: onnx |
| PyTorch | 2.10.0+cpu | torch.onnx.export | pip: torch (CPU wheel) |
| pybind11 | 3.0.2 | C++ Dialect → Python桥接 | pip + apt |
| numpy | 2.1.2 | 数值计算 | pip (随mlir-python-bindings) |
| pytest | 7.0+ | 测试框架 | pip |

注: onnx-mlir 和 torch-mlir 暂不使用。ONNX 前端直接用 onnx Python 库解析图，PyTorch 前端通过 torch.onnx.export 转 ONNX 后复用 ONNX 前端。

## 10. 测试策略

四层测试:

| 层 | 工具 | 覆盖 | 数量 |
|----|------|------|------|
| L1 MLIR单元 | lit + FileCheck | 每op解析/打印/验证 | ~100 |
| L2 Pass单元 | pytest | 每Pass输入→输出 | ~200 |
| L3 端到端 | pytest + sim | ONNX → .pllu → sim验证 cosine>0.99 | ~20 |
| L4 CI回归 | GitHub Actions | L1-L3 + 性能回归 | 全量 |

## 11. 开发路线图

### Phase 1: 基础框架 (~3周)

| 周 | 内容 | 验收 |
|----|------|------|
| W1 | GGUF 快速路径 | Llama-1B GGUF → .pllu → sim cosine > 0.99 |
| W2 | PlluLow Dialect + 后端 | 手写 PlluLow IR → .pllu → sim 正确 |
| W3 | PlluHigh Dialect 骨架 | IR 解析/打印/验证通过 |

### Phase 2: 前端 + 核心 Passes (~5周)

| 周 | 内容 | 验收 |
|----|------|------|
| W4-5 | ONNX 前端 + 模式匹配 | Llama-1B ONNX → PlluHigh IR |
| W6-7 | PlluHigh → PlluLow lowering | Llama-1B ONNX → .pllu → sim cosine > 0.99 |
| W8 | PyTorch 前端 | Llama-1B PyTorch → .pllu → sim cosine > 0.99 |

### Phase 3: 优化 Passes (~4周)

| 周 | 内容 | 验收 |
|----|------|------|
| W9 | 算子级优化 | 融合后指令数减少 >10% |
| W10-11 | 指令级优化 | 无寄存器溢出, 无非必要 NOP |
| W12 | 静态验证 + 部署 | 7项验证全过, 4-Tile PP 部署包正确 |

### Phase 4: 模型覆盖 + 加固 (~4周)

| 周 | 内容 | 验收 |
|----|------|------|
| W13-14 | 模型族覆盖 | Llama/Qwen/Phi + Mixtral MoE cosine > 0.99 |
| W15 | 性能调优 | Decode ≤ 240 条, 性能偏差 < 20% |
| W16 | 文档 + CI | CI 全绿, 文档完整 |

### 里程碑

| ID | 里程碑 | 时间 | 验收 |
|----|--------|------|------|
| M1 | GGUF 可用 | W1 | GGUF → .pllu → sim cosine > 0.99 |
| M2 | MLIR 框架就绪 | W3 | 两层 Dialect 编译, lit 全绿 |
| M3 | ONNX 端到端 | W7 | ONNX → .pllu → sim cosine > 0.99 |
| M4 | PyTorch 端到端 | W8 | PT → .pllu → sim cosine > 0.99 |
| M5 | 优化完成 | W12 | 指令 ≤ 240, 7项验证全过 |
| M6 | 模型全覆盖 | W14 | 3族+MoE cosine > 0.99 |
| M7 | 发布就绪 | W16 | CI 全绿, 文档完整 |

## 12. 关键设计决策记录

| 决策 | 选择 | 理由 |
|------|------|------|
| 架构 | 全栈MLIR (方案A) | 最完整优化管线, 全局可见性 |
| 语言 | C++ 20% + Python 80% | C++仅TableGen Dialect, 其余Python快速迭代 |
| IR层数 | 两层 (PlluHigh+PlluLow) | PlluHigh做算子级优化, PlluLow做指令级优化 |
| GGUF路径 | 独立Python, 不走MLIR | 最快落地, 共享后端 |
| Prefill/Decode | 双版本微程序 | 硬件不支持动态loop计数 |
| GQA | 编译器参数化 group_size | 不硬编码 %4, 支持任意比例 |
| PP切分 | 编译器生成, Host Runtime执行 | 编译器知道模型结构, Runtime知道硬件拓扑 |
