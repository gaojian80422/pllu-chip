"""PLLU-T1 LUT单元仿真: 256条目查找表 + 线性插值 + 范围配置

hardware_spec.md §4.1b LUT Unit (R9变更):
- SET_LUT数据格式: range_min(4B FP32) + range_max(4B FP32) + N个FP16条目
- 查表: normalized = clamp((input - range_min) * inv_range, 0, 1)
        index = normalized * (N-1)
        output = lerp(table[floor(index)], table[ceil(index)], frac(index))
- inv_range = 1/(range_max - range_min), 硬件在SET_LUT时预计算
"""
import numpy as np


class LutUnit:
    """256条目LUT + 范围配置 + 线性插值"""

    TABLE_SIZE = 256

    def __init__(self):
        self.table = np.zeros(self.TABLE_SIZE, dtype=np.float16)
        self.range_min = np.float32(-8.0)
        self.range_max = np.float32(8.0)
        self.inv_range = np.float32(1.0 / 16.0)  # 预计算

    def load_table(self, values: np.ndarray, input_min: float = -8.0,
                   input_max: float = 8.0):
        """加载查找表 + 范围配置

        对应SET_LUT指令: 从数据头部读range, 然后读条目, 预计算inv_range
        """
        n = min(len(values), self.TABLE_SIZE)
        self.table[:n] = np.asarray(values[:n], dtype=np.float16)
        self.range_min = np.float32(input_min)
        self.range_max = np.float32(input_max)
        # 预计算inv_range (硬件在SET_LUT时做)
        self.inv_range = np.float32(1.0 / (float(input_max) - float(input_min)))

    def lookup(self, inputs: np.ndarray, output_fp32: bool = False) -> np.ndarray:
        """查表 + 线性插值 (FP32 内部精度)

        normalized = clamp((input - range_min) * inv_range, 0, 1)
        index = normalized * (TABLE_SIZE - 1)
        output = lerp(table[floor], table[ceil], frac)

        Args:
            inputs: FP16 或 FP32 输入
            output_fp32: True=返回 FP32 (不截断), False=返回 FP16
        """
        x = np.asarray(inputs, dtype=np.float32)
        r_min = float(self.range_min)

        # 归一化到[0, 1]
        normalized = (x - r_min) * float(self.inv_range)
        normalized = np.clip(normalized, 0.0, 1.0)

        # 映射到[0, TABLE_SIZE-1]
        mapped = normalized * (self.TABLE_SIZE - 1)

        idx = np.floor(mapped).astype(np.int32)
        frac = mapped - idx.astype(np.float32)

        idx = np.clip(idx, 0, self.TABLE_SIZE - 2)

        t = self.table.astype(np.float32)
        result = t[idx] * (1.0 - frac) + t[idx + 1] * frac
        if output_fp32:
            return result
        clamped = np.where(np.isfinite(result), np.clip(result, -65504.0, 65504.0), result)
        return clamped.astype(np.float16)


# === 预置表生成函数 ===

def make_gelu_table(n: int = 256, x_min: float = -8.0,
                    x_max: float = 8.0) -> tuple:
    """GELU: range [-8, 8]"""
    from scipy.special import erf  # type: ignore
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = 0.5 * x * (1.0 + erf(x / np.sqrt(2.0)))
    return y.astype(np.float16), x_min, x_max


def make_gelu_gate_table(n: int = 256, x_min: float = -8.0,
                         x_max: float = 8.0) -> tuple:
    """GELU gate: g(x) = 0.5 * (1 + erf(x/sqrt(2))), 值域 [0, 1]。

    用于 GELU(x) = x * g(x) 的 LUT+MUL 策略，类比 SiLU 用 sigmoid LUT。
    避免直接存 GELU 值导致大 |x| 时 FP16 溢出。
    """
    from scipy.special import erf  # type: ignore
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = 0.5 * (1.0 + erf(x / np.sqrt(2.0)))
    return y.astype(np.float16), x_min, x_max


def make_silu_table(n: int = 256, x_min: float = -12.0,
                    x_max: float = 12.0) -> tuple:
    """SiLU(Swish): range [-12, 12] (R9扩展范围)"""
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = x / (1.0 + np.exp(-x))
    return y.astype(np.float16), x_min, x_max


def make_sigmoid_table(n: int = 256, x_min: float = -12.0,
                       x_max: float = 12.0) -> tuple:
    """Sigmoid: range [-12, 12] (R9扩展范围)"""
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = 1.0 / (1.0 + np.exp(-x))
    return y.astype(np.float16), x_min, x_max


def make_exp_table(n: int = 256, x_min: float = -17.0,
                   x_max: float = 11.0) -> tuple:
    """Exp: range [-17, 11] (FP16不溢出范围)"""
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = np.exp(x)
    # FP16 max ≈ 65504, exp(11) ≈ 59874
    y = np.clip(y, 0, 65504)
    return y.astype(np.float16), x_min, x_max


def make_tanh_table(n: int = 256, x_min: float = -4.0,
                    x_max: float = 4.0) -> tuple:
    """Tanh: range [-4, 4]"""
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = np.tanh(x)
    return y.astype(np.float16), x_min, x_max


def make_reciprocal_table(n: int = 256, x_min: float = 0.001,
                          x_max: float = 1000.0) -> tuple:
    """Reciprocal(1/x): range [log10(0.001), log10(1000)] = [-3, 3]

    对数间距: 实际使用log10(x)作为LUT输入, 输出1/x。
    调用时需先对输入取log10, 查表后得到reciprocal值。
    LUT范围设为[-3, 3]对应x∈[0.001, 1000]。
    """
    log_min, log_max = np.log10(x_min), np.log10(x_max)
    log_x = np.linspace(log_min, log_max, n, dtype=np.float64)
    x = 10.0 ** log_x
    y = 1.0 / x
    return y.astype(np.float16), log_min, log_max
