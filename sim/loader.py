"""PLLU-T1 .pllu 模型文件加载器

解析 .pllu 二进制格式（见 docs/dev_guide.md §8），提供 PlluModel 容器。
cocotb 和 pytest 共用此加载器，确保仿真器和 RTL 执行相同微程序。
"""
import struct
import dataclasses
import numpy as np
from pathlib import Path


MAGIC = b"PLLU"
VERSION = 0x0001
HEADER_SIZE = 256


@dataclasses.dataclass
class PlluHeader:
    """模型元数据，对应 .pllu Header (256B)"""
    model_name: str
    num_layers: int
    hidden_dim: int
    num_heads: int
    num_kv_heads: int
    head_dim: int
    ffn_dim: int
    vocab_size: int
    quant_type: int        # 0=W4A4, 1=W4A8, 2=FP16
    num_experts: int       # Dense=0
    top_k_experts: int
    rope_dim: int
    max_seq_len: int


@dataclasses.dataclass
class Program:
    """单条微程序"""
    prog_type: int         # 0=dense_layer, 1=moe_layer, 2=embedding, 3=lm_head
    instructions: list[int]  # 32-bit 指令字列表


@dataclasses.dataclass
class WeightBlock:
    """单个权重块"""
    name: str              # "q_proj", "k_proj" 等
    shape: tuple[int, ...]
    scale_type: int        # 0=per-tensor, 1=per-channel, 2=per-block-32
    scales: np.ndarray     # FP16 scale 值
    data: np.ndarray       # 量化后权重原始字节


@dataclasses.dataclass
class LayerWeights:
    """单层的所有权重块"""
    layer_type: int
    blocks: list[WeightBlock]


@dataclasses.dataclass
class PlluModel:
    """完整 .pllu 模型容器"""
    header: PlluHeader
    programs: list[Program]
    cos_table: np.ndarray | None  # [max_seq_len, rope_dim] FP16
    sin_table: np.ndarray | None  # [max_seq_len, rope_dim] FP16
    layers: list[LayerWeights]


def _bytes_per_element(quant_type: int) -> float:
    """每个权重元素的字节数"""
    if quant_type == 0:    # W4A4 → 4-bit
        return 0.5
    elif quant_type == 1:  # W4A8 → 4-bit 权重
        return 0.5
    elif quant_type == 2:  # FP16
        return 2.0
    else:
        raise ValueError(f"未知 quant_type: {quant_type}")


class PlluModelLoader:
    """加载 .pllu 二进制文件"""

    @staticmethod
    def load(path: str | Path) -> PlluModel:
        path = Path(path)
        data = path.read_bytes()
        offset = 0

        # --- Header (256B) ---
        if len(data) < HEADER_SIZE:
            raise ValueError(f"文件过小: {len(data)} < {HEADER_SIZE}")

        magic = data[0:4]
        if magic != MAGIC:
            raise ValueError(f"无效 magic: {magic!r}, 期望 {MAGIC!r}")

        version = struct.unpack_from("<H", data, 4)[0]
        if version != VERSION:
            raise ValueError(f"不支持的版本: 0x{version:04X}")

        model_name = data[6:70].split(b"\x00", 1)[0].decode("utf-8")

        (num_layers, hidden_dim, num_heads, num_kv_heads,
         head_dim) = struct.unpack_from("<5H", data, 70)

        ffn_dim, vocab_size = struct.unpack_from("<II", data, 80)

        quant_type = data[88]

        num_experts, = struct.unpack_from("<H", data, 89)
        top_k_experts = data[91]

        rope_dim, = struct.unpack_from("<H", data, 92)
        max_seq_len, = struct.unpack_from("<I", data, 94)

        header = PlluHeader(
            model_name=model_name,
            num_layers=num_layers,
            hidden_dim=hidden_dim,
            num_heads=num_heads,
            num_kv_heads=num_kv_heads,
            head_dim=head_dim,
            ffn_dim=ffn_dim,
            vocab_size=vocab_size,
            quant_type=quant_type,
            num_experts=num_experts,
            top_k_experts=top_k_experts,
            rope_dim=rope_dim,
            max_seq_len=max_seq_len,
        )
        offset = HEADER_SIZE

        # --- Microprogram Section ---
        num_programs, = struct.unpack_from("<H", data, offset)
        offset += 2

        programs: list[Program] = []
        for _ in range(num_programs):
            prog_type = data[offset]
            offset += 1
            length, = struct.unpack_from("<H", data, offset)
            offset += 2
            instructions = list(struct.unpack_from(f"<{length}I", data, offset))
            offset += length * 4
            programs.append(Program(prog_type=prog_type, instructions=instructions))

        # --- RoPE Table Section ---
        cos_table = None
        sin_table = None
        if rope_dim > 0 and max_seq_len > 0:
            table_size = max_seq_len * rope_dim
            cos_raw = np.frombuffer(data, dtype=np.float16,
                                    count=table_size, offset=offset)
            cos_table = cos_raw.reshape(max_seq_len, rope_dim).copy()
            offset += table_size * 2

            sin_raw = np.frombuffer(data, dtype=np.float16,
                                    count=table_size, offset=offset)
            sin_table = sin_raw.reshape(max_seq_len, rope_dim).copy()
            offset += table_size * 2

        # --- Weight Section ---
        layers: list[LayerWeights] = []
        bpe = _bytes_per_element(quant_type)

        for _ in range(num_layers):
            layer_type = data[offset]
            offset += 1

            blocks: list[WeightBlock] = []
            # 读取权重块直到没有更多数据或遇到下一层
            # 限制: 当前边界检测使用启发式前瞻(peek<=3 + next_name_len>3)，
            # 仅适用于256条目固定格式的.pllu文件。若格式扩展需同步更新此逻辑。
            while offset < len(data):
                # 检查是否还有足够数据读取 name_len
                if offset >= len(data):
                    break

                # 前瞻: 如果下一个字节可能是 layer_type (0-3)
                # 且后续还有足够数据构成另一层，则停止
                peek = data[offset]
                if peek <= 3 and len(blocks) > 0:
                    # 可能是下一层的 layer_type，
                    # 通过检查下一个字节是否像 name_len 来消歧
                    if offset + 1 < len(data):
                        next_name_len = data[offset + 1]
                        if next_name_len > 3:
                            # 像是权重块的 name_len，当前 peek 是 layer_type
                            break

                name_len = data[offset]
                if name_len == 0:
                    break
                offset += 1
                name = data[offset:offset + name_len].decode("utf-8")
                offset += name_len

                # shape: ndim 从 2B 读取维度数，再读各维度
                ndim, = struct.unpack_from("<H", data, offset)
                offset += 2
                shape = struct.unpack_from(f"<{ndim}H", data, offset)
                offset += ndim * 2

                scale_type = data[offset]
                offset += 1

                # scale 数量取决于 scale_type 和 shape
                if scale_type == 0:      # per-tensor
                    num_scales = 1
                elif scale_type == 1:    # per-channel
                    num_scales = shape[0] if len(shape) > 0 else 1
                elif scale_type == 2:    # per-block-32
                    total_elements = 1
                    for s in shape:
                        total_elements *= s
                    num_scales = (total_elements + 31) // 32
                else:
                    raise ValueError(f"未知 scale_type: {scale_type}")

                scales = np.frombuffer(data, dtype=np.float16,
                                       count=num_scales, offset=offset).copy()
                offset += num_scales * 2

                # 权重数据
                total_elements = 1
                for s in shape:
                    total_elements *= s
                data_bytes = int(total_elements * bpe)
                weight_data = np.frombuffer(data, dtype=np.uint8,
                                            count=data_bytes, offset=offset).copy()
                offset += data_bytes
                # 4KB 对齐
                offset = (offset + 4095) & ~4095

                blocks.append(WeightBlock(
                    name=name, shape=tuple(shape),
                    scale_type=scale_type, scales=scales,
                    data=weight_data,
                ))

            layers.append(LayerWeights(layer_type=layer_type, blocks=blocks))

        return PlluModel(
            header=header,
            programs=programs,
            cos_table=cos_table,
            sin_table=sin_table,
            layers=layers,
        )


class PlluModelWriter:
    """写入 .pllu 二进制文件（用于生成测试夹具）"""

    @staticmethod
    def write(model: PlluModel, path: str | Path) -> None:
        path = Path(path)
        buf = bytearray()

        h = model.header

        # --- Header (256B) ---
        header = bytearray(HEADER_SIZE)
        header[0:4] = MAGIC
        struct.pack_into("<H", header, 4, VERSION)
        name_bytes = h.model_name.encode("utf-8")[:64]
        header[6:6 + len(name_bytes)] = name_bytes
        struct.pack_into("<5H", header, 70,
                         h.num_layers, h.hidden_dim, h.num_heads,
                         h.num_kv_heads, h.head_dim)
        struct.pack_into("<II", header, 80, h.ffn_dim, h.vocab_size)
        header[88] = h.quant_type
        struct.pack_into("<H", header, 89, h.num_experts)
        header[91] = h.top_k_experts
        struct.pack_into("<H", header, 92, h.rope_dim)
        struct.pack_into("<I", header, 94, h.max_seq_len)
        buf.extend(header)

        # --- Microprogram Section ---
        buf.extend(struct.pack("<H", len(model.programs)))
        for prog in model.programs:
            buf.append(prog.prog_type)
            buf.extend(struct.pack("<H", len(prog.instructions)))
            for inst in prog.instructions:
                buf.extend(struct.pack("<I", inst))

        # --- RoPE Table Section ---
        if model.cos_table is not None:
            buf.extend(model.cos_table.astype(np.float16).tobytes())
        if model.sin_table is not None:
            buf.extend(model.sin_table.astype(np.float16).tobytes())

        # --- Weight Section ---
        bpe = _bytes_per_element(h.quant_type)
        for layer in model.layers:
            buf.append(layer.layer_type)
            for block in layer.blocks:
                name_bytes = block.name.encode("utf-8")
                buf.append(len(name_bytes))
                buf.extend(name_bytes)
                ndim = len(block.shape)
                buf.extend(struct.pack("<H", ndim))
                for dim in block.shape:
                    buf.extend(struct.pack("<H", dim))
                buf.append(block.scale_type)
                buf.extend(block.scales.astype(np.float16).tobytes())
                buf.extend(block.data.tobytes())
                # 4KB 对齐
                padding_needed = (4096 - len(buf) % 4096) % 4096
                buf.extend(b"\x00" * padding_needed)

        path.write_bytes(bytes(buf))
