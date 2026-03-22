"""deploy.json 配置生成器

根据模型参数和部署拓扑生成 deploy.json，
供 RISC-V 固件和推理调度器使用。

支持单 Tile 和多 Tile Pipeline-Parallel (PP) 两种部署方式。
"""
import math
from typing import Any


def generate_deploy_config(
    model_name: str,
    num_tiles: int,
    num_layers: int,
    quant_type: str = "w4a4",
    max_seq_len: int = 4096,
    pllus_per_tile: int = 64,
) -> dict[str, Any]:
    """生成 deploy.json 配置字典。

    单 Tile 模式：全部层分配给 Tile 0。
    多 Tile PP 模式：按层数均匀切分，每个 Tile 负责连续一段层。

    参数:
        model_name:      模型名称，写入 target.model_name
        num_tiles:       使用的 Tile 数量（≥1）
        num_layers:      模型总层数
        quant_type:      量化类型，"w4a4" / "w4a8" / "fp16"
        max_seq_len:     最大序列长度
        pllus_per_tile:  每 Tile 的 PLLU 数量（默认 64，对应 8×8 Mesh）

    返回:
        符合 spec §6.3 的 deploy.json 字典

    抛出:
        ValueError: num_tiles < 1 或 num_layers < 1
    """
    if num_tiles < 1:
        raise ValueError(f"num_tiles 必须 ≥ 1，实际: {num_tiles}")
    if num_layers < 1:
        raise ValueError(f"num_layers 必须 ≥ 1，实际: {num_layers}")

    # 量化类型编码（与 CompilerHeader.quant_type 对应）
    _quant_code = {"w4a4": 0, "w4a8": 1, "fp16": 2}
    if quant_type not in _quant_code:
        raise ValueError(f"不支持的量化类型: {quant_type!r}")

    # --- tile_assignments 构建 ---
    tile_assignments = _build_tile_assignments(
        num_tiles=num_tiles,
        num_layers=num_layers,
    )

    # --- DRAM 布局描述 ---
    # L2 SRAM: 8MB；kv_cache 动态分配（预留一半给推理缓冲）
    dram_layout = {
        "l2_sram_size_mb": 8,
        "kv_cache_policy": "dynamic",            # 动态分配
        "weight_base_addr": "0x40000000",        # DRAM 权重起始地址（32-bit hex）
        "kv_cache_base_addr": "0x60000000",      # KV Cache 起始地址
        "rope_table_base_addr": "0x20000000",    # RoPE 表（L2 SRAM，AXI 地址）
        "logits_base_addr": "0x20080000",        # logits 暂存区（L2 SRAM）
    }

    # --- 推理参数 ---
    inference = {
        "max_seq_len": max_seq_len,
        "quant_type": quant_type,
        "quant_code": _quant_code[quant_type],
        "batch_size": 1,                         # Phase 1 只支持 batch=1
        "top_k_sampling": 40,                    # 默认 top-40 采样
        "temperature": 1.0,
    }

    # --- PP 通信配置（单 Tile 时为空）---
    pp_communication: dict[str, Any]
    if num_tiles == 1:
        pp_communication = {
            "enabled": False,
            "protocol": "none",
        }
    else:
        # 多 Tile：通过 GbE 或片间互联传递 activation
        # 每个 Tile 将本 Tile 最后一层的输出（hidden_state）发送给下一个 Tile
        pp_communication = {
            "enabled": True,
            "protocol": "gbe",              # 通过 GbE 交换芯片
            "pipeline_depth": num_tiles,
            "activation_transfer": {
                # activation 大小估算（hidden_dim × seq_len × fp16 = 4096×4096×2 ≈ 32MB，按实际 hidden_dim 调整）
                "dtype": "fp16",
                "shape": ["batch_size", "seq_len", "hidden_dim"],
            },
            # 相邻 Tile 拓扑：Tile i → Tile i+1
            "topology": [
                {"src_tile": i, "dst_tile": i + 1}
                for i in range(num_tiles - 1)
            ],
        }

    return {
        "version": "1.0",
        "target": {
            "chip": "PLLU-T1",
            "model_name": model_name,
            "num_tiles": num_tiles,
            "pllus_per_tile": pllus_per_tile,
            "total_pllus": num_tiles * pllus_per_tile,
        },
        "distribution": {
            "strategy": "pipeline_parallel" if num_tiles > 1 else "single_tile",
            "tile_assignments": tile_assignments,
        },
        "dram_layout": dram_layout,
        "inference": inference,
        "pp_communication": pp_communication,
    }


def _build_tile_assignments(
    num_tiles: int,
    num_layers: int,
) -> list[dict[str, Any]]:
    """构建 tile_assignments 列表。

    单 Tile：[{"tile_id": 0, "layers": [0, num_layers-1], "pllu_file": "model.pllu"}]
    多 Tile PP：均匀切分，每段 ceil(num_layers / num_tiles) 层

    参数:
        num_tiles:  Tile 数量
        num_layers: 总层数

    返回:
        tile_assignments 列表
    """
    if num_tiles == 1:
        return [
            {
                "tile_id": 0,
                "layers": [0, num_layers - 1],  # 包含两端的闭区间 [start, end]
                "pllu_file": "model.pllu",
            }
        ]

    # 多 Tile：均匀切分
    layers_per_tile = math.ceil(num_layers / num_tiles)
    assignments = []
    for tile_id in range(num_tiles):
        layer_start = tile_id * layers_per_tile
        layer_end = min(layer_start + layers_per_tile - 1, num_layers - 1)
        if layer_start > num_layers - 1:
            # 层数比 Tile 数少时，多余的 Tile 不分配层（不写入列表）
            break
        assignments.append(
            {
                "tile_id": tile_id,
                "layers": [layer_start, layer_end],
                "pllu_file": f"model_tile{tile_id}.pllu",
            }
        )
    return assignments
