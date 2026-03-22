"""MeshInterconnect cocotb 验证测试

RTL 模块：MeshInterconnect（纯组合逻辑，无 clk/reset）

2×2 网格拓扑：
  PLLU[0](0,0) --- PLLU[1](0,1)
      |                 |
  PLLU[2](1,0) --- PLLU[3](1,1)

方向编码：North=0, South=1, East=2, West=3

信号命名规则（来自 SpinalHDL Vec 生成）：
  io_txValid_<pllu>_<dir>  — 发送端有效位（输入）
  io_txData_<pllu>_<dir>   — 发送端数据 [143:0]（输入）
  io_txReady_<pllu>_<dir>  — 发送端就绪位（输出）
  io_rxValid_<pllu>_<dir>  — 接收端有效位（输出）
  io_rxData_<pllu>_<dir>   — 接收端数据 [143:0]（输出）
  io_rxReady_<pllu>_<dir>  — 接收端就绪位（输入）

实际连线（从 assign 语句确认）：
  PLLU[0].East(2)  ↔  PLLU[1].West(3)    tx_0_2 ↔ rx_1_3 / tx_1_3 ↔ rx_0_2
  PLLU[0].South(1) ↔  PLLU[2].North(0)   tx_0_1 ↔ rx_2_0 / tx_2_0 ↔ rx_0_1
  PLLU[1].South(1) ↔  PLLU[3].North(0)   tx_1_1 ↔ rx_3_0 / tx_3_0 ↔ rx_1_1
  PLLU[2].East(2)  ↔  PLLU[3].West(3)    tx_2_2 ↔ rx_3_3 / tx_3_3 ↔ rx_2_2

边界端口（tieoff）：txReady=1 固定吸收，rxValid=0 无数据到达
  PLLU[0]: North(0), West(3)
  PLLU[1]: North(0), East(2)
  PLLU[2]: South(1), West(3)
  PLLU[3]: South(1), East(2)
"""

import cocotb
from cocotb.triggers import Timer

# ---------------------------------------------------------------------------
# 常量定义
# ---------------------------------------------------------------------------

NORTH = 0
SOUTH = 1
EAST  = 2
WEST  = 3

DATA_WIDTH = 144  # io_txData/io_rxData 位宽

# 用于测试的特征数据（144-bit，可区分每个数据包）
DATA_A = 0xAA_BBBB_CCCC_DDDD_EEEE_FFFF_0000_1111_2222_3333  # PLLU[0]→PLLU[1]
DATA_B = 0x11_2222_3333_4444_5555_6666_7777_8888_9999_AAAA  # PLLU[1]→PLLU[0]（双向）
DATA_C = 0xDE_ADBE_EFCA_FEBA_BE00_1234_5678_9ABC_DEF0_1234  # PLLU[0]→PLLU[2]

# 边界掩码（144-bit 最大值）
MASK_144 = (1 << 144) - 1


# ---------------------------------------------------------------------------
# 辅助函数
# ---------------------------------------------------------------------------

def _sig(dut, prefix: str, pllu: int, direction: int):
    """通过字符串动态访问 dut 信号，等价于 dut.io_txValid_0_2 等。"""
    name = f"io_{prefix}_{pllu}_{direction}"
    return getattr(dut, name)


def set_tx(dut, pllu: int, direction: int, valid: int, data: int, rx_ready: int = 1):
    """配置 TX 端（发送方）及对端 RX 就绪信号。"""
    _sig(dut, "txValid", pllu, direction).value = valid
    _sig(dut, "txData",  pllu, direction).value = data & MASK_144
    # 对端 rxReady 默认置 1（接收方随时准备接收）
    _sig(dut, "rxReady", pllu, direction).value = rx_ready


def get_rx(dut, pllu: int, direction: int):
    """读取 RX 端（接收方）的 (rxValid, rxData, txReady)。"""
    rx_valid = int(_sig(dut, "rxValid", pllu, direction).value)
    rx_data  = int(_sig(dut, "rxData",  pllu, direction).value)
    tx_ready = int(_sig(dut, "txReady", pllu, direction).value)
    return rx_valid, rx_data, tx_ready


def clear_all_inputs(dut):
    """将所有输入信号清零（txValid=0, txData=0, rxReady=1）。"""
    for pllu in range(4):
        for d in range(4):
            _sig(dut, "txValid", pllu, d).value = 0
            _sig(dut, "txData",  pllu, d).value = 0
            _sig(dut, "rxReady", pllu, d).value = 1


# ---------------------------------------------------------------------------
# 测试用例
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_east_west(dut):
    """PLLU[0] East TX → PLLU[1] West RX（东西方向连线验证）

    连线：io_txValid_0_2 → io_rxValid_1_3
          io_txData_0_2  → io_rxData_1_3
    """
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # PLLU[0] 向东发送数据
    set_tx(dut, pllu=0, direction=EAST, valid=1, data=DATA_A)
    await Timer(1, unit="ns")

    # 验证 PLLU[1] 西向接收端收到了正确数据
    rx_valid, rx_data, _ = get_rx(dut, pllu=1, direction=WEST)
    assert rx_valid == 1, \
        f"test_east_west: PLLU[1].West rxValid 期望 1，实际 {rx_valid}"
    assert rx_data == (DATA_A & MASK_144), \
        f"test_east_west: PLLU[1].West rxData 期望 0x{DATA_A:036X}，实际 0x{rx_data:036X}"

    # 验证 PLLU[0] 东向 txReady 由 PLLU[1] West rxReady 驱动（默认=1）
    tx_ready_0e = int(dut.io_txReady_0_2.value)
    assert tx_ready_0e == 1, \
        f"test_east_west: PLLU[0].East txReady 期望 1，实际 {tx_ready_0e}"

    # 清零后验证 rxValid 归 0
    clear_all_inputs(dut)
    await Timer(1, unit="ns")
    rx_valid_after, _, _ = get_rx(dut, pllu=1, direction=WEST)
    assert rx_valid_after == 0, \
        f"test_east_west: 清零后 PLLU[1].West rxValid 期望 0，实际 {rx_valid_after}"

    dut._log.info("test_east_west PASSED")


@cocotb.test()
async def test_north_south(dut):
    """PLLU[0] South TX → PLLU[2] North RX（南北方向连线验证）

    连线：io_txValid_0_1 → io_rxValid_2_0
          io_txData_0_1  → io_rxData_2_0
    """
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # PLLU[0] 向南发送数据
    set_tx(dut, pllu=0, direction=SOUTH, valid=1, data=DATA_C)
    await Timer(1, unit="ns")

    # 验证 PLLU[2] 北向接收端
    rx_valid, rx_data, _ = get_rx(dut, pllu=2, direction=NORTH)
    assert rx_valid == 1, \
        f"test_north_south: PLLU[2].North rxValid 期望 1，实际 {rx_valid}"
    assert rx_data == (DATA_C & MASK_144), \
        f"test_north_south: PLLU[2].North rxData 期望 0x{DATA_C:036X}，实际 0x{rx_data:036X}"

    # 验证另一条边（PLLU[1]南→PLLU[3]北）此时没有数据
    rx_valid_3n, _, _ = get_rx(dut, pllu=3, direction=NORTH)
    assert rx_valid_3n == 0, \
        f"test_north_south: 无关链路 PLLU[3].North rxValid 期望 0，实际 {rx_valid_3n}"

    dut._log.info("test_north_south PASSED")


@cocotb.test()
async def test_boundary_tieoff(dut):
    """边界端口 tieoff 验证

    边界端口（网格外边缘）：
      PLLU[0].North(0) / PLLU[0].West(3)
      PLLU[1].North(0) / PLLU[1].East(2)
      PLLU[2].South(1) / PLLU[2].West(3)
      PLLU[3].South(1) / PLLU[3].East(2)

    预期行为：
      - txReady 固定为 1（连接已被 Mesh 吸收，可继续发送）
      - rxValid 固定为 0（无外部数据到达）
    """
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    boundary_ports = [
        (0, NORTH, "PLLU[0].North"),
        (0, WEST,  "PLLU[0].West"),
        (1, NORTH, "PLLU[1].North"),
        (1, EAST,  "PLLU[1].East"),
        (2, SOUTH, "PLLU[2].South"),
        (2, WEST,  "PLLU[2].West"),
        (3, SOUTH, "PLLU[3].South"),
        (3, EAST,  "PLLU[3].East"),
    ]

    for pllu, direction, name in boundary_ports:
        # 向边界端口发送数据（即使 txValid=1 也应被吸收）
        set_tx(dut, pllu=pllu, direction=direction, valid=1, data=DATA_A)
        await Timer(1, unit="ns")

        tx_ready = int(_sig(dut, "txReady", pllu, direction).value)
        rx_valid = int(_sig(dut, "rxValid", pllu, direction).value)

        assert tx_ready == 1, \
            f"test_boundary_tieoff: {name} txReady 期望 1，实际 {tx_ready}"
        assert rx_valid == 0, \
            f"test_boundary_tieoff: {name} rxValid 期望 0，实际 {rx_valid}"

        # 清零准备下一次
        set_tx(dut, pllu=pllu, direction=direction, valid=0, data=0)
        await Timer(1, unit="ns")

    dut._log.info("test_boundary_tieoff PASSED（8个边界端口全部验证）")


@cocotb.test()
async def test_bidirectional(dut):
    """PLLU[0] ↔ PLLU[1] 东西双向同时传输

    同时驱动：
      PLLU[0].East → PLLU[1].West  (DATA_A)
      PLLU[1].West → PLLU[0].East  (DATA_B)

    两路传输相互独立，应互不干扰。
    """
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # 同时设置双向传输
    set_tx(dut, pllu=0, direction=EAST, valid=1, data=DATA_A)
    set_tx(dut, pllu=1, direction=WEST, valid=1, data=DATA_B)
    await Timer(1, unit="ns")

    # PLLU[1].West 接收来自 PLLU[0] 的数据
    rx_valid_1w, rx_data_1w, _ = get_rx(dut, pllu=1, direction=WEST)
    assert rx_valid_1w == 1, \
        f"test_bidirectional: PLLU[1].West rxValid 期望 1，实际 {rx_valid_1w}"
    assert rx_data_1w == (DATA_A & MASK_144), \
        f"test_bidirectional: PLLU[1].West rxData 期望 DATA_A，实际 0x{rx_data_1w:036X}"

    # PLLU[0].East 接收来自 PLLU[1] 的数据
    rx_valid_0e, rx_data_0e, _ = get_rx(dut, pllu=0, direction=EAST)
    assert rx_valid_0e == 1, \
        f"test_bidirectional: PLLU[0].East rxValid 期望 1，实际 {rx_valid_0e}"
    assert rx_data_0e == (DATA_B & MASK_144), \
        f"test_bidirectional: PLLU[0].East rxData 期望 DATA_B，实际 0x{rx_data_0e:036X}"

    # 两路数据内容互不干扰
    assert rx_data_1w != rx_data_0e, \
        "test_bidirectional: 两路数据不应相同（DATA_A != DATA_B）"

    dut._log.info("test_bidirectional PASSED（东西双向同时传输正确）")


@cocotb.test()
async def test_diagonal(dut):
    """PLLU[0] → PLLU[3] 对角线（两跳，不直连）

    PLLU[0] 和 PLLU[3] 之间没有直接连线，需要两跳路由：
      路径1：PLLU[0] →[East]→ PLLU[1] →[South]→ PLLU[3]
      路径2：PLLU[0] →[South]→ PLLU[2] →[East]→ PLLU[3]

    本测试验证：
    1. PLLU[0] 向东发送到达 PLLU[1]（第一跳正确）
    2. 然后模拟 PLLU[1] 继续向南转发到 PLLU[3]（第二跳正确）
    3. PLLU[0] 和 PLLU[3] 之间无直接连线（边界隔离）
    4. 验证两条路径端到端的数据完整性
    """
    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # --- 验证第一跳：PLLU[0] →[East]→ PLLU[1] ---
    DATA_HOP1 = 0x1234_5678_9ABC_DEF0_1234_5678_9ABC_DEF0_1234_5678

    set_tx(dut, pllu=0, direction=EAST, valid=1, data=DATA_HOP1)
    await Timer(1, unit="ns")

    rx_valid_1w, rx_data_1w, _ = get_rx(dut, pllu=1, direction=WEST)
    assert rx_valid_1w == 1, \
        f"test_diagonal 第一跳（0→1 East）: rxValid 期望 1，实际 {rx_valid_1w}"
    assert rx_data_1w == (DATA_HOP1 & MASK_144), \
        f"test_diagonal 第一跳（0→1 East）: rxData 不匹配"

    # 此时 PLLU[3] 不应收到任何数据（无直连）
    rx_valid_3n, _, _ = get_rx(dut, pllu=3, direction=NORTH)
    rx_valid_3w, _, _ = get_rx(dut, pllu=3, direction=WEST)
    assert rx_valid_3n == 0, \
        f"test_diagonal: 无直连，PLLU[3].North rxValid 期望 0，实际 {rx_valid_3n}"
    assert rx_valid_3w == 0, \
        f"test_diagonal: 无直连，PLLU[3].West rxValid 期望 0，实际 {rx_valid_3w}"

    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # --- 验证第二跳（路径1）：PLLU[1] →[South]→ PLLU[3] ---
    DATA_HOP2_PATH1 = 0xFEDC_BA98_7654_3210_FEDC_BA98_7654_3210_FEDC_BA98

    set_tx(dut, pllu=1, direction=SOUTH, valid=1, data=DATA_HOP2_PATH1)
    await Timer(1, unit="ns")

    rx_valid_3n, rx_data_3n, _ = get_rx(dut, pllu=3, direction=NORTH)
    assert rx_valid_3n == 1, \
        f"test_diagonal 第二跳路径1（1→3 South）: rxValid 期望 1，实际 {rx_valid_3n}"
    assert rx_data_3n == (DATA_HOP2_PATH1 & MASK_144), \
        f"test_diagonal 第二跳路径1（1→3 South）: rxData 不匹配"

    clear_all_inputs(dut)
    await Timer(1, unit="ns")

    # --- 验证第二跳（路径2）：PLLU[2] →[East]→ PLLU[3] ---
    DATA_HOP2_PATH2 = 0xA5A5_5A5A_A5A5_5A5A_A5A5_5A5A_A5A5_5A5A_A5A5_5A5A

    set_tx(dut, pllu=2, direction=EAST, valid=1, data=DATA_HOP2_PATH2)
    await Timer(1, unit="ns")

    rx_valid_3w, rx_data_3w, _ = get_rx(dut, pllu=3, direction=WEST)
    assert rx_valid_3w == 1, \
        f"test_diagonal 第二跳路径2（2→3 East）: rxValid 期望 1，实际 {rx_valid_3w}"
    assert rx_data_3w == (DATA_HOP2_PATH2 & MASK_144), \
        f"test_diagonal 第二跳路径2（2→3 East）: rxData 不匹配"

    dut._log.info("test_diagonal PASSED（对角线两跳路由两条路径均正确）")


@cocotb.test()
async def test_multihop_data_integrity(dut):
    """T67: 多跳数据完整性 — 验证两跳传输数据不丢失不篡改

    路径: PLLU[0]→[East]→PLLU[1]→[South]→PLLU[3]
    模拟软件路由: 先在第一跳验证数据, 然后在第二跳验证相同数据。
    同时测试多种数据模式(全0, 全1, 棋盘格, 随机)确保无位翻转。
    """
    # 测试数据模式(144-bit值)
    test_patterns = [
        ("全零", 0x0),
        ("全一", (1 << 144) - 1),
        ("棋盘格AA", 0xAA_AAAA_AAAA_AAAA_AAAA_AAAA_AAAA_AAAA_AAAA_AAAA),
        ("棋盘格55", 0x55_5555_5555_5555_5555_5555_5555_5555_5555_5555),
        ("递增",    0x01_0203_0405_0607_0809_0A0B_0C0D_0E0F_1011_1213),
    ]

    for pattern_name, data in test_patterns:
        clear_all_inputs(dut)
        await Timer(1, unit="ns")

        # 第一跳: PLLU[0] →[East]→ PLLU[1]
        set_tx(dut, pllu=0, direction=EAST, valid=1, data=data)
        await Timer(1, unit="ns")

        rx_valid_1w, rx_data_1w, _ = get_rx(dut, pllu=1, direction=WEST)
        assert rx_valid_1w == 1, \
            f"{pattern_name}: 第一跳 PLLU[1].West rxValid 期望1, 实际 {rx_valid_1w}"
        assert rx_data_1w == (data & MASK_144), \
            f"{pattern_name}: 第一跳数据不匹配 — " \
            f"期望 0x{data & MASK_144:036X}, 实际 0x{rx_data_1w:036X}"

        clear_all_inputs(dut)
        await Timer(1, unit="ns")

        # 第二跳: PLLU[1] →[South]→ PLLU[3] (转发相同数据)
        set_tx(dut, pllu=1, direction=SOUTH, valid=1, data=data)
        await Timer(1, unit="ns")

        rx_valid_3n, rx_data_3n, _ = get_rx(dut, pllu=3, direction=NORTH)
        assert rx_valid_3n == 1, \
            f"{pattern_name}: 第二跳 PLLU[3].North rxValid 期望1, 实际 {rx_valid_3n}"
        assert rx_data_3n == (data & MASK_144), \
            f"{pattern_name}: 第二跳数据不匹配 — " \
            f"期望 0x{data & MASK_144:036X}, 实际 0x{rx_data_3n:036X}"

        # 端到端: 第一跳和第二跳数据一致
        assert rx_data_1w == rx_data_3n, \
            f"{pattern_name}: 两跳数据不一致 — hop1=0x{rx_data_1w:036X}, hop2=0x{rx_data_3n:036X}"

    clear_all_inputs(dut)
    await Timer(1, unit="ns")
    dut._log.info("test_multihop_data_integrity PASSED（5种模式两跳数据完整性验证）")
