# Phase 1: 回归基础设施 + 覆盖率框架 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将现有分散的测试标签、覆盖率收集、回归脚本升级为系统化的分层回归体系，支持 4 级回归运行和覆盖率闭环。

**Architecture:** 在现有 `conftest.py` CoverageCollector + `run_regression.sh` 基础上扩展。新建统一回归入口 `scripts/run_regression.py` 替代 shell 脚本，整合 sim/compiler/cocotb 三类测试。覆盖率框架增加跨运行累计和 RTL 代码覆盖收集。

**Tech Stack:** Python 3.11, pytest, numpy, Verilator (--coverage), cocotb, JSON/HTML 报告

**Spec 文档:** `docs/superpowers/specs/2026-04-01-verification-compiler-roadmap-design.md` Phase 1 章节

---

## 现有基础（实现前必读）

| 组件 | 位置 | 当前能力 |
|------|------|---------|
| `conftest.py` | `sim/test/conftest.py` | `rng` fixture（SHA256 seed）、`rounds` fixture、`CoverageCollector`（12 组 115 目标）、session-finish 生成 `test_coverage_report.json` |
| `run_regression.sh` | `scripts/run_regression.sh` | 4 阶段：运行 sim/test → 统计 → 覆盖率报告 → 结果。仅覆盖 sim/test/，不含 compiler/cocotb |
| pytest markers | `pyproject.toml:29-33` | `smoke`（~20 tests）、`nightly`（~25 tests）、`slow`（1 test） |
| cocotb 回归 | `scripts/run_cocotb_all.py` | 102 模块 × 双仿真器，独立运行，不与 pytest 集成 |
| 编译器测试 | `compiler/tests/pytest/conftest.py` | 仅 path setup，无 marker、无覆盖率 |

## 文件结构

| 操作 | 路径 | 职责 |
|------|------|------|
| 修改 | `pyproject.toml` | 新增 `long_run`、`pre_release` marker 定义 |
| 修改 | `sim/test/conftest.py` | 增强 CoverageCollector：跨运行累计、新覆盖组、外设/寄存器覆盖 |
| 新建 | `sim/test/coverage_db.py` | 覆盖率数据库：JSON 持久化、合并、报告生成 |
| 新建 | `sim/test/coverage_model.py` | 功能覆盖建模：CoverPoint（带 bins）+ CoverCross（交叉覆盖） |
| 新建 | `sim/test/pytest_failure_collector.py` | pytest 插件：失败用例自动收集日志/种子/堆栈 |
| 修改 | `compiler/tests/pytest/conftest.py` | 增加 marker 支持，共享 rng/cov fixture |
| 新建 | `scripts/run_regression.py` | 统一回归入口：--level 支持 4 级、整合 sim/compiler/cocotb |
| 新建 | `scripts/collect_verilator_coverage.py` | Verilator 代码覆盖率收集与报告 |
| 修改 | `test/cocotb_tests/Makefile` | 增加 Verilator --coverage 编译选项 |
| 新建 | `sim/test/test_regression_infra.py` | 回归基础设施自身的测试 |

---

## Chunk 1: 回归标签系统

### Task 1: 扩展 pytest marker 定义

**Files:**
- Modify: `pyproject.toml:29-33`

- [ ] **Step 1: 在 pyproject.toml 添加新 marker**

```toml
markers = [
    "smoke: 快速回归, <10s, CI每次跑",
    "nightly: 含随机大轮数, <5min, 每日跑",
    "slow: 长稳定性测试, >5min, 手动/周末跑",
    "long_run: E2E推理+长序列+压力, 每周/里程碑",
    "pre_release: 全量+随机种子矩阵+覆盖率, 发版前",
]
```

> **注意**: pytest marker 名称不允许连字符，因此 spec 中的 `long-run` / `pre-release` 在实现中使用下划线 `long_run` / `pre_release`。`run_regression.py --level` 参数同理。

- [ ] **Step 2: 验证 marker 注册成功**

Run: `cd /root/gaojian/working/pllu-chip && unset PYTHONPATH && source compiler/.venv311/bin/activate && python -m pytest --markers | grep -E "smoke|nightly|slow|long_run|pre_release"`
Expected: 5 个 marker 全部出现

- [ ] **Step 3: Commit**

```bash
git add pyproject.toml
git commit -m "feat: 新增 long_run/pre_release pytest marker 定义"
```

### Task 2: 为编译器测试添加 marker 和共享 fixture

**Files:**
- Modify: `compiler/tests/pytest/conftest.py`

- [ ] **Step 1: 读取当前 compiler conftest.py**

Read: `compiler/tests/pytest/conftest.py`

- [ ] **Step 2: 添加 rng、rounds、cov fixture 和 marker 支持**

在现有 path setup 之后添加：

```python
import hashlib
import numpy as np
import os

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
```

注意：不重复定义 CoverageCollector，编译器测试暂不需要硬件覆盖率采样。

- [ ] **Step 3: 验证 compiler tests 仍然全部通过**

Run: `cd /root/gaojian/working/pllu-chip && unset PYTHONPATH && source compiler/.venv311/bin/activate && python -m pytest compiler/tests/pytest/ -v --tb=short -q | tail -5`
Expected: 全部通过，无回退

- [ ] **Step 4: Commit**

```bash
git add compiler/tests/pytest/conftest.py
git commit -m "feat: 编译器测试添加 rng/rounds fixture 支持"
```

### Task 3: 为现有 sim 测试中缺失 marker 的长时间测试补充标签

**Files:**
- Modify: 多个 `sim/test/test_*.py` 文件

**分类规则**（按文件名模式批量操作）：

| 文件名模式 | 标记 | 理由 |
|-----------|------|------|
| `test_*_random.py` | 已有 marker，不动 | 随机测试已标记 smoke/nightly |
| `test_e2e_*.py` | `nightly`（默认），`test_e2e_long_*` → `long_run` | E2E 测试较重 |
| `test_*_extended.py` | `smoke` | 核心功能扩展测试，执行快 |
| 其余纯单元测试 | `smoke` | 默认归入冒烟 |

使用文件级 `pytestmark = pytest.mark.smoke` 统一标记，个别慢测试函数用函数级 marker 覆盖。

- [ ] **Step 1: 扫描无 marker 的测试文件并分类**

Run: `grep -rL "pytest.mark" sim/test/test_*.py | wc -l`

按上述分类规则将文件分为 smoke / nightly / long_run 三组。

- [ ] **Step 2: 批量为纯单元测试和 extended 文件添加 smoke marker**

对所有无 marker 的非 e2e、非 random 文件添加文件级标记：
```python
import pytest
pytestmark = pytest.mark.smoke
```

- [ ] **Step 3: 为 E2E 测试文件添加 nightly/long_run marker**

对 `test_e2e_*.py` 文件添加文件级 `nightly`，其中 `test_e2e_long_*` 用 `long_run`。

- [ ] **Step 4: Commit marker 批量添加**

```bash
git add sim/test/
git commit -m "feat: 为 sim 测试统一补充 pytest marker 标签"
```

- [ ] **Step 5: 验证 marker 分布合理**

Run: `cd /root/gaojian/working/pllu-chip && unset PYTHONPATH && source compiler/.venv311/bin/activate && python -m pytest sim/test/ -m smoke --co -q | tail -3`
Expected: 大量 tests（核心冒烟，具体数量取决于分类结果）

Run: `python -m pytest sim/test/ -m nightly --co -q | tail -3`
Expected: 包含 E2E 和随机大轮数测试

- [ ] **Step 6: 确保全量测试仍然通过**

Run: `python -m pytest sim/test/ -v --tb=short -q | tail -5`
Expected: 全部通过

---

## Chunk 2: 覆盖率框架增强

### Task 4: 覆盖率数据库——跨运行累计

**Files:**
- Create: `sim/test/coverage_db.py`
- Test: `sim/test/test_regression_infra.py`

- [ ] **Step 1: 编写覆盖率数据库测试**

Create `sim/test/test_regression_infra.py`:

```python
"""回归基础设施自身的测试"""
import json
import pytest
import tempfile
from pathlib import Path

pytestmark = pytest.mark.smoke


class TestCoverageDb:
    """覆盖率数据库测试"""

    def test_save_and_load(self, tmp_path):
        from coverage_db import CoverageDb
        db = CoverageDb(tmp_path / ".coverage_db")
        db.record("isa_opcode", {"NOP", "ADD", "SUB"})
        db.record("mac_mode", {"W4A4"})
        db.save()

        db2 = CoverageDb(tmp_path / ".coverage_db")
        db2.load()
        assert db2.get_hits("isa_opcode") == {"NOP", "ADD", "SUB"}
        assert db2.get_hits("mac_mode") == {"W4A4"}

    def test_merge_across_runs(self, tmp_path):
        from coverage_db import CoverageDb
        db1 = CoverageDb(tmp_path / ".coverage_db")
        db1.record("isa_opcode", {"NOP", "ADD"})
        db1.save()

        db2 = CoverageDb(tmp_path / ".coverage_db")
        db2.load()
        db2.record("isa_opcode", {"SUB", "MUL"})
        db2.save()

        db3 = CoverageDb(tmp_path / ".coverage_db")
        db3.load()
        assert db3.get_hits("isa_opcode") == {"NOP", "ADD", "SUB", "MUL"}

    def test_report_with_targets(self, tmp_path):
        from coverage_db import CoverageDb
        db = CoverageDb(tmp_path / ".coverage_db")
        db.record("isa_opcode", {"NOP", "ADD", "SUB"})
        targets = {"isa_opcode": 42, "mac_mode": 3}
        report = db.report(targets)
        assert report["isa_opcode"]["hits"] == 3
        assert report["isa_opcode"]["target"] == 42
        assert report["isa_opcode"]["pct"] == pytest.approx(3 / 42 * 100, abs=0.1)
        assert report["mac_mode"]["hits"] == 0
        assert report["mac_mode"]["target"] == 3

    def test_empty_db(self, tmp_path):
        from coverage_db import CoverageDb
        db = CoverageDb(tmp_path / ".coverage_db")
        db.load()  # 不崩溃
        assert db.get_hits("anything") == set()
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest sim/test/test_regression_infra.py::TestCoverageDb -v`
Expected: FAIL (ModuleNotFoundError: coverage_db)

- [ ] **Step 3: 实现 CoverageDb**

Create `sim/test/coverage_db.py`:

```python
"""覆盖率数据库：支持跨运行累计、持久化、报告生成"""
import json
from pathlib import Path


class CoverageDb:
    """JSON 持久化的覆盖率数据库"""

    def __init__(self, db_dir: Path):
        self._db_dir = Path(db_dir)
        self._hits: dict[str, set[str]] = {}

    def record(self, group: str, values: set[str]):
        """记录覆盖点命中"""
        self._hits.setdefault(group, set()).update(values)

    def get_hits(self, group: str) -> set[str]:
        """获取某组的命中集合"""
        return set(self._hits.get(group, set()))

    def save(self):
        """持久化到 JSON 文件"""
        self._db_dir.mkdir(parents=True, exist_ok=True)
        data = {g: sorted(v) for g, v in self._hits.items()}
        (self._db_dir / "coverage.json").write_text(
            json.dumps(data, indent=2, ensure_ascii=False)
        )

    def load(self):
        """从 JSON 文件加载，与当前内存数据合并"""
        path = self._db_dir / "coverage.json"
        if not path.exists():
            return
        data = json.loads(path.read_text())
        for group, values in data.items():
            self._hits.setdefault(group, set()).update(values)

    def report(self, targets: dict[str, int]) -> dict[str, dict]:
        """生成覆盖率报告，对照 targets"""
        result = {}
        all_groups = set(self._hits.keys()) | set(targets.keys())
        for group in sorted(all_groups):
            hits = len(self._hits.get(group, set()))
            target = targets.get(group, 0)
            result[group] = {
                "hits": hits,
                "target": target,
                "pct": (hits / target * 100) if target > 0 else 100.0,
                "values": sorted(self._hits.get(group, set())),
            }
        return result
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest sim/test/test_regression_infra.py::TestCoverageDb -v`
Expected: 4 tests PASS

- [ ] **Step 5: Commit**

```bash
git add sim/test/coverage_db.py sim/test/test_regression_infra.py
git commit -m "feat: 覆盖率数据库——支持跨运行累计和持久化"
```

### Task 5: 集成 CoverageDb 到 conftest.py session hook

**Files:**
- Modify: `sim/test/conftest.py:48-61`

- [ ] **Step 1: 读取当前 conftest.py session hook**

Read: `sim/test/conftest.py:48-61`

- [ ] **Step 2: 修改 pytest_sessionfinish 使用 CoverageDb**

将现有 session hook 增强为同时写入 CoverageDb：

```python
def pytest_sessionfinish(session, exitstatus):
    """测试结束后生成覆盖率报告，并持久化到 coverage_db"""
    report = _coverage.report()
    # 原有 JSON 报告保持不变
    ...existing code...

    # 新增：持久化到 CoverageDb
    from coverage_db import CoverageDb
    db = CoverageDb(Path(".coverage_db"))
    db.load()
    for group, data in report.items():
        db.record(group, set(data["hits"]))
    db.save()
```

- [ ] **Step 3: 验证全量测试通过且 .coverage_db 生成**

Run: `python -m pytest sim/test/ -x -q --tb=short | tail -5`
然后: `ls .coverage_db/coverage.json`
Expected: 文件存在

- [ ] **Step 4: 将运行时产物加入 .gitignore**

```bash
cat >> .gitignore << 'EOF'
.coverage_db/
regression_results/
test_coverage_report.json
test_results.xml
test_output.log
EOF
```

- [ ] **Step 5: Commit**

```bash
git add sim/test/conftest.py .gitignore
git commit -m "feat: conftest session hook 集成 CoverageDb 持久化"
```

### Task 6: CoverPoint / CoverCross 功能覆盖建模

**Files:**
- Create: `sim/test/coverage_model.py`
- Test: `sim/test/test_regression_infra.py`（追加测试）

> Spec 要求"定义覆盖点类（CoverPoint / CoverCross），可在测试中采样"。
> 这是 Phase 2 覆盖率驱动随机的前置基础。
> 按模块维度的覆盖率报告留作 Phase 2 改进项。

- [ ] **Step 1: 编写 CoverPoint/CoverCross 测试**

在 `sim/test/test_regression_infra.py` 追加：

```python
class TestCoverageModel:
    """功能覆盖建模测试"""

    def test_coverpoint_basic(self):
        from coverage_model import CoverPoint
        cp = CoverPoint("isa_opcode", bins=["NOP", "ADD", "SUB", "MUL"])
        cp.sample("NOP")
        cp.sample("ADD")
        cp.sample("ADD")  # 重复命中
        assert cp.hits == {"NOP", "ADD"}
        assert cp.coverage_pct == pytest.approx(50.0)

    def test_coverpoint_auto_bins(self):
        from coverage_model import CoverPoint
        cp = CoverPoint("mac_mode", bins=["W4A4", "W4A8", "FP16"])
        cp.sample("W4A4")
        cp.sample("W4A8")
        cp.sample("FP16")
        assert cp.coverage_pct == pytest.approx(100.0)

    def test_coverpoint_invalid_sample_ignored(self):
        from coverage_model import CoverPoint
        cp = CoverPoint("vec_op", bins=["ADD", "SUB"])
        cp.sample("UNKNOWN")  # 不在 bins 中，忽略
        assert cp.hits == set()

    def test_covercross(self):
        from coverage_model import CoverPoint, CoverCross
        cp1 = CoverPoint("dma_dir", bins=["L1_TO_L2", "L2_TO_L1"])
        cp2 = CoverPoint("dma_size", bins=["small", "large"])
        cross = CoverCross("dma_dir_x_size", points=[cp1, cp2])
        cross.sample({"dma_dir": "L1_TO_L2", "dma_size": "small"})
        cross.sample({"dma_dir": "L2_TO_L1", "dma_size": "large"})
        assert cross.hit_count == 2
        assert cross.total_bins == 4  # 2 × 2
        assert cross.coverage_pct == pytest.approx(50.0)

    def test_coverpoint_export_to_collector(self):
        from coverage_model import CoverPoint
        cp = CoverPoint("reduce_op", bins=["SUM", "MAX", "ARGMAX"])
        cp.sample("SUM")
        cp.sample("MAX")
        # 导出到 CoverageCollector 格式
        group, values = cp.export()
        assert group == "reduce_op"
        assert values == {"SUM", "MAX"}
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest sim/test/test_regression_infra.py::TestCoverageModel -v`
Expected: FAIL (ModuleNotFoundError)

- [ ] **Step 3: 实现 CoverPoint 和 CoverCross**

Create `sim/test/coverage_model.py`:

```python
"""功能覆盖建模：CoverPoint（带 bins）+ CoverCross（交叉覆盖）

为 Phase 2 覆盖率驱动随机验证提供基础数据结构。
与现有 CoverageCollector 兼容，通过 export() 桥接。
"""
from itertools import product


class CoverPoint:
    """单维度覆盖点"""

    def __init__(self, name: str, bins: list[str]):
        self.name = name
        self.bins = set(bins)
        self._hits: set[str] = set()

    def sample(self, value: str):
        """采样一个值，只有在 bins 中的值才记录"""
        if value in self.bins:
            self._hits.add(value)

    @property
    def hits(self) -> set[str]:
        return set(self._hits)

    @property
    def coverage_pct(self) -> float:
        if not self.bins:
            return 100.0
        return len(self._hits) / len(self.bins) * 100

    def export(self) -> tuple[str, set[str]]:
        """导出为 (group_name, hit_values)，兼容 CoverageCollector"""
        return self.name, set(self._hits)


class CoverCross:
    """多维度交叉覆盖"""

    def __init__(self, name: str, points: list[CoverPoint]):
        self.name = name
        self._points = points
        self._hits: set[tuple[str, ...]] = set()

    def sample(self, values: dict[str, str]):
        """采样一组值，key 为 CoverPoint 名"""
        combo = []
        for pt in self._points:
            v = values.get(pt.name)
            if v is None or v not in pt.bins:
                return  # 任一维度无效则不记录
            combo.append(v)
        self._hits.add(tuple(combo))

    @property
    def hit_count(self) -> int:
        return len(self._hits)

    @property
    def total_bins(self) -> int:
        result = 1
        for pt in self._points:
            result *= len(pt.bins)
        return result

    @property
    def coverage_pct(self) -> float:
        total = self.total_bins
        if total == 0:
            return 100.0
        return self.hit_count / total * 100
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest sim/test/test_regression_infra.py::TestCoverageModel -v`
Expected: 5 tests PASS

- [ ] **Step 5: Commit**

```bash
git add sim/test/coverage_model.py sim/test/test_regression_infra.py
git commit -m "feat: CoverPoint/CoverCross 功能覆盖建模——Phase 2 覆盖率驱动的前置"
```

### Task 7: 扩展覆盖组——外设寄存器、错误位（原 Task 6）

**Files:**
- Modify: `sim/test/conftest.py:42-46`

- [ ] **Step 1: 读取当前 COVERAGE_TARGETS**

Read: `sim/test/conftest.py:42-46`

- [ ] **Step 2: 扩展 COVERAGE_TARGETS**

```python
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
```

- [ ] **Step 3: 验证测试仍然通过**

Run: `python -m pytest sim/test/ -x -q --tb=short | tail -5`
Expected: 全部通过（新覆盖组还没有测试采样，只是目标定义）

- [ ] **Step 4: Commit**

```bash
git add sim/test/conftest.py
git commit -m "feat: 扩展覆盖目标——MMIO/对齐/循环深度/寄存器/边界值"
```

---

## Chunk 3: 失败自动收集

### Task 8: pytest 失败收集插件

**Files:**
- Create: `sim/test/pytest_failure_collector.py`
- Modify: `sim/test/conftest.py`（注册插件）
- Test: `sim/test/test_regression_infra.py`（新增测试）

- [ ] **Step 1: 编写失败收集插件测试**

在 `sim/test/test_regression_infra.py` 追加：

```python
class TestFailureCollector:
    """失败收集插件测试"""

    def test_collect_failure_info(self, tmp_path):
        from pytest_failure_collector import FailureRecord
        record = FailureRecord(
            nodeid="test_foo.py::test_bar",
            seed=12345,
            error_message="assert 1 == 2",
            traceback="File test_foo.py, line 10\nassert 1 == 2",
            waveform_path="/tmp/sim_build/dump.vcd",
        )
        path = tmp_path / "failures"
        record.save(path)
        saved = json.loads((path / "test_foo_py__test_bar.json").read_text())
        assert saved["seed"] == 12345
        assert saved["nodeid"] == "test_foo.py::test_bar"
        assert "assert 1 == 2" in saved["error_message"]
        assert saved["waveform_path"] == "/tmp/sim_build/dump.vcd"

    def test_failure_record_without_waveform(self, tmp_path):
        from pytest_failure_collector import FailureRecord
        record = FailureRecord(
            nodeid="test_foo.py::test_baz",
            seed=None,
            error_message="timeout",
            traceback="...",
        )
        path = tmp_path / "failures"
        record.save(path)
        saved = json.loads((path / "test_foo_py__test_baz.json").read_text())
        assert saved["waveform_path"] is None

    def test_sanitize_nodeid_for_filename(self):
        from pytest_failure_collector import sanitize_nodeid
        assert sanitize_nodeid("test_foo.py::TestClass::test_bar[param]") == \
            "test_foo_py__TestClass__test_bar_param_"
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest sim/test/test_regression_infra.py::TestFailureCollector -v`
Expected: FAIL (ModuleNotFoundError)

- [ ] **Step 3: 实现失败收集插件**

Create `sim/test/pytest_failure_collector.py`:

```python
"""pytest 插件：失败用例自动收集日志、种子、堆栈到 regression_results/"""
import json
import re
from dataclasses import dataclass, asdict
from pathlib import Path
from datetime import datetime


def sanitize_nodeid(nodeid: str) -> str:
    """将 nodeid 转为安全文件名"""
    return re.sub(r"[^\w]", "_", nodeid)


@dataclass
class FailureRecord:
    """失败记录"""
    nodeid: str
    seed: int | None
    error_message: str
    traceback: str
    waveform_path: str | None = None
    timestamp: str = ""

    def __post_init__(self):
        if not self.timestamp:
            self.timestamp = datetime.now().isoformat()

    def save(self, output_dir: Path):
        output_dir.mkdir(parents=True, exist_ok=True)
        filename = sanitize_nodeid(self.nodeid) + ".json"
        (output_dir / filename).write_text(
            json.dumps(asdict(self), indent=2, ensure_ascii=False)
        )


class FailureCollectorPlugin:
    """pytest 插件：收集失败信息"""

    def __init__(self, output_dir: Path):
        self._output_dir = output_dir
        self._failures: list[FailureRecord] = []

    def pytest_runtest_makereport(self, item, call):
        """在测试失败时收集信息"""
        if call.when == "call" and call.excinfo is not None:
            seed = None
            for name, value in item.user_properties:
                if name == "seed":
                    seed = value
                    break
            # 尝试从 user_properties 提取波形路径（cocotb 测试可设置）
            waveform = None
            for name, value in item.user_properties:
                if name == "waveform_path":
                    waveform = value
                    break
            record = FailureRecord(
                nodeid=item.nodeid,
                seed=seed,
                error_message=str(call.excinfo.value),
                traceback=str(call.excinfo.getrepr()),
                waveform_path=waveform,
            )
            record.save(self._output_dir)
            self._failures.append(record)

    def pytest_sessionfinish(self, session, exitstatus):
        """生成失败汇总"""
        if not self._failures:
            return
        summary = {
            "total_failures": len(self._failures),
            "failures": [
                {"nodeid": f.nodeid, "seed": f.seed, "error": f.error_message}
                for f in self._failures
            ],
        }
        self._output_dir.mkdir(parents=True, exist_ok=True)
        (self._output_dir / "summary.json").write_text(
            json.dumps(summary, indent=2, ensure_ascii=False)
        )
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest sim/test/test_regression_infra.py::TestFailureCollector -v`
Expected: 2 tests PASS

- [ ] **Step 5: 在 conftest.py 注册插件**

在 `sim/test/conftest.py` 顶部添加：

```python
from pathlib import Path
from pytest_failure_collector import FailureCollectorPlugin

def pytest_configure(config):
    """注册失败收集插件"""
    output_dir = Path("regression_results") / "failures"
    config.pluginmanager.register(FailureCollectorPlugin(output_dir), "failure_collector")
```

- [ ] **Step 6: 验证全量测试通过**

Run: `python -m pytest sim/test/ -x -q --tb=short | tail -5`
Expected: 全部通过

- [ ] **Step 7: Commit**

```bash
git add sim/test/pytest_failure_collector.py sim/test/conftest.py sim/test/test_regression_infra.py
git commit -m "feat: pytest 失败收集插件——自动保存种子/堆栈/波形路径/日志"
```

---

## Chunk 4: 统一回归入口

### Task 9: run_regression.py 核心框架

**Files:**
- Create: `scripts/run_regression.py`
- Test: `sim/test/test_regression_infra.py`（新增测试）

- [ ] **Step 1: 编写回归脚本参数解析测试**

在 `sim/test/test_regression_infra.py` 追加：

```python
class TestRegressionRunner:
    """回归入口脚本测试"""

    def test_level_to_markers(self):
        # 将脚本的 level_to_markers 函数作为独立可测试单元
        import importlib.util
        spec = importlib.util.spec_from_file_location(
            "run_regression", "scripts/run_regression.py"
        )
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)

        assert mod.level_to_pytest_args("smoke") == ["-m", "smoke"]
        assert mod.level_to_pytest_args("nightly") == ["-m", "smoke or nightly"]
        assert mod.level_to_pytest_args("long_run") == ["-m", "smoke or nightly or long_run"]
        assert mod.level_to_pytest_args("pre_release") == []  # 全量运行，无 marker 过滤

    def test_level_includes_correct_suites(self):
        import importlib.util
        spec = importlib.util.spec_from_file_location(
            "run_regression", "scripts/run_regression.py"
        )
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)

        suites = mod.level_to_suites("smoke")
        assert "sim" in suites
        assert "compiler" in suites
        assert "cocotb" not in suites  # smoke 不跑 cocotb

        suites = mod.level_to_suites("nightly")
        assert "cocotb" in suites  # nightly 含 cocotb

        suites = mod.level_to_suites("pre_release")
        assert "cocotb" in suites
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest sim/test/test_regression_infra.py::TestRegressionRunner -v`
Expected: FAIL

- [ ] **Step 3: 实现 run_regression.py**

Create `scripts/run_regression.py`:

```python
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

    return {
        "suite": suite,
        "returncode": result.returncode,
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
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest sim/test/test_regression_infra.py::TestRegressionRunner -v`
Expected: 2 tests PASS

- [ ] **Step 5: 快速冒烟测试回归脚本本身**

Run: `python scripts/run_regression.py --level smoke 2>&1 | tail -10`
Expected: sim 和 compiler 套件各运行一次 smoke，输出汇总

- [ ] **Step 6: Commit**

```bash
git add scripts/run_regression.py sim/test/test_regression_infra.py
git commit -m "feat: 统一回归入口 run_regression.py — 4 级回归 + sim/compiler/cocotb 整合"
```

---

## Chunk 5: RTL 代码覆盖率收集

### Task 10: Verilator --coverage 集成

**Files:**
- Modify: `test/cocotb_tests/Makefile`
- Create: `scripts/collect_verilator_coverage.py`

- [ ] **Step 1: 读取当前 cocotb Makefile**

Read: `test/cocotb_tests/Makefile`

- [ ] **Step 2: 在 Makefile 中添加覆盖率编译选项**

在 Verilator 编译参数中添加条件覆盖率开关：

```makefile
# 覆盖率收集（通过 COVERAGE=1 启用）
ifdef COVERAGE
EXTRA_ARGS += --coverage
endif
```

这样 `make SIM=verilator COVERAGE=1` 时启用覆盖率，默认不启用（不影响性能）。

- [ ] **Step 3: 编写覆盖率收集脚本**

Create `scripts/collect_verilator_coverage.py`:

```python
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
```

- [ ] **Step 4: 验证脚本可运行（无 .dat 时 graceful 退出）**

Run: `python scripts/collect_verilator_coverage.py --search-dir /tmp`
Expected: "未找到 coverage.dat 文件"，退出码 1

- [ ] **Step 5: Commit**

```bash
git add test/cocotb_tests/Makefile scripts/collect_verilator_coverage.py
git commit -m "feat: Verilator RTL 代码覆盖率收集——Makefile 开关 + 合并脚本"
```

### Task 11: 在 run_regression.py 中集成 RTL 覆盖率

**Files:**
- Modify: `scripts/run_regression.py`

- [ ] **Step 1: 在 run_regression.py 添加覆盖率收集步骤**

在 `main()` 函数的 cocotb 运行之后，pre_release 级别自动收集覆盖率：

```python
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
```

- [ ] **Step 2: 验证 run_regression.py 仍然正常工作**

Run: `python scripts/run_regression.py --level smoke 2>&1 | tail -5`
Expected: 正常运行，无报错

- [ ] **Step 3: Commit**

```bash
git add scripts/run_regression.py
git commit -m "feat: run_regression.py 集成 RTL 覆盖率收集"
```

---

## Chunk 6: 最终集成验证

### Task 12: 端到端验证所有基础设施

- [ ] **Step 1: 运行 smoke 级别回归**

Run: `python scripts/run_regression.py --level smoke`
Expected: sim + compiler PASS，输出汇总 JSON

- [ ] **Step 2: 验证失败收集可工作**

手动创建一个必定失败的测试，运行后检查 `regression_results/failures/` 目录有记录，然后删除该测试。

- [ ] **Step 3: 验证覆盖率累计**

Run: `python -m pytest sim/test/ -m smoke -q` 两次
检查 `.coverage_db/coverage.json` 数据在两次运行后合并。

- [ ] **Step 4: 验证全量测试无回退**

Run: `python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q | tail -5`
Expected: 2855+ tests PASS（新增 test_regression_infra 会增加约 6-8 个）

- [ ] **Step 5: 更新 PROGRESS.md**

在 PROGRESS.md 的"下一步"之前添加 Phase 1 完成状态。

- [ ] **Step 6: 最终 Commit**

```bash
git add PROGRESS.md
git commit -m "chore: 更新 PROGRESS.md — Phase 1 回归基础设施 + 覆盖率框架完成"
```
