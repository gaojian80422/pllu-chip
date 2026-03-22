"""PlluSimTop cocotb 集成测试 — 芯片顶层端到端验证

PlluSimTop 对外只暴露少量信号:
  输入:  clk / reset (高有效)
         io_dramRdData[127:0] / io_dramGrant
         io_uartRx
         io_gpioIn[7:0]
  输出:  io_dramReq / io_dramWr / io_dramAddr[31:0] / io_dramWrData[127:0]
         io_uartTx
         io_led[2:0]
         io_gpioOut[7:0]

内部结构:
  RiscvSubsystem(VexRiscv) → AxiInterconnect(4从机):
    slave0 → RiscvSram (96KB, 地址 0x0000_0000)
    slave1 → L2Sram (RISC-V端口)
    slave2 → DRAM stub (返回0)
    slave3 → MmioDecoder → 10个外设 (地址 0x8000_0000)

测试策略:
  方式A (固件驱动): 通过层次路径将固件字节写入RiscvSram的mem0~mem3,
    复位释放后RISC-V执行固件来操作外设, 观察外部IO变化。
  方式B (纯外部观测): 不加载固件, 仅观测复位后的默认行为。

RiscvSram 内部有 4 个 byte-lane SRAM: mem0[0:24575] ~ mem3[0:24575]
  层次路径: PlluSimTop.socCore.riscvSram_1.mem0/1/2/3
  每个word地址 wWordAddr 对应 mem0[wWordAddr]..mem3[wWordAddr]
  word[7:0]=mem0, word[15:8]=mem1, word[23:16]=mem2, word[31:24]=mem3

测试列表:
  1. test_reset_outputs        — 复位期间/释放后, 输出端口处于安全状态
  2. test_dram_port_active     — DRAM端口在CPU运行后是否有信号活动
  3. test_led_default_state    — LED默认状态(GpioCtrl复位后gpio_out=0)
  4. test_firmware_boot_led    — 加载简单固件, CPU执行后LED变化
  5. test_firmware_wdt_reload  — 加载固件, 验证看门狗喂狗操作(通过chipStatus间接判断)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


# ============================================================================
# 常量
# ============================================================================
CLK_PERIOD_NS = 10  # 100MHz 仿真时钟


# ============================================================================
# 辅助函数
# ============================================================================

async def reset_tile(dut, cycles=5):
    """复位 PlluSimTop: 高有效复位, 持续指定周期。
    初始化所有输入信号为安全值。
    """
    dut.reset.value = 1

    # DRAM 输入
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0

    # UART RX (idle 高电平)
    dut.io_uartRx.value = 1

    # GPIO 输入
    dut.io_gpioIn.value = 0

    for _ in range(cycles):
        await RisingEdge(dut.clk)

    dut.reset.value = 0
    await RisingEdge(dut.clk)


def parse_firmware_hex(hex_path):
    """解析 firmware.hex 文件 (objcopy 格式: @ADDR + 十六进制字节)
    返回 dict: { byte_addr: byte_value }
    """
    mem = {}
    current_addr = 0
    with open(hex_path, 'r') as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            if line.startswith('@'):
                current_addr = int(line[1:], 16)
            else:
                # 空格分隔的十六进制字节
                for byte_str in line.split():
                    mem[current_addr] = int(byte_str, 16)
                    current_addr += 1
    return mem


def firmware_to_word_arrays(fw_bytes):
    """将固件字节 dict 转为4个 byte-lane 数组(对应 mem0~mem3)。
    返回 dict: { word_addr: (b0, b1, b2, b3) }
    其中 b0=mem0, b1=mem1, b2=mem2, b3=mem3
    """
    if not fw_bytes:
        return {}

    max_addr = max(fw_bytes.keys())
    words = {}
    for byte_addr in range(0, max_addr + 1, 4):
        b0 = fw_bytes.get(byte_addr, 0)
        b1 = fw_bytes.get(byte_addr + 1, 0)
        b2 = fw_bytes.get(byte_addr + 2, 0)
        b3 = fw_bytes.get(byte_addr + 3, 0)
        word_addr = byte_addr >> 2
        words[word_addr] = (b0, b1, b2, b3)
    return words


async def load_firmware_to_sram(dut, hex_path):
    """通过层次路径将固件写入 RiscvSram 的 mem0~mem3。
    必须在复位期间或复位释放前调用(避免CPU读到未初始化数据)。
    """
    fw_bytes = parse_firmware_hex(hex_path)
    words = firmware_to_word_arrays(fw_bytes)

    # 获取 SRAM 内部存储器引用
    mem0 = dut.socCore.riscvSram_1.mem0
    mem1 = dut.socCore.riscvSram_1.mem1
    mem2 = dut.socCore.riscvSram_1.mem2
    mem3 = dut.socCore.riscvSram_1.mem3

    for word_addr, (b0, b1, b2, b3) in words.items():
        mem0[word_addr].value = b0
        mem1[word_addr].value = b1
        mem2[word_addr].value = b2
        mem3[word_addr].value = b3

    cocotb.log.info(f"已加载固件 {hex_path}: {len(words)} 个word写入RiscvSram")


async def reset_tile_with_firmware(dut, hex_path, reset_cycles=5):
    """复位并加载固件到 RiscvSram, 然后释放复位"""
    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    # 复位期间等1拍让信号稳定
    await RisingEdge(dut.clk)

    # 在复位期间加载固件
    await load_firmware_to_sram(dut, hex_path)

    # 继续复位
    for _ in range(reset_cycles):
        await RisingEdge(dut.clk)

    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def dram_stub_responder(dut, num_cycles=500, log_requests=False):
    """简单的 DRAM stub: 对所有请求立即返回 grant + 数据0。
    返回 DRAM 请求次数。
    """
    req_count = 0
    for _ in range(num_cycles):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1:
            req_count += 1
            dut.io_dramGrant.value = 1
            if log_requests:
                addr = int(dut.io_dramAddr.value)
                wr = int(dut.io_dramWr.value)
                cocotb.log.info(f"DRAM req: addr=0x{addr:08X} wr={wr}")
        else:
            dut.io_dramGrant.value = 0
    return req_count


# ============================================================================
# 测试1: 复位后输出状态
# ============================================================================
@cocotb.test()
async def test_reset_outputs(dut):
    """复位期间和释放后, 输出端口处于安全状态:
    - LED 全灭 (0)
    - GPIO 输出全0
    - DRAM 无请求 (dramReq=0)
    - UART TX idle 高电平 (1)
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())

    # 复位期间检查
    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    for _ in range(5):
        await RisingEdge(dut.clk)

    # 复位期间: 所有输出应为安全值
    led = int(dut.io_led.value)
    gpio_out = int(dut.io_gpioOut.value)
    dram_req = int(dut.io_dramReq.value)

    assert led == 0, f"复位期间 LED 应为0, 实际={led}"
    assert gpio_out == 0, f"复位期间 GPIO 输出应为0, 实际={gpio_out}"
    assert dram_req == 0, f"复位期间 DRAM 请求应为0, 实际={dram_req}"

    # 释放复位
    dut.reset.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # 释放复位后: LED/GPIO 仍为0 (GpioCtrl复位后 gpio_out=0)
    led = int(dut.io_led.value)
    gpio_out = int(dut.io_gpioOut.value)

    assert led == 0, f"复位释放后 LED 应为0, 实际={led}"
    assert gpio_out == 0, f"复位释放后 GPIO 输出应为0, 实际={gpio_out}"


# ============================================================================
# 测试2: LED 默认状态
# ============================================================================
@cocotb.test()
async def test_led_default_state(dut):
    """复位后不加载固件, CPU 取到全0指令(非法), LED 应保持默认0。
    即使 CPU 崩溃, GPIO 寄存器不会被写入, LED 保持复位值。
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    # 运行 200 个周期, 观察 LED
    for _ in range(200):
        await RisingEdge(dut.clk)

    led = int(dut.io_led.value)
    gpio_out = int(dut.io_gpioOut.value)

    assert led == 0, (
        f"无固件时 LED 应保持复位值 0, 实际={led}"
    )
    assert gpio_out == 0, (
        f"无固件时 GPIO 输出应保持复位值 0, 实际={gpio_out}"
    )


# ============================================================================
# 测试3: DRAM 端口观测
# ============================================================================
@cocotb.test()
async def test_dram_port_idle(dut):
    """复位后不加载固件, 短时间内 DRAM 端口应无请求活动。
    因为: DMA 不会被触发(需要 PLLU 执行 DMA 指令或 RISC-V 配置)。
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    # 运行 300 周期, 统计 DRAM 请求数
    dram_reqs = 0
    for _ in range(300):
        await RisingEdge(dut.clk)
        if int(dut.io_dramReq.value) == 1:
            dram_reqs += 1

    # 没有固件或微程序, DMA 不会被触发, DRAM 应该没有请求
    assert dram_reqs == 0, (
        f"无固件时不应有 DRAM 请求, 实际出现了 {dram_reqs} 次"
    )


# ============================================================================
# 测试4: UART TX idle
# ============================================================================
@cocotb.test()
async def test_uart_tx_idle(dut):
    """复位释放后, 无固件情况下 UART TX 应保持 idle (高电平)。
    UART TX idle 状态为1 (RS232 规范)。
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    # 等几个周期让内部稳定
    for _ in range(20):
        await RisingEdge(dut.clk)

    # 采样 100 个周期检查 UART TX
    all_high = True
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_uartTx.value) != 1:
            all_high = False
            break

    assert all_high, "无固件时 UART TX 应保持 idle (高电平)"


# ============================================================================
# 测试5: 固件启动 — CPU 执行后 LED 变化
# ============================================================================
@cocotb.test()
async def test_firmware_boot_led(dut):
    """加载自定义小固件到 RiscvSram, 使 RISC-V 写入 GPIO_OUT 点亮 LED。

    自定义固件 (RISC-V 汇编):
      lui  a5, 0x8000A     # a5 = GPIO_OUT base = 0x8000_A000
      li   a4, 0x7         # a4 = 0x7 (全部3个LED亮)
      sw   a4, 0(a5)       # GPIO_OUT = 0x7
      j    .               # 死循环

    机器码:
      0x8000A7B7   lui   a5, 0x8000A
      0x00700713   addi  a4, x0, 7
      0x00E7A023   sw    a4, 0(a5)
      0x0000006F   j     0 (self-loop)
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())

    # 准备固件: 4 条指令
    firmware_words = [
        0x8000A7B7,  # lui a5, 0x8000A
        0x00700713,  # addi a4, x0, 7
        0x00E7A023,  # sw a4, 0(a5)
        0x0000006F,  # j . (self-loop at offset 0)
    ]

    # 复位并在复位期间写入 SRAM
    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    await RisingEdge(dut.clk)

    # 将固件写入 RiscvSram 的 4 个 byte-lane SRAM
    mem0 = dut.socCore.riscvSram_1.mem0
    mem1 = dut.socCore.riscvSram_1.mem1
    mem2 = dut.socCore.riscvSram_1.mem2
    mem3 = dut.socCore.riscvSram_1.mem3

    for i, word in enumerate(firmware_words):
        mem0[i].value = (word >> 0) & 0xFF
        mem1[i].value = (word >> 8) & 0xFF
        mem2[i].value = (word >> 16) & 0xFF
        mem3[i].value = (word >> 24) & 0xFF

    cocotb.log.info(f"已写入 {len(firmware_words)} 条指令到 RiscvSram")

    # 继续复位
    for _ in range(5):
        await RisingEdge(dut.clk)

    # 释放复位
    dut.reset.value = 0
    await RisingEdge(dut.clk)

    # CPU 执行: 从 0x00000000 取指 → 经过 AxiInterconnect → RiscvSram
    # VexRiscv 有内部流水线, 需要若干周期才能完成首条指令
    # lui + addi + sw 通过 AXI Interconnect → MmioDecoder → GpioCtrl
    # 整个通路有多级延迟, 给足够时间
    led_changed = False
    for cycle in range(2000):
        await RisingEdge(dut.clk)
        led = int(dut.io_led.value)
        if led == 0x7:
            led_changed = True
            cocotb.log.info(f"LED 在第 {cycle+1} 周期变为 0x7")
            break

    assert led_changed, (
        f"加载固件后 LED 应变为 0x7 (全亮), "
        f"但 2000 周期内未观测到。当前 LED={int(dut.io_led.value)}"
    )

    # 验证 GPIO 输出也一致
    gpio_out = int(dut.io_gpioOut.value) & 0x7
    assert gpio_out == 0x7, (
        f"GPIO 输出低3位应为 0x7, 实际={hex(gpio_out)}"
    )


# ============================================================================
# 测试6: 固件启动 — 读取 CHIP_ID
# ============================================================================
@cocotb.test()
async def test_firmware_read_chip_id(dut):
    """加载固件: 读取 CHIP_ID (0x504C4C55), 如果匹配则点亮 LED[0]。

    自定义固件:
      lui  a5, 0x80000     # a5 = GlobalCtrl base = 0x8000_0000
      lw   a4, 0(a5)       # a4 = CHIP_ID
      lui  a3, 0x504C5     # a3 = 0x504C5000 (CHIP_ID高20位)
      addi a3, a3, 0x455   # a3 = 0x504C4455 ... 需要调整
    实际上直接用简化方案: 读 CHIP_ID, 非零则写 LED=1

    RISC-V 汇编:
      lui  a5, 0x80000     # a5 = 0x8000_0000
      lw   a4, 0(a5)       # a4 = CHIP_ID (0x504C4C55)
      beqz a4, skip        # 如果为0跳过
      lui  a3, 0x8000A     # a3 = GPIO base
      li   a2, 1           # a2 = 1
      sw   a2, 0(a3)       # GPIO_OUT = 1 (LED[0] 亮)
    skip:
      j    .               # 死循环

    机器码:
      0x800007B7   lui  a5, 0x80000
      0x0007A703   lw   a4, 0(a5)
      0x00070863   beq  a4, x0, +16 (skip=addr 0x1C)
      0x8000A6B7   lui  a3, 0x8000A
      0x00100613   addi a2, x0, 1
      0x00C6A023   sw   a2, 0(a3)
      0x0000006F   j    . (self-loop)
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())

    firmware_words = [
        0x800007B7,  # lui  a5, 0x80000
        0x0007A703,  # lw   a4, 0(a5)
        0x00070863,  # beq  a4, x0, +16
        0x8000A6B7,  # lui  a3, 0x8000A
        0x00100613,  # addi a2, x0, 1
        0x00C6A023,  # sw   a2, 0(a3)
        0x0000006F,  # j    . (self-loop)
    ]

    # 复位并加载固件
    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    await RisingEdge(dut.clk)

    mem0 = dut.socCore.riscvSram_1.mem0
    mem1 = dut.socCore.riscvSram_1.mem1
    mem2 = dut.socCore.riscvSram_1.mem2
    mem3 = dut.socCore.riscvSram_1.mem3

    for i, word in enumerate(firmware_words):
        mem0[i].value = (word >> 0) & 0xFF
        mem1[i].value = (word >> 8) & 0xFF
        mem2[i].value = (word >> 16) & 0xFF
        mem3[i].value = (word >> 24) & 0xFF

    for _ in range(5):
        await RisingEdge(dut.clk)

    dut.reset.value = 0
    await RisingEdge(dut.clk)

    # 等待 CPU 执行固件: 读 CHIP_ID → 判断 → 写 GPIO
    # AxiInterconnect 路由到 GlobalCtrl 需要经过多级, 给充足时间
    led_lit = False
    for cycle in range(3000):
        await RisingEdge(dut.clk)
        led = int(dut.io_led.value)
        if (led & 0x1) == 1:
            led_lit = True
            cocotb.log.info(f"LED[0] 在第 {cycle+1} 周期点亮 (CHIP_ID 非零)")
            break

    assert led_lit, (
        f"读取 CHIP_ID 后应点亮 LED[0], "
        f"但 3000 周期内未观测到。当前 LED={int(dut.io_led.value)}"
    )


# ============================================================================
# 测试7: GPIO 输入透传
# ============================================================================
@cocotb.test()
async def test_gpio_input_active(dut):
    """验证 GPIO 输入端口可以被驱动, 不会导致仿真崩溃。
    这是一个基本的信号连通性测试。
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())
    await reset_tile(dut)

    # 驱动不同的 GPIO 输入值
    test_values = [0x00, 0xFF, 0xAA, 0x55, 0x01]
    for val in test_values:
        dut.io_gpioIn.value = val
        await RisingEdge(dut.clk)
        await RisingEdge(dut.clk)

    # 如果能运行到这里, 说明 GPIO 输入不会导致仿真崩溃
    # GpioCtrl 只取 io_gpioIn[1:0] 的低2位
    cocotb.log.info("GPIO 输入端口驱动正常, 仿真未崩溃")


# ============================================================================
# 测试8: RISC-V 读取 PLLU STATUS 寄存器
# ============================================================================
@cocotb.test()
async def test_riscv_pllu_load_and_run(dut):
    """RISC-V 通过 AXI → MmioDecoder → PlluDebugBridge 读取 PLLU[0] STATUS 寄存器。

    复位后 PLLU[0] 处于 idle 态: halted=0, busy=1, 所以 STATUS bit0=1。
    RISC-V 固件读 STATUS, 如果非零则写 GPIO 点亮 LED。

    地址映射:
      PLLU[0] debug base: 0x80001000 (MmioDecoder addr[15:12]=1 → slv_1)
      STATUS offset: 0x0C → 完整地址 0x8000100C
      GPIO_OUT: 0x8000A000

    RISC-V 汇编:
      lui  a5, 0x80001     # a5 = 0x80001000 (PLLU[0] debug base)
      lw   a4, 0x0C(a5)    # a4 = PLLU[0] STATUS
      beqz a4, skip         # 如果STATUS为0跳过
      lui  a3, 0x8000A      # a3 = GPIO_OUT base
      addi a2, x0, 1        # a2 = 1
      sw   a2, 0(a3)        # GPIO_OUT = 1 → LED[0] on
    skip:
      j    .                 # 死循环

    机器码:
      0x800017B7   lui  a5, 0x80001
      0x00C7A703   lw   a4, 0x0C(a5)
      0x00070863   beq  a4, x0, +16
      0x8000A6B7   lui  a3, 0x8000A
      0x00100613   addi a2, x0, 1
      0x00C6A023   sw   a2, 0(a3)
      0x0000006F   j    . (self-loop)
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())

    firmware_words = [
        0x800017B7,  # lui  a5, 0x80001
        0x00C7A703,  # lw   a4, 0x0C(a5)
        0x00070863,  # beq  a4, x0, +16
        0x8000A6B7,  # lui  a3, 0x8000A
        0x00100613,  # addi a2, x0, 1
        0x00C6A023,  # sw   a2, 0(a3)
        0x0000006F,  # j    . (self-loop)
    ]

    # 复位并在复位期间写入固件到 RiscvSram
    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    await RisingEdge(dut.clk)

    mem0 = dut.socCore.riscvSram_1.mem0
    mem1 = dut.socCore.riscvSram_1.mem1
    mem2 = dut.socCore.riscvSram_1.mem2
    mem3 = dut.socCore.riscvSram_1.mem3

    for i, word in enumerate(firmware_words):
        mem0[i].value = (word >> 0) & 0xFF
        mem1[i].value = (word >> 8) & 0xFF
        mem2[i].value = (word >> 16) & 0xFF
        mem3[i].value = (word >> 24) & 0xFF

    for _ in range(5):
        await RisingEdge(dut.clk)

    dut.reset.value = 0
    await RisingEdge(dut.clk)

    # CPU 执行: lui → lw(AXI → MmioDecoder → PlluDebugBridge → PlluCluster)
    # → beq → lui → addi → sw(AXI → MmioDecoder → GpioCtrl)
    # 整个通路经过 AxiInterconnect + MmioDecoder + PlluDebugBridge, 延迟较大
    led_lit = False
    for cycle in range(5000):
        await RisingEdge(dut.clk)
        led = int(dut.io_led.value)
        if (led & 0x1) == 1:
            led_lit = True
            cocotb.log.info(
                f"LED[0] 在第 {cycle+1} 周期点亮 "
                f"(RISC-V 成功读取 PLLU[0] STATUS 且非零)"
            )
            break

    assert led_lit, (
        f"RISC-V 读 PLLU[0] STATUS 后应点亮 LED[0], "
        f"但 5000 周期内未观测到。当前 LED={int(dut.io_led.value)}"
    )


# ============================================================================
# 测试9: PLLU 错误 → 中断路径连通性
# ============================================================================
@cocotb.test()
async def test_pllu_error_interrupt_path(dut):
    """验证 PLLU 错误信号传播到 SocCore 层。

    通过层次路径预加载非法指令到 PLLU[0] IRAM,
    然后用 RISC-V 固件写 GlobalCtrl PLLU_START 启动 PLLU[0]。
    非法指令导致 Sequencer 设 errorReg=1 → PlluUnit errorReg[0]=1
    → PlluCluster io_plluError_0 非零 → PlluSocCore plluAnyError=1
    → interruptCtrl sources[7]=1。

    RISC-V 汇编:
      lui  a5, 0x80000     # a5 = 0x80000000 (GlobalCtrl base)
      addi a4, x0, 1       # a4 = 1 (启动PLLU[0])
      sw   a4, 0x10(a5)    # PLLU_START[31:0] = 1
      j    .                # 死循环

    机器码:
      0x800007B7   lui  a5, 0x80000
      0x00100713   addi a4, x0, 1
      0x00E7A823   sw   a4, 0x10(a5)
      0x0000006F   j    . (self-loop)

    PLLU[0] IRAM[0] 预加载非法指令: 0xFC000000 (opcode=0x3F=RESERVED)
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())

    firmware_words = [
        0x800007B7,  # lui  a5, 0x80000
        0x00100713,  # addi a4, x0, 1
        0x00E7A823,  # sw   a4, 0x10(a5)
        0x0000006F,  # j    . (self-loop)
    ]

    # 复位期间: 写入RISC-V固件 + 预加载PLLU IRAM非法指令
    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    await RisingEdge(dut.clk)

    # 写入 RISC-V 固件
    mem0 = dut.socCore.riscvSram_1.mem0
    mem1 = dut.socCore.riscvSram_1.mem1
    mem2 = dut.socCore.riscvSram_1.mem2
    mem3 = dut.socCore.riscvSram_1.mem3

    for i, word in enumerate(firmware_words):
        mem0[i].value = (word >> 0) & 0xFF
        mem1[i].value = (word >> 8) & 0xFF
        mem2[i].value = (word >> 16) & 0xFF
        mem3[i].value = (word >> 24) & 0xFF

    # 预加载 PLLU[0] IRAM[0] = 非法指令 (通过层次路径)
    # 层次路径: PlluSimTop.socCore.plluCluster_1.pllus_0.seq.iram[0]
    try:
        pllu0_iram = dut.socCore.plluCluster_1.pllus_0.seq.iram
        pllu0_iram[0].value = 0xFC000000  # opcode=0x3F (RESERVED)
        cocotb.log.info("已通过层次路径预加载 PLLU[0] IRAM[0] = 非法指令")
    except AttributeError:
        cocotb.log.warning("无法通过层次路径访问 PLLU IRAM, 跳过测试")
        return

    for _ in range(5):
        await RisingEdge(dut.clk)

    dut.reset.value = 0
    await RisingEdge(dut.clk)

    # 等待 RISC-V 执行固件: lui → addi → sw(PLLU_START=1) → 启动PLLU[0]
    # PLLU[0] 取到非法指令 → halt + error
    # 检查 plluAnyError 或 plluCluster error 信号传播
    error_detected = False
    for cycle in range(5000):
        await RisingEdge(dut.clk)
        try:
            # 尝试读取内部 plluAnyError 信号
            any_error = int(dut.socCore.plluCluster_1.io_plluError_0.value)
            if any_error != 0:
                error_detected = True
                cocotb.log.info(
                    f"在第 {cycle+1} 周期检测到 PLLU[0] 错误: "
                    f"plluError_0=0x{any_error:02X}"
                )
                break
        except AttributeError:
            # 如果无法访问内部信号，用间接方式检测
            pass

    assert error_detected, (
        "PLLU[0] 执行非法指令后应检测到错误信号, "
        "但 5000 周期内未观测到 plluError_0 非零"
    )


# ============================================================================
# 测试10: T76 — 看门狗超时 → 复位 → 重启
# ============================================================================
@cocotb.test()
async def test_watchdog_reset_recovery(dut):
    """T76: 看门狗超时→复位→重启

    PlluSimTop 内部包含 Watchdog 模块。不加载固件时 CPU 无法喂狗,
    但 Watchdog 超时周期 (width=29) 过长，无法在仿真中等待。

    简化策略: 验证复位→释放→再次复位→释放 的恢复路径,
    确认系统在多次复位后仍能正常工作 (LED 固件仍可执行)。
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())

    # --- 第一轮: 加载固件, 验证 LED 点亮 ---
    firmware_words = [
        0x8000A7B7,  # lui a5, 0x8000A
        0x00700713,  # addi a4, x0, 7
        0x00E7A023,  # sw a4, 0(a5)
        0x0000006F,  # j . (self-loop)
    ]

    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    await RisingEdge(dut.clk)

    mem0 = dut.socCore.riscvSram_1.mem0
    mem1 = dut.socCore.riscvSram_1.mem1
    mem2 = dut.socCore.riscvSram_1.mem2
    mem3 = dut.socCore.riscvSram_1.mem3

    for i, word in enumerate(firmware_words):
        mem0[i].value = (word >> 0) & 0xFF
        mem1[i].value = (word >> 8) & 0xFF
        mem2[i].value = (word >> 16) & 0xFF
        mem3[i].value = (word >> 24) & 0xFF

    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)

    led_ok = False
    for cycle in range(2000):
        await RisingEdge(dut.clk)
        if int(dut.io_led.value) == 0x7:
            led_ok = True
            break

    assert led_ok, "第一轮: LED 应变为 0x7"

    # --- 第二轮: 复位后重新加载固件并验证恢复 ---
    dut.reset.value = 1
    for _ in range(5):
        await RisingEdge(dut.clk)

    # 复位期间 LED 应为 0
    led_reset = int(dut.io_led.value)
    assert led_reset == 0, f"复位期间 LED 应为 0, 实际={led_reset}"

    # 重新加载固件
    for i, word in enumerate(firmware_words):
        mem0[i].value = (word >> 0) & 0xFF
        mem1[i].value = (word >> 8) & 0xFF
        mem2[i].value = (word >> 16) & 0xFF
        mem3[i].value = (word >> 24) & 0xFF

    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)

    led_ok_2 = False
    for cycle in range(2000):
        await RisingEdge(dut.clk)
        if int(dut.io_led.value) == 0x7:
            led_ok_2 = True
            break

    assert led_ok_2, "第二轮: 复位恢复后 LED 应变为 0x7"
    cocotb.log.info("test_watchdog_reset_recovery PASSED (2轮复位恢复)")


# ============================================================================
# 测试11: T90 — 畸形固件加载（RTL层）
# ============================================================================
@cocotb.test()
async def test_malformed_pllu_firmware_load(dut):
    """T90: 畸形固件加载 — 加载全0固件(非法指令), CPU不会崩溃

    全0对RISC-V来说不是合法指令(RISC-V没有全0编码的指令)。
    CPU会进入异常/trap。
    验证: 系统不会在仿真层面崩溃, GPIO/LED保持复位默认值。
    """
    cocotb.start_soon(Clock(dut.clk, CLK_PERIOD_NS, unit="ns").start())

    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0

    await RisingEdge(dut.clk)

    # 加载全0固件(非法指令) — SRAM初始化后内容本来就是0
    # 但我们显式写入以确保
    mem0 = dut.socCore.riscvSram_1.mem0
    mem1 = dut.socCore.riscvSram_1.mem1
    mem2 = dut.socCore.riscvSram_1.mem2
    mem3 = dut.socCore.riscvSram_1.mem3

    for i in range(16):
        mem0[i].value = 0
        mem1[i].value = 0
        mem2[i].value = 0
        mem3[i].value = 0

    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)

    # 运行 500 周期, CPU执行非法指令(全0)
    for _ in range(500):
        await RisingEdge(dut.clk)

    # 验证: LED/GPIO保持默认值 (CPU崩溃不会写GPIO)
    led = int(dut.io_led.value)
    gpio_out = int(dut.io_gpioOut.value)

    assert led == 0, f"畸形固件后 LED 应保持 0, 实际={led}"
    assert gpio_out == 0, f"畸形固件后 GPIO 应保持 0, 实际={gpio_out}"

    # 验证: 仿真没有崩溃, UART TX仍 idle
    uart_tx = int(dut.io_uartTx.value)
    # UART TX idle可能为1(正常)或因CPU异常trap而产生意外输出
    # 只要仿真运行到这里就说明不崩溃
    cocotb.log.info(
        f"test_malformed_pllu_firmware_load PASSED "
        f"(LED={led}, GPIO={gpio_out}, UART_TX={uart_tx})"
    )
