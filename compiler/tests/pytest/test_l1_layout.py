"""L1 地址空间模型单元测试"""
import pytest
from pllu_compiler.core.l1_layout import L1Layout


class TestL1Layout:
    """L1Layout 基本属性"""

    def test_default_total_half(self):
        layout = L1Layout()
        assert layout.total_half == 32 * 1024

    def test_weight_budget_bounded_by_dma(self):
        """权重预算不超过 DMA 单次传输上限"""
        layout = L1Layout()
        assert layout.weight_budget <= layout.dma_max_bytes

    def test_weight_budget_bounded_by_l1(self):
        """权重预算不超过 L1 可用空间"""
        layout = L1Layout()
        l1_available = (layout.total_half - layout.layer_param_size
                        - layout.lut_size - layout.activation_size
                        - layout.output_size)
        assert layout.weight_budget <= l1_available

    def test_regions_no_overlap(self):
        """所有区域地址不重叠"""
        layout = L1Layout()
        regions = layout.all_regions()
        for i, a in enumerate(regions):
            for b in regions[i + 1:]:
                assert a.end <= b.start or b.end <= a.start, \
                    f"区域重叠: {a.name}[{a.start:#x}-{a.end:#x}] vs {b.name}[{b.start:#x}-{b.end:#x}]"

    def test_regions_within_half(self):
        """所有区域在半区范围内"""
        layout = L1Layout()
        for r in layout.all_regions():
            assert r.end <= layout.total_half, f"{r.name} 越界: {r.end:#x} > {layout.total_half:#x}"

    def test_custom_l1_size(self):
        """未来芯片 128KB L1，同时放开 DMA 上限"""
        layout = L1Layout(total_half=64 * 1024, dma_max_bytes=64 * 1024)
        assert layout.weight_budget > L1Layout().weight_budget


class TestKTileMax:
    """K_tile_max 计算"""

    @pytest.mark.parametrize("precision,expected", [
        (0, 4088),  # W4A4: (16368 // 4 // 8) * 8
        (1, 4088),  # W4A8: 同 (权重仍为 INT4)
        (2, 1016),  # FP16: (16368 // 16 // 8) * 8
    ])
    def test_k_tile_max(self, precision, expected):
        layout = L1Layout()
        assert layout.k_tile_max(precision) == expected

    def test_k_tile_max_larger_l1(self):
        """更大 L1 时 K_tile_max 仍受 DMA 限制"""
        layout = L1Layout(total_half=64 * 1024)
        # DMA 上限不变，K_tile_max 不会超过 DMA 约束
        assert layout.k_tile_max(0) == 4088  # 仍受 DMA 限制


class TestTileCalc:
    """分块计算"""

    @pytest.mark.parametrize("k,precision,expected_tiles", [
        (64, 0, 1),      # 小 K，不分块
        (511, 0, 2),     # 511 对齐到 504，余 7
        (512, 0, 1),     # 512 已对齐，< k_tile_max 4088
        (896, 0, 1),     # Qwen 0.5B，单块可容纳
        (4096, 0, 2),    # Llama 7B 规模，k_tile_max=4088
        (127, 2, 2),     # FP16: 127 对齐到 120，余 7
        (128, 2, 1),     # FP16: 128 已对齐，< k_tile_max 1016
    ])
    def test_k_tiling(self, k, precision, expected_tiles):
        layout = L1Layout()
        result = layout.compute_k_tiling(k, precision)
        assert result.k_tiles == expected_tiles
        assert result.k_tile * (result.k_tiles - 1) + result.k_remainder == k
        assert result.k_remainder > 0
        assert result.k_remainder <= result.k_tile

    @pytest.mark.parametrize("m,expected_tiles", [
        (1, 1), (8, 1), (9, 2), (14, 2), (64, 8), (128, 16),
    ])
    def test_m_tiling(self, m, expected_tiles):
        layout = L1Layout()
        result = layout.compute_m_tiling(m)
        assert result.m_tiles == expected_tiles
        assert result.m_tile * (result.m_tiles - 1) + result.m_remainder == m

    def test_weight_bytes_per_tile(self):
        """分块后权重大小在 DMA 上限内"""
        layout = L1Layout()
        for precision in [0, 1, 2]:
            result = layout.compute_k_tiling(4096, precision)
            assert result.weight_bytes_per_tile <= layout.dma_max_bytes


class TestParamTableLayout:
    def test_slot_index_weight_offset(self):
        from pllu_compiler.core.l1_layout import ParamTableLayout
        assert ParamTableLayout.slot_index(0x00, 0) == 0
        assert ParamTableLayout.slot_index(0x00, 3) == 3

    def test_slot_index_step_units(self):
        from pllu_compiler.core.l1_layout import ParamTableLayout
        assert ParamTableLayout.slot_index(0x80, 0) == 64
        assert ParamTableLayout.slot_index(0x80, 5) == 69

    def test_total_size(self):
        from pllu_compiler.core.l1_layout import ParamTableLayout
        assert ParamTableLayout.TOTAL_SIZE == 256

    def test_param_table_kv_slots(self):
        """ParamTableLayout KV cache slots 存在"""
        from pllu_compiler.core.l1_layout import ParamTableLayout
        assert hasattr(ParamTableLayout, 'KV_K_HEAD_OFFSET')
        assert hasattr(ParamTableLayout, 'KV_V_HEAD_OFFSET')
        assert hasattr(ParamTableLayout, 'KV_WRITE_SIZE')
        # 不与 GAMMA 重叠
        assert ParamTableLayout.KV_K_HEAD_OFFSET >= ParamTableLayout.GAMMA_OFFSET_BASE + 6
        # 不超过 TOTAL_SIZE
        assert ParamTableLayout.KV_WRITE_SIZE + 2 <= ParamTableLayout.TOTAL_SIZE
