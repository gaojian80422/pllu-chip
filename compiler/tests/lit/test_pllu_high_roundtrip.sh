#!/bin/bash
# 测试 PlluHigh 20 ops 的解析/打印往返
# pllu_high.gemm 格式: M, K, N, precision (4个参数)
set -e

PLLU_OPT="${1:-compiler/build/tools/pllu-opt/pllu-opt}"

# ---- 计算密集 ops ----
echo 'func.func @compute() {
    pllu_high.gemm 1, 4096, 4096, 2
    pllu_high.softmax
    pllu_high.swap_buffer
    return
}' | $PLLU_OPT | grep -q "pllu_high.gemm"

# ---- 归一化 + 激活 ops ----
echo 'func.func @norm() {
    pllu_high.layer_norm 4096, 1.000000e-05, 64, 7864320
    pllu_high.activation "silu"
    return
}' | $PLLU_OPT | grep -q 'pllu_high.activation "silu"'

# ---- 数据移动 + 控制 ----
echo 'func.func @control() {
    pllu_high.barrier 0
    pllu_high.layer_loop 32
    pllu_high.swap_buffer
    return
}' | $PLLU_OPT | grep -q "pllu_high.layer_loop 32"

# ---- RMS norm + RoPE ----
echo 'func.func @rms_rope() {
    pllu_high.rms_norm 4096, 1.0e-06, 64
    pllu_high.rope 128, 128
    return
}' | $PLLU_OPT | grep -q "pllu_high.rms_norm"

# ---- reduce + topk ----
echo 'func.func @reduce() {
    pllu_high.reduce "sum", 8
    pllu_high.topk 4
    return
}' | $PLLU_OPT | grep -q "pllu_high.topk 4"

# ---- 完整往返: Transformer decode 层 ----
FIRST=$(echo 'func.func @transformer_decode() {
    pllu_high.rms_norm 4096, 1.0e-06, 64
    pllu_high.rope 128, 128
    pllu_high.attention 32, 8, 128, 2048, 0
    pllu_high.barrier 0
    pllu_high.ffn 11008, "silu", 1
    pllu_high.rms_norm 4096, 1.0e-06, 64
    pllu_high.swap_buffer
    return
}' | $PLLU_OPT)

SECOND=$(echo "$FIRST" | $PLLU_OPT)

if [ "$FIRST" != "$SECOND" ]; then
    echo "FAIL: PlluHigh 往返不一致"
    echo "--- 第一次 ---"
    echo "$FIRST"
    echo "--- 第二次 ---"
    echo "$SECOND"
    exit 1
fi

echo "PASS: All PlluHigh roundtrip tests passed"
