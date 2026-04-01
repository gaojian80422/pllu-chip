"""共享测试工具函数

cosine_similarity / numpy_layernorm / numpy_silu / softmax_fp32
各测试文件统一从此处导入, 避免重复定义。
"""
import numpy as np

import pytest
pytestmark = pytest.mark.smoke


def cosine_similarity(a, b):
    """余弦相似度"""
    a, b = a.flatten().astype(float), b.flatten().astype(float)
    return float(np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-10))


def numpy_layernorm(x, gamma, beta, eps=1e-5):
    """NumPy 参考 LayerNorm (FP32 精度计算)"""
    x32 = x.astype(np.float32)
    mean = np.mean(x32)
    var = np.var(x32)
    normed = (x32 - mean) / np.sqrt(var + eps)
    return (normed * gamma.astype(np.float32) + beta.astype(np.float32)).astype(np.float16)


def numpy_silu(x):
    """SiLU 参考实现"""
    x32 = x.astype(np.float32)
    return (x32 / (1.0 + np.exp(-x32))).astype(np.float16)


def softmax_fp32(x):
    """数值稳定 softmax (FP32)"""
    x = x.astype(np.float32)
    x -= np.max(x)
    e = np.exp(x)
    return e / np.sum(e)
