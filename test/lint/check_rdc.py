#!/usr/bin/env python3
"""RDC检测: 扫描Verilog, 检查异步复位"""
import re, sys
from pathlib import Path

RTL_DIR = Path(__file__).parent.parent.parent / "rtl" / "gen"

def scan_file(vfile):
    text = vfile.read_text()
    resets = set(re.findall(r'\b(reset|rst_n?|async_reset)\b', text, re.IGNORECASE))
    if len(resets) > 1:
        if "ResetSynchronizer" not in text and "sync_2ff" not in text:
            return [f"{vfile.name}: multiple resets({', '.join(sorted(resets))}) without synchronizer"]
    return []

def main():
    violations = []
    for vfile in sorted(RTL_DIR.glob("*.v")):
        violations.extend(scan_file(vfile))
    if violations:
        print("=== RDC Violations ===")
        for v in violations:
            print(f"  WARN: {v}")
        sys.exit(1)
    else:
        print("RDC check: OK")

if __name__ == "__main__":
    main()
