#!/usr/bin/env python3
"""形式验证批量运行 + 报告生成。

Usage:
    python scripts/run_formal_all.py              # 运行全部
    python scripts/run_formal_all.py --module dma  # 运行单个模块
    python scripts/run_formal_all.py --dry-run     # 仅列出任务，不运行
    python scripts/run_formal_all.py --task prove  # 指定 sby 任务（bmc/prove）
"""
import argparse
import json
import shutil
import subprocess
import sys
import time
from pathlib import Path

FORMAL_DIR = Path(__file__).resolve().parent.parent / "test" / "formal"
PROJECT_ROOT = Path(__file__).resolve().parent.parent
REPORT_DIR = PROJECT_ROOT / "regression_results"


def find_sby_files(module_filter: str = "") -> list[Path]:
    """查找 .sby 配置文件（按文件名排序）。"""
    files = sorted(FORMAL_DIR.glob("*.sby"))
    if module_filter:
        files = [f for f in files if module_filter in f.stem]
    return files


def check_sby_available() -> bool:
    """检查 sby 是否已安装。"""
    return shutil.which("sby") is not None


def run_sby(sby_path: Path, task: str = "") -> dict:
    """运行单个 SymbiYosys 任务，返回结果字典。

    sby 的 [files] 路径相对于项目根目录，因此必须从项目根执行。
    sby_path 传入绝对路径以确保 sby 能定位配置文件。
    """
    cmd = ["sby", "-f", str(sby_path)]
    if task:
        cmd.append(task)
    start = time.time()
    result = subprocess.run(
        cmd,
        cwd=PROJECT_ROOT,
        capture_output=True,
        text=True,
        timeout=600,
    )
    elapsed = time.time() - start

    passed = result.returncode == 0
    return {
        "module": sby_path.stem,
        "task": task or "default",
        "passed": passed,
        "elapsed_s": round(elapsed, 1),
        "returncode": result.returncode,
        "stdout_tail": result.stdout[-500:] if result.stdout else "",
        "stderr_tail": result.stderr[-500:] if result.stderr else "",
    }


def print_summary(results: list[dict]) -> None:
    """打印汇总表格。"""
    passed = sum(1 for r in results if r["passed"])
    failed = sum(1 for r in results if not r["passed"])
    total_time = sum(r["elapsed_s"] for r in results)

    print(f"\n{'=' * 48}")
    print(f"  形式验证结果")
    print(f"{'=' * 48}")
    for r in results:
        status = "PASS" if r["passed"] else "FAIL"
        print(f"  [{status}] {r['module']:<25} {r['elapsed_s']:>6.1f}s")
    print(f"{'=' * 48}")
    print(f"  PASS: {passed}  FAIL: {failed}  总耗时: {total_time:.1f}s")

    if failed > 0:
        print("\n  失败模块:")
        for r in results:
            if not r["passed"]:
                print(f"    - {r['module']} (returncode={r['returncode']})")


def save_report(results: list[dict], report_path: Path) -> None:
    """将结果保存为 JSON 报告。"""
    passed = sum(1 for r in results if r["passed"])
    failed = sum(1 for r in results if not r["passed"])
    total_time = sum(r["elapsed_s"] for r in results)

    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text(
        json.dumps(
            {
                "timestamp": time.strftime("%Y-%m-%dT%H:%M:%S"),
                "total": len(results),
                "passed": passed,
                "failed": failed,
                "total_elapsed_s": round(total_time, 1),
                "results": results,
            },
            indent=2,
            ensure_ascii=False,
        )
    )
    print(f"\n  报告已保存: {report_path}")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="形式验证批量运行（SymbiYosys）",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument("--module", default="", help="按模块名过滤（子串匹配）")
    parser.add_argument(
        "--task",
        default="",
        help="指定 sby 任务名（如 bmc、prove）；留空则使用 .sby 默认",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="仅列出将运行的 .sby 文件，不实际运行",
    )
    parser.add_argument(
        "--report",
        default=str(REPORT_DIR / "formal_report.json"),
        help="JSON 报告输出路径",
    )
    args = parser.parse_args()

    # 检查 sby 可用性
    if not check_sby_available():
        print("错误: sby (SymbiYosys) 未找到，请安装后重试。")
        print("  安装参考: https://symbiyosys.readthedocs.io/")
        return 1

    sby_files = find_sby_files(args.module)
    if not sby_files:
        filter_hint = f" (过滤: '{args.module}')" if args.module else ""
        print(f"未找到 .sby 文件{filter_hint}，目录: {FORMAL_DIR}")
        return 1

    print(f"找到 {len(sby_files)} 个形式验证任务:")
    for f in sby_files:
        print(f"  {f.stem}")

    if args.dry_run:
        print("\n[dry-run] 未实际运行验证。")
        return 0

    print()
    results = []
    for sby in sby_files:
        task_label = f"[{args.task}]" if args.task else ""
        print(f"  运行 {sby.stem}{task_label}...", end=" ", flush=True)
        try:
            r = run_sby(sby, args.task)
        except subprocess.TimeoutExpired:
            r = {
                "module": sby.stem,
                "task": args.task or "default",
                "passed": False,
                "elapsed_s": 600.0,
                "returncode": -1,
                "stdout_tail": "",
                "stderr_tail": "timeout",
            }
        results.append(r)
        status = "PASS" if r["passed"] else "FAIL"
        print(f"{status} ({r['elapsed_s']}s)")

    print_summary(results)
    save_report(results, Path(args.report))

    failed_count = sum(1 for r in results if not r["passed"])
    return 0 if failed_count == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
