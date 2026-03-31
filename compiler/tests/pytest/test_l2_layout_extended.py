"""L2 SRAM 地址空间布局扩展测试

覆盖边界条件、不同模型配置、地址计算正确性：
  - 全部 64 PLLU output 偏移计算
  - KV cache 不同模型参数下的布局
  - Region 边界条件和总容量
  - 地址对齐验证
"""
import pytest

from pllu_compiler.core.l2_layout import L2Layout, L2Region


# ============================================================
# TestRegionLayout: 地址区域
# ============================================================

class TestRegionLayout:

    def test_total_fits_8mb(self):
        """全部 region 总和不超过 8MB"""
        l2 = L2Layout()
        regions = l2.all_regions()
        total_used = sum(r.size for r in regions)
        assert total_used <= L2Layout.TOTAL

    def test_regions_sorted_by_start(self):
        """regions 按起始地址排序"""
        l2 = L2Layout()
        regions = l2.all_regions()
        for i in range(len(regions) - 1):
            assert regions[i].start < regions[i + 1].start

    def test_region_names_unique(self):
        """所有 region 名称唯一"""
        l2 = L2Layout()
        regions = l2.all_regions()
        names = [r.name for r in regions]
        assert len(names) == len(set(names))

    def test_five_regions_exist(self):
        """恰好 5 个 region（input/kv_cache/rope/output/logits）"""
        l2 = L2Layout()
        regions = l2.all_regions()
        assert len(regions) == 5
        region_names = {r.name for r in regions}
        assert region_names == {"input", "kv_cache", "rope", "output", "logits"}

    def test_last_region_ends_at_8mb(self):
        """最后一个 region 的 end <= 8MB"""
        l2 = L2Layout()
        regions = l2.all_regions()
        assert regions[-1].end <= L2Layout.TOTAL

    def test_region_end_property(self):
        """L2Region.end = start + size"""
        r = L2Region("test", 0x1000, 0x500)
        assert r.end == 0x1500


# ============================================================
# TestPlluOutputOffset: PLLU 输出偏移
# ============================================================

class TestPlluOutputOffset:

    def test_pllu_0_at_output_base(self):
        """PLLU 0 的输出在 output_base"""
        l2 = L2Layout()
        assert l2.pllu_output_offset(0) == l2.output_base

    def test_pllu_63_within_output_region(self):
        """PLLU 63 的输出仍在 output region 内"""
        l2 = L2Layout()
        offset_63 = l2.pllu_output_offset(63)
        per_pllu = l2.output_size // 64
        assert offset_63 + per_pllu <= l2.output_base + l2.output_size

    def test_all_64_pllus_no_overlap(self):
        """64 个 PLLU 的输出区域互不重叠"""
        l2 = L2Layout()
        per_pllu = l2.output_size // 64
        for i in range(64):
            offset_i = l2.pllu_output_offset(i)
            assert offset_i == l2.output_base + i * per_pllu

    def test_pllu_offsets_monotonic(self):
        """PLLU 偏移严格递增"""
        l2 = L2Layout()
        offsets = [l2.pllu_output_offset(i) for i in range(64)]
        for i in range(63):
            assert offsets[i] < offsets[i + 1]


# ============================================================
# TestKvCacheLayout: KV Cache 布局
# ============================================================

class TestKvCacheLayout:

    def test_qwen_05b_layout(self):
        """Qwen-0.5B: 2 kv_heads, 64 head_dim, 512 seq_len, 24 layers"""
        l2 = L2Layout()
        kv = l2.kv_cache_layout(num_kv_heads=2, head_dim=64,
                                 max_seq_len=512, num_layers=24)
        assert kv["total_bytes"] <= l2.kv_cache_size
        assert kv["v_offset"] == 512 * 64 * 2
        assert kv["head_stride"] == 2 * kv["v_offset"]
        assert kv["layer_stride"] == 2 * kv["head_stride"]

    def test_llama_7b_layout(self):
        """Llama-7B: 32 kv_heads, 128 head_dim, 256 seq_len, 32 layers"""
        l2 = L2Layout()
        kv = l2.kv_cache_layout(num_kv_heads=32, head_dim=128,
                                 max_seq_len=256, num_layers=1)
        # 单层：32 heads × 2(K+V) × 256 × 128 × 2B = 4MB
        assert kv["total_bytes"] == 32 * 2 * 256 * 128 * 2

    def test_kv_cache_units_conversion(self):
        """×16B 单位换算正确"""
        l2 = L2Layout()
        kv = l2.kv_cache_layout(num_kv_heads=2, head_dim=64,
                                 max_seq_len=512, num_layers=24)
        assert kv["v_offset_units"] == kv["v_offset"] // 16
        assert kv["head_stride_units"] == kv["head_stride"] // 16
        assert kv["layer_stride_units"] == kv["layer_stride"] // 16

    def test_kv_cache_overflow_raises(self):
        """KV cache 超出 6MB 区域应 raise AssertionError"""
        l2 = L2Layout()
        with pytest.raises(AssertionError):
            l2.kv_cache_layout(num_kv_heads=32, head_dim=128,
                               max_seq_len=4096, num_layers=32)

    def test_minimal_kv_cache(self):
        """最小 KV cache 配置"""
        l2 = L2Layout()
        kv = l2.kv_cache_layout(num_kv_heads=1, head_dim=64,
                                 max_seq_len=1, num_layers=1)
        assert kv["total_bytes"] > 0
        assert kv["kv_cache_base"] == l2.kv_cache_base
