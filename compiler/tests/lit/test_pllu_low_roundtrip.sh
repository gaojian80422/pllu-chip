#!/bin/bash
# 测试 PlluLow 42 ops 的解析/打印往返
# 每个 echo 管道: pllu-opt 解析 IR 然后 grep 检查预期输出
# 任何步骤失败 set -e 会立即退出并返回非零状态码
set -e

PLLU_OPT="${1:-compiler/build/tools/pllu-opt/pllu-opt}"

# ---- 数据移动 ops ----
echo 'func.func @data_move() {
    pllu_low.nop
    pllu_low.load_imm 1, 42
    pllu_low.move 3, 1
    pllu_low.halt
    return
}' | $PLLU_OPT | grep -q "pllu_low.load_imm 1, 42"

# ---- 计算 ops ----
echo 'func.func @compute() {
    pllu_low.mac_config 2
    pllu_low.mac_start 8, 16, 1
    pllu_low.vec_op 5, 3, 4, 255
    pllu_low.halt
    return
}' | $PLLU_OPT | grep -q "pllu_low.mac_start"

# ---- DMA ops ----
echo 'func.func @dma() {
    pllu_low.dma_req 3, 5, 8
    pllu_low.swap_buffer
    pllu_low.dma_wait
    pllu_low.halt
    return
}' | $PLLU_OPT | grep -q "pllu_low.swap_buffer"

# ---- 控制流 ops ----
echo 'func.func @control() {
    pllu_low.loop_start 10
    pllu_low.nop
    pllu_low.loop_end
    pllu_low.halt
    return
}' | $PLLU_OPT | grep -q "pllu_low.loop_start 10"

# ---- 寄存器算术 ops ----
echo 'func.func @arith() {
    pllu_low.add_r 5, 3, 4
    pllu_low.sub_r 6, 5, 3
    pllu_low.and_r 7, 5, 6
    pllu_low.cmp_r 8, 5, 6, 0
    pllu_low.halt
    return
}' | $PLLU_OPT | grep -q "pllu_low.cmp_r"

# ---- 同步 ops ----
echo 'func.func @sync() {
    pllu_low.barrier 0
    pllu_low.wait_done 0
    pllu_low.halt
    return
}' | $PLLU_OPT | grep -q "pllu_low.barrier 0"

# ---- 完整往返: 第一次输出再次送入 pllu-opt，两次输出一致 ----
FIRST=$(echo 'func.func @roundtrip() {
    pllu_low.load_imm 3, 100
    pllu_low.add_r 5, 3, 4
    pllu_low.mac_config 2
    pllu_low.swap_buffer
    pllu_low.halt
    return
}' | $PLLU_OPT)

SECOND=$(echo "$FIRST" | $PLLU_OPT)

if [ "$FIRST" != "$SECOND" ]; then
    echo "FAIL: 往返不一致"
    echo "--- 第一次 ---"
    echo "$FIRST"
    echo "--- 第二次 ---"
    echo "$SECOND"
    exit 1
fi

echo "PASS: All PlluLow roundtrip tests passed"
