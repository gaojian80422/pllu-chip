#!/bin/bash
# Llama 编译+推理演示：CPU 参考 vs PLLU 仿真对比
#
# 用法:
#   bash scripts/run_llama_demo.sh "The capital of France is"
#   bash scripts/run_llama_demo.sh "1+1=" 10
#   bash scripts/run_llama_demo.sh "What is AI?" 20 meta-llama/Llama-3.2-1B-Instruct --chat
#   bash scripts/run_llama_demo.sh "你好" 5 Qwen/Qwen2.5-0.5B
#
# 参数:
#   $1  提示词 (必填)
#   $2  最大输出 token 数 (默认: 5)
#   $3  模型 ID (默认: meta-llama/Llama-3.2-1B)
#   $4+ 额外参数 (--chat, --recompile, --cpu-only, --pllu-only)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# 参数解析：先提取位置参数，再收集额外 flag
PROMPT="${1:?用法: bash scripts/run_llama_demo.sh \"提示词\" [max_tokens] [model_id] [--chat] [--recompile]}"
MAX_TOKENS="5"
MODEL="meta-llama/Llama-3.2-1B"
EXTRA_ARGS=""

# $2 开始：数字视为 max_tokens，非 -- 开头的字符串视为 model，-- 开头的收集为 extra
shift
for arg in "$@"; do
    if [[ "$arg" =~ ^[0-9]+$ ]]; then
        MAX_TOKENS="$arg"
    elif [[ "$arg" == --* ]]; then
        EXTRA_ARGS="$EXTRA_ARGS $arg"
    else
        MODEL="$arg"
    fi
done

# 激活环境
unset PYTHONPATH 2>/dev/null || true
source "$PROJECT_ROOT/compiler/.venv311/bin/activate"

cd "$PROJECT_ROOT"

echo "============================================================"
echo "  PLLU-T1 Llama 推理演示"
echo "============================================================"
echo "  模型:     $MODEL"
echo "  提示词:   $PROMPT"
echo "  最大输出: $MAX_TOKENS tokens"
echo "  额外参数: ${EXTRA_ARGS:-无}"
echo "============================================================"

python scripts/run_llama_demo.py \
    --model "$MODEL" \
    --prompt "$PROMPT" \
    --max-tokens "$MAX_TOKENS" \
    $EXTRA_ARGS
