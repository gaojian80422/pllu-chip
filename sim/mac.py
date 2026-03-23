"""PLLU-T1 MAC Array仿真: 8×8 weight-stationary脉动阵列

hardware_spec.md §4.1:
- 8×8 PE阵列, 每PE含乘法器+累加器
- W4A4: INT4×INT4→INT32累加, 权重和激活各打包在128-bit中
- W4A8: INT4×INT8→INT32累加
- FP16: FP16×FP16→FP16累加
- dequant: 8×(INT32 × FP16_scale → FP16)
- K维迭代: 每次读8个权重列和8个激活元素

数据布局(128-bit = 16 bytes):
  W4A4 权重: 8行×8列 INT4 = 32 bytes → 2个128-bit读(每行16B包含2块)
    实际: 每块(K=1): 权重 8×8 INT4 = 32B = 2×16B
    激活: 8 INT4 = 4B (打包在16B中)
  W4A8 权重: 同W4A4, 激活: 8 INT8 = 8B
  FP16: 权重 8×8 FP16 = 128B = 8×16B, 激活 8 FP16 = 16B = 1×16B
"""
import numpy as np
from enum import IntEnum


class MacMode(IntEnum):
    W4A4 = 0
    W4A8 = 1
    FP16 = 2


class MacArray:
    """8×8 MAC脉动阵列功能仿真

    功能仿真器不模拟时序/流水线, 直接完成矩阵乘。
    输出: 8个结果值(对应8行), 每行是8个乘积之和。
    """

    ROWS = 8
    COLS = 8

    def __init__(self):
        self.mode = MacMode.W4A4
        self.accum_mode = False   # False=清零, True=续累加
        self.output_dequant = False  # False=RAW INT32, True=DEQUANT FP16
        self.accum = np.zeros(self.ROWS, dtype=np.int32)  # INT32累加器
        self.accum_fp16 = np.zeros(self.ROWS, dtype=np.float16)  # FP16累加器
        self.scales = np.zeros(self.ROWS, dtype=np.float16)  # dequant scale

    def configure(self, imm: int):
        """MAC_CONFIG: 设置精度/累加/输出模式"""
        self.mode = MacMode(imm & 0x3)
        self.accum_mode = bool((imm >> 2) & 0x1)
        self.output_dequant = bool((imm >> 4) & 0x1)

    def set_scales(self, scales: np.ndarray):
        """MAC_SET_SCALE: 加载8×FP16 dequant scale"""
        self.scales[:] = scales[:self.ROWS].astype(np.float16)

    def compute(self, weights: np.ndarray, activations: np.ndarray,
                k_count: int) -> np.ndarray:
        """执行MAC运算

        Args:
            weights: 权重数据, 形状取决于模式和k_count
            activations: 激活数据, 形状取决于模式和k_count
            k_count: K维迭代次数

        Returns:
            8个输出值, INT32(raw)或FP16(dequant)
        """
        if not self.accum_mode:
            self.accum[:] = 0
            self.accum_fp16[:] = 0.0

        if self.mode == MacMode.FP16:
            return self._compute_fp16(weights, activations, k_count)
        else:
            return self._compute_int(weights, activations, k_count)

    def _compute_int(self, weights: np.ndarray, activations: np.ndarray,
                     k_count: int) -> np.ndarray:
        """W4A4 / W4A8 整数MAC

        每次K迭代: 8×8权重矩阵 × 8×1激活向量 → 8×1累加
        weights: (k_count, 8, 8) int8 (INT4范围 -8~7)
        activations: (k_count, 8) int8 (W4A4: INT4 -8~7, W4A8: INT8 -128~127)
        """
        for k in range(k_count):
            w = weights[k].astype(np.int32)  # (8, 8)
            a = activations[k].astype(np.int32)  # (8,)
            self.accum += w @ a  # (8,) += (8,8) @ (8,)

        if self.output_dequant:
            # INT32 × FP16 scale → FP16
            result = (self.accum.astype(np.float32) *
                      self.scales.astype(np.float32))
            return result.astype(np.float16)
        else:
            return self.accum.copy()

    def _compute_fp16(self, weights: np.ndarray, activations: np.ndarray,
                      k_count: int) -> np.ndarray:
        """FP16 MAC

        weights: (k_count, 8, 8) float16
        activations: (k_count, 8) float16

        使用批量矩阵乘 (float32 累加后截断为 FP16) 加速大 k_count 计算。
        对于小 k_count 使用逐步模式保持硬件精度一致性。
        """
        if k_count > 16:
            # 大 k_count: 批量计算 (性能优先)
            # weights: (k, 8, 8), activations: (k, 8)
            # result[i] = sum_k(sum_j(w[k,i,j] * a[k,j]))
            w = weights.astype(np.float32).reshape(k_count, 8, 8)
            a = activations.astype(np.float32).reshape(k_count, 8, 1)
            # (k, 8, 8) @ (k, 8, 1) -> (k, 8, 1) -> sum over k -> (8,)
            partial = np.matmul(w, a).reshape(k_count, 8).sum(axis=0)
            self.accum_fp16 = (self.accum_fp16.astype(np.float32) + partial).astype(np.float16)
        else:
            # 小 k_count: 逐步计算, 保持 FP16 截断精度
            for k in range(k_count):
                w = weights[k].astype(np.float16)  # (8, 8)
                a = activations[k].astype(np.float16)  # (8,)
                for j in range(w.shape[1]):
                    prod = (w[:, j].astype(np.float16) * np.float16(a[j])).astype(np.float16)
                    self.accum_fp16 = (self.accum_fp16 + prod).astype(np.float16)

        return self.accum_fp16.copy()
