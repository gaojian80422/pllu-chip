"""编译器测试共享 fixtures"""
import sys
from pathlib import Path

# 确保 sim 和 compiler 都可导入
sys.path.insert(0, str(Path(__file__).resolve().parents[3]))
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
