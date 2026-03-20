# test/cocotb_tests/test_global_ctrl.py
"""GlobalCtrlSim cocotb验证测试

RTL端口 (来自GlobalCtrlSim.v, SpinalHDL生成, numPllus=4):
  AXI-Lite输入:
    io_axi_aw_valid / io_axi_aw_payload_addr[7:0] / io_axi_aw_payload_prot[2:0]
    io_axi_w_valid / io_axi_w_payload_data[31:0] / io_axi_w_payload_strb[3:0]
    io_axi_b_ready
    io_axi_ar_valid / io_axi_ar_payload_addr[7:0] / io_axi_ar_payload_prot[2:0]
    io_axi_r_ready
  AXI-Lite输出:
    io_axi_aw_ready / io_axi_w_ready
    io_axi_b_valid / io_axi_b_payload_resp[1:0]
    io_axi_ar_ready
    io_axi_r_valid / io_axi_r_payload_data[31:0] / io_axi_r_payload_resp[1:0]
  其他输入:
    io_chipStatus[31:0] — 芯片状态输入
    io_errorMap[3:0]    — 错误映射输入（numPllus=4）
    io_temperature[15:0] — 温度输入
  其他输出:
    io_plluEnable[3:0]  — PLLU使能输出
    io_plluStart[3:0]   — PLLU启动脉冲输出
    io_plluStop[3:0]    — PLLU停止脉冲输出
    io_barrierMask[3:0] — 屏障掩码输出
    io_wdtReload        — 看门狗重载脉冲输出
    clk / reset         — 时钟/复位(高有效)

寄存器映射:
  0x00 CHIP_ID       (RO) — 0x504C4C55
  0x04 CHIP_STATUS   (RO) — from io_chipStatus
  0x08 PLLU_ENABLE_L (RW)
  0x10 PLLU_START_L  (W, 脉冲)
  0x18 PLLU_STOP_L   (W, 脉冲)
  0x20 ERROR_MAP_L   (RO) — from io_errorMap
  0x28 BARRIER_MASK_L (RW)
  0x30 TEMPERATURE   (RO) — from io_temperature
  0x34 WDT_RELOAD    (W, 写任意值→脉冲)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read


# ---------------------------------------------------------------------------
# 本地复位辅助（reset 高有效）
# ---------------------------------------------------------------------------
async def reset_dut(dut):
    """高有效复位：拉高 reset 3周期后释放"""
    dut.reset.value = 1
    dut.io_chipStatus.value = 0
    dut.io_errorMap.value = 0
    dut.io_temperature.value = 0
    # 初始化AXI信号
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_aw_payload_addr.value = 0
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 0
    dut.io_axi_w_payload_data.value = 0
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 0
    dut.io_axi_ar_valid.value = 0
    dut.io_axi_ar_payload_addr.value = 0
    dut.io_axi_ar_payload_prot.value = 0
    dut.io_axi_r_ready.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_reg(dut, addr, data):
    """写GlobalCtrl寄存器"""
    await axi_write(dut, addr, data, strb=0xF, prefix="io_axi")


async def read_reg(dut, addr):
    """读GlobalCtrl寄存器"""
    return await axi_read(dut, addr, prefix="io_axi")


# ---------------------------------------------------------------------------
# 测试1: CHIP_ID只读 — 硬编码常量，写入被忽略
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_chip_id_readonly(dut):
    """CHIP_ID是硬编码常量0x504C4C55，写入被忽略"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 读取CHIP_ID，期望0x504C4C55
    chip_id = await read_reg(dut, 0x00)
    assert chip_id == 0x504C4C55, \
        f"CHIP_ID应为0x504C4C55，实际={hex(chip_id)}"

    # 尝试写入（应被忽略）
    await write_reg(dut, 0x00, 0xDEADBEEF)
    await RisingEdge(dut.clk)

    # 读回，仍应为0x504C4C55
    chip_id = await read_reg(dut, 0x00)
    assert chip_id == 0x504C4C55, \
        f"写入后CHIP_ID仍应为0x504C4C55，实际={hex(chip_id)}"


# ---------------------------------------------------------------------------
# 测试2: PLLU_ENABLE — 写入低32位→读回验证→输出正确（numPllus=4只用低4位）
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_pllu_enable(dut):
    """写入PLLU_ENABLE低32位→读回验证→io_plluEnable输出正确"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后使能应为0
    enable_val = await read_reg(dut, 0x08)
    assert enable_val == 0, f"复位后PLLU_ENABLE应为0，实际={hex(enable_val)}"
    assert int(dut.io_plluEnable.value) == 0, \
        f"复位后io_plluEnable应为0，实际={int(dut.io_plluEnable.value)}"

    # 写入0xF（numPllus=4，低4位有效）
    await write_reg(dut, 0x08, 0xF)
    await RisingEdge(dut.clk)

    # 读回，低4位应为0xF
    enable_val = await read_reg(dut, 0x08)
    assert (enable_val & 0xF) == 0xF, \
        f"PLLU_ENABLE读回应为0xF，实际={hex(enable_val & 0xF)}"

    # io_plluEnable输出应为0xF
    assert int(dut.io_plluEnable.value) == 0xF, \
        f"io_plluEnable应为0xF，实际={int(dut.io_plluEnable.value)}"

    # 写入0x5（bit0和bit2使能）
    await write_reg(dut, 0x08, 0x5)
    await RisingEdge(dut.clk)

    enable_val = await read_reg(dut, 0x08)
    assert (enable_val & 0xF) == 0x5, \
        f"PLLU_ENABLE读回应为0x5，实际={hex(enable_val & 0xF)}"
    assert int(dut.io_plluEnable.value) == 0x5, \
        f"io_plluEnable应为0x5，实际={int(dut.io_plluEnable.value)}"


# ---------------------------------------------------------------------------
# 测试3: PLLU_START 脉冲 — 写1→产生单周期脉冲→自动清零
#
# 时序说明（通过 test_debug_pulse 实测验证）：
#   SpinalHDL 生成的 AxiLite4SlaveFactory 中：
#     io_axi_aw_ready = factory_writeOccur (组合逻辑)
#   cocotb while 循环在时钟沿 N 检测到 aw_ready && w_ready 后退出。
#   startReg 是时序寄存器，在时钟沿 N 锁存写数据，因此需等待时钟沿 N+1
#   后才能读到新值（post-cycle 1）。时钟沿 N+2 时 startReg 被清零。
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_pllu_start_pulse(dut):
    """PLLU_START写1→产生单周期脉冲→自动清零"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 初始状态io_plluStart应为0
    assert int(dut.io_plluStart.value) == 0, \
        f"初始io_plluStart应为0，实际={int(dut.io_plluStart.value)}"

    # 写0xF到PLLU_START（0x10）
    dut.io_axi_aw_valid.value = 1
    dut.io_axi_aw_payload_addr.value = 0x10
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 1
    dut.io_axi_w_payload_data.value = 0xF
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 1

    # 等待AW和W握手（时钟沿 N，此沿锁存 startReg=0xF）
    while True:
        await RisingEdge(dut.clk)
        if int(dut.io_axi_aw_ready.value) and int(dut.io_axi_w_ready.value):
            break
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_w_valid.value = 0

    # 等待时钟沿 N+1（startReg 的新值在此沿后可读）
    await RisingEdge(dut.clk)
    start_val = int(dut.io_plluStart.value)
    assert start_val == 0xF, \
        f"PLLU_START脉冲期间io_plluStart应为0xF，实际={hex(start_val)}"

    # 时钟沿 N+2：startReg := 0（自动清零）
    await RisingEdge(dut.clk)
    start_val = int(dut.io_plluStart.value)
    assert start_val == 0, \
        f"PLLU_START脉冲后io_plluStart应自动清零，实际={hex(start_val)}"


# ---------------------------------------------------------------------------
# 测试4: PLLU_STOP — 写1→产生停止脉冲→自动清零
# 时序说明同 test_pllu_start_pulse：握手时钟沿 N 后需额外等一个 RisingEdge
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_pllu_stop(dut):
    """PLLU_STOP写1→产生停止脉冲→自动清零"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 初始状态io_plluStop应为0
    assert int(dut.io_plluStop.value) == 0, \
        f"初始io_plluStop应为0，实际={int(dut.io_plluStop.value)}"

    # 写0xA（bit1、bit3）到PLLU_STOP (0x18)
    dut.io_axi_aw_valid.value = 1
    dut.io_axi_aw_payload_addr.value = 0x18
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 1
    dut.io_axi_w_payload_data.value = 0xA
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 1

    # 等待AW和W握手（时钟沿 N）
    while True:
        await RisingEdge(dut.clk)
        if int(dut.io_axi_aw_ready.value) and int(dut.io_axi_w_ready.value):
            break
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_w_valid.value = 0

    # 等待时钟沿 N+1（stopReg 的新值在此沿后可读）
    await RisingEdge(dut.clk)
    stop_val = int(dut.io_plluStop.value)
    assert stop_val == 0xA, \
        f"PLLU_STOP脉冲期间io_plluStop应为0xA，实际={hex(stop_val)}"

    # 时钟沿 N+2：stopReg := 0（自动清零）
    await RisingEdge(dut.clk)
    stop_val = int(dut.io_plluStop.value)
    assert stop_val == 0, \
        f"PLLU_STOP脉冲后io_plluStop应自动清零，实际={hex(stop_val)}"


# ---------------------------------------------------------------------------
# 测试5: ERROR_MAP 只读 — 从外部输入，不可写
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_error_map_readonly(dut):
    """ERROR_MAP从外部输入→只读，写入被忽略"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 设置外部errorMap输入
    dut.io_errorMap.value = 0xA  # bit1、bit3有错误
    await RisingEdge(dut.clk)

    # 读取ERROR_MAP_L
    error_val = await read_reg(dut, 0x20)
    assert (error_val & 0xF) == 0xA, \
        f"ERROR_MAP应反映外部输入0xA，实际={hex(error_val & 0xF)}"

    # 尝试写入（应被忽略）
    await write_reg(dut, 0x20, 0x0)
    await RisingEdge(dut.clk)

    # io_errorMap输入改变，读回应跟随外部输入
    dut.io_errorMap.value = 0x5
    await RisingEdge(dut.clk)

    error_val = await read_reg(dut, 0x20)
    assert (error_val & 0xF) == 0x5, \
        f"ERROR_MAP应跟随外部输入变化为0x5，实际={hex(error_val & 0xF)}"


# ---------------------------------------------------------------------------
# 测试6: BARRIER_MASK 读写
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_barrier_mask_rw(dut):
    """BARRIER_MASK读写测试"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 复位后应为0
    val = await read_reg(dut, 0x28)
    assert val == 0, f"复位后BARRIER_MASK应为0，实际={hex(val)}"
    assert int(dut.io_barrierMask.value) == 0, \
        f"复位后io_barrierMask应为0，实际={int(dut.io_barrierMask.value)}"

    # 写入0xC（bit2、bit3）
    await write_reg(dut, 0x28, 0xC)
    await RisingEdge(dut.clk)

    val = await read_reg(dut, 0x28)
    assert (val & 0xF) == 0xC, \
        f"BARRIER_MASK读回应为0xC，实际={hex(val & 0xF)}"
    assert int(dut.io_barrierMask.value) == 0xC, \
        f"io_barrierMask应为0xC，实际={int(dut.io_barrierMask.value)}"

    # 写入0x3（bit0、bit1）
    await write_reg(dut, 0x28, 0x3)
    await RisingEdge(dut.clk)

    val = await read_reg(dut, 0x28)
    assert (val & 0xF) == 0x3, \
        f"BARRIER_MASK读回应为0x3，实际={hex(val & 0xF)}"
    assert int(dut.io_barrierMask.value) == 0x3, \
        f"io_barrierMask应为0x3，实际={int(dut.io_barrierMask.value)}"


# ---------------------------------------------------------------------------
# 测试7: TEMPERATURE 只读 — 从外部输入
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_temperature_readonly(dut):
    """TEMPERATURE从外部输入→只读"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 设置温度 = 25°C * 16 = 400 = 0x190
    dut.io_temperature.value = 400
    await RisingEdge(dut.clk)

    temp_val = await read_reg(dut, 0x30)
    assert (temp_val & 0xFFFF) == 400, \
        f"TEMPERATURE应为400（25°C×16），实际={hex(temp_val & 0xFFFF)}"

    # 尝试写入（应被忽略）
    await write_reg(dut, 0x30, 0xFFFF)
    await RisingEdge(dut.clk)

    # 温度变为85°C * 16 = 1360 = 0x550
    dut.io_temperature.value = 1360
    await RisingEdge(dut.clk)

    temp_val = await read_reg(dut, 0x30)
    assert (temp_val & 0xFFFF) == 1360, \
        f"TEMPERATURE应跟随外部输入变为1360（85°C×16），实际={hex(temp_val & 0xFFFF)}"


# ---------------------------------------------------------------------------
# 测试8: WDT_RELOAD 脉冲 — 写入任意值→产生脉冲→自动清零
# 时序说明同 test_pllu_start_pulse：握手时钟沿 N 后、时钟沿 N+1 前采样
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_wdt_reload_pulse(dut):
    """WDT_RELOAD写入→产生单周期脉冲→自动清零"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset_dut(dut)

    # 初始状态io_wdtReload应为0
    assert int(dut.io_wdtReload.value) == 0, \
        f"初始io_wdtReload应为0，实际={int(dut.io_wdtReload.value)}"

    # 写任意值到WDT_RELOAD (0x34)
    dut.io_axi_aw_valid.value = 1
    dut.io_axi_aw_payload_addr.value = 0x34
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 1
    dut.io_axi_w_payload_data.value = 0xDEAD
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 1

    # 等待AW和W握手（时钟沿 N）
    while True:
        await RisingEdge(dut.clk)
        if int(dut.io_axi_aw_ready.value) and int(dut.io_axi_w_ready.value):
            break
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_w_valid.value = 0

    # 等待时钟沿 N+1（wdtReg 的新值在此沿后可读）
    await RisingEdge(dut.clk)
    wdt_val = int(dut.io_wdtReload.value)
    assert wdt_val == 1, \
        f"WDT_RELOAD脉冲期间io_wdtReload应为1，实际={wdt_val}"

    # 时钟沿 N+2：wdtReg := False（自动清零）
    await RisingEdge(dut.clk)
    wdt_val = int(dut.io_wdtReload.value)
    assert wdt_val == 0, \
        f"WDT_RELOAD脉冲后io_wdtReload应自动清零，实际={wdt_val}"

    # 再次写入验证重复脉冲
    dut.io_axi_aw_valid.value = 1
    dut.io_axi_aw_payload_addr.value = 0x34
    dut.io_axi_aw_payload_prot.value = 0
    dut.io_axi_w_valid.value = 1
    dut.io_axi_w_payload_data.value = 0x1234
    dut.io_axi_w_payload_strb.value = 0xF
    dut.io_axi_b_ready.value = 1

    while True:
        await RisingEdge(dut.clk)
        if int(dut.io_axi_aw_ready.value) and int(dut.io_axi_w_ready.value):
            break
    dut.io_axi_aw_valid.value = 0
    dut.io_axi_w_valid.value = 0

    # 等待时钟沿 N+1 后采样第二次脉冲
    await RisingEdge(dut.clk)
    wdt_val = int(dut.io_wdtReload.value)
    assert wdt_val == 1, \
        f"第二次WDT_RELOAD脉冲期间io_wdtReload应为1，实际={wdt_val}"

    await RisingEdge(dut.clk)
    wdt_val = int(dut.io_wdtReload.value)
    assert wdt_val == 0, \
        f"第二次WDT_RELOAD脉冲后io_wdtReload应自动清零，实际={wdt_val}"
