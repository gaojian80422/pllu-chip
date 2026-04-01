#!/usr/bin/env python3
"""统一回归入口：支持 4 级回归，整合 sim/compiler/cocotb 测试。

Usage:
    python scripts/run_regression.py --level smoke
    python scripts/run_regression.py --level nightly
    python scripts/run_regression.py --level long_run
    python scripts/run_regression.py --level pre_release
    python scripts/run_regression.py --level pre_release --coverage
"""
import argparse
import json
import subprocess
import sys
import time
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent

# --- 可独立测试的纯函数 ---

def level_to_pytest_args(level: str) -> list[str]:
    """将回归级别映射为 pytest marker 参数"""
    marker_map = {
        "smoke": "smoke",
        "nightly": "smoke or nightly",
        "long_run": "smoke or nightly or long_run",
        "pre_release": "",  # 全量
    }
    marker_expr = marker_map[level]
    return ["-m", marker_expr] if marker_expr else []


def level_to_suites(level: str) -> list[str]:
    """将回归级别映射为测试套件列表"""
    suite_map = {
        "smoke": ["sim", "compiler"],
        "nightly": ["sim", "compiler", "cocotb"],
        "long_run": ["sim", "compiler", "cocotb"],
        "pre_release": ["sim", "compiler", "cocotb"],
    }
    return suite_map[level]


# --- 执行逻辑 ---

def run_pytest_suite(suite: str, level: str, coverage: bool) -> dict:
    """运行一个 pytest 测试套件，返回结果摘要"""
    path_map = {
        "sim": "sim/test/",
        "compiler": "compiler/tests/pytest/",
    }
    if suite not in path_map:
        return {"suite": suite, "skipped": True, "reason": "not a pytest suite"}

    cmd = [sys.executable, "-m", "pytest", path_map[suite], "-v", "--tb=short",
           f"--junitxml=regression_results/{suite}_results.xml"]
    cmd.extend(level_to_pytest_args(level))

    start = time.time()
    result = subprocess.run(cmd, cwd=PROJECT_ROOT, capture_output=True, text=True)
    elapsed = time.time() - start

    # pytest 退出码 5 = 没有收集到测试（marker 过滤后为空），视为通过
    effective_returncode = 0 if result.returncode == 5 else result.returncode
    return {
        "suite": suite,
        "returncode": effective_returncode,
        "elapsed_s": round(elapsed, 1),
        "stdout_tail": result.stdout[-500:] if result.stdout else "",
    }


def run_cocotb_suite(sim: str = "verilator") -> dict:
    """运行 cocotb 测试套件"""
    cmd = [sys.executable, "scripts/run_cocotb_all.py", "--sim", sim]
    start = time.time()
    result = subprocess.run(cmd, cwd=PROJECT_ROOT, capture_output=True, text=True)
    elapsed = time.time() - start
    return {
        "suite": f"cocotb-{sim}",
        "returncode": result.returncode,
        "elapsed_s": round(elapsed, 1),
        "stdout_tail": result.stdout[-500:] if result.stdout else "",
    }


def generate_summary(results: list[dict], level: str) -> dict:
    """生成回归摘要"""
    summary = {
        "level": level,
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%S"),
        "total_suites": len(results),
        "passed_suites": sum(1 for r in results if r.get("returncode") == 0),
        "failed_suites": sum(1 for r in results if r.get("returncode", 0) != 0 and not r.get("skipped")),
        "total_elapsed_s": round(sum(r.get("elapsed_s", 0) for r in results), 1),
        "suites": results,
    }
    return summary


def main():
    parser = argparse.ArgumentParser(description="PLLU-T1 统一回归入口")
    parser.add_argument("--level", choices=["smoke", "nightly", "long_run", "pre_release"],
                        default="smoke", help="回归级别")
    parser.add_argument("--coverage", action="store_true", help="收集覆盖率")
    parser.add_argument("--cocotb-sim", choices=["verilator", "icarus", "both"],
                        default="verilator", help="cocotb 仿真器")
    args = parser.parse_args()

    Path("regression_results").mkdir(exist_ok=True)
    suites = level_to_suites(args.level)
    results = []

    # pytest 套件
    for suite in suites:
        if suite == "cocotb":
            continue
        print(f"\n{'='*60}")
        print(f"  运行 {suite} 测试 (level={args.level})")
        print(f"{'='*60}")
        r = run_pytest_suite(suite, args.level, args.coverage)
        results.append(r)
        status = "PASS" if r["returncode"] == 0 else "FAIL"
        print(f"  {suite}: {status} ({r['elapsed_s']}s)")

    # cocotb 套件
    if "cocotb" in suites:
        print(f"\n{'='*60}")
        print(f"  运行 cocotb 测试")
        print(f"{'='*60}")
        if args.cocotb_sim == "both":
            for sim in ["verilator", "icarus"]:
                r = run_cocotb_suite(sim)
                results.append(r)
        else:
            r = run_cocotb_suite(args.cocotb_sim)
            results.append(r)

    # RTL 覆盖率收集（仅 pre_release + --coverage）
    if args.coverage and "cocotb" in suites:
        print(f"\n{'='*60}")
        print(f"  收集 RTL 代码覆盖率")
        print(f"{'='*60}")
        cov_result = subprocess.run(
            [sys.executable, "scripts/collect_verilator_coverage.py"],
            cwd=PROJECT_ROOT, capture_output=True, text=True
        )
        if cov_result.returncode == 0:
            print("  RTL 覆盖率收集完成")
        else:
            print(f"  RTL 覆盖率收集失败: {cov_result.stderr[-200:]}")

    # 汇总
    summary = generate_summary(results, args.level)
    summary_path = Path("regression_results") / "summary.json"
    summary_path.write_text(json.dumps(summary, indent=2, ensure_ascii=False))

    print(f"\n{'='*60}")
    print(f"  回归汇总 (level={args.level})")
    print(f"{'='*60}")
    print(f"  套件: {summary['passed_suites']}/{summary['total_suites']} PASS")
    print(f"  耗时: {summary['total_elapsed_s']}s")
    print(f"  报告: {summary_path}")

    sys.exit(0 if summary["failed_suites"] == 0 else 1)


if __name__ == "__main__":
    main()
