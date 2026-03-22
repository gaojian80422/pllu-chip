#!/usr/bin/env python3
"""CDC直连检测: 扫描Verilog, 检查跨时钟域信号"""
import re, sys
from pathlib import Path

RTL_DIR = Path(__file__).parent.parent.parent / "rtl" / "gen"
SYNC_MODULES = {"AsyncFifo", "HandshakeSync", "PulseSync", "sync_2ff"}

def scan_file(vfile):
    text = vfile.read_text()
    domains = set()
    if re.search(r'\bclk\b', text) and not re.search(r'\bclk_io\b|\bclk_dram\b', text):
        return []  # single domain
    for name, pat in [("clk_core", r'\bclk\b'), ("clk_io", r'\bclk_io\b'), ("clk_dram", r'\bclk_dram\b')]:
        if re.search(pat, text):
            domains.add(name)
    if len(domains) < 2:
        return []
    has_sync = any(sm in text for sm in SYNC_MODULES)
    if not has_sync:
        return [f"{vfile.name}: multi-clock({', '.join(sorted(domains))}) without sync module"]
    return []

def main():
    violations = []
    for vfile in sorted(RTL_DIR.glob("*.v")):
        violations.extend(scan_file(vfile))
    if violations:
        print("=== CDC Violations ===")
        for v in violations:
            print(f"  WARN: {v}")
        sys.exit(1)
    else:
        print("CDC check: OK")

if __name__ == "__main__":
    main()
