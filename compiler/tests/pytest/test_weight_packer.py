"""权重打包器测试

覆盖：
  - test_fp16_passthrough : FP16 直通，字节数 = elements × 2
  - test_int4_packing     : 已知 INT4 值打包后字节数正确
  - test_int4_roundtrip   : 随机权重 INT4 量化→解量化，cosine > 0.9
"""

import numpy as np
import pytest

from pllu_compiler.backend.weight_packer import pack_weights, unpack_int4


# ------------------------------------------------------------------ #
# 辅助函数                                                             #
# ------------------------------------------------------------------ #

def _cosine_similarity(a: np.ndarray, b: np.ndarray) -> float:
    """计算两个向量的余弦相似度"""
    a = a.flatten().astype(np.float32)
    b = b.flatten().astype(np.float32)
    denom = (np.linalg.norm(a) * np.linalg.norm(b))
    if denom == 0.0:
        return 1.0
    return float(np.dot(a, b) / denom)


# ------------------------------------------------------------------ #
# 测试 1: FP16 直通打包                                                #
# ------------------------------------------------------------------ #

def test_fp16_passthrough():
    """FP16 权重直接打包，字节数 = elements × 2，scales 为空"""
    rng = np.random.default_rng(42)
    w = rng.standard_normal((4, 8)).astype(np.float32)

    data, scales = pack_weights(w, quant_type=2)

    expected_bytes = w.size * 2  # float16 = 2 字节/元素
    assert data.dtype == np.uint8, "data 应为 uint8"
    assert len(data) == expected_bytes, (
        f"期望字节数 {expected_bytes}，实际 {len(data)}"
    )
    assert len(scales) == 0, "FP16 模式 scales 应为空数组"

    # 验证内容可还原（view 逆操作）
    restored = data.view(np.float16).reshape(w.shape)
    np.testing.assert_array_equal(
        restored, w.astype(np.float16),
        err_msg="FP16 直通打包内容不一致"
    )


# ------------------------------------------------------------------ #
# 测试 2: INT4 打包字节数正确                                           #
# ------------------------------------------------------------------ #

@pytest.mark.parametrize("shape,quant_type", [
    ((4, 4),  0),   # W4A4，偶数元素
    ((3, 5),  1),   # W4A8，奇数元素（15个），应填充到 16/2=8 字节
    ((8, 16), 0),   # W4A4，per-tensor
])
def test_int4_packing(shape, quant_type):
    """INT4 打包后字节数 = ceil(elements / 2)"""
    rng = np.random.default_rng(0)
    w = rng.uniform(-1.0, 1.0, shape).astype(np.float32)

    data, scales = pack_weights(w, quant_type=quant_type, scale_type=0)

    n_elem = int(np.prod(shape))
    expected_bytes = (n_elem + 1) // 2  # ceil(N/2)

    assert data.dtype == np.uint8, "data 应为 uint8"
    assert len(data) == expected_bytes, (
        f"shape={shape}: 期望字节数 {expected_bytes}，实际 {len(data)}"
    )
    # per-tensor 应有 1 个 scale
    assert len(scales) == 1, f"per-tensor 应有 1 个 scale，实际 {len(scales)}"
    assert scales.dtype == np.float16, "scales 应为 float16"


# ------------------------------------------------------------------ #
# 测试 3: INT4 量化→解量化 roundtrip，cosine > 0.9                    #
# ------------------------------------------------------------------ #

@pytest.mark.parametrize("scale_type,desc", [
    (0, "per-tensor"),
    (1, "per-channel"),
])
def test_int4_roundtrip(scale_type: int, desc: str):
    """随机权重 INT4 量化后解量化，余弦相似度 > 0.9"""
    rng = np.random.default_rng(123)
    shape = (8, 32)
    w = rng.standard_normal(shape).astype(np.float32)

    # 打包
    data, scales = pack_weights(w, quant_type=0, scale_type=scale_type)
    # 解包
    w_rec = unpack_int4(data, scales, shape, scale_type)

    assert w_rec.shape == shape, f"解量化后形状 {w_rec.shape} ≠ 原始 {shape}"
    assert w_rec.dtype == np.float16, "解量化结果应为 float16"

    cos = _cosine_similarity(w, w_rec)
    assert cos > 0.9, (
        f"[{desc}] INT4 roundtrip 余弦相似度 {cos:.4f} < 0.9"
    )
