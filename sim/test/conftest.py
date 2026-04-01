"""PLLU-T1 pytest 配置: 随机种子控制 + 功能覆盖收集器"""
import os
import hashlib
import json
from pathlib import Path
import numpy as np
import pytest
from pytest_failure_collector import FailureCollectorPlugin


def pytest_configure(config):
    """注册失败收集插件"""
    output_dir = Path("regression_results") / "failures"
    config.pluginmanager.register(FailureCollectorPlugin(output_dir), "failure_collector")

PLLU_RANDOM_SEED = int(os.environ.get("PLLU_RANDOM_SEED", "2026"))
PLLU_RANDOM_ROUNDS = int(os.environ.get("PLLU_RANDOM_ROUNDS", "20"))

@pytest.fixture
def rng(request):
    """提供可复现的随机数生成器, 失败时打印种子"""
    h = int(hashlib.sha256(request.node.nodeid.encode()).hexdigest(), 16)
    seed = (PLLU_RANDOM_SEED + h) % (2**32)
    gen = np.random.default_rng(seed)
    request.node.user_properties.append(("seed", seed))
    return gen

@pytest.fixture
def rounds():
    """随机测试轮数, 由 PLLU_RANDOM_ROUNDS 环境变量控制"""
    return PLLU_RANDOM_ROUNDS

class CoverageCollector:
    """轻量级功能覆盖点收集器"""
    def __init__(self):
        self._hits: dict[str, set[str]] = {}
    def hit(self, group: str, value: str):
        self._hits.setdefault(group, set()).add(value)
    def report(self) -> dict[str, dict]:
        return {g: {"hits": sorted(v), "count": len(v)} for g, v in sorted(self._hits.items())}

_coverage = CoverageCollector()

@pytest.fixture
def cov():
    """提供功能覆盖收集器"""
    return _coverage

COVERAGE_TARGETS = {
    # 原有
    "isa_opcode": 42, "mac_mode": 3, "vec_op": 16, "lut_func": 6,
    "reduce_op": 6, "dma_direction": 12, "dma_size": 4, "stall_type": 4,
    "interrupt_src": 8, "fp16_edge": 6, "barrier_mask": 3, "error_path": 5,
    # 新增
    "mmio_register": 20,       # MMIO 寄存器访问覆盖
    "dma_alignment": 4,        # DMA 对齐模式: 0/4/8/16
    "loop_depth": 4,           # 循环嵌套深度: 0/1/2/3
    "reg_pair": 16,            # 寄存器对组合覆盖 (R0-R15 作为 dst)
    "boundary_value": 8,       # 边界值覆盖: imm min/max, reg min/max 等
}

def pytest_sessionfinish(session, exitstatus):
    """测试结束后输出功能覆盖报告"""
    report = _coverage.report()
    if not report:
        return
    out = Path("test_coverage_report.json")
    full_report = {}
    for group, target in COVERAGE_TARGETS.items():
        hits = report.get(group, {}).get("hits", [])
        full_report[group] = {
            "target": target, "hit_count": len(hits), "hits": hits,
            "coverage": f"{len(hits)/target*100:.0f}%" if target > 0 else "N/A",
        }
    out.write_text(json.dumps(full_report, indent=2, ensure_ascii=False))

    # 新增：持久化到 CoverageDb
    from coverage_db import CoverageDb
    db = CoverageDb(Path(".coverage_db"))
    db.load()
    for group, data in report.items():
        db.record(group, set(data["hits"]))
    db.save()
