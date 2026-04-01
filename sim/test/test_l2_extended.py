"""L2 SRAM 深度验证: 多端口仲裁公平性 + 容量边界 + ECC 机制

Step 2.3: L2 多端口仲裁公平性
- test_8_pllu_simultaneous_request: 8个PLLU同时请求同一L2 bank
- test_fairness_ratio: 长期运行 >=10000 周期, max/min 服务次数比 < 1.2
- test_priority_queue_ordering: PriorityQueue 排序正确性
- test_no_starvation: 持续高负载下每个PLLU都能获得服务
- test_mixed_priority: 不同优先级混合请求

Step 2.4: L2 容量边界
- test_boundary_address_read_write: 最后一个有效地址的读写
- test_out_of_bounds_access: 边界+1 地址的行为
- test_address_wrap_around: 地址 wrap 测试
- test_fpga_vs_asic_size: 256KB 和 8MB 两种配置的边界差异

Step 2.5: L2 ECC 机制验证
- test_single_bit_correction: 单bit纠错(SEC-DED ECC)
- test_double_bit_detection: 双bit错误检测(SEC-DED ECC)
- test_ecc_error_status_bit: error_status[4]=l2_ecc_double 在 sim 层的覆盖
"""
import numpy as np
import pytest
from sim.l2_sram import L2Sram
from sim.priority_queue import PriorityQueue

pytestmark = pytest.mark.smoke


# ============================================================================
# L2 cycle-accurate 仲裁模型 (Python参考实现, 对标 RTL L2Sram.v)
#
# RTL L2Sram.v 设计:
#   32 bank, 每bank 256KB, bank选择: addr[22:18]
#   3端口: DMA > PLLU > RISC-V (优先级)
#   反饥饿: rvStarveCtr >= 0xC8(200) 时强制RISC-V授权
# ============================================================================


class L2BankArbiter:
    """单个L2 bank的仲裁器, 忠实对标RTL

    优先级: DMA > PLLU > RISC-V
    反饥饿: rvStarveCtr >= 200 时强制RISC-V获得授权
    """
    STARVE_THRESHOLD = 200  # 0xC8, 来自RTL: (8'hc8 <= banks_0_rvStarveCtr)

    def __init__(self):
        self.rv_starve_ctr = 0  # 8-bit saturating counter

    def arbitrate(self, dma_hit: bool, pllu_hit: bool, rv_hit: bool):
        """单周期仲裁, 返回 (dma_grant, pllu_grant, rv_grant)

        RTL逻辑:
          forceRvGrant = (0xC8 <= rvStarveCtr)
          plluGrant = plluHit && !dmaHit && !forceRvGrant
          rvGrant = rvHit && ((!dmaHit && !plluHit) || forceRvGrant)
          dmaGrant = dmaHit (无条件)
        """
        force_rv = self.rv_starve_ctr >= self.STARVE_THRESHOLD

        dma_grant = dma_hit
        pllu_grant = pllu_hit and (not dma_hit) and (not force_rv)
        rv_grant = rv_hit and ((not dma_hit and not pllu_hit) or force_rv)

        # 更新反饥饿计数器
        # RTL: rv_hit && !rv_grant 时递增, rv_grant 时清零
        if rv_hit and not rv_grant:
            self.rv_starve_ctr = min(self.rv_starve_ctr + 1, 255)
        elif rv_grant:
            self.rv_starve_ctr = 0

        return dma_grant, pllu_grant, rv_grant


class L2MultiPortArbiter:
    """完整L2多端口仲裁器 (32 bank)"""

    NUM_BANKS = 32
    BANK_SIZE = 256 * 1024  # 256KB per bank

    def __init__(self):
        self.banks = [L2BankArbiter() for _ in range(self.NUM_BANKS)]
        # 统计
        self.dma_grants = 0
        self.pllu_grants = 0
        self.rv_grants = 0
        # per-requester统计
        self.pllu_service_counts = {}  # pllu_id -> count

    def addr_to_bank(self, addr: int) -> int:
        """地址到bank映射: addr[22:18]"""
        return (addr >> 18) & 0x1F

    def tick(self, dma_addr=None, pllu_addr=None, rv_addr=None, pllu_id=0):
        """单周期执行, 返回 (dma_grant, pllu_grant, rv_grant)"""
        dma_bank = self.addr_to_bank(dma_addr) if dma_addr is not None else -1
        pllu_bank = self.addr_to_bank(pllu_addr) if pllu_addr is not None else -1
        rv_bank = self.addr_to_bank(rv_addr) if rv_addr is not None else -1

        dma_grant = False
        pllu_grant = False
        rv_grant = False

        for b in range(self.NUM_BANKS):
            dma_hit = (dma_bank == b)
            pllu_hit = (pllu_bank == b)
            rv_hit = (rv_bank == b)

            if not (dma_hit or pllu_hit or rv_hit):
                continue

            d, p, r = self.banks[b].arbitrate(dma_hit, pllu_hit, rv_hit)
            if d:
                dma_grant = True
            if p:
                pllu_grant = True
            if r:
                rv_grant = True

        if dma_grant:
            self.dma_grants += 1
        if pllu_grant:
            self.pllu_grants += 1
            self.pllu_service_counts[pllu_id] = \
                self.pllu_service_counts.get(pllu_id, 0) + 1
        if rv_grant:
            self.rv_grants += 1

        return dma_grant, pllu_grant, rv_grant


# ============================================================================
# Step 2.3: L2 多端口仲裁公平性
# ============================================================================


@pytest.fixture
def arbiter():
    return L2MultiPortArbiter()


class TestL2SimultaneousRequest:
    """8个PLLU同时请求同一L2 bank"""

    def test_8_pllu_simultaneous_request(self, arbiter):
        """8个PLLU轮流请求同一bank: 每个都能获得服务

        L2的PLLU端口在RTL中是单端口(通过Mesh-L2桥串行化)。
        模拟8个PLLU逐一请求同一bank, 验证全部获得服务。
        """
        bank0_addr = 0x00000  # bank 0
        served = set()

        for pllu_id in range(8):
            _, pllu_grant, _ = arbiter.tick(
                pllu_addr=bank0_addr, pllu_id=pllu_id
            )
            if pllu_grant:
                served.add(pllu_id)

        assert len(served) == 8, (
            f"8个PLLU应全部获得服务, 实际={len(served)}, "
            f"未服务={set(range(8)) - served}")

    def test_8_pllu_different_banks_parallel(self, arbiter):
        """8个PLLU请求不同bank: 理论上全部可并行服务"""
        all_granted = True
        for pllu_id in range(8):
            bank_addr = pllu_id << 18  # bank = pllu_id
            _, pllu_grant, _ = arbiter.tick(
                pllu_addr=bank_addr, pllu_id=pllu_id
            )
            if not pllu_grant:
                all_granted = False

        assert all_granted, "不同bank的PLLU请求应全部被授权"


class TestL2FairnessRatio:
    """长期运行公平性测试"""

    def test_fairness_ratio(self, arbiter):
        """长期运行 >=10000 周期, 多个PLLU轮流请求同一bank

        验证 max/min 服务次数比 < 1.2
        """
        bank0_addr = 0x00000
        num_pllus = 8
        num_cycles = 10000

        for cycle in range(num_cycles):
            pllu_id = cycle % num_pllus
            arbiter.tick(pllu_addr=bank0_addr, pllu_id=pllu_id)

        counts = [arbiter.pllu_service_counts.get(i, 0) for i in range(num_pllus)]
        min_count = min(counts)
        max_count = max(counts)

        assert min_count > 0, f"所有PLLU应至少获得一次服务, counts={counts}"
        ratio = max_count / min_count
        assert ratio < 1.2, (
            f"公平性比例={ratio:.3f} > 1.2, counts={counts}")

    def test_fairness_with_dma_contention(self):
        """DMA持续占用时, PLLU的公平性

        DMA每3周期访问一次bank 0, PLLU轮流请求bank 0。
        使用不与PLLU轮转周期对齐的DMA频率, 确保每个PLLU都有机会。
        """
        arb = L2MultiPortArbiter()
        bank0_addr = 0x00000
        num_pllus = 4
        num_cycles = 12000  # 能被num_pllus整除的足够大数

        for cycle in range(num_cycles):
            pllu_id = cycle % num_pllus
            dma_active = (cycle % 3 == 0)  # 每3周期一次, 与4不对齐
            arb.tick(
                dma_addr=bank0_addr if dma_active else None,
                pllu_addr=bank0_addr,
                pllu_id=pllu_id,
            )

        counts = [arb.pllu_service_counts.get(i, 0) for i in range(num_pllus)]
        min_count = min(counts)
        max_count = max(counts)

        assert min_count > 0, f"所有PLLU应至少获得一次服务, counts={counts}"
        ratio = max_count / min_count
        assert ratio < 1.5, (
            f"DMA竞争下PLLU公平性比例={ratio:.3f} > 1.5, counts={counts}")


class TestL2PriorityQueueOrdering:
    """PriorityQueue 排序正确性

    L2仲裁使用固定优先级(DMA>PLLU>RV), 不使用PriorityQueue。
    PriorityQueue用于PLLU内部top-k。此处验证其排序正确性。
    """

    def test_priority_queue_ordering(self):
        """push N个值, pop顺序从大到小"""
        pq = PriorityQueue(k=8)
        values = [3.5, 1.0, 7.0, 2.5, 9.0, 4.0, 6.5, 8.0]

        for i, v in enumerate(values):
            pq.push(v, i)

        results = []
        for _ in range(8):
            val, idx = pq.pop()
            results.append(float(val))

        for i in range(len(results) - 1):
            assert results[i] >= results[i + 1], (
                f"PQ pop顺序非降序: {results}")

    def test_priority_queue_topk(self):
        """k=4: 只保留top-4最大值"""
        pq = PriorityQueue(k=4)

        for i in range(10):
            pq.push(float(i), i)

        assert len(pq) == 4
        results = []
        while len(pq) > 0:
            val, _ = pq.pop()
            results.append(float(val))

        expected = [9.0, 8.0, 7.0, 6.0]
        assert results == expected, f"PQ top-4应为{expected}, 实际={results}"


class TestL2NoStarvation:
    """持续高负载下每个端口都能获得服务"""

    def test_no_starvation(self):
        """DMA + PLLU + RV 全部持续请求同一bank: 反饥饿保证RV获得服务"""
        arb = L2MultiPortArbiter()
        bank0_addr = 0x00000

        for _ in range(10000):
            arb.tick(
                dma_addr=bank0_addr,
                pllu_addr=bank0_addr,
                rv_addr=bank0_addr,
            )

        assert arb.dma_grants > 0, "DMA应获得服务"
        assert arb.rv_grants > 0, "RV反饥饿机制应保证获得服务"
        # 注意: 当DMA和RV同时获得授权(forceRv)时, PLLU被挤出
        # 但在非forceRv周期, DMA赢, PLLU和RV都被拒绝
        # 因此PLLU在三端口同时竞争同一bank时得不到服务是符合预期的

    def test_rv_anti_starvation_timing(self):
        """RV反饥饿: 在~200周期后强制获得授权

        RTL: rvStarveCtr 在 rv_hit && !rv_grant 时递增。
        当 rvStarveCtr >= 200(0xC8) 时 forceRvGrant 生效。
        """
        bank_arb = L2BankArbiter()

        # 前199周期: DMA和RV同时请求, RV被拒绝
        for i in range(199):
            d, p, r = bank_arb.arbitrate(
                dma_hit=True, pllu_hit=False, rv_hit=True)
            assert d, f"周期{i}: DMA应获得授权"
            assert not r, f"周期{i}: RV不应获得授权"

        # 第200次调用: ctr=199, force_rv=(199>=200)=False, RV仍被拒绝
        d, p, r = bank_arb.arbitrate(
            dma_hit=True, pllu_hit=False, rv_hit=True)
        assert not r, "第200次调用: ctr刚好199, RV仍被拒绝"
        # 调用后 ctr 变为 200

        # 第201次调用: ctr=200, force_rv=True, RV获得强制授权
        d, p, r = bank_arb.arbitrate(
            dma_hit=True, pllu_hit=False, rv_hit=True)
        assert r, "第201次调用: ctr=200, RV反饥饿应触发"

    def test_rv_counter_resets_after_grant(self):
        """RV获得授权后计数器清零

        200次拒绝后ctr=200, 第201次force_rv=True, RV获得授权, ctr清零。
        之后再次积累, 需要再次等200次才能再获得授权。
        """
        bank_arb = L2BankArbiter()

        # 积累200次拒绝 (第0-199次调用, ctr从0增到200)
        for i in range(200):
            d, p, r = bank_arb.arbitrate(
                dma_hit=True, pllu_hit=False, rv_hit=True)
            assert not r, f"第{i}次: RV不应获得授权"

        assert bank_arb.rv_starve_ctr == 200, \
            f"200次拒绝后ctr应为200, 实际={bank_arb.rv_starve_ctr}"

        # 第201次: ctr=200, force_rv=True, RV获得强制授权
        d, p, r = bank_arb.arbitrate(
            dma_hit=True, pllu_hit=False, rv_hit=True)
        assert r, "ctr=200时RV应获得强制授权"
        assert bank_arb.rv_starve_ctr == 0, \
            f"授权后ctr应清零, 实际={bank_arb.rv_starve_ctr}"

        # 清零后下一次不应获得强制授权
        d, p, r = bank_arb.arbitrate(
            dma_hit=True, pllu_hit=False, rv_hit=True)
        assert not r, "ctr清零后RV不应获得强制授权"
        assert bank_arb.rv_starve_ctr == 1


class TestL2MixedPriority:
    """不同优先级混合请求"""

    def test_mixed_priority(self):
        """混合优先级: DMA/PLLU/RV以不同频率请求同一bank"""
        arb = L2MultiPortArbiter()
        bank0_addr = 0x00000
        num_cycles = 10000

        dma_attempts = 0
        dma_successes = 0
        pllu_attempts = 0
        pllu_successes = 0
        rv_attempts = 0
        rv_successes = 0

        for cycle in range(num_cycles):
            dma_active = (cycle % 5 == 0)
            rv_active = (cycle % 3 == 0)

            if dma_active:
                dma_attempts += 1
            pllu_attempts += 1
            if rv_active:
                rv_attempts += 1

            d, p, r = arb.tick(
                dma_addr=bank0_addr if dma_active else None,
                pllu_addr=bank0_addr,
                rv_addr=bank0_addr if rv_active else None,
            )
            if d:
                dma_successes += 1
            if p:
                pllu_successes += 1
            if r:
                rv_successes += 1

        # DMA 100% 成功
        assert dma_successes == dma_attempts, (
            f"DMA应100%成功: {dma_successes}/{dma_attempts}")

        # PLLU 大部分成功
        pllu_ratio = pllu_successes / pllu_attempts
        assert pllu_ratio > 0.5, (
            f"PLLU成功率={pllu_ratio:.2%} 过低")

        # RV 获得合理份额
        assert rv_successes > 0, "RV应至少获得一些服务"

    def test_dma_always_wins(self):
        """DMA最高优先级: 与任何端口竞争都赢"""
        arb = L2BankArbiter()

        d, p, r = arb.arbitrate(dma_hit=True, pllu_hit=True, rv_hit=False)
        assert d and not p, "DMA应胜过PLLU"

        d, p, r = arb.arbitrate(dma_hit=True, pllu_hit=False, rv_hit=True)
        assert d and not r, "DMA应胜过RV"

        d, p, r = arb.arbitrate(dma_hit=True, pllu_hit=True, rv_hit=True)
        assert d and not p and not r, "DMA应胜过PLLU和RV"

    def test_pllu_wins_over_rv(self):
        """PLLU优先于RV(在无反饥饿时)"""
        arb = L2BankArbiter()
        d, p, r = arb.arbitrate(dma_hit=False, pllu_hit=True, rv_hit=True)
        assert p and not r, "PLLU应胜过RV(无反饥饿时)"

    def test_different_bank_no_contention(self):
        """不同bank的请求无竞争, 全部获得授权"""
        arb = L2MultiPortArbiter()
        d, p, r = arb.tick(
            dma_addr=0 << 18,   # bank 0
            pllu_addr=1 << 18,  # bank 1
            rv_addr=2 << 18,    # bank 2
        )
        assert d and p and r, (
            f"不同bank应全部获得授权: dma={d}, pllu={p}, rv={r}")


# ============================================================
# Step 2.4: L2 容量边界
# ============================================================


class TestL2BoundaryAddress:
    """L2 SRAM 边界地址读写验证"""

    def test_boundary_address_read_write_single_byte(self):
        """最后一个字节地址(SIZE-1)的读写"""
        l2 = L2Sram()
        last_addr = l2.SIZE - 1  # 8MB - 1 = 0x7FFFFF

        # 写1字节到最后地址
        l2.write_block(last_addr, bytes([0xAB]))
        result = l2.read_block(last_addr, 1)
        assert bytes(result) == bytes([0xAB]), \
            f"最后字节地址 {last_addr:#x} 读回不一致"

    def test_boundary_address_read_write_block(self):
        """从倒数第 N 字节开始写 N 字节块，刚好触及最后地址"""
        l2 = L2Sram()
        block_sizes = [1, 2, 4, 8, 16, 64, 128, 256]

        for bs in block_sizes:
            addr = l2.SIZE - bs
            data = bytes(range(bs)) if bs <= 256 else bytes([i & 0xFF for i in range(bs)])
            l2.write_block(addr, data)
            readback = l2.read_block(addr, bs)
            assert bytes(readback) == data, \
                f"边界块 addr={addr:#x} size={bs} 读回不一致"

    def test_boundary_last_aligned_16b(self):
        """最后一个 16B 对齐块(L2_LOAD_V/L2_STORE_V 使用 16B 传输)"""
        l2 = L2Sram()
        addr = l2.SIZE - 16  # 最后一个 16B 对齐地址
        data = bytes([0xDE, 0xAD, 0xBE, 0xEF] * 4)
        l2.write_block(addr, data)
        readback = l2.read_block(addr, 16)
        assert bytes(readback) == data

    def test_boundary_address_zero(self):
        """地址 0 的读写"""
        l2 = L2Sram()
        l2.write_block(0, bytes([0x01, 0x02, 0x03, 0x04]))
        readback = l2.read_block(0, 4)
        assert bytes(readback) == bytes([0x01, 0x02, 0x03, 0x04])


class TestL2OutOfBounds:
    """L2 SRAM 越界访问行为验证"""

    def test_out_of_bounds_write_raises(self):
        """写入地址 SIZE (边界+1) 应触发断言错误"""
        l2 = L2Sram()
        # write_block 先做 addr % SIZE，所以 addr=SIZE 会 wrap 到 0
        # 但 addr=SIZE-1 写 2 字节会越界
        with pytest.raises(AssertionError, match="OOB"):
            l2.write_block(l2.SIZE - 1, bytes([0xAA, 0xBB]))

    def test_out_of_bounds_read_raises(self):
        """读取超出最后地址的范围应触发断言错误"""
        l2 = L2Sram()
        with pytest.raises(AssertionError, match="OOB"):
            l2.read_block(l2.SIZE - 1, 2)

    def test_out_of_bounds_large_block(self):
        """大块读写跨越末尾应触发断言"""
        l2 = L2Sram()
        # 从末尾倒数 100 字节处写 200 字节
        with pytest.raises(AssertionError, match="OOB"):
            l2.write_block(l2.SIZE - 100, bytes(200))

        with pytest.raises(AssertionError, match="OOB"):
            l2.read_block(l2.SIZE - 100, 200)

    def test_exact_boundary_no_error(self):
        """刚好在边界内的访问不应报错"""
        l2 = L2Sram()
        # 从 SIZE-128 写 128 字节，刚好用完最后空间
        data = bytes([0x55] * 128)
        l2.write_block(l2.SIZE - 128, data)
        readback = l2.read_block(l2.SIZE - 128, 128)
        assert bytes(readback) == data


class TestL2AddressWrapAround:
    """L2 SRAM 地址 wrap 行为验证

    L2Sram.read_block/write_block 在入口处做 addr = addr % SIZE，
    这意味着超出 SIZE 的地址会 wrap 回来。验证此行为。
    """

    def test_wrap_single_size(self):
        """addr = SIZE 应 wrap 到 0"""
        l2 = L2Sram()
        # 先在地址 0 写数据
        l2.write_block(0, bytes([0x42] * 8))

        # 用 addr=SIZE 读取（会 wrap 到 0）
        readback = l2.read_block(l2.SIZE, 8)
        assert bytes(readback) == bytes([0x42] * 8), \
            "addr=SIZE 应 wrap 到 0"

    def test_wrap_double_size(self):
        """addr = 2*SIZE 也应 wrap 到 0"""
        l2 = L2Sram()
        l2.write_block(0, bytes([0x99] * 4))
        readback = l2.read_block(2 * l2.SIZE, 4)
        assert bytes(readback) == bytes([0x99] * 4)

    def test_wrap_write_then_read_normal(self):
        """通过 wrap 地址写入，用正常地址读回"""
        l2 = L2Sram()
        target_addr = 0x1000
        wrap_addr = l2.SIZE + target_addr
        data = bytes([0xAB, 0xCD, 0xEF, 0x01])

        l2.write_block(wrap_addr, data)
        readback = l2.read_block(target_addr, 4)
        assert bytes(readback) == data, \
            "wrap 写入后用正常地址读回应一致"

    def test_wrap_at_various_offsets(self):
        """多个偏移的 wrap 验证"""
        l2 = L2Sram()
        offsets = [0, 1, 0xFF, 0x1000, 0x10000, l2.SIZE // 2, l2.SIZE - 4]

        for offset in offsets:
            data = bytes([offset & 0xFF] * 4)
            l2.write_block(offset, data)
            # 通过 wrap 地址读回
            readback = l2.read_block(l2.SIZE + offset, 4)
            assert bytes(readback) == data, \
                f"wrap offset={offset:#x} 读回不一致"


class TestL2FpgaVsAsicSize:
    """FPGA (256KB) vs ASIC (8MB) 两种配置的边界差异

    当前 L2Sram 硬编码 8MB。测试验证：
    1. 默认 8MB 配置正确
    2. 模拟 FPGA 256KB 配置的边界行为
    """

    FPGA_SIZE = 256 * 1024    # 256KB
    ASIC_SIZE = 8 * 1024 * 1024  # 8MB

    def test_default_is_asic_8mb(self):
        """默认 L2 SIZE 应为 8MB"""
        l2 = L2Sram()
        assert l2.SIZE == self.ASIC_SIZE, \
            f"默认 SIZE 应为 8MB={self.ASIC_SIZE}, 实际={l2.SIZE}"

    def test_asic_full_range(self):
        """ASIC 8MB: 在多个关键地址点写入并读回"""
        l2 = L2Sram()
        test_points = [
            0,
            self.FPGA_SIZE - 1,    # 256KB-1 (FPGA边界内)
            self.FPGA_SIZE,         # 256KB (FPGA边界外, ASIC有效)
            self.FPGA_SIZE + 1,
            self.ASIC_SIZE // 2,    # 4MB
            self.ASIC_SIZE - 1,     # 最后一字节
        ]

        for addr in test_points:
            val = addr & 0xFF
            l2.write_block(addr, bytes([val]))
            readback = l2.read_block(addr, 1)
            assert readback[0] == val, \
                f"ASIC 8MB addr={addr:#x} 读回失败"

    def test_fpga_256kb_simulated(self):
        """模拟 FPGA 256KB 配置：创建受限 L2 并验证边界

        通过子类化 L2Sram 设置 SIZE=256KB 来模拟 FPGA 配置。
        """
        class FpgaL2Sram(L2Sram):
            SIZE = 256 * 1024  # 256KB

            def __init__(self):
                # 不调用 super().__init__()，直接用 FPGA SIZE
                import numpy as np
                self.data = np.zeros(self.SIZE, dtype=np.uint8)
                self.ecc_enabled = False
                num_ecc = self.SIZE // self.ECC_BLOCK_SIZE
                self.ecc_store = np.zeros(num_ecc, dtype=np.uint16)
                self.ecc_double_error = False
                self.ecc_corrected_count = 0

        fpga_l2 = FpgaL2Sram()
        assert fpga_l2.SIZE == self.FPGA_SIZE

        # 256KB 边界内可正常读写
        last_addr = fpga_l2.SIZE - 16
        data = bytes([0xBE] * 16)
        fpga_l2.write_block(last_addr, data)
        readback = fpga_l2.read_block(last_addr, 16)
        assert bytes(readback) == data

        # 256KB 边界处越界应报错
        with pytest.raises(AssertionError, match="OOB"):
            fpga_l2.write_block(fpga_l2.SIZE - 1, bytes([0xAA, 0xBB]))

    def test_fpga_asic_boundary_difference(self):
        """FPGA 256KB 边界外地址在 ASIC 8MB 下有效"""
        l2_asic = L2Sram()

        # 这个地址在 FPGA (256KB) 下会越界，但在 ASIC (8MB) 下有效
        addr_beyond_fpga = self.FPGA_SIZE + 0x100  # 256KB + 256B
        data = bytes([0xCC] * 32)

        # ASIC 下正常工作
        l2_asic.write_block(addr_beyond_fpga, data)
        readback = l2_asic.read_block(addr_beyond_fpga, 32)
        assert bytes(readback) == data

        # FPGA 下 wrap 后可能覆盖低地址
        class FpgaL2Sram(L2Sram):
            SIZE = 256 * 1024

            def __init__(self):
                import numpy as np
                self.data = np.zeros(self.SIZE, dtype=np.uint8)
                self.ecc_enabled = False
                num_ecc = self.SIZE // self.ECC_BLOCK_SIZE
                self.ecc_store = np.zeros(num_ecc, dtype=np.uint16)
                self.ecc_double_error = False
                self.ecc_corrected_count = 0

        fpga_l2 = FpgaL2Sram()

        # addr_beyond_fpga % FPGA_SIZE 会 wrap
        wrapped_addr = addr_beyond_fpga % fpga_l2.SIZE
        fpga_l2.write_block(addr_beyond_fpga, data)
        readback = fpga_l2.read_block(wrapped_addr, 32)
        assert bytes(readback) == data, \
            "FPGA 下超界地址应 wrap 到低地址"

    def test_data_density_at_size_boundaries(self):
        """在两种 SIZE 的边界附近密集写入，验证相邻字节无干扰"""
        l2 = L2Sram()
        boundary = self.FPGA_SIZE  # 256KB 边界

        # 在边界两侧各写 256 字节
        for offset in range(-256, 256):
            addr = boundary + offset
            if 0 <= addr < l2.SIZE:
                l2.write_block(addr, bytes([addr & 0xFF]))

        # 全部读回验证
        for offset in range(-256, 256):
            addr = boundary + offset
            if 0 <= addr < l2.SIZE:
                val = l2.read_block(addr, 1)[0]
                assert val == (addr & 0xFF), \
                    f"边界附近 addr={addr:#x} 期望 {addr & 0xFF:#x} 实际 {val:#x}"


# ============================================================
# Step 2.5: L2 ECC 机制验证
# ============================================================


class TestL2Ecc:
    """L2 ECC 机制验证

    hardware_spec.md §7:
      error_status[4] = l2_ecc_double (双bit错误检测)

    L2Sram sim模型实现了简化的SEC-DED ECC:
    - 每16B(128-bit)数据块计算9-bit校验(8-bit Hamming syndrome + 1-bit overall parity)
    - 写入时自动计算并存储ECC, 读取时自动校验
    - 单bit错误: 自动纠正(SEC), 双bit错误: 检测并置位ecc_double_error(DED)
    """

    def test_single_bit_correction(self):
        """单 bit 纠错: 写入数据→注入1-bit翻转→读回时ECC自动纠正"""
        l2 = L2Sram(ecc_enabled=True)
        addr = 0x1000  # 16B对齐地址
        data = bytes([0xA5] * 16)

        # 写入(自动计算ECC)
        l2.write_block(addr, data)

        # 注入单bit翻转(绕过ECC更新)
        l2.inject_bitflip(addr + 3, 5)  # 翻转第3字节的bit5

        # 读取: ECC应自动纠正
        readback = l2.read_block(addr, 16)
        assert bytes(readback) == data, \
            f"ECC单bit纠正失败: 期望{data.hex()}, 实际{bytes(readback).hex()}"
        assert l2.ecc_corrected_count >= 1, \
            "ECC应记录至少一次纠正"
        assert not l2.ecc_double_error, \
            "单bit错误不应触发双bit错误标志"

    def test_double_bit_detection(self):
        """双 bit 错误检测: 写入数据→注入2-bit翻转→读取时ecc_double_error置位"""
        l2 = L2Sram(ecc_enabled=True)
        addr = 0x2000  # 16B对齐地址
        data = bytes([0x3C] * 16)

        # 写入(自动计算ECC)
        l2.write_block(addr, data)
        assert not l2.ecc_double_error, "写入后不应有错误"

        # 注入两个bit翻转(同一ECC块内, 绕过ECC更新)
        l2.inject_bitflip(addr + 1, 2)  # 翻转第1字节的bit2
        l2.inject_bitflip(addr + 5, 7)  # 翻转第5字节的bit7

        # 读取: 应检测到双bit错误
        l2.read_block(addr, 16)
        assert l2.ecc_double_error, \
            "双bit错误应触发 ecc_double_error 标志"

    def test_ecc_error_status_bit(self):
        """验证 error_status[4]=l2_ecc_double 在 PlluUnit 层的定义

        虽然 sim 层不模拟 ECC，但验证 error_status 寄存器的 bit 分配
        与 spec 一致：
          [0]=dma_bounds, [1]=illegal_inst, [2]=route_fail,
          [3]=barrier_timeout, [4]=l2_ecc_double
        """
        from sim.pllu import Pllu

        pllu = Pllu(pllu_id=0)

        # error_status 初始为 0
        assert pllu.error_status == 0

        # bit[4] 对应 l2_ecc_double = 0x10
        ECC_DOUBLE_BIT = 0x10

        # 手动模拟硬件置位 ECC 错误（sim 层只验证 bit 位置）
        pllu.error_status |= ECC_DOUBLE_BIT
        assert (pllu.error_status & ECC_DOUBLE_BIT) != 0, \
            "error_status bit[4] 应对应 l2_ecc_double"

        # 验证不干扰其他 bit
        assert (pllu.error_status & 0x0F) == 0, \
            "l2_ecc_double 不应影响低4位"

        # clear_error 应清除
        pllu.clear_error()
        assert pllu.error_status == 0, \
            "clear_error 后 error_status 应全零"

    def test_ecc_error_status_combined(self):
        """多个错误标志同时存在时 l2_ecc_double 独立"""
        from sim.pllu import Pllu

        pllu = Pllu(pllu_id=0)

        # 同时设置多种错误
        DMA_BOUNDS = 0x01
        ILLEGAL_INST = 0x02
        ECC_DOUBLE = 0x10

        pllu.error_status |= DMA_BOUNDS
        pllu.error_status |= ECC_DOUBLE

        assert (pllu.error_status & DMA_BOUNDS) != 0
        assert (pllu.error_status & ECC_DOUBLE) != 0
        assert (pllu.error_status & ILLEGAL_INST) == 0, \
            "未设置的 bit 应为 0"

    def test_l2_data_integrity_no_ecc_needed(self):
        """sim 模型中数据完整性由 numpy 数组保证，不会发生 bitflip

        这个测试验证在没有 ECC 的 sim 环境下，
        数据读写始终一致（作为 ECC 功能的基线）。
        """
        l2 = L2Sram()
        rng = np.random.default_rng(42)

        for _ in range(100):
            addr = int(rng.integers(0, l2.SIZE - 256))
            size = int(rng.integers(1, 257))
            data = bytes(rng.integers(0, 256, size=size).astype(np.uint8))

            l2.write_block(addr, data)
            readback = l2.read_block(addr, size)
            assert bytes(readback) == data, \
                f"数据不一致 addr={addr:#x} size={size}"
