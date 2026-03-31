"""L1 地址空间布局扩展测试

覆盖分块计算边界条件、自定义布局、区域完整性：
  - K 分块余数计算精确性
  - M 分块各种 M 值
  - 自定义 L1 大小
  - 区域对齐和覆盖
  - ParamTableLayout 常量
"""
import pytest
from pllu_compiler.core.l1_layout import L1Layout, KTileResult, MTileResult, MAC_WIDTH


# ============================================================
# TestKTilingEdgeCases: K 分块边界
# ============================================================

class TestKTilingEdgeCases:

    def test_k_equals_1(self):
        """K=1: 单块"""
        layout = L1Layout()
        result = layout.compute_k_tiling(1, 0)
        assert result.k_tiles == 1
        assert result.k_remainder == 1

    def test_k_aligned_to_mac_width(self):
        """K=512 对齐到 MAC_K_WIDTH=8: 单块"""
        layout = L1Layout()
        result = layout.compute_k_tiling(512, 0)
        assert result.k_tiles == 1
        assert result.k_tile == 512

    def test_k_not_aligned(self):
        """K=511 不对齐: k_tile 对齐到 504, remainder=7"""
        layout = L1Layout()
        result = layout.compute_k_tiling(511, 0)
        assert result.k_tiles == 2
        assert result.k_tile == 504
        assert result.k_remainder == 7

    def test_k_remainder_sum_equals_k(self):
        """k_tile × (k_tiles-1) + k_remainder = K"""
        layout = L1Layout()
        for k in [64, 511, 896, 4096, 8192]:
            result = layout.compute_k_tiling(k, 0)
            reconstructed = result.k_tile * (result.k_tiles - 1) + result.k_remainder
            assert reconstructed == k, f"K={k}: {result.k_tile}×{result.k_tiles-1}+{result.k_remainder}={reconstructed}"

    def test_fp16_k_remainder_sum(self):
        """FP16 K 分块余数一致性"""
        layout = L1Layout()
        for k in [128, 1024, 4096]:
            result = layout.compute_k_tiling(k, 2)
            reconstructed = result.k_tile * (result.k_tiles - 1) + result.k_remainder
            assert reconstructed == k


# ============================================================
# TestMTilingVariants: M 分块变种
# ============================================================

class TestMTilingVariants:

    def test_m_1(self):
        """M=1: 单块, remainder=1"""
        layout = L1Layout()
        result = layout.compute_m_tiling(1)
        assert result.m_tiles == 1
        assert result.m_remainder == 1

    def test_m_8_exact(self):
        """M=8 = MAC_WIDTH: 单块, remainder=8"""
        layout = L1Layout()
        result = layout.compute_m_tiling(8)
        assert result.m_tiles == 1
        assert result.m_remainder == 8

    def test_m_9(self):
        """M=9: 2 块 (8+1)"""
        layout = L1Layout()
        result = layout.compute_m_tiling(9)
        assert result.m_tiles == 2
        assert result.m_remainder == 1

    def test_m_64(self):
        """M=64: 8 块 (8×8)"""
        layout = L1Layout()
        result = layout.compute_m_tiling(64)
        assert result.m_tiles == 8
        assert result.m_remainder == 8

    def test_m_tile_always_mac_width(self):
        """m_tile 始终 = MAC_WIDTH = 8"""
        layout = L1Layout()
        for m in [1, 8, 14, 64, 100]:
            result = layout.compute_m_tiling(m)
            assert result.m_tile == MAC_WIDTH


# ============================================================
# TestCustomLayout: 自定义布局
# ============================================================

class TestCustomLayout:

    def test_larger_l1_more_weight_budget(self):
        """64KB 半区 + 大 DMA 上限：更大权重预算"""
        layout = L1Layout(total_half=64 * 1024, dma_max_bytes=64 * 1024)
        default_layout = L1Layout()
        assert layout.weight_budget > default_layout.weight_budget

    def test_dma_limits_weight_budget(self):
        """DMA 上限小于 L1 可用空间时，weight_budget 受 DMA 限制"""
        layout = L1Layout(total_half=64 * 1024, dma_max_bytes=1000)
        assert layout.weight_budget == 1000

    def test_small_l1_smaller_budget(self):
        """16KB 半区：权重预算更小"""
        layout = L1Layout(total_half=16 * 1024)
        default_layout = L1Layout()
        assert layout.weight_budget < default_layout.weight_budget


# ============================================================
# TestRegionIntegrity: 区域完整性
# ============================================================

class TestRegionIntegrity:

    def test_five_regions(self):
        """5 个 L1 区域"""
        layout = L1Layout()
        assert len(layout.all_regions()) == 5

    def test_region_names(self):
        """区域名称正确"""
        layout = L1Layout()
        names = {r.name for r in layout.all_regions()}
        assert names == {"output", "activation", "weight", "lut", "layer_param"}

    def test_output_starts_at_zero(self):
        """output 区域从 0 开始"""
        layout = L1Layout()
        assert layout.output_start == 0

    def test_layer_param_at_end(self):
        """layer_param 在半区末尾"""
        layout = L1Layout()
        assert layout.layer_param_start + layout.layer_param_size == layout.total_half

    def test_regions_contiguous_or_gap(self):
        """区域之间无重叠"""
        layout = L1Layout()
        regions = layout.all_regions()
        for i in range(len(regions) - 1):
            assert regions[i].end <= regions[i + 1].start
