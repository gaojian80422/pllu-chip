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
        group, values = cp.export()
        assert group == "reduce_op"
        assert values == {"SUM", "MAX"}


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


class TestRegressionRunner:
    """回归入口脚本测试"""

    def test_level_to_markers(self):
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
        assert "cocotb" not in suites

        suites = mod.level_to_suites("nightly")
        assert "cocotb" in suites

        suites = mod.level_to_suites("pre_release")
        assert "cocotb" in suites
