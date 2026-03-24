#!/usr/bin/env python3
"""精度验证: PLLU 仿真器输出 vs numpy 参考

验证单个 PLLU 的算子精度: RMSNorm → gate_proj → SiLU → down_proj → 残差
参考计算匹配 PLLU 的实际数据视角 (局部输入 + 截断权重)。
"""
import sys
import math
import numpy as np
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "scripts"))

from run_inference import (
    load_compiled_model, setup_tile, prepare_pllu_l1,
    _describe_layer_weights, _is_new_lowering,
)
from sim.tile import Tile


def cosine_similarity(a, b):
    a, b = a.flatten().astype(np.float64), b.flatten().astype(np.float64)
    na, nb = np.linalg.norm(a), np.linalg.norm(b)
    if na < 1e-12 or nb < 1e-12:
        return 0.0
    return float(np.dot(a, b) / (na * nb))


def parse_layer_weights(weights_bin, meta, layer_idx=0):
    """解析单层权重为字典。"""
    desc = _describe_layer_weights(meta)
    total = sum(math.prod(s) for _, s in desc)
    all_w = np.frombuffer(weights_bin, dtype=np.float16)
    start = layer_idx * total
    layer_w = all_w[start:start + total]
    result, offset = {}, 0
    for name, shape in desc:
        n = math.prod(shape)
        result[name] = layer_w[offset:offset + n].reshape(shape).copy()
        offset += n
    return result


def pllu_local_ref(x_local, weights, pllu_id, num_pllus, num_layers):
    """匹配 PLLU 实际计算的 numpy 参考。

    每个 PLLU 执行:
      RMSNorm(无γ) → gate_proj(局部权重, 截断输入) → SiLU → down_proj → 残差

    MAC 视角: 只看到 local_dim 个真实激活值，其余为零。
    等价于 W[:8, :local_dim] @ x_local。
    """
    gate_w_full = weights["gate_proj.weight"]  # (ffn, hidden)
    down_w_full = weights["down_proj.weight"]  # (hidden, ffn)
    ffn_dim, hidden_dim = gate_w_full.shape
    local_dim = hidden_dim // num_pllus
    local_out_gate = ffn_dim // num_pllus
    local_out_down = hidden_dim // num_pllus

    # PLLU 的局部权重切片
    gate_slice = gate_w_full[pllu_id * local_out_gate:
                             pllu_id * local_out_gate + local_out_gate]
    down_slice = down_w_full[pllu_id * local_out_down:
                             pllu_id * local_out_down + local_out_down]

    x = x_local.astype(np.float64)

    for layer in range(num_layers):
        residual = x.copy()

        # RMSNorm (无 γ, 匹配 op_lowering 的实现)
        rms = np.sqrt(np.mean(x ** 2) + 1e-5)
        h = x / rms

        # gate_proj: MAC 只看到前 local_dim 个激活 (其余为零)
        # 且只算前 min(8, local_out_gate) 行
        mac_rows = min(8, local_out_gate)
        gate_local = gate_slice[:mac_rows, :local_dim].astype(np.float64)
        h_gate = gate_local @ h[:local_dim]  # (mac_rows,)

        # SiLU (LUT 近似，这里用精确值)
        h_gate = h_gate / (1.0 + np.exp(-h_gate))

        # down_proj: 输入是 gate 输出 (mac_rows 个), 其余为零
        # MAC K=ffn, 但只有前 mac_rows 个激活非零
        down_mac_rows = min(8, local_out_down)
        down_cols = min(mac_rows, down_slice.shape[1])
        down_local = down_slice[:down_mac_rows, :down_cols].astype(np.float64)
        h_down = down_local @ h_gate[:down_cols]

        # 残差
        x = residual.copy()
        x[:down_mac_rows] += h_down

    return x.astype(np.float16)


def main():
    import argparse
    parser = argparse.ArgumentParser(description="精度验证")
    parser.add_argument("--model-dir", required=True)
    parser.add_argument("--token-id", type=int, default=42)
    parser.add_argument("--pllu-id", type=int, default=0)
    args = parser.parse_args()

    print("[validate] 加载编译产物...")
    model = load_compiled_model(Path(args.model_dir))
    meta = model["meta"]
    hidden_dim = meta["hidden_dim"]
    num_layers = meta["num_layers"]
    num_pllus = 8 if meta["model_name"] == "tiny" else 64
    local_dim = hidden_dim // num_pllus

    print(f"  模型: {meta['model_name']}, hidden={hidden_dim}, ffn={meta['ffn_dim']}, "
          f"layers={num_layers}, PLLUs={num_pllus}")

    # 输入
    embed = model["embed"]
    x_full = embed[args.token_id].copy()
    x_local = x_full[args.pllu_id * local_dim:(args.pllu_id + 1) * local_dim]
    print(f"  PLLU[{args.pllu_id}]: local_dim={local_dim}, "
          f"input norm={np.linalg.norm(x_local.astype(float)):.4f}")

    # --- numpy 参考 (匹配 PLLU 局部视角) ---
    print("\n[validate] numpy 参考 (PLLU 局部视角)...")
    layer0_w = parse_layer_weights(model["weights"], meta, 0)
    ref_output = pllu_local_ref(
        x_local, layer0_w, args.pllu_id, num_pllus, num_layers)
    print(f"  参考输出: norm={np.linalg.norm(ref_output.astype(float)):.4f}")

    # --- PLLU 仿真器 ---
    print("\n[validate] PLLU 仿真器执行...")
    tile = setup_tile(model)
    prepare_pllu_l1(tile, model, x_full, position=0)
    cycles = tile.run(max_cycles=10_000_000)

    pllu = tile.pllus[args.pllu_id]
    output_addr = 0x0000 if _is_new_lowering(model) else 0x0050
    raw = pllu.l1.read_block(output_addr, local_dim * 2)
    sim_output = np.frombuffer(raw, dtype=np.float16).copy()
    print(f"  仿真输出: norm={np.linalg.norm(sim_output.astype(float)):.4f}, "
          f"cycles={cycles}")

    # --- 比较 ---
    cos = cosine_similarity(sim_output, ref_output)
    mse = float(np.mean((sim_output.astype(float) - ref_output.astype(float)) ** 2))

    print(f"\n[validate] 精度结果 (PLLU[{args.pllu_id}]):")
    print(f"  余弦相似度: {cos:.6f}")
    print(f"  MSE:         {mse:.6e}")
    print(f"  判定:        {'PASS' if cos > 0.99 else 'FAIL'} (阈值 > 0.99)")

    # 逐元素对比
    print(f"\n  逐元素对比:")
    print(f"  {'idx':>4s}  {'sim':>10s}  {'ref':>10s}  {'diff':>10s}")
    for i in range(local_dim):
        s, r = float(sim_output[i]), float(ref_output[i])
        print(f"  {i:4d}  {s:10.4f}  {r:10.4f}  {s - r:10.4f}")

    # 诊断
    if cos <= 0.99:
        if np.all(sim_output == 0):
            print("\n  [诊断] 仿真器输出全零!")
        if np.any(np.isnan(sim_output)):
            print(f"\n  [诊断] NaN: {np.sum(np.isnan(sim_output))} 个")
        # 检查输入是否被修改
        input_raw = pllu.l1.read_block(0x1000, local_dim * 2)
        residual_data = np.frombuffer(input_raw, dtype=np.float16)
        print(f"\n  [诊断] L1[residual] = {residual_data}")
        print(f"  [诊断] input was   = {x_local}")

    return 0 if cos > 0.99 else 1


if __name__ == "__main__":
    sys.exit(main())
