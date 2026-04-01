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
