#!/usr/bin/env python3
"""收集 Verilator 覆盖率数据，合并并生成报告。

Verilator 生成 coverage.dat 文件，本脚本调用 verilator_coverage
将多个 .dat 合并并输出文本/HTML 报告。

Usage:
    python scripts/collect_verilator_coverage.py [--output-dir regression_results/rtl_coverage]
"""
import argparse
import subprocess
import sys
from pathlib import Path


def find_coverage_files(search_dir: Path) -> list[Path]:
    """查找所有 Verilator 覆盖率数据文件"""
    return sorted(search_dir.rglob("coverage.dat"))


def merge_and_report(dat_files: list[Path], output_dir: Path):
    """合并覆盖率数据并生成报告"""
    output_dir.mkdir(parents=True, exist_ok=True)

    if not dat_files:
        print("未找到 coverage.dat 文件")
        return False

    # 合并为文本报告
    cmd = ["verilator_coverage", "--annotate", str(output_dir / "annotated")]
    cmd.extend(str(f) for f in dat_files)
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"verilator_coverage 失败: {result.stderr}")
        return False

    # 生成摘要
    cmd_summary = ["verilator_coverage", "--annotate-min", "1"]
    cmd_summary.extend(str(f) for f in dat_files)
    result = subprocess.run(cmd_summary, capture_output=True, text=True)

    summary_path = output_dir / "coverage_summary.txt"
    summary_path.write_text(result.stdout)
    print(f"覆盖率报告: {output_dir}")
    print(f"找到 {len(dat_files)} 个覆盖率文件")
    return True


def main():
    parser = argparse.ArgumentParser(description="收集 Verilator RTL 覆盖率")
    parser.add_argument("--search-dir", default="test/cocotb_tests",
                        help="搜索 coverage.dat 的目录")
    parser.add_argument("--output-dir", default="regression_results/rtl_coverage",
                        help="报告输出目录")
    args = parser.parse_args()

    dat_files = find_coverage_files(Path(args.search_dir))
    success = merge_and_report(dat_files, Path(args.output_dir))
    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()
