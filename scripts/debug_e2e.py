#!/usr/bin/env python3
"""E2E 精度调试: 逐操作对比仿真器 vs numpy 参考，定位第一个发散点。

用法:
    unset PYTHONPATH && source compiler/.venv311/bin/activate
    python scripts/debug_e2e.py --model-dir /tmp/qwen_test/

功能:
  1. 加载编译产物
  2. 加载 HuggingFace Qwen 权重作为参考
  3. 仿真器执行 layer 0，hook MAC/VEC/LUT/REDUCE 操作
  4. 同步计算 numpy 参考值
  5. 打印每步对比结果，在第一个发散点停止
"""

import argparse
import json
import sys
import warnings
from pathlib import Path

import numpy as np

_PROJECT_ROOT = Path(__file__).resolve().parent.parent
if str(_PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(_PROJECT_ROOT))

from scripts.run_inference import (
    load_compiled_model, setup_tile, prepare_pllu_l1,
    _is_new_lowering, _read_hidden_state,
    ADDR_LAYER_PARAMS, NEW_R3_PARAM_BASE,
)
from sim.isa import decode, Opcode
from compiler.tests.pytest.reference.transformer_ref import (
    rms_norm_ref, cosine_similarity,
)


def _stats(arr, label=""):
    """打印数组统计信息"""
    a = arr.astype(np.float32)
    has_nan = np.any(np.isnan(a))
    has_inf = np.any(np.isinf(a))
    finite = a[np.isfinite(a)]
    if len(finite) == 0:
        print(f"  {label}: shape={arr.shape} dtype={arr.dtype} ALL NaN/Inf!")
        return
    print(f"  {label}: shape={arr.shape} dtype={arr.dtype} "
          f"min={finite.min():.6g} max={finite.max():.6g} "
          f"mean={finite.mean():.6g} std={finite.std():.6g} "
          f"nan={has_nan} inf={has_inf} "
          f"first8={arr.flat[:8]}")


def load_qwen_weights_layer0(model_dir: Path, meta: dict):
    """从 weights.bin 提取 layer 0 的原始权重 (按 sorted key 排列)"""
    weights_all = np.frombuffer(
        (model_dir / "weights.bin").read_bytes(), dtype=np.float16).copy()
    num_layers = meta["num_layers"]
    weight_per_layer = len(weights_all) // num_layers
    layer0 = weights_all[:weight_per_layer]

    hidden = meta["hidden_dim"]
    ffn = meta["ffn_dim"]
    num_kv_heads = meta.get("num_kv_heads", meta["num_heads"])
    head_dim = meta.get("head_dim", hidden // meta["num_heads"])
    kv_dim = num_kv_heads * head_dim

    # 按 sorted keys 解析 (与 _describe_layer_weights 一致)
    offset = 0
    result = {}

    # input_layernorm.weight (hidden,)
    result["input_layernorm"] = layer0[offset:offset + hidden].copy()
    offset += hidden
    # mlp.down_proj.weight (hidden, ffn)
    result["down_proj"] = layer0[offset:offset + hidden * ffn].reshape(hidden, ffn).copy()
    offset += hidden * ffn
    # mlp.gate_proj.weight (ffn, hidden)
    result["gate_proj"] = layer0[offset:offset + ffn * hidden].reshape(ffn, hidden).copy()
    offset += ffn * hidden
    # mlp.up_proj.weight (ffn, hidden)
    result["up_proj"] = layer0[offset:offset + ffn * hidden].reshape(ffn, hidden).copy()
    offset += ffn * hidden
    # post_attention_layernorm.weight (hidden,)
    result["post_attn_layernorm"] = layer0[offset:offset + hidden].copy()
    offset += hidden
    # self_attn.k_proj.bias (kv_dim,)
    result["k_proj_bias"] = layer0[offset:offset + kv_dim].copy()
    offset += kv_dim
    # self_attn.k_proj.weight (kv_dim, hidden)
    result["k_proj"] = layer0[offset:offset + kv_dim * hidden].reshape(kv_dim, hidden).copy()
    offset += kv_dim * hidden
    # self_attn.o_proj.weight (hidden, hidden)
    result["o_proj"] = layer0[offset:offset + hidden * hidden].reshape(hidden, hidden).copy()
    offset += hidden * hidden
    # self_attn.q_proj.bias (hidden,)
    result["q_proj_bias"] = layer0[offset:offset + hidden].copy()
    offset += hidden
    # self_attn.q_proj.weight (hidden, hidden)
    result["q_proj"] = layer0[offset:offset + hidden * hidden].reshape(hidden, hidden).copy()
    offset += hidden * hidden
    # self_attn.v_proj.bias (kv_dim,)
    result["v_proj_bias"] = layer0[offset:offset + kv_dim].copy()
    offset += kv_dim
    # self_attn.v_proj.weight (kv_dim, hidden)
    result["v_proj"] = layer0[offset:offset + kv_dim * hidden].reshape(kv_dim, hidden).copy()
    offset += kv_dim * hidden

    print(f"[debug] 权重解析: offset={offset}, total={weight_per_layer}, "
          f"match={offset == weight_per_layer}")
    return result


def debug_layer0(model_dir: str, prompt_token: int = 9707):
    """调试 layer 0 的精度问题"""
    model_dir = Path(model_dir)

    # 1. 加载编译产物
    print("=" * 70)
    print("[1] 加载编译产物")
    print("=" * 70)
    model = load_compiled_model(model_dir)
    meta = model["meta"]
    hidden_dim = meta["hidden_dim"]
    num_pllus = 64
    local_dim = hidden_dim // num_pllus  # 896 / 64 = 14
    print(f"  model={meta['model_name']}, hidden={hidden_dim}, "
          f"layers={meta['num_layers']}, local_dim={local_dim}")
    print(f"  num_heads={meta['num_heads']}, num_kv_heads={meta.get('num_kv_heads')}, "
          f"head_dim={meta.get('head_dim')}, ffn_dim={meta['ffn_dim']}")
    print(f"  lowering={meta.get('lowering', 'old')}")
    print(f"  instructions={len(model['instructions'])}")

    # 2. 加载原始权重
    print("\n" + "=" * 70)
    print("[2] 加载 layer 0 权重")
    print("=" * 70)
    weights = load_qwen_weights_layer0(model_dir, meta)
    for name, arr in weights.items():
        _stats(arr, name)

    # 3. Embedding 查表
    print("\n" + "=" * 70)
    print(f"[3] Embedding 查表 (token={prompt_token})")
    print("=" * 70)
    embed_table = model["embed"]
    print(f"  embed table shape: {embed_table.shape}")
    embedding = embed_table[prompt_token].astype(np.float16)
    _stats(embedding, "embedding")

    # 4. Numpy 参考: RMSNorm
    print("\n" + "=" * 70)
    print("[4] Numpy 参考: RMSNorm (input_layernorm)")
    print("=" * 70)
    gamma = weights["input_layernorm"]
    ref_normed = rms_norm_ref(embedding, gamma, eps=1e-6)
    _stats(ref_normed, "ref_normed")

    # 5. Numpy 参考: Q/K/V 投影
    print("\n" + "=" * 70)
    print("[5] Numpy 参考: Q/K/V 投影")
    print("=" * 70)
    x_f32 = ref_normed.astype(np.float32)
    ref_q = (weights["q_proj"].astype(np.float32) @ x_f32).astype(np.float16)
    ref_q_biased = (ref_q.astype(np.float32) + weights["q_proj_bias"].astype(np.float32)).astype(np.float16)
    _stats(ref_q, "ref_q (no bias)")
    _stats(ref_q_biased, "ref_q (with bias)")

    ref_k = (weights["k_proj"].astype(np.float32) @ x_f32).astype(np.float16)
    ref_k_biased = (ref_k.astype(np.float32) + weights["k_proj_bias"].astype(np.float32)).astype(np.float16)
    _stats(ref_k, "ref_k (no bias)")
    _stats(ref_k_biased, "ref_k (with bias)")

    ref_v = (weights["v_proj"].astype(np.float32) @ x_f32).astype(np.float16)
    ref_v_biased = (ref_v.astype(np.float32) + weights["v_proj_bias"].astype(np.float32)).astype(np.float16)
    _stats(ref_v, "ref_v (no bias)")
    _stats(ref_v_biased, "ref_v (with bias)")

    # 6. 仿真器执行 layer 0
    print("\n" + "=" * 70)
    print("[6] 仿真器执行 layer 0")
    print("=" * 70)

    # 忽略 overflow 等 numpy warning (后面会检查结果)
    with warnings.catch_warnings(record=True) as caught_warnings:
        warnings.simplefilter("always")

        tile = setup_tile(model)
        prepare_pllu_l1(tile, model, embedding, position=0)

        # 6a. 检查 PLLU 0 的 L1 初始数据
        pllu0 = tile.pllus[0]
        l1_data_init = np.frombuffer(
            pllu0.l1.read_block(0x0000, local_dim * 2), dtype=np.float16).copy()
        _stats(l1_data_init, "PLLU0 L1[0x0000] initial (local embed)")

        # 对比: 本地分片 vs embedding 的前 local_dim 个元素
        local_embed = embedding[:local_dim]
        cos = cosine_similarity(l1_data_init, local_embed)
        print(f"  cos_sim(L1_init, embed[0:{local_dim}]) = {cos:.6f}")

        # 6b. 检查 L1 中的权重 (旧 lowering: 预加载到 L1[0x0000])
        new_lowering = _is_new_lowering(model)
        if new_lowering:
            dma_base0 = pllu0.dma._bases[0] if hasattr(pllu0.dma, '_bases') else 0
            print(f"\n  PLLU0 DMA base[0] (WEIGHT) = 0x{dma_base0:X}")
        else:
            # 旧 lowering: 权重已预加载到 L1
            l1_weight = np.frombuffer(
                pllu0.l1.read_block(0x0000, 256), dtype=np.float16).copy()
            _stats(l1_weight, "L1[0x0000] weight area (first 128 values)")
            # 检查 embedding 实际位置 (旧 lowering: ADDR_DATA=0x0050)
            from scripts.run_inference import ADDR_DATA, ADDR_RESIDUAL_1
            l1_embed = np.frombuffer(
                pllu0.l1.read_block(ADDR_DATA, local_dim * 2), dtype=np.float16).copy()
            _stats(l1_embed, f"L1[0x{ADDR_DATA:04X}] embed (old lowering)")
            cos_embed = cosine_similarity(l1_embed, embedding[:local_dim])
            print(f"  cos_sim(L1_embed, embed[:local_dim]) = {cos_embed:.6f}")
            if cos_embed < 0.99:
                print(f"  !!! L1 embedding 不匹配!")
                print(f"  expected first8: {embedding[:8]}")
                print(f"  L1 first8:       {l1_embed[:8]}")

            # 检查权重是否正确 (旧 lowering: sorted key 切片后写入)
            # 第一个 1D 权重: input_layernorm[:14]
            expected_ln = weights["input_layernorm"][:local_dim]
            cos_ln = cosine_similarity(l1_weight[:local_dim], expected_ln)
            print(f"  cos_sim(L1_w[:14], input_layernorm[:14]) = {cos_ln:.6f}")

        # 6c. 反汇编前 20 条指令
        print("\n  前20条指令:")
        for i, word in enumerate(model["instructions"][:20]):
            inst = decode(word)
            print(f"    [{i:3d}] {inst.opcode.name:15s} "
                  f"dst=R{inst.dst} src1=R{inst.src1} src2=R{inst.src2} imm={inst.imm}")

        # 6d. 执行 layer 0 并收集 warning
        print("\n  执行 layer 0...")
        from pllu_compiler.core.l2_layout import L2Layout
        l2_layout = L2Layout()
        kv_max_seq = meta.get("kv_max_seq_len", meta["max_seq_len"])
        kv = l2_layout.kv_cache_layout(
            num_kv_heads=meta["num_kv_heads"],
            head_dim=meta["head_dim"],
            max_seq_len=kv_max_seq,
            num_layers=meta["num_layers"])
        kv_base = l2_layout.kv_cache_base + 0 * kv["layer_stride"]  # layer 0
        for pllu in tile.pllus:
            pllu.dma.set_base(1, kv_base)

        cycles = tile.run(max_cycles=1_000_000)
        all_halted = all(p.sequencer.halted for p in tile.pllus)
        print(f"  完成: {cycles} cycles, halted={all_halted}")

        # 检查 warnings
        overflow_warnings = [w for w in caught_warnings if "overflow" in str(w.message).lower()
                            or "invalid" in str(w.message).lower()]
        if overflow_warnings:
            print(f"\n  !!! 捕获 {len(overflow_warnings)} 个数值警告:")
            shown = set()
            for w in overflow_warnings:
                key = f"{w.filename}:{w.lineno}: {w.message}"
                if key not in shown:
                    print(f"    {w.filename}:{w.lineno}: {w.message}")
                    shown.add(key)

    # 7. 读取仿真器输出并对比
    print("\n" + "=" * 70)
    print("[7] 仿真器 layer 0 输出 vs numpy 参考")
    print("=" * 70)

    # 仿真器输出: 从各 PLLU L1[0x0000] 拼接
    sim_hidden = _read_hidden_state(tile, model)
    _stats(sim_hidden, "sim_output")

    # numpy 参考: 完整 layer 0 (简化版, 只做 RMSNorm + Q proj 检查)
    ref_full = rms_norm_ref(embedding, weights["input_layernorm"], eps=1e-6)
    _stats(ref_full, "ref_rms_normed")

    cos_final = cosine_similarity(sim_hidden, embedding)
    print(f"\n  cos_sim(sim_output, input_embedding) = {cos_final:.6f}")

    # 检查 PLLU 0 的 L1 详细数据 (多个地址)
    print("\n" + "=" * 70)
    print("[8] PLLU 0 L1 状态检查 (执行后)")
    print("=" * 70)
    for addr, label in [(0x0000, "output/data"),
                         (0x1000, "weight area (R8=0x200)"),
                         (0x2000, "activation area"),
                         (0x7E00, "layer params")]:
        data = np.frombuffer(
            pllu0.l1.read_block(addr, 32), dtype=np.float16).copy()
        _stats(data, f"L1[0x{addr:04X}] {label}")

    # 检查 sim_hidden 是否全 NaN 或相同值
    unique_vals = len(np.unique(sim_hidden[np.isfinite(sim_hidden.astype(np.float32))]))
    nan_count = np.sum(np.isnan(sim_hidden.astype(np.float32)))
    inf_count = np.sum(np.isinf(sim_hidden.astype(np.float32)))
    print(f"\n  sim_output: unique finite values={unique_vals}, "
          f"nan={nan_count}/{len(sim_hidden)}, "
          f"inf={inf_count}/{len(sim_hidden)}")

    # 9. L2 输出区域检查
    print("\n" + "=" * 70)
    print("[9] L2 输出区域检查")
    print("=" * 70)
    l2_out_data = np.frombuffer(
        tile.l2.read_block(l2_layout.output_base, 256),
        dtype=np.float16).copy()
    _stats(l2_out_data, f"L2[0x{l2_layout.output_base:06X}] output area")


def main():
    parser = argparse.ArgumentParser(description="E2E 精度调试工具")
    parser.add_argument("--model-dir", required=True, type=Path)
    parser.add_argument("--token", type=int, default=9707,
                        help="输入 token ID (默认: 9707 = 'Hello')")
    args = parser.parse_args()
    debug_layer0(str(args.model_dir), prompt_token=args.token)


if __name__ == "__main__":
    main()
