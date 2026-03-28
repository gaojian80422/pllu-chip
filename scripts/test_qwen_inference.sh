#!/bin/bash
# Qwen2.5-0.5B E2E 推理对比测试
# 用法: bash scripts/test_qwen_inference.sh [提示词] [max_tokens]
#
# 对比 CPU 参考推理 (HuggingFace transformers) 和 PLLU 仿真推理结果
# 每个 PLLU token 约 13 分钟 (纯 Python 仿真)

set -e
cd "$(dirname "$0")/.."

PROMPT="${1:-床前明}"
MAX_TOKENS="${2:-2}"

unset PYTHONPATH
source compiler/.venv311/bin/activate

OUTPUT_DIR=/tmp/qwen_compiled
MODEL_NAME="Qwen/Qwen2.5-0.5B"

# 每次重新编译 (确保使用最新编译器)
echo "=== 编译 Qwen2.5-0.5B ==="
rm -rf "$OUTPUT_DIR"
python -u scripts/compile_model.py --model "$MODEL_NAME" --output "$OUTPUT_DIR"/

# CPU 参考推理 + PLLU 仿真推理
echo "=== 开始对比推理 (prompt='$PROMPT', max_tokens=$MAX_TOKENS) ==="
python -u scripts/compare_inference.py \
    --model-name "$MODEL_NAME" \
    --model-dir "$OUTPUT_DIR"/ \
    --prompt "$PROMPT" \
    --max-tokens "$MAX_TOKENS"
