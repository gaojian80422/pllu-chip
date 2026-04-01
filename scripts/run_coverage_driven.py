#!/usr/bin/env python3
"""覆盖率驱动随机验证：迭代运行直到覆盖目标达成或达到最大轮数。

Usage:
    python scripts/run_coverage_driven.py --max-iterations 100 --target-pct 90
"""
import argparse
import json
import subprocess
import sys
import os
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent


def load_coverage_db() -> dict:
    db_path = PROJECT_ROOT / ".coverage_db" / "coverage.json"
    if not db_path.exists():
        return {}
    return json.loads(db_path.read_text())


def load_targets() -> dict[str, int]:
    sys.path.insert(0, str(PROJECT_ROOT / "sim" / "test"))
    from conftest import COVERAGE_TARGETS
    return COVERAGE_TARGETS


def compute_overall_coverage(db: dict, targets: dict[str, int]) -> float:
    total_hits = 0
    total_targets = 0
    for group, target in targets.items():
        hits = len(db.get(group, []))
        total_hits += min(hits, target)
        total_targets += target
    if total_targets == 0:
        return 100.0
    return total_hits / total_targets * 100


def run_random_tests(seed: int, rounds: int) -> int:
    env = {**os.environ,
           "PLLU_RANDOM_SEED": str(seed),
           "PLLU_RANDOM_ROUNDS": str(rounds)}
    cmd = [sys.executable, "-m", "pytest", "sim/test/", "-m", "nightly",
           "-x", "-q", "--tb=short"]
    result = subprocess.run(cmd, cwd=PROJECT_ROOT, env=env,
                           capture_output=True, text=True)
    return result.returncode


def main():
    parser = argparse.ArgumentParser(description="覆盖率驱动随机验证")
    parser.add_argument("--max-iterations", type=int, default=50)
    parser.add_argument("--rounds-per-iter", type=int, default=50)
    parser.add_argument("--target-pct", type=float, default=90.0)
    parser.add_argument("--base-seed", type=int, default=2026)
    args = parser.parse_args()

    targets = load_targets()
    pct = 0.0

    for iteration in range(args.max_iterations):
        seed = args.base_seed + iteration * 1000
        print(f"\n--- 迭代 {iteration + 1}/{args.max_iterations} (seed={seed}) ---")

        rc = run_random_tests(seed, args.rounds_per_iter)
        if rc not in (0, 5):
            print(f"  测试失败 (exit={rc})")

        db = load_coverage_db()
        pct = compute_overall_coverage(db, targets)
        print(f"  当前覆盖率: {pct:.1f}% (目标: {args.target_pct}%)")

        if pct >= args.target_pct:
            print(f"\n覆盖率目标达成！({pct:.1f}% >= {args.target_pct}%)")
            sys.exit(0)

    print(f"\n达到最大迭代次数 ({args.max_iterations})，当前覆盖率 {pct:.1f}%")
    sys.exit(1 if pct < args.target_pct else 0)


if __name__ == "__main__":
    main()
