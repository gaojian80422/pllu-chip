"""L2 SRAM 地址空间常量测试"""
from pllu_compiler.core.l2_layout import L2Layout


def test_regions_no_overlap():
    """L2 regions must not overlap and fit in 8MB."""
    l2 = L2Layout()
    regions = l2.all_regions()
    for i in range(len(regions) - 1):
        assert regions[i].end <= regions[i + 1].start, (
            f"{regions[i].name} end 0x{regions[i].end:X} > "
            f"{regions[i + 1].name} start 0x{regions[i + 1].start:X}"
        )
    assert regions[-1].end <= 8 * 1024 * 1024


def test_input_base():
    l2 = L2Layout()
    assert l2.input_base == 0x000000


def test_kv_cache_base():
    l2 = L2Layout()
    assert l2.kv_cache_base == 0x100000


def test_output_base():
    l2 = L2Layout()
    assert l2.output_base == 0x780000


def test_pllu_output_offset():
    l2 = L2Layout()
    off0 = l2.pllu_output_offset(0)
    off1 = l2.pllu_output_offset(1)
    assert off0 == l2.output_base
    assert off1 > off0
    # 64 PLLUs 均分 output_size
    per_pllu = l2.output_size // 64
    assert off1 - off0 == per_pllu


def test_kv_cache_layout_qwen():
    """Qwen 0.5B KV cache layout"""
    l2 = L2Layout()
    kv = l2.kv_cache_layout(num_kv_heads=2, head_dim=64, max_seq_len=512, num_layers=24)
    assert kv["v_offset"] == 512 * 64 * 2  # 65536
    assert kv["head_stride"] == 2 * 65536   # 131072
    assert kv["layer_stride"] == 2 * 131072  # 262144
    assert kv["total_bytes"] == 24 * 262144  # 6291456
    assert kv["total_bytes"] <= l2.kv_cache_size
    # ×16B unit 版本
    assert kv["layer_stride_units"] == 262144 // 16  # 16384
    assert kv["head_stride_units"] == 131072 // 16   # 8192
