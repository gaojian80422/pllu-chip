"""微程序组装器: 将编译器产出的单层指令包装为完整推理微程序。

输出结构:
  LOOP_START R13, num_layers
    [单层指令 (去掉末尾 HALT)]
    BARRIER
    SWAP_BUFFER
  LOOP_END R13
  HALT
"""

import struct
from sim.isa import Opcode, Instruction, encode, decode


def assemble_inference_program(
    single_layer_instructions: list,
    num_layers: int,
) -> list:
    """将单层指令包装为多层 loop 微程序。

    Args:
        single_layer_instructions: 编译器产出的单层 ISA 指令 (32-bit int list)
        num_layers: 层数 (e.g. 24 for Qwen, 2 for tiny)

    Returns:
        完整微程序指令列表 (含 LOOP_START/END, BARRIER, HALT)
    """
    # 去掉单层末尾的 HALT (loop 内不 halt)
    layer_body = list(single_layer_instructions)
    while layer_body and decode(layer_body[-1]).opcode == Opcode.HALT:
        layer_body.pop()

    program = []

    # LOOP_START R13, num_layers (imm=N executes N times)
    program.append(encode(Instruction(Opcode.LOOP_START, imm=num_layers)))

    # 单层指令
    program.extend(layer_body)

    # 层间同步
    program.append(encode(Instruction(Opcode.BARRIER)))
    program.append(encode(Instruction(Opcode.SWAP_BUFFER)))

    # LOOP_END R13
    program.append(encode(Instruction(Opcode.LOOP_END)))

    # 程序结束
    program.append(encode(Instruction(Opcode.HALT)))

    return program


def generate_layer_param_table(
    num_layers: int,
    weight_base: int,
    weight_size_per_layer: int,
) -> bytes:
    """生成 L1 层参数表 (0x7E00-0x7FFF, 256B)。

    每层 8B: weight_offset(2B) + kv_offset(2B) + act_offset(2B) + pad(2B)
    硬件规格固定 32 个 slot (即使模型层数 < 32)。
    offset 单位: ×16 bytes (DMA 偏移规范)
    """
    table = bytearray(256)  # 32 slots × 8B

    for i in range(min(num_layers, 32)):
        slot_offset = i * 8
        w_off = (weight_base + i * weight_size_per_layer) // 16
        struct.pack_into("<HHHxx", table, slot_offset,
                         w_off & 0xFFFF, 0, 0)

    return bytes(table)
