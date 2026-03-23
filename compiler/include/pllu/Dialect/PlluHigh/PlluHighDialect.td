#ifndef PLLUHIGHDIALECT_TD
#define PLLUHIGHDIALECT_TD

include "mlir/IR/OpBase.td"

// PlluHigh Dialect — 算子级 IR，每个 op 代表一个完整的计算模式
// 在 PlluHighToPlluLow Pass 中被 lower 为 PlluLow 指令序列
def PlluHigh_Dialect : Dialect {
  let name = "pllu_high";
  let summary = "PLLU-T1 算子级Dialect (~20 ops)";
  let description = [{
    PlluHigh Dialect 是 PLLU-T1 编译器的算子级 IR。
    约 20 个 op，每个 op 对应一个完整的计算模式
    （如 Attention、FFN、LayerNorm），在后续 Pass 中
    被 lower 为 PlluLow 指令序列。

    分类：
      - 计算密集 (4 ops): gemm / attention / ffn / moe_ffn
      - 归一化    (2 ops): layer_norm / rms_norm
      - 激活      (2 ops): softmax / activation
      - 逐元素    (2 ops): elementwise / rope
      - 归约      (2 ops): reduce / topk
      - 数据移动  (4 ops): dma_load / dma_store / all_gather / swap_buffer
      - 控制      (4 ops): barrier / layer_loop / cond_branch / quantize
  }];
  let cppNamespace = "::pllu::pllu_high";
}

#endif // PLLUHIGHDIALECT_TD
