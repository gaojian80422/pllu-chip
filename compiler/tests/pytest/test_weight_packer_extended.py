"""权重打包器扩展测试

覆盖多种形状、精度模式、边界条件：
  - FP16 不同形状打包
  - INT4 大矩阵打包
  - 量化精度验证（cosine similarity）
  - 边界条件（单元素、大矩阵、奇数维度）
  - per-channel 量化
"""
import numpy as np
import pytest

from pllu_compiler.backend.weight_packer import pack_weights, unpack_int4


# ============================================================
# 工具函数
# ============================================================

def _cosine_similarity(a: np.ndarray, b: np.ndarray) -> float:
    a = a.flatten().astype(np.float32)
    b = b.flatten().astype(np.float32)
    denom = np.linalg.norm(a) * np.linalg.norm(b)
    if denom == 0.0:
        return 1.0
    return float(np.dot(a, b) / denom)


# ============================================================
# TestFP16Extended: FP16 打包
# ============================================================

class TestFP16Extended:

    def test_fp16_1d_array(self):
        """1D 向量 FP16 打包"""
        w = np.array([1.0, 2.0, 3.0, 4.0], dtype=np.float32)
        data, scales = pack_weights(w, quant_type=2)
        assert len(data) == w.size * 2
        assert len(scales) == 0

    def test_fp16_large_matrix(self):
        """大矩阵 FP16 打包"""
        rng = np.random.default_rng(42)
        w = rng.standard_normal((256, 512)).astype(np.float32)
        data, scales = pack_weights(w, quant_type=2)
        assert len(data) == 256 * 512 * 2
        restored = data.view(np.float16).reshape(w.shape)
        assert _cosine_similarity(w, restored.astype(np.float32)) > 0.999

    def test_fp16_single_element(self):
        """单元素 FP16 打包"""
        w = np.array([[3.14]], dtype=np.float32)
        data, scales = pack_weights(w, quant_type=2)
        assert len(data) == 2
        restored = data.view(np.float16)
        assert abs(float(restored[0]) - 3.14) < 0.01

    def test_fp16_zeros(self):
        """全零矩阵 FP16 打包"""
        w = np.zeros((4, 8), dtype=np.float32)
        data, scales = pack_weights(w, quant_type=2)
        restored = data.view(np.float16).reshape(w.shape)
        np.testing.assert_array_equal(restored, np.zeros_like(restored))


# ============================================================
# TestINT4Extended: INT4 打包
# ============================================================

class TestINT4Extended:

    def test_int4_square_matrix(self):
        """方阵 INT4 打包字节数正确"""
        rng = np.random.default_rng(0)
        w = rng.uniform(-1.0, 1.0, (8, 8)).astype(np.float32)
        data, scales = pack_weights(w, quant_type=0, scale_type=0)
        expected = (64 + 1) // 2
        assert len(data) == expected

    def test_int4_odd_elements(self):
        """奇数元素 INT4 打包（需 padding）"""
        rng = np.random.default_rng(0)
        w = rng.uniform(-1.0, 1.0, (3, 3)).astype(np.float32)
        data, scales = pack_weights(w, quant_type=0, scale_type=0)
        n_elem = 9
        expected = (n_elem + 1) // 2
        assert len(data) == expected

    def test_int4_large_matrix(self):
        """大矩阵 INT4 打包"""
        rng = np.random.default_rng(42)
        w = rng.uniform(-1.0, 1.0, (64, 128)).astype(np.float32)
        data, scales = pack_weights(w, quant_type=0, scale_type=0)
        n_elem = 64 * 128
        expected = (n_elem + 1) // 2
        assert len(data) == expected

    def test_int4_per_channel_scales(self):
        """per-channel 量化有正确数量的 scales"""
        rng = np.random.default_rng(0)
        w = rng.uniform(-1.0, 1.0, (8, 16)).astype(np.float32)
        data, scales = pack_weights(w, quant_type=1, scale_type=1)
        # per-channel: 每行一个 scale
        assert len(scales) == 8


# ============================================================
# TestRoundtrip: 量化精度
# ============================================================

class TestRoundtrip:

    @pytest.mark.parametrize("quant_type,desc", [
        (0, "W4A4"),
        (1, "W4A8"),
    ])
    def test_int4_roundtrip_cosine(self, quant_type, desc):
        """INT4 量化→解量化 cosine > 0.9"""
        rng = np.random.default_rng(42)
        w = rng.uniform(-1.0, 1.0, (16, 32)).astype(np.float32)
        data, scales = pack_weights(w, quant_type=quant_type, scale_type=0)
        unpacked = unpack_int4(data, scales, w.shape, scale_type=0)
        sim = _cosine_similarity(w, unpacked)
        assert sim > 0.9, f"{desc}: cosine={sim:.4f} < 0.9"

    def test_fp16_roundtrip_exact(self):
        """FP16 打包→还原应精确一致（FP16 精度内）"""
        w = np.array([1.0, 0.5, -0.25, 3.14], dtype=np.float32)
        data, _ = pack_weights(w, quant_type=2)
        restored = data.view(np.float16)
        expected = w.astype(np.float16)
        np.testing.assert_array_equal(restored, expected)

    def test_int4_preserves_sign(self):
        """INT4 量化保持符号（正/负值解量化后符号一致）"""
        w = np.array([[1.0, -1.0, 0.5, -0.5]], dtype=np.float32)
        data, scales = pack_weights(w, quant_type=0, scale_type=0)
        unpacked = unpack_int4(data, scales, w.shape, scale_type=0)
        # 正值→正值，负值→负值
        assert unpacked[0, 0] > 0
        assert unpacked[0, 1] < 0
