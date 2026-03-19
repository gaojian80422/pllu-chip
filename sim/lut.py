"""PLLU-T1 LUT单元仿真: 256条目查找表 + 线性插值

hardware_spec.md §4.1 LUT_EXEC:
- 256条目, 每条目FP16值
- 输入FP16 → 查表 + 线性插值 → 输出FP16
- 用于非线性激活函数: GELU, SiLU, Sigmoid等

插值方法:
  输入x映射到[0, 255]范围(通过input_min/input_max线性映射)
  idx = floor(mapped), frac = mapped - idx
  result = table[idx] * (1-frac) + table[idx+1] * frac
"""
import numpy as np


class LutUnit:
    """256条目LUT + 线性插值"""

    TABLE_SIZE = 256

    def __init__(self):
        self.table = np.zeros(self.TABLE_SIZE, dtype=np.float16)
        self.input_min = np.float16(-8.0)  # 输入映射范围下界
        self.input_max = np.float16(8.0)   # 输入映射范围上界

    def load_table(self, values: np.ndarray, input_min: float = -8.0,
                   input_max: float = 8.0):
        """加载查找表

        Args:
            values: 256个FP16值
            input_min: 输入映射下界
            input_max: 输入映射上界
        """
        n = min(len(values), self.TABLE_SIZE)
        self.table[:n] = np.asarray(values[:n], dtype=np.float16)
        self.input_min = np.float16(input_min)
        self.input_max = np.float16(input_max)

    def lookup(self, inputs: np.ndarray) -> np.ndarray:
        """查表 + 线性插值

        Args:
            inputs: FP16输入数组
        Returns:
            FP16输出数组, 与inputs等长
        """
        x = np.asarray(inputs, dtype=np.float32)  # 用float32做插值运算避免精度损失
        x_min = float(self.input_min)
        x_max = float(self.input_max)

        # 映射到[0, TABLE_SIZE-1]
        mapped = (x - x_min) / (x_max - x_min) * (self.TABLE_SIZE - 1)
        mapped = np.clip(mapped, 0, self.TABLE_SIZE - 1)

        idx = np.floor(mapped).astype(np.int32)
        frac = mapped - idx.astype(np.float32)

        # 边界: idx不超过TABLE_SIZE-2以保证idx+1有效
        idx = np.clip(idx, 0, self.TABLE_SIZE - 2)

        t = self.table.astype(np.float32)
        result = t[idx] * (1.0 - frac) + t[idx + 1] * frac
        return result.astype(np.float16)


def make_gelu_table(n: int = 256, x_min: float = -8.0,
                    x_max: float = 8.0) -> tuple:
    """生成GELU查找表"""
    from scipy.special import erf  # type: ignore
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = 0.5 * x * (1.0 + erf(x / np.sqrt(2.0)))
    return y.astype(np.float16), x_min, x_max


def make_silu_table(n: int = 256, x_min: float = -8.0,
                    x_max: float = 8.0) -> tuple:
    """生成SiLU(Swish)查找表"""
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = x / (1.0 + np.exp(-x))
    return y.astype(np.float16), x_min, x_max


def make_sigmoid_table(n: int = 256, x_min: float = -8.0,
                       x_max: float = 8.0) -> tuple:
    """生成Sigmoid查找表"""
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = 1.0 / (1.0 + np.exp(-x))
    return y.astype(np.float16), x_min, x_max
