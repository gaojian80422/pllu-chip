#ifndef PLLUHIGHOPS_TD
#define PLLUHIGHOPS_TD

include "PlluHighDialect.td"
include "mlir/IR/OpBase.td"
include "mlir/Interfaces/SideEffectInterfaces.td"

// 所有 PlluHigh op 的基类
// PlluHigh op 表示完整计算模式，不携带 SSA 值，
// 通过属性参数描述配置，整体被 lower 为 PlluLow 序列
class PlluHigh_Op<string mnemonic, list<Trait> traits = []> :
    Op<PlluHigh_Dialect, mnemonic, traits>;

// ============================================================
// 计算密集 (4 ops)
// ============================================================

def PlluHigh_GemmOp : PlluHigh_Op<"gemm"> {
  let summary = "通用矩阵乘法: C[M×N] = A[M×K] × B[K×N]";
  let description = [{
    对应 PLLU MAC 脉动阵列的 8×8 Tiling 实现。
    M/K/N 单位均为 FP16 元素数，编译器负责分块映射到 MAC 配置。
    precision: 0=W4A4, 1=W4A8, 2=FP16
  }];
  let arguments = (ins
    I32Attr:$M,           // 输出行数
    I32Attr:$K,           // 内积维度
    I32Attr:$N,           // 输出列数
    I32Attr:$precision    // 精度: 0=W4A4, 1=W4A8, 2=FP16
  );
  let results = (outs);
  // 格式: pllu_high.gemm 1, 4096, 4096, 0  (M, K, N, prec)
  let assemblyFormat = "$M `,` $K `,` $N `,` $precision attr-dict";
}

def PlluHigh_AttentionOp : PlluHigh_Op<"attention"> {
  let summary = "Multi-Head Attention（含 GQA/MHA 两种模式）";
  let description = [{
    对应 Transformer Attention 计算，内部分解为：
      Q @ K^T → scale → softmax → @ V
    支持 decode/prefill 两种执行模式：
      decode  — 单 token，KV Cache 直接读取
      prefill — 多 token，整矩阵运算
    GQA：num_kv_heads < num_heads，共享 KV Head。
    mode: 0=decode, 1=prefill
  }];
  let arguments = (ins
    I32Attr:$num_heads,       // Query head 数量
    I32Attr:$num_kv_heads,    // KV head 数量 (GQA: < num_heads)
    I32Attr:$head_dim,        // 每个 head 的维度
    I32Attr:$max_seq_len,     // 支持的最大序列长度
    I32Attr:$mode             // 执行模式: 0=decode, 1=prefill
  );
  let results = (outs);
  // 格式: pllu_high.attention 32, 8, 128, 2048, 0  (num_heads, num_kv_heads, head_dim, max_seq_len, mode)
  let assemblyFormat = "$num_heads `,` $num_kv_heads `,` $head_dim `,` $max_seq_len `,` $mode attr-dict";
}

def PlluHigh_FfnOp : PlluHigh_Op<"ffn"> {
  let summary = "Feed-Forward Network（含门控变体 SwiGLU/GeGLU）";
  let description = [{
    标准 FFN 或门控 FFN (has_gate=1 时为 SwiGLU/GeGLU)。
    展开为两次 GEMM + 逐元素激活 (+ 门控乘法)。
    activation: "silu" | "gelu" | "relu"
  }];
  let arguments = (ins
    I32Attr:$ffn_dim,         // FFN 中间维度
    StrAttr:$activation,      // 激活函数: "silu" / "gelu" / "relu"
    I32Attr:$has_gate         // 是否为门控变体 (SwiGLU/GeGLU): 0=否, 1=是
  );
  let results = (outs);
  // 格式: pllu_high.ffn 11008, "silu", 1  (ffn_dim, activation, has_gate)
  let assemblyFormat = "$ffn_dim `,` $activation `,` $has_gate attr-dict";
}

def PlluHigh_MoeFfnOp : PlluHigh_Op<"moe_ffn"> {
  let summary = "Mixture-of-Experts FFN（Top-K 路由 + 稀疏计算）";
  let description = [{
    MoE FFN 包含：
      1. Router: GEMM → softmax → Top-K 选择
      2. 选中 Expert 各自执行 FFN
      3. 加权聚合输出
    top_k Expert 的分配由编译器静态调度到对应 PLLU。
  }];
  let arguments = (ins
    I32Attr:$num_experts,     // Expert 总数
    I32Attr:$top_k,           // 每 token 路由到的 Expert 数
    I32Attr:$ffn_dim,         // 单个 Expert 的 FFN 中间维度
    StrAttr:$activation       // 激活函数: "silu" / "gelu"
  );
  let results = (outs);
  // 格式: pllu_high.moe_ffn 8, 2, 4096, "silu"  (num_experts, top_k, ffn_dim, activation)
  let assemblyFormat = "$num_experts `,` $top_k `,` $ffn_dim `,` $activation attr-dict";
}

// ============================================================
// 归一化 (2 ops)
// ============================================================

def PlluHigh_LayerNormOp : PlluHigh_Op<"layer_norm"> {
  let summary = "Layer Normalization（分布式多PLLU并行计算）";
  let description = [{
    跨 num_pllus 个 PLLU 并行归一化：
      1. 每 PLLU 计算局部 sum / sum_sq
      2. Barrier 同步后收集到 l2_temp_base 指向的 L2 区域
      3. 主 PLLU 计算全局均值/方差并广播
      4. 各 PLLU 完成 (x - mean) / sqrt(var + eps) × γ + β
    eps 为避免除零的小量，以 FP32 存储。
  }];
  let arguments = (ins
    I32Attr:$hidden_dim,      // 归一化维度 (= 模型隐藏维度)
    F32Attr:$eps,             // 数值稳定项 (典型值 1e-5)
    I32Attr:$num_pllus,       // 参与计算的 PLLU 数量
    I32Attr:$l2_temp_base     // L2 中间结果暂存基地址 (× 16 字节)
  );
  let results = (outs);
  // 格式: pllu_high.layer_norm 4096, 1.0e-05, 64, 0
  let assemblyFormat = "$hidden_dim `,` $eps `,` $num_pllus `,` $l2_temp_base attr-dict";
}

def PlluHigh_RmsNormOp : PlluHigh_Op<"rms_norm"> {
  let summary = "RMS Normalization（LLaMA/Mistral 等模型使用）";
  let description = [{
    RMSNorm 是 LayerNorm 的简化变体，省去均值中心化步骤：
      x_norm = x / sqrt(mean(x^2) + eps) × γ
    常见于 LLaMA、Mistral、Qwen 等开源大模型。
    多 PLLU 时同样需要 Barrier 同步全局 RMS。
  }];
  let arguments = (ins
    I32Attr:$hidden_dim,      // 归一化维度
    F32Attr:$eps,             // 数值稳定项 (典型值 1e-6)
    I32Attr:$num_pllus        // 参与计算的 PLLU 数量
  );
  let results = (outs);
  // 格式: pllu_high.rms_norm 4096, 1.0e-06, 64
  let assemblyFormat = "$hidden_dim `,` $eps `,` $num_pllus attr-dict";
}

// ============================================================
// 激活 (2 ops)
// ============================================================

def PlluHigh_SoftmaxOp : PlluHigh_Op<"softmax"> {
  let summary = "Softmax（在 Attention Score 维度展开）";
  let description = [{
    Attention Softmax 内部展开为：
      1. 求最大值 (reduce_max，数值稳定)
      2. exp(x - max)  → LUT 实现
      3. 求和 (reduce_sum)
      4. 除以总和 → LUT reciprocal + VEC_MUL 实现
    硬件无除法器，通过 LUT(reciprocal) + MUL 完成。
  }];
  let arguments = (ins);
  let results = (outs);
  let assemblyFormat = "attr-dict";
}

def PlluHigh_ActivationOp : PlluHigh_Op<"activation"> {
  let summary = "元素级激活函数（通过 LUT 实现）";
  let description = [{
    支持的激活函数（均通过 256 条目 LUT 查表 + 线性插值实现）：
      gelu    — Gaussian Error Linear Unit
      silu    — Sigmoid Linear Unit (x × sigmoid(x))
      sigmoid — σ(x) = 1/(1+exp(-x))
      tanh    — 双曲正切
      exp     — 指数函数（用于 softmax 数值稳定步骤）
    func_name 在 lower 时决定 SET_LUT 加载的范围和表内容。
  }];
  let arguments = (ins
    StrAttr:$func_name        // 激活函数名: "gelu"/"silu"/"sigmoid"/"tanh"/"exp"
  );
  let results = (outs);
  // 格式: pllu_high.activation "silu"
  let assemblyFormat = "$func_name attr-dict";
}

// ============================================================
// 逐元素 (3 ops)
// ============================================================

def PlluHigh_ElementwiseOp : PlluHigh_Op<"elementwise"> {
  let summary = "逐元素向量操作（映射到 VEC ALU 16 种 op）";
  let description = [{
    支持的操作 (op 属性)：
      add / sub / mul           — 加减乘
      max / min                 — 逐元素极值
      abs / neg                 — 绝对值 / 取反
      select                    — 条件选择 (if cond then a else b)
      gather / scatter          — 向量聚集/分散
      clamp                     — 截断到 [lo, hi]
      scale                     — 标量缩放 (FP16)
      cast_i4_f16               — INT4 → FP16 反量化
      cast_f16_i4               — FP16 → INT4 量化
    lower 时根据 op 名称选择对应的 VEC_OP op_code。
  }];
  let arguments = (ins
    StrAttr:$op               // 操作名称，见上方列表
  );
  let results = (outs);
  // 格式: pllu_high.elementwise "add"
  let assemblyFormat = "$op attr-dict";
}

def PlluHigh_BiasAddOp : PlluHigh_Op<"bias_add"> {
  let summary = "显式 bias 广播加法";
  let description = [{
    表示逐元素 `x + bias`，其中 bias 是沿最后一维广播的 1D 参数。
    lowering 时会按 num_pllus 将 bias 切成 per-PLLU local slice，
    再从 per-PLLU packed layer 前缀 DMA 到 L1 scratch，最后对 output buffer
    执行逐 chunk VEC_ADD。
  }];
  let arguments = (ins
    I32Attr:$bias_dim,         // 全局 bias 长度
    I32Attr:$num_pllus         // 用于计算 per-PLLU local_dim
  );
  let results = (outs);
  // 格式: pllu_high.bias_add 896, 64
  let assemblyFormat = "$bias_dim `,` $num_pllus attr-dict";
}

def PlluHigh_RopeOp : PlluHigh_Op<"rope"> {
  let summary = "Rotary Positional Embedding（旋转位置编码）";
  let description = [{
    RoPE 实现：
      1. RISC-V 每 token 将 current_position 写入各 PLLU R2
      2. 微程序用 R2 计算 L2 偏移，从预计算表读取 cos/sin 值
         (表由编译器生成，存于 L2 的 512KB RoPE 区域)
      3. 对 Q/K 的每对维度执行旋转变换

    rope_dim ≤ head_dim，余下维度不应用旋转。
    无需硬件三角函数，所有 cos/sin 均为预计算表查询。
  }];
  let arguments = (ins
    I32Attr:$head_dim,        // Head 维度
    I32Attr:$rope_dim         // 应用旋转的维度数 (≤ head_dim)
  );
  let results = (outs);
  // 格式: pllu_high.rope 128, 128  (head_dim, rope_dim)
  let assemblyFormat = "$head_dim `,` $rope_dim attr-dict";
}

// ============================================================
// 归约 (2 ops)
// ============================================================

def PlluHigh_ReduceOp : PlluHigh_Op<"reduce"> {
  let summary = "向量归约（sum/max/argmax 之一）";
  let description = [{
    映射到 PLLU REDUCE 单元，支持：
      sum    — 求和归约 (用于 LayerNorm/SoftMax 中间步骤)
      max    — 最大值归约 (用于 SoftMax 数值稳定)
      argmax — 最大值下标归约 (用于 Top-1 采样)
    length 为参与归约的向量长度，单位为 FP16 元素，
    最大 8（对应 8-lane VEC ALU）。
  }];
  let arguments = (ins
    StrAttr:$op,              // 操作: "sum" / "max" / "argmax"
    I32Attr:$length           // 归约长度 (1-8)
  );
  let results = (outs);
  // 格式: pllu_high.reduce "sum", 8  (op, length)
  let assemblyFormat = "$op `,` $length attr-dict";
}

def PlluHigh_TopkOp : PlluHigh_Op<"topk"> {
  let summary = "Top-K 选择（利用硬件优先队列）";
  let description = [{
    通过 PLLU 内置优先队列 (PQ) 实现 Top-K：
      1. PQ_RESET(k) 配置队列大小
      2. 逐元素 PQ_PUSH 入队
      3. 依次 PQ_POP 取出 Top-K 结果
    典型用途：
      MoE 路由选择 top_k Expert
      语言模型最终 logits 采样 (top-k sampling)
    logits 先 DMA 到 L2，由 RISC-V 从 0x2000_0000 读取做完整 top-k。
  }];
  let arguments = (ins
    I32Attr:$k                // 选取的 Top-K 数量 (1-8)
  );
  let results = (outs);
  // 格式: pllu_high.topk 4
  let assemblyFormat = "$k attr-dict";
}

// ============================================================
// 数据移动 (4 ops)
// ============================================================

def PlluHigh_DmaLoadOp : PlluHigh_Op<"dma_load"> {
  let summary = "从 L2/DRAM 加载数据到 L1（DMA 搬运）";
  let description = [{
    触发 DMA 引擎将数据从 L2 搬运到 L1 当前活跃缓冲区：
      base_sel: 0=DRAM_BASE0, 1=DRAM_BASE1, 2=DRAM_BASE2, 3=DRAM_BASE3
        (对应 RISC-V 通过 MMIO 配置的 32-bit 基地址)
      direction: 0=L2->L1, 1=DRAM->L1
    地址 = 基地址寄存器 + (16-bit 偏移 × 16)
    双缓冲：DMA 总是写入非活跃半区 (addr[15] XOR active_buf)。
  }];
  let arguments = (ins
    I32Attr:$base_sel,        // 基地址寄存器选择 (0-3)
    I32Attr:$direction        // 传输方向: 0=L2->L1, 1=DRAM->L1
  );
  let results = (outs);
  // 格式: pllu_high.dma_load 0, 0  (base_sel, direction)
  let assemblyFormat = "$base_sel `,` $direction attr-dict";
}

def PlluHigh_DmaStoreOp : PlluHigh_Op<"dma_store"> {
  let summary = "将 L1 数据写回 L2/DRAM（DMA 搬运）";
  let description = [{
    触发 DMA 引擎将 L1 数据写回 L2 或 DRAM：
      base_sel: 0=DRAM_BASE0..3=DRAM_BASE3
      direction: 0=L1->L2, 1=L1->DRAM
    KV Cache 写入约束：仅 pllu_id % 4 == 0 的 PLLU 可写 KV Cache
    (GQA 4:1 比例，编译器负责插入 cond_branch 保障此约束)。
  }];
  let arguments = (ins
    I32Attr:$base_sel,        // 基地址寄存器选择 (0-3)
    I32Attr:$direction        // 传输方向: 0=L1->L2, 1=L1->DRAM
  );
  let results = (outs);
  // 格式: pllu_high.dma_store 0, 0  (base_sel, direction)
  let assemblyFormat = "$base_sel `,` $direction attr-dict";
}

def PlluHigh_AllGatherOp : PlluHigh_Op<"all_gather"> {
  let summary = "跨 PLLU AllGather（通过 L2 共享内存实现）";
  let description = [{
    所有 num_pllus 个 PLLU 将各自结果写到 L2 的指定区域：
      l2_temp_base + pllu_id × stride
    然后通过 Barrier 同步，各 PLLU 再各自从 L2 读回全部数据。
    消息接口（最大 256B）仅用于控制信号，大数据必须走 L2。
    典型用途：
      分布式 LayerNorm 全局统计量聚合
      MoE 路由分数聚合
  }];
  let arguments = (ins
    I32Attr:$num_pllus,       // 参与 AllGather 的 PLLU 数量
    I32Attr:$l2_temp_base     // L2 暂存区基地址 (× 16 字节)
  );
  let results = (outs);
  // 格式: pllu_high.all_gather 64, 0  (num_pllus, l2_temp_base)
  let assemblyFormat = "$num_pllus `,` $l2_temp_base attr-dict";
}

def PlluHigh_SwapBufferOp : PlluHigh_Op<"swap_buffer"> {
  let summary = "L1 双缓冲切换（active_buf ^= 1）";
  let description = [{
    切换 L1 活跃/非活跃缓冲区：
      addr[15] XOR active_buf 确保计算和 DMA 永远访问不同半区。
    典型调用位置：
      - 每个 Transformer 层结束时切换
      - prefill/decode 切换时重置缓冲区状态
    直接 lower 为 PlluLow swap_buffer 指令（1:1 映射）。
  }];
  let arguments = (ins);
  let results = (outs);
  let assemblyFormat = "attr-dict";
}

// ============================================================
// 控制 (4 ops)
// ============================================================

def PlluHigh_BarrierOp : PlluHigh_Op<"barrier"> {
  let summary = "全局 Barrier 同步（peer_mask 指定参与 PLLU）";
  let description = [{
    等待 mask 中所有 PLLU 到达 Barrier 后一起放行。
    mask = 0 表示广播到全部 64 个 PLLU。
    下层使用 PlluLow barrier 指令，硬件 BarrierTree 在 ~10 周期内完成。
    典型用途：
      AllGather 前后的同步点
      分布式 LayerNorm 统计量聚合后的同步点
  }];
  let arguments = (ins
    I32Attr:$mask             // PLLU 参与掩码 (0=全部64个)
  );
  let results = (outs);
  // 格式: pllu_high.barrier 0  (mask)
  let assemblyFormat = "$mask attr-dict";
}

def PlluHigh_LayerLoopOp : PlluHigh_Op<"layer_loop"> {
  let summary = "Transformer 层循环（PLLUs 自主执行多层，无需 RISC-V 介入）";
  let description = [{
    PLLUs 自主执行 num_layers 个 Transformer 层（硬件设计约束 10）：
      每层参数表存于 L1 0x7E00-0x7FFF (512 字节)
      RISC-V 在 decode 模式每 token 更新 R2 = current_position
      层内所有操作封装在此 loop body 内
    lower 为 PlluLow loop_start / loop_end 指令（最多 3 级嵌套）。
  }];
  let arguments = (ins
    I32Attr:$num_layers       // 循环的层数（典型值 32）
  );
  let results = (outs);
  // 格式: pllu_high.layer_loop 32
  let assemblyFormat = "$num_layers attr-dict";
}

def PlluHigh_CondBranchOp : PlluHigh_Op<"cond_branch"> {
  let summary = "条件分支（用于 pllu_id % N 的条件执行）";
  let description = [{
    支持的条件类型 (condition 属性)：
      "pllu_mod_N" — 根据 R1(pllu_id) % N 决定是否执行后续 block
    典型用途：
      KV Cache 写入约束: pllu_id % 4 == 0 的 PLLU 才写 KV Cache (GQA 4:1)
      MoE Expert 分配: 根据 pllu_id 范围路由到对应 Expert
    lower 为 PlluLow branch_if 指令序列，包含前置 CMP + 条件跳转。
  }];
  let arguments = (ins
    StrAttr:$condition        // 条件类型: "pllu_mod_N"
  );
  let results = (outs);
  // 格式: pllu_high.cond_branch "pllu_mod_N"
  let assemblyFormat = "$condition attr-dict";
}

def PlluHigh_QuantizeOp : PlluHigh_Op<"quantize"> {
  let summary = "量化/反量化（INT4↔FP16，含 scale 处理）";
  let description = [{
    支持两个方向：
      FP16 → INT4: 量化，用于权重双缓冲写入前的压缩
      INT4 → FP16: 反量化，MAC 输出 INT32 → dequant(×FP16 scale) → FP16
    quant_type: "w4a4" / "w4a8" / "fp16"
    scale_type:  "per_channel" / "per_tensor" / "per_group"
    实现：
      量化   → cast_f16_i4 (VEC ALU op 14)
      反量化 → cast_i4_f16 (VEC ALU op 13) + MAC SET_SCALE
  }];
  let arguments = (ins
    StrAttr:$quant_type,      // 量化类型: "w4a4" / "w4a8" / "fp16"
    StrAttr:$scale_type       // Scale 粒度: "per_channel" / "per_tensor" / "per_group"
  );
  let results = (outs);
  // 格式: pllu_high.quantize "w4a4", "per_channel"
  let assemblyFormat = "$quant_type `,` $scale_type attr-dict";
}

#endif // PLLUHIGHOPS_TD
