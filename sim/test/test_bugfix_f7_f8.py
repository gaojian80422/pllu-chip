"""Bug 修复测试: F8(小修复合集)

F8a: VEC SCATTER 冲突检测 — 重复索引时 warnings.warn()
F8b: Tile barrier 超时保护 — 1000 周期未 resume 所有 PLLU 则强制 reset
F8c: DMA 变量名修正 — transfer() 参数 src_offset→read_offset, dst_addr→write_offset
"""
import warnings
import numpy as np
import pytest
from sim.vec import vec_execute, VecOp, LANES
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.l1_sram import L1Sram
from sim.tile import Tile

pytestmark = pytest.mark.smoke


# ========== F8a: VEC SCATTER 冲突检测 ==========

class TestF8aScatterConflict:
    """SCATTER 操作中重复索引应发出 warning"""

    def test_scatter_duplicate_indices_warns(self):
        """SCATTER 索引有重复时应发出 warning"""
        a = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
        # 索引: lane 0 和 lane 1 都写到位置 0 — 冲突
        b = np.array([0, 0, 2, 3, 4, 5, 6, 7], dtype=np.float16)
        with warnings.catch_warnings(record=True) as w:
            warnings.simplefilter("always")
            result = vec_execute(VecOp.SCATTER, a, b)
            scatter_warns = [x for x in w
                             if "scatter" in str(x.message).lower()
                             or "duplicate" in str(x.message).lower()
                             or "conflict" in str(x.message).lower()]
            assert len(scatter_warns) >= 1, "重复索引未产生 warning"

    def test_scatter_no_duplicate_no_warning(self):
        """SCATTER 无重复索引时不应发出 warning"""
        a = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
        b = np.array([0, 1, 2, 3, 4, 5, 6, 7], dtype=np.float16)
        with warnings.catch_warnings(record=True) as w:
            warnings.simplefilter("always")
            vec_execute(VecOp.SCATTER, a, b)
            scatter_warns = [x for x in w
                             if "scatter" in str(x.message).lower()
                             or "duplicate" in str(x.message).lower()
                             or "conflict" in str(x.message).lower()]
            assert len(scatter_warns) == 0, "无冲突时不应有 scatter warning"

    def test_scatter_all_same_index_warns(self):
        """SCATTER 所有 lane 写到同一位置应发出 warning"""
        a = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
        b = np.zeros(8, dtype=np.float16)  # 全部写到位置 0
        with warnings.catch_warnings(record=True) as w:
            warnings.simplefilter("always")
            vec_execute(VecOp.SCATTER, a, b)
            scatter_warns = [x for x in w
                             if "scatter" in str(x.message).lower()
                             or "duplicate" in str(x.message).lower()
                             or "conflict" in str(x.message).lower()]
            assert len(scatter_warns) >= 1, "全部重复索引未产生 warning"


# ========== F8b: Tile barrier 超时保护 ==========

class TestF8bBarrierTimeout:
    """Barrier 释放后 1000 周期内未 resume 所有 PLLU 应强制 reset"""

    def test_barrier_release_cycle_tracked(self):
        """Tile 应记录 barrier 释放时刻"""
        tile = Tile(rows=2, cols=2)
        assert hasattr(tile, '_barrier_release_cycle'), \
            "Tile 缺少 _barrier_release_cycle 属性"
        assert tile._barrier_release_cycle is None

    def test_barrier_normal_reset(self):
        """正常场景: barrier 释放后 PLLU 很快 resume, 正常 reset"""
        tile = Tile(rows=2, cols=2)
        from sim.isa import Opcode, Instruction, encode
        # 每个 PLLU: BARRIER + HALT
        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        tile.load_program(prog)
        tile.write_pllu_ids()
        cycles = tile.run(max_cycles=500)
        assert cycles < 500, "正常 barrier 应快速完成"

    def test_barrier_timeout_forced_reset_warns(self):
        """barrier 释放后超过 1000 周期未全部 resume, 应强制 reset 并发出 warning"""
        tile = Tile(rows=2, cols=2)

        # 手动让所有 PLLU arrive
        for p in tile.pllus:
            tile.barrier.arrive(p.pllu_id, 0)

        # 多次 tick 让 barrier 释放 (release_countdown = 6)
        for _ in range(10):
            tile.barrier.tick()
        assert tile.barrier.is_released(), "barrier 应已释放"

        # 让所有 PLLU stall 在 "barrier" 但阻止 check_wakeup 中的 resume
        # 方式: stall_reason 设为非 barrier, 这样 check_wakeup 不会 resume
        # 但 tile.run 中的 all_resumed 检查看 stall_reason == "barrier"
        # 所以设 stall_reason="barrier" 且覆盖 check_wakeup 使其无效
        for p in tile.pllus:
            p.sequencer.stalled = True
            p.sequencer.stall_reason = "barrier"

        # 禁用 barrier 释放时的自动 resume: 临时替换 check_wakeup
        for p in tile.pllus:
            p.check_wakeup = lambda: None

        with warnings.catch_warnings(record=True) as w:
            warnings.simplefilter("always")
            tile.run(max_cycles=1500)
            timeout_warns = [x for x in w
                             if "barrier" in str(x.message).lower()
                             and "timeout" in str(x.message).lower()]
            assert len(timeout_warns) >= 1, \
                "barrier 超时后未发出 warning"
        # 强制 reset 后 barrier 应已重置
        assert not tile.barrier.is_released(), \
            "barrier 超时 reset 后应处于未释放状态"


# ========== F8c: DMA 变量名修正 ==========

class TestF8cDmaParamRename:
    """DMA transfer() 参数应重命名为 read_offset / write_offset"""

    def test_transfer_accepts_new_param_names(self):
        """transfer() 应接受 read_offset, write_offset 参数名"""
        l1 = L1Sram()
        dram = bytearray(1024)
        dram[:16] = bytes([0xAB] * 16)
        dma = DmaController(l1=l1,
                            dram_read=lambda addr, size: bytes(dram[addr:addr+size]))
        dma.set_base(0, 0)
        # 使用新参数名
        dma.transfer(read_offset=0, write_offset=0, length=16,
                     base_sel=0, direction=DmaDirection.DRAM_TO_L1)
        l1.swap_buffer()
        result = l1.read_block(0, 16)
        assert all(b == 0xAB for b in result)

    def test_transfer_2d_uses_new_names_internally(self):
        """transfer_2d 内部调用 transfer 时应使用新参数名"""
        l1 = L1Sram()
        dram = bytearray(1024)
        for row in range(2):
            for j in range(16):
                dram[row * 32 + j] = row * 16 + j
        dma = DmaController(l1=l1,
                            dram_read=lambda addr, size: bytes(dram[addr:addr+size]))
        dma.set_base(0, 0)
        dma.transfer_2d(
            row_width=16, src_stride=32, dst_stride=16,
            num_rows=2, src_addr=0, dst_addr=0,
            base_sel=0, direction=DmaDirection.DRAM_TO_L1,
        )
        l1.swap_buffer()
        for row in range(2):
            block = l1.read_block(row * 16, 16)
            for j in range(16):
                assert block[j] == row * 16 + j
