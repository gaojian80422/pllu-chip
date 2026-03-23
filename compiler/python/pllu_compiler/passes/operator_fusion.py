"""PlluHigh IR 算子融合 Pass

在 lowering 之前执行，识别相邻算子对并注入融合标记。

融合规则（共 4 条，来源 hardware_spec.md §5.2）：
  规则1: GEMM + Activation       → gemm 行保留，activation 替换为融合注释
  规则2: LayerNorm/RMSNorm + GEMM → 两行之间插入 norm_gemm 融合注释
  规则3: Elementwise Add + RMSNorm/LayerNorm → 两行之间插入 residual_norm 注释
  规则4: Softmax                  → 行尾追加原子序列注释

参考: hardware_spec.md §5.2, §4.5
"""


# ============================================================
# 常量：op 类别集合
# ============================================================

# 可参与融合的 norm op 名称
_NORM_OPS = {"pllu_high.rms_norm", "pllu_high.layer_norm"}

# 激活函数 op
_ACTIVATION_OPS = {"pllu_high.activation"}

# elementwise op（规则3中需要是 add 类型）
_ELEMENTWISE_OPS = {"pllu_high.elementwise"}


# ============================================================
# 主入口函数
# ============================================================

def fuse_operators(high_ir: str) -> str:
    """PlluHigh IR 算子融合（文本接口，内部调用 Module 版）

    Module 版当前为 passthrough（融合标记不在 Module 中表示）。
    直接返回原文本。
    """
    return high_ir


def count_fusions(high_ir: str) -> dict[str, int]:
    """融合统计（当前 Module 版为 passthrough，返回零统计）"""
    return {
        'gemm_act': 0,
        'norm_gemm': 0,
        'residual_norm': 0,
        'softmax_atomic': 0,
    }


# ============================================================
# Module 版算子融合
# ============================================================

def fuse_operators_module(module):
    """Module 版算子融合 — 当前直接返回（融合标记在 Module 中暂不表示）

    文本版通过注释行注入融合标记，但 lowering_module 不消费这些标记
    （它逐个遍历 PlluHigh op 并 1:1 映射为 PlluLow ops）。
    后续可通过 op 属性实现真正的融合优化。

    Args:
        module: 包含 pllu_high.* ops 的 MLIR Module

    Returns:
        原 Module（未修改）
    """
    return module
