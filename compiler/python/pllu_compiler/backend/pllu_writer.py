"""PlluWriter — 将 CompilerModel 写出为 .pllu 二进制文件

文件格式与 sim/loader.py 中的 PlluModelLoader.load() 完全兼容。
格式细节以 sim/loader.py 为权威参考，本实现与 sim/loader.py 中的
PlluModelWriter 逻辑一一对应，仅输入类型换为 CompilerModel。
"""
import struct
import numpy as np
from pathlib import Path

from ..common.model import CompilerModel

# 与 sim/loader.py 保持一致的常量
MAGIC = b"PLLU"
VERSION = 0x0001
HEADER_SIZE = 256


def _bytes_per_element(quant_type: int) -> float:
    """每个权重元素的字节数，与 sim/loader.py 保持一致"""
    if quant_type == 0:    # W4A4 → 4-bit
        return 0.5
    elif quant_type == 1:  # W4A8 → 4-bit 权重
        return 0.5
    elif quant_type == 2:  # FP16
        return 2.0
    else:
        raise ValueError(f"未知 quant_type: {quant_type}")


class PlluWriter:
    """将 CompilerModel 序列化为 .pllu 二进制文件"""

    @staticmethod
    def write(model: CompilerModel, path: Path) -> None:
        """写出 .pllu 文件

        格式（偏移量与 sim/loader.py 严格对应）:
          [0]   Header 256B
          [256] Microprogram Section
          [?]   RoPE Table Section (仅当 rope_dim>0 且 max_seq_len>0)
          [?]   Weight Section (每层: layer_type 1B + N 个权重块 + 4KB 对齐)
        """
        path = Path(path)
        buf = bytearray()

        h = model.header

        # --- Header (256B) ---
        # 偏移量与 sim/loader.py 的解析代码完全对应
        header = bytearray(HEADER_SIZE)
        header[0:4] = MAGIC
        struct.pack_into("<H", header, 4, VERSION)
        # model_name: 偏移 6，64B，UTF-8，不足则以 \x00 填充
        name_bytes = h.model_name.encode("utf-8")[:64]
        header[6:6 + len(name_bytes)] = name_bytes
        # num_layers(2B) hidden_dim(2B) num_heads(2B) num_kv_heads(2B) head_dim(2B): 偏移 70
        struct.pack_into("<5H", header, 70,
                         h.num_layers, h.hidden_dim, h.num_heads,
                         h.num_kv_heads, h.head_dim)
        # ffn_dim(4B) vocab_size(4B): 偏移 80
        struct.pack_into("<II", header, 80, h.ffn_dim, h.vocab_size)
        # quant_type(1B): 偏移 88
        header[88] = h.quant_type
        # num_experts(2B): 偏移 89
        struct.pack_into("<H", header, 89, h.num_experts)
        # top_k_experts(1B): 偏移 91
        header[91] = h.top_k_experts
        # rope_dim(2B): 偏移 92
        struct.pack_into("<H", header, 92, h.rope_dim)
        # max_seq_len(4B): 偏移 94
        struct.pack_into("<I", header, 94, h.max_seq_len)
        # 剩余字节默认为 \x00 (bytearray 初始化保证)
        buf.extend(header)

        # --- Microprogram Section ---
        # num_programs(2B LE)
        buf.extend(struct.pack("<H", len(model.programs)))
        for prog in model.programs:
            # prog_type(1B) + length(2B LE) + instructions(length × 4B LE)
            buf.append(prog.prog_type)
            buf.extend(struct.pack("<H", len(prog.instructions)))
            for inst in prog.instructions:
                buf.extend(struct.pack("<I", inst))

        # --- RoPE Table Section ---
        # 仅当 rope_dim>0 且 max_seq_len>0 时写入，与 loader 读取条件一致
        if h.rope_dim > 0 and h.max_seq_len > 0:
            if model.cos_table is not None:
                buf.extend(model.cos_table.astype(np.float16).tobytes())
            if model.sin_table is not None:
                buf.extend(model.sin_table.astype(np.float16).tobytes())

        # --- Weight Section ---
        bpe = _bytes_per_element(h.quant_type)
        for layer in model.layers:
            # layer_type(1B)
            buf.append(layer.layer_type)
            for block in layer.blocks:
                # name_len(1B) + name(UTF-8)
                name_bytes = block.name.encode("utf-8")
                buf.append(len(name_bytes))
                buf.extend(name_bytes)
                # ndim(2B LE) + shape(ndim × 2B LE)
                ndim = len(block.shape)
                buf.extend(struct.pack("<H", ndim))
                for dim in block.shape:
                    buf.extend(struct.pack("<H", dim))
                # scale_type(1B)
                buf.append(block.scale_type)
                # scales(num_scales × 2B FP16)
                buf.extend(block.scales.astype(np.float16).tobytes())
                # 权重数据
                buf.extend(block.data.tobytes())
                # 4KB 对齐: 将 buf 总长度补齐到 4096 的倍数
                padding_needed = (4096 - len(buf) % 4096) % 4096
                buf.extend(b"\x00" * padding_needed)

        path.write_bytes(bytes(buf))
