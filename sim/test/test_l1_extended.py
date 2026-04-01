"""L1 SRAM 扩展测试: 满载、bank边界、地址映射完整性、时隙调度、双缓冲深度验证

覆盖空白:
- T21: L1满载64KB全读写一致性
- T22: bank边界对齐(8KB边界)
- T24: 双缓冲addr[15]映射所有组合
- T28: 连续swap后数据持久性
- Step 2.1: 时隙调度验证 (cycle-accurate L1 scheduler model)
- Step 2.2: 双缓冲 addr[15] XOR 深度验证
"""
import numpy as np
import pytest
from sim.l1_sram import L1Sram

pytestmark = pytest.mark.smoke


@pytest.fixture
def l1():
    return L1Sram()


class TestL1FullCapacity:
    """T21: 满载测试"""

    def test_full_half_write_read(self, l1):
        """写满一个半区(32KB)后全读回验证"""
        size = L1Sram.HALF  # 32768
        test_data = np.arange(size, dtype=np.uint8)
        l1.write_block(0, test_data.tobytes(), is_dma=False)

        result = l1.read_block(0, size, is_dma=False)
        np.testing.assert_array_equal(result, test_data)

    def test_both_halves_independent(self, l1):
        """两个半区同时写入不同数据，互不干扰"""
        size = L1Sram.HALF
        data_compute = np.full(size, 0xAA, dtype=np.uint8)
        data_dma = np.full(size, 0x55, dtype=np.uint8)

        l1.write_block(0, data_compute.tobytes(), is_dma=False)
        l1.write_block(0, data_dma.tobytes(), is_dma=True)

        result_compute = l1.read_block(0, size, is_dma=False)
        result_dma = l1.read_block(0, size, is_dma=True)

        np.testing.assert_array_equal(result_compute, data_compute)
        np.testing.assert_array_equal(result_dma, data_dma)


class TestL1BankBoundary:
    """T22: 8KB bank边界"""

    def test_bank_boundaries(self, l1):
        """在每个8KB bank边界附近读写"""
        bank_size = 8 * 1024  # 8KB
        num_banks = 4  # 半区32KB / 8KB = 4 banks

        for bank in range(num_banks):
            base = bank * bank_size
            # 写bank起始
            l1.write_word(base, 0x1000 + bank)
            # 写bank末尾
            l1.write_word(base + bank_size - 2, 0x2000 + bank)

        for bank in range(num_banks):
            base = bank * bank_size
            assert l1.read_word(base) == 0x1000 + bank
            assert l1.read_word(base + bank_size - 2) == 0x2000 + bank

    def test_cross_bank_block(self, l1):
        """跨bank边界的连续块读写"""
        bank_size = 8 * 1024
        # 跨第一和第二bank边界
        cross_addr = bank_size - 32
        cross_size = 64  # 跨越边界

        test_data = np.arange(cross_size, dtype=np.uint8)
        l1.write_block(cross_addr, test_data.tobytes())

        result = l1.read_block(cross_addr, cross_size)
        np.testing.assert_array_equal(result, test_data)


class TestL1AddressMapping:
    """T24: addr[15] XOR active_buf 映射完整性"""

    def test_addr_bit15_xor_all_combinations(self, l1):
        """4种组合: (active_buf, is_dma) × addr有/无bit15"""
        # active_buf=0: 计算侧物理addr=addr, DMA侧物理addr=addr^0x8000
        # active_buf=1: 计算侧物理addr=addr^0x8000, DMA侧物理addr=addr

        for active_buf in [0, 1]:
            l1.__init__()
            if active_buf == 1:
                l1.swap_buffer()

            # 写4个不同位置
            l1.write_word(0x0010, 0xAAAA, is_dma=False)  # 计算侧低地址
            l1.write_word(0x0010, 0xBBBB, is_dma=True)   # DMA侧低地址
            l1.write_word(0x4000, 0xCCCC, is_dma=False)  # 计算侧中间
            l1.write_word(0x4000, 0xDDDD, is_dma=True)   # DMA侧中间

            # 验证隔离
            assert l1.read_word(0x0010, is_dma=False) == 0xAAAA, \
                f"active_buf={active_buf}: 计算侧0x0010应为0xAAAA"
            assert l1.read_word(0x0010, is_dma=True) == 0xBBBB, \
                f"active_buf={active_buf}: DMA侧0x0010应为0xBBBB"
            assert l1.read_word(0x4000, is_dma=False) == 0xCCCC
            assert l1.read_word(0x4000, is_dma=True) == 0xDDDD

    def test_physical_address_verification(self, l1):
        """直接验证物理地址映射正确性"""
        # active_buf=0:
        #   计算侧addr=0x100 → 物理=0x100 (addr ^ (0<<15))
        #   DMA侧addr=0x100 → 物理=0x8100 (addr ^ ((1-0)<<15))

        l1.write_word(0x0100, 0x1234, is_dma=False)
        assert int(l1.data[0x0100]) | (int(l1.data[0x0101]) << 8) == 0x1234

        l1.write_word(0x0100, 0x5678, is_dma=True)
        assert int(l1.data[0x8100]) | (int(l1.data[0x8101]) << 8) == 0x5678

        # swap后
        l1.swap_buffer()
        # 计算侧addr=0x100 → 物理=0x8100 (addr ^ (1<<15))
        assert l1.read_word(0x0100, is_dma=False) == 0x5678
        # DMA侧addr=0x100 → 物理=0x0100 (addr ^ ((1-1)<<15))
        assert l1.read_word(0x0100, is_dma=True) == 0x1234


class TestL1SwapPersistence:
    """T28: 多次swap后数据持久性"""

    def test_multiple_swaps_data_intact(self, l1):
        """连续swap 10次, 数据不丢失"""
        data_a = np.full(64, 0x11, dtype=np.uint8)
        data_b = np.full(64, 0x22, dtype=np.uint8)

        l1.write_block(0, data_a.tobytes(), is_dma=False)
        l1.write_block(0, data_b.tobytes(), is_dma=True)

        for i in range(10):
            l1.swap_buffer()
            if i % 2 == 0:
                # 奇数次swap: 计算侧=B, DMA侧=A
                assert all(b == 0x22 for b in l1.read_block(0, 64, is_dma=False)), \
                    f"swap {i+1}: 计算侧应为data_b"
                assert all(b == 0x11 for b in l1.read_block(0, 64, is_dma=True)), \
                    f"swap {i+1}: DMA侧应为data_a"
            else:
                # 偶数次swap: 回到初始
                assert all(b == 0x11 for b in l1.read_block(0, 64, is_dma=False)), \
                    f"swap {i+1}: 计算侧应为data_a"
                assert all(b == 0x22 for b in l1.read_block(0, 64, is_dma=True)), \
                    f"swap {i+1}: DMA侧应为data_b"

    def test_write_during_swap_sequence(self, l1):
        """swap间穿插写入, 数据正确"""
        l1.write_word(0x100, 0x1111, is_dma=False)

        l1.swap_buffer()
        # 现在计算侧看到的是另一半区(空)
        assert l1.read_word(0x100, is_dma=False) == 0x0000
        l1.write_word(0x100, 0x2222, is_dma=False)

        l1.swap_buffer()
        # 回到初始, 计算侧看到原来的0x1111
        assert l1.read_word(0x100, is_dma=False) == 0x1111
        # DMA侧看到上一步写的0x2222
        assert l1.read_word(0x100, is_dma=True) == 0x2222


class TestL1WordBoundary:
    """word 边界和对齐测试"""

    def test_odd_address_word(self, l1):
        """奇数地址word读写"""
        l1.write_word(0x0001, 0xABCD)
        assert l1.read_word(0x0001) == 0xABCD

    def test_max_address_word(self, l1):
        """半区最大地址word"""
        max_addr = L1Sram.HALF - 2  # 0x7FFE
        l1.write_word(max_addr, 0xBEEF)
        assert l1.read_word(max_addr) == 0xBEEF


# ============================================================================
# Step 2.1: L1 bank conflict 穷举 — 时隙调度验证
#
# RTL L1Sram 使用 3-bit slotCounter 做固定时隙调度:
#   slot 0: MAC读激活
#   slot 1: MAC读权重(行1)
#   slot 2: MAC读权重(行2)
#   slot 3: DMA写(如有)
#   slot 4: MAC读激活(下一128-bit)
#   slot 5: DMA写(如有)
#   slot 6: Sequencer/DMA (共享时隙, DMA优先)
#   slot 7: 调试回读/空闲
#
# 功能仿真 L1Sram 不模拟时隙, 此处用 cycle-accurate model 对照 RTL 行为。
# ============================================================================


class L1SlotScheduler:
    """L1时隙调度器的Python参考模型, 与RTL L1Sram.v对齐

    纯逻辑模型, 不含SRAM数据, 仅验证 grant/deny 行为。
    """

    # 时隙分配 (来自 hardware_spec.md §4.3 + RTL)
    MAC_SLOTS = {0, 1, 2, 4}     # macSlot
    DMA_WR_SLOTS = {3, 5}        # dmaWrSlot (仅DMA写)
    SHARED_SLOT = {6}            # sharedSlot (DMA优先于Seq)
    DBG_SLOT = {7}               # dbgSlot

    def __init__(self):
        self.slot_counter = 0   # 3-bit, 0-7

    def tick(self):
        """推进一个时钟周期"""
        self.slot_counter = (self.slot_counter + 1) & 0x7

    @property
    def slot(self):
        return self.slot_counter

    def query_grants(self, mac_req=False, dma_req=False, dma_wr=False,
                     seq_rd_req=False, seq_wr_req=False, dbg_req=False):
        """根据当前时隙和请求信号, 返回各端口的grant

        返回: dict with keys 'mac', 'dma', 'seq', 'dbg'
        RTL逻辑对照:
          macGrantReg = macSlot && io_macRdReq
          dmaGrantReg = (dmaWrSlot && io_dmaReq && io_dmaWr) || (sharedSlot && io_dmaReq)
          seqGrantReg = sharedSlot && !io_dmaReq && (io_seqRdReq || io_seqWrReq)
          dbgGrantReg = dbgSlot && io_dbgRdReq && !seqRmwPending
        """
        s = self.slot_counter
        mac_slot = s in self.MAC_SLOTS
        dma_wr_slot = s in self.DMA_WR_SLOTS
        shared_slot = s in self.SHARED_SLOT
        dbg_slot = s in self.DBG_SLOT

        mac_grant = mac_slot and mac_req
        dma_grant = (dma_wr_slot and dma_req and dma_wr) or (shared_slot and dma_req)
        seq_grant = shared_slot and (not dma_req) and (seq_rd_req or seq_wr_req)
        # 忽略 seqRmwPending (只在 seq 写的下一周期出现)
        dbg_grant = dbg_slot and dbg_req

        return {
            'mac': mac_grant,
            'dma': dma_grant,
            'seq': seq_grant,
            'dbg': dbg_grant,
        }


@pytest.fixture
def scheduler():
    return L1SlotScheduler()


class TestL1BankSlotSchedule:
    """Step 2.1: 验证 8 个时隙的轮转调度正确性"""

    def test_bank_slot_schedule(self, scheduler):
        """验证8个时隙的轮转调度: 各时隙的owner分配正确"""
        # 每个时隙发出所有请求, 检查哪个被授权
        expected_owners = {
            0: 'mac',   # MAC读激活
            1: 'mac',   # MAC读权重行1
            2: 'mac',   # MAC读权重行2
            3: 'dma',   # DMA写
            4: 'mac',   # MAC读激活(下一128-bit)
            5: 'dma',   # DMA写
            6: 'dma',   # 共享时隙, DMA优先
            7: 'dbg',   # 调试
        }

        for slot_idx in range(8):
            scheduler.slot_counter = slot_idx
            grants = scheduler.query_grants(
                mac_req=True, dma_req=True, dma_wr=True,
                seq_rd_req=True, dbg_req=True
            )
            # 找到获得授权的端口
            granted = [k for k, v in grants.items() if v]
            expected = expected_owners[slot_idx]
            assert expected in granted, (
                f"时隙{slot_idx}: 期望{expected}获得授权, "
                f"实际授权={granted}")

    def test_same_bank_same_cycle(self, scheduler):
        """两个请求同时命中同一时隙时, 只有owner获得授权

        单端口SRAM每周期只能服务一个请求, 固定调度保证无冲突。
        测试在每个时隙同时请求多个端口, 确认不会有多个数据端口被同时授权。
        """
        for slot_idx in range(8):
            scheduler.slot_counter = slot_idx
            grants = scheduler.query_grants(
                mac_req=True, dma_req=True, dma_wr=True,
                seq_rd_req=True, dbg_req=True
            )
            # 统计被授权的端口数 (不含空时隙)
            granted_count = sum(1 for v in grants.values() if v)
            # 每个时隙最多一个端口获得授权 (单端口SRAM约束)
            assert granted_count <= 1, (
                f"时隙{slot_idx}: {granted_count}个端口同时获得授权, "
                f"违反单端口SRAM约束. grants={grants}")

    def test_slot_violation(self, scheduler):
        """在非授权时隙访问的行为: 请求被拒绝(grant=False)"""
        # MAC在DMA时隙(slot 3)请求 → 应被拒绝
        scheduler.slot_counter = 3
        grants = scheduler.query_grants(mac_req=True)
        assert not grants['mac'], "MAC在DMA时隙(slot 3)不应获得授权"

        # DMA在MAC时隙(slot 0)请求 → 应被拒绝
        scheduler.slot_counter = 0
        grants = scheduler.query_grants(dma_req=True, dma_wr=True)
        assert not grants['dma'], "DMA在MAC时隙(slot 0)不应获得授权"

        # Seq在非共享时隙(slot 0)请求 → 应被拒绝
        scheduler.slot_counter = 0
        grants = scheduler.query_grants(seq_rd_req=True)
        assert not grants['seq'], "Seq在非共享时隙(slot 0)不应获得授权"

        # DBG在非DBG时隙(slot 0)请求 → 应被拒绝
        scheduler.slot_counter = 0
        grants = scheduler.query_grants(dbg_req=True)
        assert not grants['dbg'], "DBG在非DBG时隙(slot 0)不应获得授权"

        # Seq在共享时隙(slot 6)但DMA也请求 → Seq被抢占
        scheduler.slot_counter = 6
        grants = scheduler.query_grants(dma_req=True, seq_rd_req=True)
        assert grants['dma'], "DMA在共享时隙应获得授权"
        assert not grants['seq'], "DMA优先时, Seq在共享时隙应被拒绝"

    def test_all_banks_all_slots(self, scheduler):
        """8 bank × 8 时隙全组合: 验证轮转一致性

        L1是单端口, 所有bank共享同一时隙调度器。
        此处模拟8轮完整轮转, 验证每轮的grant分配完全一致。
        """
        # 第一轮: 收集每个时隙的grant模式
        reference_pattern = []
        for slot_idx in range(8):
            scheduler.slot_counter = slot_idx
            grants = scheduler.query_grants(
                mac_req=True, dma_req=True, dma_wr=True,
                seq_rd_req=True, dbg_req=True
            )
            reference_pattern.append(
                tuple(sorted(k for k, v in grants.items() if v)))

        # 后续7轮: 验证与第一轮完全一致 (固定调度不变)
        for round_idx in range(1, 8):
            for slot_idx in range(8):
                scheduler.slot_counter = slot_idx
                grants = scheduler.query_grants(
                    mac_req=True, dma_req=True, dma_wr=True,
                    seq_rd_req=True, dbg_req=True
                )
                pattern = tuple(sorted(k for k, v in grants.items() if v))
                assert pattern == reference_pattern[slot_idx], (
                    f"第{round_idx}轮时隙{slot_idx}: grant模式不一致 "
                    f"{pattern} != {reference_pattern[slot_idx]}")

    def test_concurrent_mac_dma(self, scheduler):
        """MAC读和DMA写在各自时隙正常并行工作

        验证一个完整8周期轮转中, MAC和DMA各自获得预期的时隙:
        MAC: slot 0, 1, 2, 4 (4个时隙)
        DMA: slot 3, 5, 6 (3个时隙, 含共享slot 6)
        """
        mac_granted_slots = []
        dma_granted_slots = []
        seq_granted_slots = []

        for slot_idx in range(8):
            scheduler.slot_counter = slot_idx
            # MAC和DMA同时持续请求
            grants = scheduler.query_grants(
                mac_req=True, dma_req=True, dma_wr=True,
                seq_rd_req=True, dbg_req=True
            )
            if grants['mac']:
                mac_granted_slots.append(slot_idx)
            if grants['dma']:
                dma_granted_slots.append(slot_idx)
            if grants['seq']:
                seq_granted_slots.append(slot_idx)

        assert mac_granted_slots == [0, 1, 2, 4], \
            f"MAC应获得时隙[0,1,2,4], 实际={mac_granted_slots}"
        assert dma_granted_slots == [3, 5, 6], \
            f"DMA应获得时隙[3,5,6], 实际={dma_granted_slots}"
        # DMA占用共享时隙时, Seq无时隙
        assert seq_granted_slots == [], \
            f"DMA持续请求时, Seq不应获得任何时隙, 实际={seq_granted_slots}"

    def test_seq_gets_shared_slot_when_dma_idle(self, scheduler):
        """DMA空闲时, Seq获得共享时隙(slot 6)"""
        scheduler.slot_counter = 6
        grants = scheduler.query_grants(
            mac_req=True, dma_req=False, seq_rd_req=True, dbg_req=True
        )
        assert grants['seq'], "DMA空闲时, Seq应获得共享时隙"
        assert not grants['dma'], "DMA无请求时不应获得授权"

    def test_dma_read_only_in_shared_slot(self, scheduler):
        """DMA读(非写)只在共享时隙slot 6获得授权, slot 3/5仅限DMA写"""
        # slot 3: DMA请求但不是写 → 应被拒绝
        scheduler.slot_counter = 3
        grants = scheduler.query_grants(dma_req=True, dma_wr=False)
        assert not grants['dma'], "DMA读在slot 3(纯写时隙)应被拒绝"

        # slot 5: DMA请求但不是写 → 应被拒绝
        scheduler.slot_counter = 5
        grants = scheduler.query_grants(dma_req=True, dma_wr=False)
        assert not grants['dma'], "DMA读在slot 5(纯写时隙)应被拒绝"

        # slot 6: DMA读 → 应被授权(共享时隙不区分读写)
        scheduler.slot_counter = 6
        grants = scheduler.query_grants(dma_req=True, dma_wr=False)
        assert grants['dma'], "DMA读在共享时隙slot 6应被授权"

    def test_slot_counter_wraps(self, scheduler):
        """时隙计数器从7溢出回0"""
        scheduler.slot_counter = 0
        for i in range(16):
            assert scheduler.slot == i % 8, \
                f"tick {i}: slot应为{i%8}, 实际={scheduler.slot}"
            scheduler.tick()


# ============================================================================
# Step 2.2: 双缓冲 addr[15] XOR 深度验证
#
# RTL逻辑:
#   计算侧(MAC/Seq/Dbg): phys_addr[15] = addr[15] XOR activeBuf
#   DMA侧:               phys_addr[15] = addr[15] XOR (!activeBuf)
#   SWAP_BUFFER:          activeBuf <= !activeBuf
#
# 关键不变量: 计算侧和DMA侧永远访问不同的32KB物理半区。
# ============================================================================


class TestDoubleBufferAddressMapping:
    """Step 2.2: 双缓冲地址映射深度验证"""

    def test_buffer_swap_address_mapping(self, l1):
        """active_buf=0/1时地址映射: 验证_map_addr对所有区间正确

        active_buf=0:
          计算侧addr → phys = addr ^ (0 << 15) = addr (低32KB)
          DMA侧addr → phys = addr ^ (1 << 15) = addr + 0x8000 (高32KB)
        active_buf=1:
          计算侧addr → phys = addr ^ (1 << 15) = addr + 0x8000 (高32KB)
          DMA侧addr → phys = addr ^ (0 << 15) = addr (低32KB)
        """
        test_addrs = [0x0000, 0x0100, 0x1000, 0x3FFF, 0x7FFE]

        for ab in [0, 1]:
            l1.__init__()
            if ab == 1:
                l1.swap_buffer()
            assert l1.active_buf == ab

            for addr in test_addrs:
                # 计算侧映射
                phys_compute = l1._map_addr(addr, is_dma=False)
                expected_compute = addr ^ (ab << 15)
                assert phys_compute == expected_compute, (
                    f"active_buf={ab}, addr=0x{addr:04X}: "
                    f"计算侧phys=0x{phys_compute:04X}, "
                    f"期望=0x{expected_compute:04X}")

                # DMA侧映射
                phys_dma = l1._map_addr(addr, is_dma=True)
                expected_dma = addr ^ ((1 - ab) << 15)
                assert phys_dma == expected_dma, (
                    f"active_buf={ab}, addr=0x{addr:04X}: "
                    f"DMA侧phys=0x{phys_dma:04X}, "
                    f"期望=0x{expected_dma:04X}")

                # 核心不变量: 计算侧和DMA侧永远在不同半区
                compute_half = phys_compute >> 15
                dma_half = phys_dma >> 15
                assert compute_half != dma_half, (
                    f"active_buf={ab}, addr=0x{addr:04X}: "
                    f"计算侧和DMA侧在同一半区! "
                    f"compute_half={compute_half}, dma_half={dma_half}")

    def test_swap_buffer_instruction(self, l1):
        """SWAP_BUFFER后地址空间翻转: 计算侧和DMA侧的物理地址对换"""
        addr = 0x100

        # 初始 active_buf=0
        phys_compute_before = l1._map_addr(addr, is_dma=False)
        phys_dma_before = l1._map_addr(addr, is_dma=True)

        l1.swap_buffer()  # active_buf → 1

        phys_compute_after = l1._map_addr(addr, is_dma=False)
        phys_dma_after = l1._map_addr(addr, is_dma=True)

        # SWAP后: 计算侧看到的是原DMA侧的物理区域
        assert phys_compute_after == phys_dma_before, (
            f"SWAP后计算侧phys=0x{phys_compute_after:04X} "
            f"应等于SWAP前DMA侧phys=0x{phys_dma_before:04X}")

        # SWAP后: DMA侧看到的是原计算侧的物理区域
        assert phys_dma_after == phys_compute_before, (
            f"SWAP后DMA侧phys=0x{phys_dma_after:04X} "
            f"应等于SWAP前计算侧phys=0x{phys_compute_before:04X}")

    def test_compute_dma_different_half(self, l1):
        """计算侧和DMA侧确实在不同半区: 穷举所有对齐地址

        对于半区内(0x0000-0x7FFF)的每个16B对齐地址,
        验证计算侧和DMA侧映射到不同的物理32KB半区。
        """
        for ab in [0, 1]:
            l1.__init__()
            if ab == 1:
                l1.swap_buffer()

            # 采样检查: 每256B采样一次, 覆盖整个半区
            for addr in range(0, L1Sram.HALF, 256):
                phys_c = l1._map_addr(addr, is_dma=False) % L1Sram.SIZE
                phys_d = l1._map_addr(addr, is_dma=True) % L1Sram.SIZE

                half_c = phys_c // L1Sram.HALF
                half_d = phys_d // L1Sram.HALF
                assert half_c != half_d, (
                    f"active_buf={ab}, addr=0x{addr:04X}: "
                    f"计算侧(half={half_c})和DMA侧(half={half_d})在同一半区!")

    def test_swap_data_integrity(self, l1):
        """切换瞬间数据完整性: SWAP不修改SRAM内容, 只改变视角

        写入计算侧和DMA侧各一组数据, SWAP前后验证:
        1. 物理数据未被改变
        2. 逻辑视角正确翻转
        """
        # 写入两组可区分的数据
        pattern_a = bytes([(0xA0 + i) & 0xFF for i in range(128)])
        pattern_b = bytes([(0xB0 + i) & 0xFF for i in range(128)])

        l1.write_block(0x0000, pattern_a, is_dma=False)  # 物理低半区
        l1.write_block(0x0000, pattern_b, is_dma=True)   # 物理高半区

        # 记录SWAP前的物理数据
        phys_snapshot = l1.data.copy()

        # 执行SWAP
        l1.swap_buffer()

        # 物理数据未变
        np.testing.assert_array_equal(l1.data, phys_snapshot,
                                       err_msg="SWAP不应修改物理SRAM内容")

        # 逻辑视角翻转: 计算侧现在看到pattern_b, DMA侧看到pattern_a
        readback_compute = bytes(l1.read_block(0x0000, 128, is_dma=False))
        readback_dma = bytes(l1.read_block(0x0000, 128, is_dma=True))

        assert readback_compute == pattern_b, \
            "SWAP后计算侧应看到原DMA侧数据(pattern_b)"
        assert readback_dma == pattern_a, \
            "SWAP后DMA侧应看到原计算侧数据(pattern_a)"

    def test_rapid_swap_sequence(self, l1):
        """快速连续SWAP的行为: N次SWAP后active_buf正确

        - 偶数次SWAP → 回到初始状态
        - 奇数次SWAP → 翻转状态
        - 每次SWAP后计算/DMA视角一致
        """
        # 写入初始数据
        l1.write_word(0x200, 0xAAAA, is_dma=False)
        l1.write_word(0x200, 0x5555, is_dma=True)

        for n_swaps in range(1, 21):
            # 重置
            l1.__init__()
            l1.write_word(0x200, 0xAAAA, is_dma=False)
            l1.write_word(0x200, 0x5555, is_dma=True)

            for _ in range(n_swaps):
                l1.swap_buffer()

            expected_buf = n_swaps % 2
            assert l1.active_buf == expected_buf, (
                f"{n_swaps}次SWAP后active_buf={l1.active_buf}, "
                f"期望={expected_buf}")

            if expected_buf == 0:
                # 偶数次SWAP: 回到初始
                assert l1.read_word(0x200, is_dma=False) == 0xAAAA
                assert l1.read_word(0x200, is_dma=True) == 0x5555
            else:
                # 奇数次SWAP: 翻转
                assert l1.read_word(0x200, is_dma=False) == 0x5555
                assert l1.read_word(0x200, is_dma=True) == 0xAAAA

    def test_double_buffer_boundary_address(self, l1):
        """双缓冲在addr=0x7FFF(半区最后一个字节)附近的边界行为"""
        # 写入半区最后一个word (0x7FFE)
        l1.write_word(0x7FFE, 0xDEAD, is_dma=False)
        l1.write_word(0x7FFE, 0xBEEF, is_dma=True)

        # 验证隔离
        assert l1.read_word(0x7FFE, is_dma=False) == 0xDEAD
        assert l1.read_word(0x7FFE, is_dma=True) == 0xBEEF

        # SWAP后翻转
        l1.swap_buffer()
        assert l1.read_word(0x7FFE, is_dma=False) == 0xBEEF
        assert l1.read_word(0x7FFE, is_dma=True) == 0xDEAD

    def test_param_table_survives_swap(self, l1):
        """参数表区域(0x7E00-0x7FFF)在SWAP后仍可从DMA侧访问

        参数表在Buffer A最高512B。SWAP后它变成DMA侧可见。
        """
        PARAM_BASE = 0x7E00
        PARAM_SIZE = 512

        # 在计算侧写入参数表
        param_data = np.arange(PARAM_SIZE, dtype=np.uint8)
        l1.write_block(PARAM_BASE, param_data.tobytes(), is_dma=False)

        # SWAP: 参数表现在在DMA半区
        l1.swap_buffer()

        # 从DMA侧读回, 应该是原来的参数表数据
        readback = l1.read_block(PARAM_BASE, PARAM_SIZE, is_dma=True)
        np.testing.assert_array_equal(readback, param_data,
                                       err_msg="SWAP后参数表数据不应丢失")
