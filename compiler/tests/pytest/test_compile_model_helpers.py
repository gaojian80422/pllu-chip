"""`scripts.compile_model` 辅助函数回归测试。"""

import struct

from scripts import compile_model
from pllu_compiler.core.l1_layout import ParamTableLayout


class _Cfg:
    pass


def test_extract_rope_base_prefers_rope_parameters():
    cfg = _Cfg()
    cfg.rope_parameters = {"rope_theta": 1_000_000.0}
    cfg.rope_theta = 500_000.0
    assert compile_model._extract_rope_base(cfg) == 1_000_000.0


def test_extract_rope_base_falls_back_to_rope_theta():
    cfg = _Cfg()
    cfg.rope_theta = 500_000.0
    assert compile_model._extract_rope_base(cfg) == 500_000.0


def test_extract_rope_base_defaults_to_10000():
    cfg = _Cfg()
    assert compile_model._extract_rope_base(cfg) == 10_000.0


def test_generate_model_rope_tables_passes_base(monkeypatch):
    cfg = _Cfg()
    cfg.rope_parameters = {"rope_theta": 1_000_000.0}
    seen = {}

    def _fake_generate_rope_tables(*, max_seq_len, head_dim, rope_dim, base):
        seen["args"] = {
            "max_seq_len": max_seq_len,
            "head_dim": head_dim,
            "rope_dim": rope_dim,
            "base": base,
        }
        return "cos", "sin"

    monkeypatch.setattr(compile_model, "generate_rope_tables", _fake_generate_rope_tables)

    cos_table, sin_table = compile_model._generate_model_rope_tables(
        cfg, max_seq_len=128, head_dim=64, rope_dim=64)

    assert (cos_table, sin_table) == ("cos", "sin")
    assert seen["args"] == {
        "max_seq_len": 128,
        "head_dim": 64,
        "rope_dim": 64,
        "base": 1_000_000.0,
    }


def test_tinyllama_projection_windows_use_second_base_for_down_proj():
    projections = compile_model._get_projections_for_model(
        "llama", 2048, 5632, num_kv_heads=4, head_dim=64)
    base_sel, window_starts = compile_model._plan_projection_weight_windows(
        projections,
        precision=2,
        num_pllus=64,
        gamma_offsets=[],
        bias_dims=[],
    )
    assert base_sel == [0, 0, 0, 0, 0, 0, 2]
    assert window_starts == [0, 0, 1048576]


def test_tinyllama_param_table_rebases_down_proj_into_second_window():
    projections = compile_model._get_projections_for_model(
        "llama", 2048, 5632, num_kv_heads=4, head_dim=64)
    base_sel, window_starts = compile_model._plan_projection_weight_windows(
        projections,
        precision=2,
        num_pllus=64,
        gamma_offsets=[],
        bias_dims=[],
    )
    table = compile_model._generate_new_param_table(
        projections,
        precision=2,
        num_pllus=64,
        gamma_offsets=[],
        bias_dims=[],
        projection_dma_base_sel=base_sel,
        weight_window_starts=window_starts,
    )
    q_offset = struct.unpack_from("<H", table, ParamTableLayout.WEIGHT_OFFSET_BASE)[0] * 16
    down_offset = struct.unpack_from(
        "<H", table, ParamTableLayout.WEIGHT_OFFSET_BASE + 6 * 2)[0] * 16
    assert q_offset == 0
    assert down_offset == 0
