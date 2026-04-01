"""背压/拥塞扩展测试: DMA压力、Barrier压力、组合场景、L1内存压力、集成测试

覆盖15个场景，验证系统在高负载和边界条件下的正确性。
"""
import numpy as np
import pytest
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.barrier import BarrierUnit
from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode

pytestmark = pytest.mark.nightly


# ============================================================
# DMA 压力测试
# ============================================================


class TestDmaStress:
    """DMA 传输压力测试"""

    def _make_dma(self, dram_size=1 << 16):
        """创建 DMA 控制器及关联的 DRAM / L1"""
        dram = bytearray(dram_size)
        l1 = L1Sram()
        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: bytes(dram[a:a + s]),
            dram_write=lambda a, d: dram.__setitem__(slice(a, a + len(d)), bytes(d)),
        )
        return dram, l1, dma

    def test_dma_50_sequential_transfers(self):
        """连续50个DMA传输(DRAM→L1)，全部完成且数据不丢失"""
        dram, l1, dma = self._make_dma()

        for i in range(50):
            # 每次传输16字节，使用不同模式填充以区分
            pattern = bytes([(i * 7 + j) & 0xFF for j in range(16)])
            offset = i * 16
            dram[offset:offset + 16] = pattern
            result = dma.transfer(offset, offset, 16, DmaBaseSel.WEIGHT,
                                  DmaDirection.DRAM_TO_L1)
            assert result is None, f"第{i}次传输失败: {result}"

        # DMA 写到非活跃半区，swap 后计算侧可读
        l1.swap_buffer()
        for i in range(50):
            expected = bytes([(i * 7 + j) & 0xFF for j in range(16)])
            actual = bytes(l1.read_block(i * 16, 16))
            assert actual == expected, f"第{i}次传输数据不匹配"

        assert dma.transfer_count == 50

    def test_dma_alternating_directions(self):
        """交替执行 DRAM→L1 和 L1→DRAM，验证双向数据完整性"""
        dram, l1, dma = self._make_dma()

        for i in range(20):
            offset = i * 16
            # DRAM→L1: 写入数据到 DRAM，传入 L1
            data = bytes([i & 0xFF] * 16)
            dram[offset:offset + 16] = data
            result = dma.transfer(offset, offset, 16, DmaBaseSel.WEIGHT,
                                  DmaDirection.DRAM_TO_L1)
            assert result is None, f"DRAM→L1 第{i}次失败: {result}"

            # L1→DRAM: 先在计算侧 L1 写入不同数据，再传出到 DRAM 新位置
            out_data = bytes([(i + 0x80) & 0xFF] * 16)
            l1.write_block(offset, out_data, is_dma=False)  # 计算侧写
            dram_dst = 0x8000 + offset
            result = dma.transfer(offset, dram_dst, 16, DmaBaseSel.WEIGHT,
                                  DmaDirection.L1_TO_DRAM)
            assert result is None, f"L1→DRAM 第{i}次失败: {result}"

            # 验证 DRAM 目标位置数据
            # L1→DRAM 读 DMA 侧(非活跃半区)，即之前 DRAM→L1 写入的数据
            # (is_dma=True 读到的是 DMA 侧)
            # 这里 read_block with is_dma=True 读的是非活跃半区
            actual_dram = bytes(dram[dram_dst:dram_dst + 16])
            # DMA 读源是 DMA 侧 = 非活跃半区 = 刚才 DRAM→L1 写入的
            assert actual_dram == data, f"L1→DRAM 第{i}次数据不匹配"

    def test_dma_different_sizes(self):
        """不同大小的传输(16/32/64/128/256字节)依次执行，验证各尺寸正确"""
        dram, l1, dma = self._make_dma()
        sizes = [16, 32, 64, 128, 256]
        current_offset = 0

        for size in sizes:
            # 用递增字节模式填充
            pattern = bytes([b & 0xFF for b in range(size)])
            dram[current_offset:current_offset + size] = pattern
            result = dma.transfer(current_offset, current_offset, size,
                                  DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
            assert result is None, f"传输大小{size}失败: {result}"
            current_offset += size

        # swap 后验证
        l1.swap_buffer()
        current_offset = 0
        for size in sizes:
            expected = bytes([b & 0xFF for b in range(size)])
            actual = bytes(l1.read_block(current_offset, size))
            assert actual == expected, f"大小{size}的传输数据不匹配"
            current_offset += size

    def test_dma_different_base_sels(self):
        """三种基地址选择(WEIGHT/KV/ACT)均正常工作"""
        dram, l1, dma = self._make_dma()
        base_sels = [DmaBaseSel.WEIGHT, DmaBaseSel.KV, DmaBaseSel.ACT]

        for idx, base_sel in enumerate(base_sels):
            # 设置不同的基地址
            base_addr = idx * 0x1000
            dma.set_base(int(base_sel), base_addr)

            # 在 DRAM 对应位置写入数据
            data = bytes([idx * 0x33 + j & 0xFF for j in range(16)])
            dram[base_addr:base_addr + 16] = data

            # 传输: read_offset=0 → 实际 DRAM 地址 = base + 0
            l1_offset = idx * 16
            result = dma.transfer(0, l1_offset, 16, base_sel,
                                  DmaDirection.DRAM_TO_L1)
            assert result is None, f"base_sel={base_sel.name} 传输失败: {result}"

        # 验证
        l1.swap_buffer()
        for idx, base_sel in enumerate(base_sels):
            expected = bytes([idx * 0x33 + j & 0xFF for j in range(16)])
            actual = bytes(l1.read_block(idx * 16, 16))
            assert actual == expected, f"base_sel={base_sel.name} 数据不匹配"

    def test_dma_overwrite_same_l1_region(self):
        """两次写入同一 L1 区域，第二次数据覆盖第一次"""
        dram, l1, dma = self._make_dma()

        # 第一次写入
        data1 = bytes([0xAA] * 32)
        dram[0:32] = data1
        result = dma.transfer(0, 0, 32, DmaBaseSel.WEIGHT,
                              DmaDirection.DRAM_TO_L1)
        assert result is None, "第一次写入失败"

        # 第二次写入同一区域，不同数据
        data2 = bytes([0x55] * 32)
        dram[0:32] = data2
        result = dma.transfer(0, 0, 32, DmaBaseSel.WEIGHT,
                              DmaDirection.DRAM_TO_L1)
        assert result is None, "第二次写入失败"

        # swap 后验证第二次数据生效
        l1.swap_buffer()
        actual = bytes(l1.read_block(0, 32))
        assert actual == data2, "覆盖后数据应为第二次写入的值"
        assert actual != data1, "第一次数据应被覆盖"


# ============================================================
# Barrier 压力测试
# ============================================================


class TestBarrierStress:
    """Barrier 同步压力测试"""

    def test_barrier_4_sequential(self):
        """4次连续 barrier 同步，每次都正确释放和重置"""
        barrier = BarrierUnit(num_pllus=4)
        barrier.set_barrier_mask(0xF)  # 全部4个PLLU参与

        for round_idx in range(4):
            # 所有PLLU到达
            for pllu_id in range(4):
                barrier.arrive(pllu_id, imm=0)

            # tick 直到释放
            for _ in range(20):
                barrier.tick()

            assert barrier.is_released(), f"第{round_idx}轮 barrier 未释放"
            assert not barrier.error_barrier_timeout, \
                f"第{round_idx}轮 barrier 超时"

            # 重置为下一轮
            barrier.reset()
            assert not barrier.is_released(), \
                f"第{round_idx}轮 reset 后 barrier 仍为 released"

    def test_barrier_partial_mask(self):
        """只有2个(共4个)PLLU参与 barrier，非参与者不影响同步"""
        barrier = BarrierUnit(num_pllus=4)
        # 仅 PLLU 0 和 PLLU 1 参与 (mask = 0b0011)
        barrier.set_barrier_mask(0x3)

        # 仅参与者到达
        barrier.arrive(0, imm=0)
        barrier.arrive(1, imm=0)

        for _ in range(20):
            barrier.tick()

        assert barrier.is_released(), "部分掩码 barrier 应释放"

        # PLLU 2 和 3 未到达也不影响
        assert 2 not in barrier.arrived
        assert 3 not in barrier.arrived

    def test_barrier_single_pllu(self):
        """单 PLLU barrier（平凡情况）：到达即释放"""
        barrier = BarrierUnit(num_pllus=1)
        barrier.set_barrier_mask(0x1)

        barrier.arrive(0, imm=0)

        for _ in range(20):
            barrier.tick()

        assert barrier.is_released(), "单 PLLU barrier 应释放"

    def test_barrier_64_pllus(self):
        """64个 PLLU 全部到达后 barrier 正确释放"""
        barrier = BarrierUnit(num_pllus=64)
        all_mask = (1 << 64) - 1
        barrier.set_barrier_mask(all_mask)

        # 所有64个PLLU到达
        for pllu_id in range(64):
            barrier.arrive(pllu_id, imm=0)

        for _ in range(20):
            barrier.tick()

        assert barrier.is_released(), "64 PLLU barrier 应释放"
        assert not barrier.error_barrier_timeout, "不应超时"


# ============================================================
# DMA + Barrier 组合测试
# ============================================================


class TestDmaBarrierCombined:
    """DMA 与 Barrier 组合场景"""

    def test_dma_between_barriers(self):
        """barrier → DMA传输 → barrier → DMA传输，验证同步不干扰DMA"""
        dram = bytearray(1 << 16)
        l1 = L1Sram()
        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: bytes(dram[a:a + s]),
            dram_write=lambda a, d: dram.__setitem__(slice(a, a + len(d)), bytes(d)),
        )
        barrier = BarrierUnit(num_pllus=2)
        barrier.set_barrier_mask(0x3)

        # 第一次 barrier
        barrier.arrive(0, imm=0)
        barrier.arrive(1, imm=0)
        for _ in range(20):
            barrier.tick()
        assert barrier.is_released(), "第一次 barrier 未释放"
        barrier.reset()

        # DMA 传输 1
        data1 = bytes([0xAB] * 16)
        dram[0:16] = data1
        result = dma.transfer(0, 0, 16, DmaBaseSel.WEIGHT,
                              DmaDirection.DRAM_TO_L1)
        assert result is None, "barrier 后 DMA 传输失败"

        # 第二次 barrier
        barrier.arrive(0, imm=0)
        barrier.arrive(1, imm=0)
        for _ in range(20):
            barrier.tick()
        assert barrier.is_released(), "第二次 barrier 未释放"
        barrier.reset()

        # DMA 传输 2
        data2 = bytes([0xCD] * 16)
        dram[16:32] = data2
        result = dma.transfer(16, 16, 16, DmaBaseSel.WEIGHT,
                              DmaDirection.DRAM_TO_L1)
        assert result is None, "第二次 barrier 后 DMA 传输失败"

        # 验证
        l1.swap_buffer()
        assert bytes(l1.read_block(0, 16)) == data1
        assert bytes(l1.read_block(16, 16)) == data2

    def test_tile_barrier_then_dma(self):
        """Tile级别: barrier同步 → L2→L1 DMA传输"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        # 在 L2 准备数据
        l2_data = np.arange(8, dtype=np.float16)
        tile.l2.write_block(0, l2_data.tobytes())

        # 设置 DMA 基地址 (ACT 基地址用于 L2 访问)
        tile.set_dma_bases(weight=0, kv=0, act=0)

        # barrier 同步所有4个 PLLU
        tile.barrier.set_barrier_mask(0xF)
        for pllu_id in range(4):
            tile.barrier.arrive(pllu_id, imm=0)
        for _ in range(20):
            tile.barrier.tick()
        assert tile.barrier.is_released(), "Tile barrier 未释放"
        tile.barrier.reset()

        # barrier 后执行 L2→L1 DMA (使用 L2_DIRECT base_sel)
        for pllu in tile.pllus:
            result = pllu.dma.transfer(
                read_offset=0, write_offset=0,
                length=16, base_sel=DmaBaseSel.L2_DIRECT,
                direction=DmaDirection.L2_TO_L1,
            )
            assert result is None, f"PLLU {pllu.pllu_id} L2→L1 DMA 失败"

        # swap 后验证每个 PLLU 都收到了 L2 数据
        for pllu in tile.pllus:
            pllu.l1.swap_buffer()
            actual = np.frombuffer(
                pllu.l1.read_block(0, 16), dtype=np.float16)
            np.testing.assert_array_equal(actual, l2_data,
                                          err_msg=f"PLLU {pllu.pllu_id} 数据不匹配")


# ============================================================
# L1 内存压力测试
# ============================================================


class TestL1MemoryStress:
    """L1 SRAM 边界和压力测试"""

    def test_l1_fill_all_banks(self):
        """向所有8个bank写入数据，验证bank间隔离（无交叉污染）"""
        l1 = L1Sram()
        # L1 半区 = 32KB = 32768 字节
        # 8 bank, 每 bank 4096 字节
        bank_size = l1.HALF // 8  # 4096

        # 每个bank写入不同模式
        for bank in range(8):
            addr = bank * bank_size
            pattern = bytes([bank & 0xFF] * bank_size)
            l1.write_block(addr, pattern)

        # 验证各 bank 数据独立
        for bank in range(8):
            addr = bank * bank_size
            actual = bytes(l1.read_block(addr, bank_size))
            expected = bytes([bank & 0xFF] * bank_size)
            assert actual == expected, f"Bank {bank} 数据被污染"

    def test_l1_swap_buffer_stress(self):
        """多次 swap_buffer 后验证活跃半区正确切换"""
        l1 = L1Sram()

        # 初始状态: active_buf=0
        assert l1.active_buf == 0

        # 计算侧写入 Buffer A (active_buf=0 时计算侧=Buffer A)
        data_a = bytes([0xAA] * 16)
        l1.write_block(0, data_a, is_dma=False)

        # DMA 侧写入 Buffer B (active_buf=0 时 DMA 侧=Buffer B)
        data_b = bytes([0xBB] * 16)
        l1.write_block(0, data_b, is_dma=True)

        # swap 1: active_buf → 1, 计算侧现在指向 Buffer B
        l1.swap_buffer()
        assert l1.active_buf == 1
        actual = bytes(l1.read_block(0, 16, is_dma=False))
        assert actual == data_b, "swap后计算侧应读到原DMA侧(Buffer B)的数据"

        # swap 2: active_buf → 0, 计算侧回到 Buffer A
        l1.swap_buffer()
        assert l1.active_buf == 0
        actual = bytes(l1.read_block(0, 16, is_dma=False))
        assert actual == data_a, "二次swap后计算侧应回到Buffer A"

        # swap 3: active_buf → 1
        l1.swap_buffer()
        assert l1.active_buf == 1

        # swap 4: active_buf → 0
        l1.swap_buffer()
        assert l1.active_buf == 0
        actual = bytes(l1.read_block(0, 16, is_dma=False))
        assert actual == data_a, "4次swap后数据应不变"

    def test_l1_read_write_interleave(self):
        """交替读写不同地址，验证地址独立性"""
        l1 = L1Sram()
        num_slots = 32  # 32个16字节slot

        # 写入所有 slot
        for i in range(num_slots):
            data = bytes([(i + j) & 0xFF for j in range(16)])
            l1.write_block(i * 16, data)

        # 交替读写: 读 slot i, 写 slot (i+num_slots) — 不同地址
        for i in range(num_slots):
            # 先读
            expected = bytes([(i + j) & 0xFF for j in range(16)])
            actual = bytes(l1.read_block(i * 16, 16))
            assert actual == expected, f"Slot {i} 读取不正确"

            # 再写到不同位置
            new_data = bytes([(0xFF - i - j) & 0xFF for j in range(16)])
            new_addr = (num_slots + i) * 16
            l1.write_block(new_addr, new_data)

        # 验证新写入的数据
        for i in range(num_slots):
            expected = bytes([(0xFF - i - j) & 0xFF for j in range(16)])
            addr = (num_slots + i) * 16
            actual = bytes(l1.read_block(addr, 16))
            assert actual == expected, f"新写入 slot {num_slots + i} 数据不正确"

        # 验证原始数据未被破坏
        for i in range(num_slots):
            expected = bytes([(i + j) & 0xFF for j in range(16)])
            actual = bytes(l1.read_block(i * 16, 16))
            assert actual == expected, f"原始 slot {i} 被意外修改"


# ============================================================
# 集成测试
# ============================================================


class TestIntegration:
    """Tile级别集成测试：微程序驱动"""

    def test_tile_multi_barrier_compute(self):
        """Tile(2x2) 执行 barrier → VEC ADD → barrier → HALT

        验证多个 barrier 之间穿插计算的完整流程:
        1. 第一次 barrier 同步所有 PLLU
        2. VEC ADD 计算
        3. 第二次 barrier 同步
        4. HALT
        """
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        num_pllus = 4

        # 准备输入数据: 每个 PLLU 的 L1 中放入两个向量
        # slot 0: 向量 A, slot 1: 向量 B, slot 2: 输出
        for i, pllu in enumerate(tile.pllus):
            a = np.full(8, float(i + 1), dtype=np.float16)  # [i+1, i+1, ...]
            b = np.full(8, 10.0, dtype=np.float16)           # [10, 10, ...]
            pllu.l1.write_block(0 * 16, a.tobytes())
            pllu.l1.write_block(1 * 16, b.tobytes())

        # 微程序: BARRIER → VEC ADD → BARRIER → HALT
        # VEC_OP imm 编码: bits[3:0]=opcode(0=ADD), bits[11:4]=lane_mask(0xFF)
        vec_add_imm = 0x00 | (0xFF << 4)  # ADD, 全 lane
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),     # R3=0 (A addr slot)
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),     # R4=1 (B addr slot)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=2)),     # R5=2 (out addr slot)
            encode(Instruction(Opcode.BARRIER, imm=0)),              # 第一次 barrier
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4,
                               imm=vec_add_imm)),                    # out = A + B
            encode(Instruction(Opcode.BARRIER, imm=0)),              # 第二次 barrier
            encode(Instruction(Opcode.HALT)),
        ]
        tile.load_program(prog)
        tile.write_pllu_ids()
        tile.barrier.set_barrier_mask(0xF)

        # 执行
        cycles = tile.run(max_cycles=5000)

        # 验证所有 PLLU halt
        for pllu in tile.pllus:
            assert pllu.sequencer.halted, \
                f"PLLU {pllu.pllu_id} 未 halt"

        # 验证计算结果: A + B = (i+1) + 10
        for i, pllu in enumerate(tile.pllus):
            result = np.frombuffer(pllu.l1.read_block(2 * 16, 16),
                                   dtype=np.float16)
            expected = np.full(8, float(i + 1) + 10.0, dtype=np.float16)
            np.testing.assert_array_equal(
                result, expected,
                err_msg=f"PLLU {i} 计算结果不正确")

        # 执行应在合理周期内完成
        assert cycles < 500, f"执行周期过多: {cycles}"
