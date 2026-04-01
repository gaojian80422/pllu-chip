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
                return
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
