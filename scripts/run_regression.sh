#!/bin/bash
# PLLU-T1 全量回归测试脚本
# 用法: bash scripts/run_regression.sh [额外pytest参数]
#
# 功能:
# - 运行全量pytest
# - 输出PASS/FAIL/SKIP统计
# - 输出运行时间
# - 检查覆盖率报告

set -euo pipefail

PROJ_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJ_ROOT"

echo "═══════════════════════════════════════════════════"
echo " PLLU-T1 全量回归测试"
echo " 时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo " 项目: $PROJ_ROOT"
echo "═══════════════════════════════════════════════════"
echo ""

# 检查Python环境
if ! python3 -c "import sim" 2>/dev/null; then
    echo "[错误] sim模块未安装, 请先执行: pip install -e '.[dev]'"
    exit 1
fi

# 运行全量测试
START_TIME=$(date +%s)

echo "[1/4] 运行全量pytest..."
echo ""

# 使用JUnit XML输出便于CI解析, 同时保留终端输出
PYTEST_EXIT=0
python3 -m pytest sim/test/ -v \
    --tb=short \
    --junitxml=test_results.xml \
    "$@" 2>&1 | tee test_output.log || PYTEST_EXIT=$?

END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))

echo ""
echo "═══════════════════════════════════════════════════"
echo "[2/4] 测试统计"
echo "═══════════════════════════════════════════════════"

# 从pytest输出提取统计
if [ -f test_output.log ]; then
    # 提取最后的统计行 (如: "1292 passed, 29 skipped in 45.23s")
    SUMMARY=$(grep -E "^=+ .*(passed|failed|error|skipped)" test_output.log | tail -1)
    if [ -n "$SUMMARY" ]; then
        echo "  $SUMMARY"
    fi

    PASSED=$(echo "$SUMMARY" | grep -oP '\d+ passed' | grep -oP '\d+' || echo "0")
    FAILED=$(echo "$SUMMARY" | grep -oP '\d+ failed' | grep -oP '\d+' || echo "0")
    SKIPPED=$(echo "$SUMMARY" | grep -oP '\d+ skipped' | grep -oP '\d+' || echo "0")
    ERRORS=$(echo "$SUMMARY" | grep -oP '\d+ error' | grep -oP '\d+' || echo "0")

    echo ""
    echo "  PASS:    ${PASSED:-0}"
    echo "  FAIL:    ${FAILED:-0}"
    echo "  SKIP:    ${SKIPPED:-0}"
    echo "  ERROR:   ${ERRORS:-0}"
fi

echo "  运行时间: ${ELAPSED}s"

echo ""
echo "═══════════════════════════════════════════════════"
echo "[3/4] 覆盖率报告"
echo "═══════════════════════════════════════════════════"

if [ -f test_coverage_report.json ]; then
    echo "  覆盖率报告: test_coverage_report.json"
    # 显示各group的覆盖率
    python3 -c "
import json
data = json.load(open('test_coverage_report.json'))
for group, info in sorted(data.items()):
    target = info.get('target', '?')
    hits = info.get('hit_count', 0)
    cov = info.get('coverage', 'N/A')
    status = '✓' if hits >= target else '✗'
    print(f'  {status} {group}: {hits}/{target} ({cov})')
" 2>/dev/null || echo "  [警告] 覆盖率报告解析失败"
else
    echo "  [警告] test_coverage_report.json 未生成"
fi

echo ""
echo "═══════════════════════════════════════════════════"
echo "[4/4] 结果判定"
echo "═══════════════════════════════════════════════════"

if [ "$PYTEST_EXIT" -eq 0 ]; then
    echo "  结果: PASS — 全量回归通过"
    echo ""
    # 清理临时文件
    rm -f test_output.log
    exit 0
else
    echo "  结果: FAIL — 存在失败测试 (exit code: $PYTEST_EXIT)"
    echo "  详见: test_output.log"
    echo ""
    exit "$PYTEST_EXIT"
fi
