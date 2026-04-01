import struct

import numpy as np
import torch

from pllu_compiler.core.l2_layout import L2Layout
from pllu_compiler.core.l1_layout import ParamTableLayout
from scripts.compile_model import _export_weights_fp16, _generate_new_param_table
from scripts.run_inference import (
    _bias_names_for_model,
    _describe_layer_weights,
    _gamma_names_for_model,
    _layer_params_for_pllu,
    _pack_pllu_dram_weights,
    _packed_matrix_bytes,
    _packed_pllu_layer_size,
    _projection_names_for_model,
    _set_attention_layer_bases,
    make_reciprocal_lut_tuple,
)
from sim.lut import LutUnit


def _make_small_qwen_meta() -> dict:
    return {
        "model_name": "qwen2",
        "hidden_dim": 16,
        "num_heads": 2,
        "num_kv_heads": 1,
        "head_dim": 8,
        "ffn_dim": 32,
        "quant_type": 2,
    }


def _make_tail_qwen_meta() -> dict:
    return {
        "model_name": "qwen2",
        "hidden_dim": 56,
        "num_heads": 4,
        "num_kv_heads": 1,
        "head_dim": 14,
        "ffn_dim": 112,
        "quant_type": 2,
    }


def _make_marker_layer(meta: dict) -> tuple[np.ndarray, dict[str, np.float16]]:
    markers = {
        "input_layernorm.weight": np.float16(1),
        "mlp.down_proj.weight": np.float16(2),
        "mlp.gate_proj.weight": np.float16(3),
        "mlp.up_proj.weight": np.float16(4),
        "post_attention_layernorm.weight": np.float16(5),
        "self_attn.k_proj.bias": np.float16(6),
        "self_attn.k_proj.weight": np.float16(7),
        "self_attn.o_proj.weight": np.float16(8),
        "self_attn.q_proj.bias": np.float16(9),
        "self_attn.q_proj.weight": np.float16(10),
        "self_attn.v_proj.bias": np.float16(11),
        "self_attn.v_proj.weight": np.float16(12),
    }
    parts = []
    for name, shape in _describe_layer_weights(meta):
        n = int(np.prod(shape))
        parts.append(np.full(n, markers[name], dtype=np.float16))
    return np.concatenate(parts), markers


def test_qwen_runtime_weight_order_matches_projection_order():
    """运行时 DRAM 打包顺序应与参数表投影顺序一致，而非导出 sorted 顺序。"""
    meta = _make_small_qwen_meta()
    layer_weights, markers = _make_marker_layer(meta)
    packed = _pack_pllu_dram_weights(
        layer_weights, meta, pllu_id=0, num_pllus=2)
    packed_fp16 = np.frombuffer(packed, dtype=np.float16)
    shape_map = dict(_describe_layer_weights(meta))
    gamma_prefix_fp16 = 0
    local_dim = meta["hidden_dim"] // 2
    for _ in _gamma_names_for_model(meta):
        gamma_prefix_fp16 += ((local_dim * 2 + 15) // 16) * 16 // 2
    bias_prefix_fp16 = 0
    for name in _bias_names_for_model(meta):
        local_bias = shape_map[name][0] // 2
        bias_prefix_fp16 += ((local_bias * 2 + 15) // 16) * 16 // 2
    prefix_fp16 = gamma_prefix_fp16 + bias_prefix_fp16

    # 第一个投影必须是 q_proj，而不是 sorted 导出顺序中的 down_proj。
    assert np.all(
        packed_fp16[prefix_fp16:prefix_fp16 + 8]
        == markers["self_attn.q_proj.weight"]
    )

    down_offset = prefix_fp16 * 2
    for name in _projection_names_for_model(meta)[:-1]:
        down_offset += _packed_matrix_bytes(shape_map[name], precision=2, num_pllus=2)
    down_start = down_offset // 2
    assert np.all(
        packed_fp16[down_start:down_start + 8] == markers["mlp.down_proj.weight"]
    )


def test_runtime_pack_prefix_contains_aligned_gamma_and_bias_slices():
    """per-PLLU packed layer 前缀应包含按 16B 对齐的 gamma/bias 切片。"""
    meta = _make_tail_qwen_meta()
    num_pllus = 2
    layer_weights, markers = _make_marker_layer(meta)
    packed = _pack_pllu_dram_weights(
        layer_weights, meta, pllu_id=0, num_pllus=num_pllus)
    packed_fp16 = np.frombuffer(packed, dtype=np.float16)

    shape_map = dict(_describe_layer_weights(meta))
    proj_bytes = 0
    for name in _projection_names_for_model(meta):
        proj_bytes += _packed_matrix_bytes(shape_map[name], precision=2, num_pllus=num_pllus)
    local_dim = meta["hidden_dim"] // num_pllus  # 56 / 2 = 28
    aligned_fp16 = ((local_dim * 2 + 15) // 16) * 16 // 2  # 64B -> 32 fp16
    gamma_total_bytes = len(_gamma_names_for_model(meta)) * aligned_fp16 * 2
    bias_total_bytes = 0
    for name in _bias_names_for_model(meta):
        local_bias = shape_map[name][0] // num_pllus
        bias_total_bytes += ((local_bias * 2 + 15) // 16) * 16
    assert proj_bytes == (
        _packed_pllu_layer_size(meta, num_pllus=num_pllus, precision=2)
        - gamma_total_bytes - bias_total_bytes
    )

    gamma_start = 0
    gamma_names = _gamma_names_for_model(meta)

    assert np.all(
        packed_fp16[gamma_start:gamma_start + local_dim] == markers[gamma_names[0]]
    )
    assert np.all(
        packed_fp16[gamma_start + local_dim:gamma_start + aligned_fp16] == 0
    )

    post_start = gamma_start + aligned_fp16
    assert np.all(
        packed_fp16[post_start:post_start + local_dim] == markers[gamma_names[1]]
    )
    assert np.all(
        packed_fp16[post_start + local_dim:post_start + aligned_fp16] == 0
    )

    bias_start = post_start + aligned_fp16
    for name in _bias_names_for_model(meta):
        local_bias = shape_map[name][0] // num_pllus
        aligned_bias_fp16 = ((local_bias * 2 + 15) // 16) * 16 // 2
        assert np.all(
            packed_fp16[bias_start:bias_start + local_bias] == markers[name]
        )
        assert np.all(
            packed_fp16[bias_start + local_bias:bias_start + aligned_bias_fp16] == 0
        )
        bias_start += aligned_bias_fp16


def test_param_table_gamma_bias_offsets_follow_packed_layout():
    """gamma/bias offset 应指向 per-PLLU packed layer 前缀，而非 sorted weights.bin 偏移。"""
    meta = _make_tail_qwen_meta()
    num_pllus = 2
    projections = [
        (56, 56),
        (56, 14),
        (56, 14),
        (56, 56),
        (56, 112),
        (56, 112),
        (112, 56),
    ]
    table = _generate_new_param_table(
        projections,
        precision=2,
        num_pllus=num_pllus,
        gamma_offsets=[0, 26150656],  # 旧 sorted 导出偏移，仅用于提供 gamma 数量
        bias_dims=[56, 14, 14],
    )

    shape_map = dict(_describe_layer_weights(meta))
    local_dim = meta["hidden_dim"] // num_pllus
    gamma_stride = ((local_dim * 2 + 15) // 16) * 16

    gamma0 = struct.unpack_from("<H", table, ParamTableLayout.GAMMA_OFFSET_BASE)[0] * 16
    gamma1 = struct.unpack_from("<H", table, ParamTableLayout.GAMMA_OFFSET_BASE + 2)[0] * 16
    bias0 = struct.unpack_from("<H", table, ParamTableLayout.BIAS_OFFSET_BASE)[0] * 16
    bias1 = struct.unpack_from("<H", table, ParamTableLayout.BIAS_OFFSET_BASE + 2)[0] * 16
    bias2 = struct.unpack_from("<H", table, ParamTableLayout.BIAS_OFFSET_BASE + 4)[0] * 16
    weight0 = struct.unpack_from("<H", table, ParamTableLayout.WEIGHT_OFFSET_BASE)[0] * 16
    q_bias_stride = ((shape_map["self_attn.q_proj.bias"][0] // num_pllus * 2 + 15) // 16) * 16
    k_bias_stride = ((shape_map["self_attn.k_proj.bias"][0] // num_pllus * 2 + 15) // 16) * 16
    v_bias_stride = ((shape_map["self_attn.v_proj.bias"][0] // num_pllus * 2 + 15) // 16) * 16

    assert gamma0 == 0
    assert gamma1 == gamma_stride
    assert bias0 == 2 * gamma_stride
    assert bias1 == 2 * gamma_stride + q_bias_stride
    assert bias2 == 2 * gamma_stride + q_bias_stride + k_bias_stride
    assert weight0 == 2 * gamma_stride + q_bias_stride + k_bias_stride + v_bias_stride


def test_layer_params_for_pllu_packs_output_base_units():
    """runtime layer_params 应为每个 PLLU 写入自己的 output base。"""
    meta = _make_small_qwen_meta()
    base = bytes(ParamTableLayout.TOTAL_SIZE)
    l2 = L2Layout()

    table0 = _layer_params_for_pllu(base, meta, pllu_id=0)
    table1 = _layer_params_for_pllu(base, meta, pllu_id=1)

    out0 = struct.unpack_from("<H", table0, ParamTableLayout.OUTPUT_BASE_UNITS)[0]
    out1 = struct.unpack_from("<H", table1, ParamTableLayout.OUTPUT_BASE_UNITS)[0]

    assert out0 == (l2.pllu_output_offset(0) // 16) & 0xFFFF
    assert out1 == (l2.pllu_output_offset(1) // 16) & 0xFFFF
    assert out0 != out1


class _FakeDma:
    def __init__(self):
        self.bases = {}

    def set_base(self, idx: int, value: int) -> None:
        self.bases[idx] = value


class _FakePllu:
    def __init__(self):
        self.dma = _FakeDma()


class _FakeTile:
    def __init__(self):
        self.pllus = [_FakePllu(), _FakePllu()]
        self._weight_base_per_pllu = [0x1000, 0x2000]
        self._weight_layer_stride = 0x80


def test_attention_layer_base_updates_weight_and_kv_bases():
    """逐层执行 attention 时，WEIGHT/KV DMA base 都应按层更新。"""
    tile = _FakeTile()

    _set_attention_layer_bases(tile, layer_idx=3, kv_base=0x700000)

    assert tile.pllus[0].dma.bases[0] == 0x1000 + 3 * 0x80
    assert tile.pllus[1].dma.bases[0] == 0x2000 + 3 * 0x80
    assert tile.pllus[0].dma.bases[1] == 0x700000
    assert tile.pllus[1].dma.bases[1] == 0x700000


def test_export_weights_layer_order_is_numerical():
    """weights.bin 层顺序必须按数字排序 (0,1,2,...,23)，而非字符串排序 (0,1,10,11,...)。"""
    num_layers = 12
    hidden = 8

    class NormModule(torch.nn.Module):
        def __init__(self, val, dim):
            super().__init__()
            self.weight = torch.nn.Parameter(
                torch.full((dim,), val, dtype=torch.float32))

    class LayerModule(torch.nn.Module):
        def __init__(self, val, dim):
            super().__init__()
            self.norm = NormModule(val, dim)

    class FakeModel(torch.nn.Module):
        def __init__(self):
            super().__init__()
            self.layers = torch.nn.ModuleList(
                [LayerModule(float(i), hidden) for i in range(num_layers)]
            )

    model = FakeModel()
    raw, info = _export_weights_fp16(model, layer_prefix="layers")
    arr = np.frombuffer(raw, dtype=np.float16)
    elems_per_layer = hidden
    for i in range(num_layers):
        chunk = arr[i * elems_per_layer:(i + 1) * elems_per_layer]
        assert float(chunk[0]) == float(i), (
            f"Layer {i}: expected marker {i}, got {chunk[0]} "
            f"(string sort would put layer {[0,1,10,11,12,2,3,4,5,6,7,8,9][i]} here)"
        )


def test_softmax_reciprocal_lut_tuple_matches_linear_sum_domain():
    """softmax reciprocal LUT 覆盖归一化域 [1.0, 2.0)。

    fused attention 使用 FP16 指数归一化: 任意正数先映射到 [1.0, 2.0)
    再查 reciprocal LUT，因此 LUT 范围必须是 [1.0, 2.0]。
    """
    table, xmin, xmax = make_reciprocal_lut_tuple()
    assert xmin == 1.0
    assert xmax == 2.0

    lut = LutUnit()
    lut.load_table(table, xmin, xmax)
    out = lut.lookup(np.array([1.0, 2.0], dtype=np.float16))
    assert abs(float(out[0]) - 1.0) < 0.02
    assert abs(float(out[1]) - 0.5) < 0.01
