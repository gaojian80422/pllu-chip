#!/bin/bash
# PLLU-T1 编译+推理演示：CPU 参考 vs PLLU 仿真对比
#
# 用法:
#   bash scripts/run_llama_demo.sh "提示词"
#   bash scripts/run_llama_demo.sh "提示词" 10
#   bash scripts/run_llama_demo.sh "提示词" 10 模型ID
#   bash scripts/run_llama_demo.sh "提示词" 10 模型ID --chat
#
# 参数:
#   $1       提示词 (必填)
#   数字     最大输出 token 数 (默认: 5)
#   字符串   HuggingFace 模型 ID (默认: Qwen/Qwen2.5-0.5B)
#   --chat   使用聊天模板 (Instruct 模型)
#   --recompile  强制重新编译
#   --cpu-only   仅 CPU 参考
#   --pllu-only  仅 PLLU 仿真
#
# ============================================================
# 已验证模型 (CPU vs PLLU 完全一致)
# ============================================================
#
# --- 非对话模型 ---
#
#   Qwen/Qwen2.5-0.5B          896h/14heads/2kv  24层  完全一致
#     bash scripts/run_llama_demo.sh "1+1=" 10 Qwen/Qwen2.5-0.5B
#     → CPU: 2，2+2=4，3+    PLLU: 2，2+2=4，3+    10/10 match
#
# --- 对话模型 (需 --chat) ---
#
#   Qwen/Qwen2.5-0.5B-Instruct 896h/14heads/2kv  24层  完全一致
#     bash scripts/run_llama_demo.sh "你好，你是谁？" 15 Qwen/Qwen2.5-0.5B-Instruct --chat
#     → PLLU: 我是来自阿里云的超大规模语言模型，我叫通义千
#
#     bash scripts/run_llama_demo.sh "1+1=" 10 Qwen/Qwen2.5-0.5B-Instruct --chat
#     → PLLU: 1+1=2
#
# --- 编译+运行通过，PLLU 输出有差异 (需调试 PLLU 数据分片) ---
#
#   HuggingFaceTB/SmolLM2-135M-Instruct  576h/9heads/3kv   30层  编译OK 运行OK 输出不正确
#     原因: hidden=576 / 64 PLLU = 9 (非8倍数), kv_heads=3 不整除64
#   HuggingFaceTB/SmolLM2-360M-Instruct  960h/15heads/5kv  32层  同上预期
#
# --- 编译+运行通过，PLLU 可出结果 ---
#
#   TinyLlama/TinyLlama-1.1B-Chat-v1.0   2048h/32heads/4kv 22层  编译+推理OK
#     bash scripts/run_llama_demo.sh "Write a haiku about AI" 15 TinyLlama/TinyLlama-1.1B-Chat-v1.0 --chat
#     → PLLU: Intelligence evolving, Artificial intelligence takes flight, Future unknown.
#
# --- 需要认证 (gated) ---
#
#   meta-llama/Llama-3.2-1B               需 huggingface-cli login
#   meta-llama/Llama-3.2-1B-Instruct      需 huggingface-cli login
#
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# 参数解析：数字=max_tokens, --开头=flag, 其他=model
PROMPT="${1:?用法: bash scripts/run_llama_demo.sh \"提示词\" [max_tokens] [model_id] [--chat]}"
MAX_TOKENS="5"
MODEL="Qwen/Qwen2.5-0.5B"
EXTRA_ARGS=""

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
echo "  PLLU-T1 推理演示"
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
