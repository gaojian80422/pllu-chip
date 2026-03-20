"""生成最小 .pllu 测试文件

极简配置: 2层、4头、dim=16，用于验证加载器解析正确性。
"""
import numpy as np
from pathlib import Path

from sim.isa import Opcode, Instruction, encode
from sim.loader import (
    PlluHeader, Program, WeightBlock, LayerWeights,
    PlluModel, PlluModelWriter,
)


def generate_minimal_model() -> PlluModel:
    """生成最小测试模型: 2层, 4头, head_dim=16, hidden_dim=64"""
    header = PlluHeader(
        model_name="test-minimal",
        num_layers=2,
        hidden_dim=64,
        num_heads=4,
        num_kv_heads=4,
        head_dim=16,
        ffn_dim=128,
        vocab_size=256,
        quant_type=0,          # W4A4
        num_experts=0,         # Dense
        top_k_experts=0,
        rope_dim=8,            # head_dim/2
        max_seq_len=32,
    )

    # 微程序: 一个简单的 dense_layer 模板
    dense_prog = Program(
        prog_type=0,  # dense_layer
        instructions=[
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=0)),
            encode(Instruction(Opcode.WAIT_DONE, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ],
    )

    programs = [dense_prog]

    # RoPE 表: cos/sin 预计算
    rng = np.random.RandomState(42)
    rope_dim = header.rope_dim
    max_seq_len = header.max_seq_len
    freqs = 1.0 / (10000.0 ** (2.0 * np.arange(rope_dim) / header.head_dim))
    positions = np.arange(max_seq_len).reshape(-1, 1)
    angles = positions * freqs.reshape(1, -1)
    cos_table = np.cos(angles).astype(np.float16)
    sin_table = np.sin(angles).astype(np.float16)

    # 权重: 每层 q_proj + k_proj (极简)
    layers = []
    for i in range(header.num_layers):
        blocks = []
        for name in ("q_proj", "k_proj"):
            shape = (header.hidden_dim, header.hidden_dim)
            total = shape[0] * shape[1]
            # W4A4: 每元素 0.5B，数据随机填充
            data_bytes = total // 2
            data = rng.randint(0, 256, size=data_bytes, dtype=np.uint8)
            # per-tensor scale
            scale = np.array([0.125], dtype=np.float16)
            blocks.append(WeightBlock(
                name=name, shape=shape,
                scale_type=0, scales=scale, data=data,
            ))
        layers.append(LayerWeights(layer_type=0, blocks=blocks))

    return PlluModel(
        header=header,
        programs=programs,
        cos_table=cos_table,
        sin_table=sin_table,
        layers=layers,
    )


def generate_test_file(output_path: str | Path | None = None) -> Path:
    """生成测试 .pllu 文件并返回路径"""
    if output_path is None:
        output_path = Path(__file__).parent / "test_minimal.pllu"
    output_path = Path(output_path)

    model = generate_minimal_model()
    PlluModelWriter.write(model, output_path)
    return output_path


if __name__ == "__main__":
    path = generate_test_file()
    print(f"生成测试文件: {path} ({path.stat().st_size} bytes)")
