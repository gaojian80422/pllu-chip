#!/usr/bin/env bash
# Qwen2.5-0.5B-Instruct 问答脚本: CPU参考 + 编译 + PLLU仿真推理
#
# 用法:
#   bash scripts/run_qwen_chat.sh "1+1等于几？"
#   bash scripts/run_qwen_chat.sh "什么是人工智能？" 50
#   bash scripts/run_qwen_chat.sh --help
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

MODEL_ID="Qwen/Qwen2.5-0.5B-Instruct"
OUTPUT_DIR="/tmp/qwen25_05b_instruct_compiled"
TARGET="sim"

usage() {
    cat <<'EOF'
用法:
  bash scripts/run_qwen_chat.sh <提示词> [最大输出token数]

参数:
  提示词              问题或指令文本 (必需)
  最大输出token数     最大生成 token 数 (默认: 20)

选项:
  --output-dir DIR    编译输出目录 (默认: /tmp/qwen25_05b_instruct_compiled)
  -h, --help          显示帮助

示例:
  bash scripts/run_qwen_chat.sh "1+1等于几？"
  bash scripts/run_qwen_chat.sh "什么是人工智能？" 50
EOF
}

PROMPT=""
MAX_TOKENS=20
# 解析参数
while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        --output-dir)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        -*)
            echo "[错误] 未知选项: $1" >&2
            usage
            exit 1
            ;;
        *)
            if [[ -z "${PROMPT}" ]]; then
                PROMPT="$1"
            elif [[ "${MAX_TOKENS}" -eq 20 ]]; then
                MAX_TOKENS="$1"
            else
                echo "[错误] 多余参数: $1" >&2
                usage
                exit 1
            fi
            shift
            ;;
    esac
done

if [[ -z "${PROMPT}" ]]; then
    echo "[错误] 缺少提示词参数" >&2
    usage
    exit 1
fi

# 环境检查
if [[ ! -f "${ROOT_DIR}/compiler/.venv311/bin/activate" ]]; then
    echo "[错误] 未找到虚拟环境: ${ROOT_DIR}/compiler/.venv311" >&2
    exit 1
fi

unset PYTHONPATH
# shellcheck disable=SC1091
source "${ROOT_DIR}/compiler/.venv311/bin/activate"
cd "${ROOT_DIR}"

echo "========================================"
echo " Qwen2.5-0.5B-Instruct 问答"
echo " 提示词: ${PROMPT}"
echo " 最大输出: ${MAX_TOKENS} tokens"
echo "========================================"
echo ""

# ---- 1. CPU 参考推理 ----
echo "==== CPU 参考推理 ===="
python3.11 -c "
import sys, time
from transformers import AutoModelForCausalLM, AutoTokenizer

model_id = '${MODEL_ID}'
prompt = '''${PROMPT}'''
max_tokens = ${MAX_TOKENS}

tokenizer = AutoTokenizer.from_pretrained(model_id)
model = AutoModelForCausalLM.from_pretrained(model_id, torch_dtype='float16')
model.eval()

messages = [
    {'role': 'system', 'content': 'You are a helpful assistant.'},
    {'role': 'user', 'content': prompt},
]
input_ids = tokenizer.apply_chat_template(
    messages, add_generation_prompt=True, return_dict=False, return_tensors='pt',
)
num_prompt = input_ids.shape[1]

import torch
generated_ids = []
past_key_values = None
cur_ids = input_ids
t0 = time.time()

with torch.no_grad():
    # prefill
    out = model(cur_ids, past_key_values=past_key_values, use_cache=True)
    past_key_values = out.past_key_values
    next_id = int(out.logits[0, -1].argmax())
    generated_ids.append(next_id)
    text = tokenizer.decode([next_id], skip_special_tokens=True)
    prefill_time = time.time() - t0
    print(f'[CPU] prefill: {num_prompt} tokens ({prefill_time:.1f}s)')
    print(f'[CPU] token 1: {text!r}  (id={next_id})', flush=True)

    # decode
    for i in range(1, max_tokens):
        if next_id == tokenizer.eos_token_id:
            break
        cur_ids = torch.tensor([[next_id]])
        out = model(cur_ids, past_key_values=past_key_values, use_cache=True)
        past_key_values = out.past_key_values
        next_id = int(out.logits[0, -1].argmax())
        generated_ids.append(next_id)
        text = tokenizer.decode([next_id], skip_special_tokens=True)
        print(f'[CPU] token {i+1}: {text!r}  (id={next_id})', flush=True)
        if next_id == tokenizer.eos_token_id:
            break

elapsed = time.time() - t0
full_text = tokenizer.decode(generated_ids, skip_special_tokens=True)
print()
print(f'[CPU] 完整输出: {full_text}')
print(f'[CPU] 总耗时: {elapsed:.1f}s')
" 2>&1

echo ""

# ---- 2. 编译 ----
echo "==== 编译 ===="
python3.11 scripts/compile_model.py \
    --model "${MODEL_ID}" \
    --output "${OUTPUT_DIR}" \
    --target "${TARGET}"

echo ""

# ---- 3. PLLU 仿真推理 ----
echo "==== PLLU 仿真推理 ===="
python3.11 scripts/run_inference.py \
    --model-dir "${OUTPUT_DIR}" \
    --tokenizer "${MODEL_ID}" \
    --prompt "${PROMPT}" \
    --max-tokens "${MAX_TOKENS}" \
    --chat
