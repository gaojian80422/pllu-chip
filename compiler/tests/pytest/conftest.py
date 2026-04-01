"""编译器测试共享 fixtures"""
import hashlib
import numpy as np
import os
import sys
import pytest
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

PLLU_RANDOM_SEED = int(os.environ.get("PLLU_RANDOM_SEED", "2026"))
PLLU_RANDOM_ROUNDS = int(os.environ.get("PLLU_RANDOM_ROUNDS", "20"))


@pytest.fixture
def rng(request):
    """提供可复现的随机数生成器"""
    h = int(hashlib.sha256(request.node.nodeid.encode()).hexdigest(), 16)
    seed = (PLLU_RANDOM_SEED + h) % (2**32)
    gen = np.random.default_rng(seed)
    request.node.user_properties.append(("seed", seed))
    return gen


@pytest.fixture
def rounds():
    return PLLU_RANDOM_ROUNDS
