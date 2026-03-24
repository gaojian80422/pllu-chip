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
