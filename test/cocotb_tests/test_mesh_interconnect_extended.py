"""MeshInterconnect 扩展 RTL cocotb 测试

覆盖:
  - 背压测试: rxReady=0 → txReady 传播
  - 4 链路同时活跃: 不同数据包同时传输
  - 全 PLLU 并发双向通信
  - 数据模式快速切换
  - 144-bit 全范围位模式
  - 边界端口隔离验证 (增强)
"""
import cocotb
from cocotb.triggers import Timer

# ---------------------------------------------------------------------------
# 常量 (与 test_mesh_interconnect.py 一致)
# ---------------------------------------------------------------------------
NORTH = 0
SOUTH = 1
EAST  = 2
WEST  = 3
MASK_144 = (1 << 144) - 1


def _sig(dut, prefix, pllu, direction):
    return getattr(dut, f"io_{prefix}_{pllu}_{direction}")


def set_tx(dut, pllu, direction, valid, data, rx_ready=1):
    _sig(dut, "txValid", pllu, direction).value = valid
    _sig(dut, "txData", pllu, direction).value = data & MASK_144
    _sig(dut, "rxReady", pllu, direction).value = rx_ready


def get_rx(dut, pllu, direction):
    rx_valid = int(_sig(dut, "rxValid", pllu, direction).value)
    rx_data = int(_sig(dut, "rxData", pllu, direction).value)
    tx_ready = int(_sig(dut, "txReady", pllu, direction).value)
    return rx_valid, rx_data, tx_ready


def clear_all_inputs(dut):
    for pllu in range(4):
        for d in range(4):
            _sig(dut, "txValid", pllu, d).value = 0
            _sig(dut, "txData", pllu, d).value = 0
            _sig(dut, "rxReady", pllu, d).value = 1


# ===========================================================================
# 背压测试: rxReady=0 → txReady 传播
# ===========================================================================

@cocotb.test()
async def test_backpressure_east_west(dut):
    """背压: PLLU[1].West rxReady=0 → PLLU[0].East txReady=0"""
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # PLLU[0] 向东发送
    set_tx(dut, 0, EAST, valid=1, data=0xDEAD)
    # PLLU[1] 西向接收端设为不就绪
    _sig(dut, "rxReady", 1, WEST).value = 0
    await Timer(1, unit="ns")

    # PLLU[0].East txReady 应反映 PLLU[1].West rxReady
    tx_ready = int(_sig(dut, "txReady", 0, EAST).value)
    assert tx_ready == 0, f"backpressure: txReady should be 0, got {tx_ready}"

    # 数据仍然到达 rxData (组合逻辑)
    rx_valid, rx_data, _ = get_rx(dut, 1, WEST)
    assert rx_valid == 1, "rxValid should still be 1"
    assert rx_data == 0xDEAD, f"rxData: 0x{rx_data:X}"

    # 恢复 rxReady=1
    _sig(dut, "rxReady", 1, WEST).value = 1
    await Timer(1, unit="ns")
    tx_ready = int(_sig(dut, "txReady", 0, EAST).value)
    assert tx_ready == 1, "txReady should recover to 1"

    dut._log.info("test_backpressure_east_west PASSED")


@cocotb.test()
async def test_backpressure_north_south(dut):
    """背压: PLLU[2].North rxReady=0 → PLLU[0].South txReady=0"""
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    set_tx(dut, 0, SOUTH, valid=1, data=0xBEEF)
    _sig(dut, "rxReady", 2, NORTH).value = 0
    await Timer(1, unit="ns")

    tx_ready = int(_sig(dut, "txReady", 0, SOUTH).value)
    assert tx_ready == 0, f"backpressure NS: txReady={tx_ready}"

    _sig(dut, "rxReady", 2, NORTH).value = 1
    await Timer(1, unit="ns")
    tx_ready = int(_sig(dut, "txReady", 0, SOUTH).value)
    assert tx_ready == 1

    dut._log.info("test_backpressure_north_south PASSED")


# ===========================================================================
# 4 链路同时活跃
# ===========================================================================

@cocotb.test()
async def test_all_4_links_simultaneous(dut):
    """4 条内部链路同时传输不同数据"""
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # 4 条内部链路:
    # Link 1: PLLU[0].East → PLLU[1].West
    # Link 2: PLLU[0].South → PLLU[2].North
    # Link 3: PLLU[1].South → PLLU[3].North
    # Link 4: PLLU[2].East → PLLU[3].West
    DATA_L1 = 0x1111_1111_1111_1111_1111_1111_1111_1111_1111_1111
    DATA_L2 = 0x2222_2222_2222_2222_2222_2222_2222_2222_2222_2222
    DATA_L3 = 0x3333_3333_3333_3333_3333_3333_3333_3333_3333_3333
    DATA_L4 = 0x4444_4444_4444_4444_4444_4444_4444_4444_4444_4444

    set_tx(dut, 0, EAST,  valid=1, data=DATA_L1)
    set_tx(dut, 0, SOUTH, valid=1, data=DATA_L2)
    set_tx(dut, 1, SOUTH, valid=1, data=DATA_L3)
    set_tx(dut, 2, EAST,  valid=1, data=DATA_L4)
    await Timer(1, unit="ns")

    # 验证每条链路
    rv1, rd1, _ = get_rx(dut, 1, WEST)
    rv2, rd2, _ = get_rx(dut, 2, NORTH)
    rv3, rd3, _ = get_rx(dut, 3, NORTH)
    rv4, rd4, _ = get_rx(dut, 3, WEST)

    assert rv1 == 1 and rd1 == (DATA_L1 & MASK_144), "Link 1 failed"
    assert rv2 == 1 and rd2 == (DATA_L2 & MASK_144), "Link 2 failed"
    assert rv3 == 1 and rd3 == (DATA_L3 & MASK_144), "Link 3 failed"
    assert rv4 == 1 and rd4 == (DATA_L4 & MASK_144), "Link 4 failed"

    dut._log.info("test_all_4_links_simultaneous PASSED")


# ===========================================================================
# 全 PLLU 并发双向通信
# ===========================================================================

@cocotb.test()
async def test_full_bidirectional(dut):
    """8 条链路 (4 内部 × 双向) 全部同时传输"""
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # 每条链路用不同数据
    links = [
        (0, EAST,  1, WEST,  0xAA << 120),
        (1, WEST,  0, EAST,  0xBB << 120),
        (0, SOUTH, 2, NORTH, 0xCC << 120),
        (2, NORTH, 0, SOUTH, 0xDD << 120),
        (1, SOUTH, 3, NORTH, 0xEE << 120),
        (3, NORTH, 1, SOUTH, 0xFF << 120),
        (2, EAST,  3, WEST,  0x11 << 120),
        (3, WEST,  2, EAST,  0x22 << 120),
    ]

    # 发送
    for src, src_dir, _, _, data in links:
        set_tx(dut, src, src_dir, valid=1, data=data)
    await Timer(1, unit="ns")

    # 验证接收
    for src, src_dir, dst, dst_dir, data in links:
        rv, rd, _ = get_rx(dut, dst, dst_dir)
        assert rv == 1, f"PLLU[{src}].{src_dir}→PLLU[{dst}].{dst_dir}: rxValid=0"
        assert rd == (data & MASK_144), (
            f"PLLU[{src}]→PLLU[{dst}]: data mismatch 0x{rd:X} vs 0x{data & MASK_144:X}")

    dut._log.info("test_full_bidirectional PASSED (8 links)")


# ===========================================================================
# 快速 valid 切换
# ===========================================================================

@cocotb.test()
async def test_rapid_valid_toggle(dut):
    """快速切换 txValid: 1→0→1→0, 验证 rxValid 实时跟随"""
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    for i in range(10):
        valid = i % 2
        data = (i + 1) * 0x1111_1111_1111_1111 if valid else 0
        set_tx(dut, 0, EAST, valid=valid, data=data)
        await Timer(1, unit="ns")

        rv, rd, _ = get_rx(dut, 1, WEST)
        assert rv == valid, f"cycle {i}: rxValid={rv}, expected {valid}"
        if valid:
            assert rd == (data & MASK_144), f"cycle {i}: data mismatch"

    clear_all_inputs(dut)
    dut._log.info("test_rapid_valid_toggle PASSED (10 cycles)")


# ===========================================================================
# 144-bit 全范围数据
# ===========================================================================

@cocotb.test()
async def test_144bit_full_range(dut):
    """144-bit 全 1 和全 0 数据"""
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # 全 1 (144-bit)
    set_tx(dut, 0, EAST, valid=1, data=MASK_144)
    await Timer(1, unit="ns")
    _, rd, _ = get_rx(dut, 1, WEST)
    assert rd == MASK_144, f"全1: 0x{rd:036X} vs 0x{MASK_144:036X}"

    # 全 0
    set_tx(dut, 0, EAST, valid=1, data=0)
    await Timer(1, unit="ns")
    _, rd, _ = get_rx(dut, 1, WEST)
    assert rd == 0, f"全0: 0x{rd:036X}"

    # 交替位模式
    PATTERN = int('10' * 72, 2) & MASK_144
    set_tx(dut, 0, EAST, valid=1, data=PATTERN)
    await Timer(1, unit="ns")
    _, rd, _ = get_rx(dut, 1, WEST)
    assert rd == PATTERN, f"交替: 0x{rd:036X} vs 0x{PATTERN:036X}"

    dut._log.info("test_144bit_full_range PASSED")


# ===========================================================================
# 独立链路隔离
# ===========================================================================

@cocotb.test()
async def test_link_isolation(dut):
    """向一条链路发送数据, 其他链路不受影响"""
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # 只在 PLLU[0].East 发送
    set_tx(dut, 0, EAST, valid=1, data=0xCAFE)
    await Timer(1, unit="ns")

    # PLLU[1].West 应收到
    rv, _, _ = get_rx(dut, 1, WEST)
    assert rv == 1

    # 其他非边界接收端应为 0
    # PLLU[2].North (来自 PLLU[0].South — 未发送)
    rv_2n, _, _ = get_rx(dut, 2, NORTH)
    assert rv_2n == 0, "PLLU[2].North should not receive"

    # PLLU[3].North (来自 PLLU[1].South — 未发送)
    rv_3n, _, _ = get_rx(dut, 3, NORTH)
    assert rv_3n == 0, "PLLU[3].North should not receive"

    # PLLU[3].West (来自 PLLU[2].East — 未发送)
    rv_3w, _, _ = get_rx(dut, 3, WEST)
    assert rv_3w == 0, "PLLU[3].West should not receive"

    dut._log.info("test_link_isolation PASSED")


# ===========================================================================
# 所有内部链路逐个验证
# ===========================================================================

@cocotb.test()
async def test_all_internal_links_individually(dut):
    """逐个验证 4 条内部链路的正反方向 (共 8 条单向通道)"""
    channels = [
        # (src_pllu, src_dir, dst_pllu, dst_dir, name)
        (0, EAST,  1, WEST,  "0E→1W"),
        (1, WEST,  0, EAST,  "1W→0E"),
        (0, SOUTH, 2, NORTH, "0S→2N"),
        (2, NORTH, 0, SOUTH, "2N→0S"),
        (1, SOUTH, 3, NORTH, "1S→3N"),
        (3, NORTH, 1, SOUTH, "3N→1S"),
        (2, EAST,  3, WEST,  "2E→3W"),
        (3, WEST,  2, EAST,  "3W→2E"),
    ]

    for src, src_dir, dst, dst_dir, name in channels:
        clear_all_inputs(dut)
        await Timer(1, unit="ns")

        data = hash(name) & MASK_144
        set_tx(dut, src, src_dir, valid=1, data=data)
        await Timer(1, unit="ns")

        rv, rd, _ = get_rx(dut, dst, dst_dir)
        assert rv == 1, f"{name}: rxValid=0"
        assert rd == (data & MASK_144), f"{name}: data mismatch"

    clear_all_inputs(dut)
    dut._log.info("test_all_internal_links_individually PASSED (8 channels)")
