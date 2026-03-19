"""64 PLLU 协作 GEMM 测试"""
import numpy as np
import pytest
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode


def cosine_similarity(a, b):
    """余弦相似度"""
    a, b = a.flatten().astype(float), b.flatten().astype(float)
    return np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-10)


class TestGemmBasic:
    """基本 GEMM: 每 PLLU 独立做 8×8 FP16 矩阵乘"""

    def test_tile_gemm_independent(self):
        """64 PLLU 各自独立做 8×8 矩阵乘, 验证 Tile 基本工作"""
        tile = Tile(rows=8, cols=8, dram_size=1024 * 1024)
        np.random.seed(42)

        # 每 PLLU 的权重和输入不同: 用 pllu_id 作 seed
        # 权重存 DRAM: pllu_id × 256B 偏移 (8×8 FP16 = 128B weight + 16B input)
        all_expected = []
        for i in range(64):
            np.random.seed(i)
            w = np.random.randn(8, 8).astype(np.float16)
            x = np.random.randn(8).astype(np.float16)
            offset = i * 256
            tile.dram_write_block(offset, w.tobytes())
            tile.dram_write_block(offset + 128, x.tobytes())
            expected = (w.astype(np.float32) @ x.astype(np.float32)).astype(np.float16)
            all_expected.append(expected)

        # 微程序: DMA 加载权重+输入 → SWAP_BUFFER → MAC → SWAP_BUFFER → DMA 写回结果
        #
        # 双缓冲地址映射 (active_buf=0 初始):
        #   DMA写入: 物理 = addr ^ 0x8000 (上半区)
        #   计算读取: 物理 = addr ^ 0       (下半区, 对应 addr < 0x8000 时无变化)
        # SWAP_BUFFER 后 (active_buf=1):
        #   计算读取: 物理 = addr ^ 0x8000 (上半区, 即 DMA 刚写入的区域) ✓
        #   DMA写入: 物理 = addr ^ 0       (下半区)
        # 再 SWAP_BUFFER (active_buf=0):
        #   DMA读取: 物理 = addr ^ 0x8000 (上半区, 即 MAC 刚写入的区域) ✓
        #
        # 寄存器约定:
        #   R1 = pllu_id (由 write_pllu_ids 预设)
        #   R3 = pllu_id × 16 (DRAM 偏移单位, 字节 = R3×16 = pllu_id×256)
        #   R4 = 16 (乘法常数)
        #   R5 = 0  (L1 权重目标地址 slot, 0×16=0)
        #   R6 = R3+8 (input DRAM slot: (R3+8)×16 = pllu_id×256+128)
        #   R7 = 16 (L1 input 目标地址 slot, 16×16=0x100)
        #   R8 = 0  (MAC weight addr slot)
        #   R9 = 16 (MAC input addr slot = 0x100)
        prog = [
            # 计算 DRAM 偏移: R3 = R1 × 16
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=16)),
            encode(Instruction(Opcode.MUL_R, dst=3, src1=1, src2=4)),
            # DMA DRAM→L1(DMA半区): 权重 128B
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),   # R5=0 (L1 slot 0)
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=5, imm=8)),  # 8×16=128B
            # DMA DRAM→L1(DMA半区): 输入 16B
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=8)),
            encode(Instruction(Opcode.ADD_R, dst=6, src1=3, src2=6)),    # R6=R3+8
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=16)),  # R7=16 (L1 slot 0x100)
            encode(Instruction(Opcode.DMA_REQ, src1=6, src2=7, imm=1)),  # 1×16=16B
            # SWAP_BUFFER: DMA半区 → 计算半区
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # MAC FP16: weight@L1[0], input@L1[0x100], k=1
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=0)),   # R8=0
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=16)),  # R9=16
            encode(Instruction(Opcode.MAC_START, src1=8, src2=9, imm=1)),
            # SWAP_BUFFER: 计算半区(含MAC结果)→ DMA半区
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # DMA L1→DRAM: 结果 16B 写回 DRAM[R6×16=pllu_id×256+128]
            encode(Instruction(Opcode.DMA_REQ, src1=7, src2=6,
                               imm=1 | (0 << 10) | (1 << 12))),
            encode(Instruction(Opcode.HALT)),
        ]
        tile.load_program(prog)
        tile.write_pllu_ids()
        tile.set_dma_bases(weight=0)
        cycles = tile.run(max_cycles=100_000)

        # 验证每个 PLLU 的结果
        for i in range(64):
            result_bytes = tile.dram_read_block(i * 256 + 128, 16)
            result = np.frombuffer(result_bytes, dtype=np.float16)
            sim = cosine_similarity(result, all_expected[i])
            assert sim > 0.99, (
                f"PLLU {i}: cosine_sim={sim:.4f}, "
                f"result={result}, expected={all_expected[i]}"
            )
