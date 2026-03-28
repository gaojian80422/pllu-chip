#!/bin/bash
# Qwen2.5-0.5B E2E 推理测试脚本
# 用法: bash scripts/test_qwen_inference.sh
#
# 预期输出: prefill next=3837, decode 输出中文字符
# 每个 token 约 13 分钟 (纯 Python 仿真), --max-tokens 2 约 40 分钟完成

set -e
cd "$(dirname "$0")/.."

unset PYTHONPATH
source compiler/.venv311/bin/activate

OUTPUT_DIR=/tmp/qwen_compiled

# 每次重新编译 (确保使用最新编译器)
echo "=== 编译 Qwen2.5-0.5B ==="
rm -rf "$OUTPUT_DIR"
python -u scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output "$OUTPUT_DIR"/

# 推理
echo "=== 开始推理 (--max-tokens 2, 预计 ~40 分钟) ==="
python -u scripts/run_inference.py \
    --model-dir "$OUTPUT_DIR"/ \
    --tokenizer Qwen/Qwen2.5-0.5B \
    --prompt "你好" \
    --max-tokens 2

echo "=== 完成 ==="
