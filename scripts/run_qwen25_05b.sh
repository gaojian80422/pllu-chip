#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

MODEL_ID="Qwen/Qwen2.5-0.5B"
TOKENIZER="${MODEL_ID}"
OUTPUT_DIR="/tmp/qwen25_05b_compiled"
PROMPT="Hello"
MAX_TOKENS=1
TARGET="sim"

usage() {
    cat <<'EOF'
用法:
  bash scripts/run_qwen25_05b.sh [compile|run|all] [选项]

模式:
  compile          只编译 Qwen2.5 0.5B
  run              只运行推理
  all              先编译再运行推理（默认）

选项:
  --output-dir DIR    编译输出目录，默认: /tmp/qwen25_05b_compiled
  --prompt TEXT       推理提示词，默认: Hello
  --max-tokens N      最大生成 token 数，默认: 1
  --target PLATFORM   编译目标: asic|fpga|sim，默认: sim
  --tokenizer NAME    tokenizer 名称，默认: Qwen/Qwen2.5-0.5B
  -h, --help          显示帮助
EOF
}

print_cmd() {
    printf '  '
    printf '%q ' "$@"
    printf '\n'
}

MODE="all"
if [[ $# -gt 0 && "${1}" != -* ]]; then
    MODE="$1"
    shift
fi

while [[ $# -gt 0 ]]; do
    case "$1" in
        --output-dir)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --prompt)
            PROMPT="$2"
            shift 2
            ;;
        --max-tokens)
            MAX_TOKENS="$2"
            shift 2
            ;;
        --target)
            TARGET="$2"
            shift 2
            ;;
        --tokenizer)
            TOKENIZER="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "[错误] 未知参数: $1" >&2
            usage
            exit 1
            ;;
    esac
done

case "${MODE}" in
    compile|run|all)
        ;;
    *)
        echo "[错误] 未知模式: ${MODE}" >&2
        usage
        exit 1
        ;;
esac

if [[ ! -f "${ROOT_DIR}/compiler/.venv311/bin/activate" ]]; then
    echo "[错误] 未找到虚拟环境: ${ROOT_DIR}/compiler/.venv311" >&2
    exit 1
fi

unset PYTHONPATH
# shellcheck disable=SC1091
source "${ROOT_DIR}/compiler/.venv311/bin/activate"
cd "${ROOT_DIR}"

COMPILE_CMD=(
    python3.11 scripts/compile_model.py
    --model "${MODEL_ID}"
    --output "${OUTPUT_DIR}"
    --target "${TARGET}"
)

RUN_CMD=(
    python3.11 scripts/run_inference.py
    --model-dir "${OUTPUT_DIR}"
    --tokenizer "${TOKENIZER}"
    --prompt "${PROMPT}"
    --max-tokens "${MAX_TOKENS}"
)

run_compile() {
    echo "[Qwen2.5-0.5B] 编译命令:"
    print_cmd "${COMPILE_CMD[@]}"
    "${COMPILE_CMD[@]}"
}

run_infer() {
    if [[ ! -d "${OUTPUT_DIR}" ]]; then
        echo "[错误] 输出目录不存在: ${OUTPUT_DIR}" >&2
        echo "请先执行 compile 或 all 模式。" >&2
        exit 1
    fi
    echo "[Qwen2.5-0.5B] 推理命令:"
    print_cmd "${RUN_CMD[@]}"
    "${RUN_CMD[@]}"
}

case "${MODE}" in
    compile)
        run_compile
        ;;
    run)
        run_infer
        ;;
    all)
        run_compile
        run_infer
        ;;
esac
