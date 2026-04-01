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
