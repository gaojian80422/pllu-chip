"""编译器测试共享 fixtures"""
import sys
from pathlib import Path

_project_root = str(Path(__file__).resolve().parents[3])
_compiler_python = str(Path(__file__).resolve().parents[2] / "python")
_pytest_dir = str(Path(__file__).resolve().parent)

# compiler/python/ → pllu_compiler 和 pllu 包
if _compiler_python not in sys.path:
    sys.path.insert(0, _compiler_python)

# compiler/tests/pytest/ → reference 包（transformer_ref 等）
if _pytest_dir not in sys.path:
    sys.path.insert(0, _pytest_dir)

# 项目根目录 → sim 包（仅在 sim 不可导入时添加）
try:
    import sim  # noqa: F401
except ImportError:
    if _project_root not in sys.path:
        sys.path.insert(0, _project_root)
