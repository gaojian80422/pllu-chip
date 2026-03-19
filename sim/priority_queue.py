"""PLLU-T1 优先队列仿真: top-k (k≤8)

hardware_spec.md:
- PQ_RESET: 设定k值(1-8), 清空队列
- PQ_PUSH: 推入(value, index)对
- PQ_POP: 弹出当前最大值

内部维护一个大小为k的最小堆, 保留最大的k个元素。
弹出时按从大到小顺序输出。
"""
import heapq
import numpy as np


class PriorityQueue:
    """硬件top-k优先队列"""

    def __init__(self, k: int = 8):
        self.k = k
        self._heap: list[tuple[float, int]] = []  # min-heap of (value, index)

    def reset(self, k: int):
        """PQ_RESET: 重置队列"""
        self.k = k
        self._heap.clear()

    def push(self, value: float, index: int):
        """PQ_PUSH: 推入元素, 保留top-k最大值"""
        val = float(value)
        if len(self._heap) < self.k:
            heapq.heappush(self._heap, (val, index))
        elif val > self._heap[0][0]:
            heapq.heapreplace(self._heap, (val, index))

    def pop(self) -> tuple[float, int]:
        """PQ_POP: 弹出当前最大值"""
        if not self._heap:
            return (0.0, 0)
        # 找到最大值(堆中最大的)
        max_idx = max(range(len(self._heap)), key=lambda i: self._heap[i][0])
        val, idx = self._heap[max_idx]
        # 移除: 交换到末尾后pop
        self._heap[max_idx] = self._heap[-1]
        self._heap.pop()
        if max_idx < len(self._heap):
            heapq.heapify(self._heap)
        return (np.float16(val), idx)

    def __len__(self):
        return len(self._heap)
