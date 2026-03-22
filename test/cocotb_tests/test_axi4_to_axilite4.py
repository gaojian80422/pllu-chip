"""Axi4ToAxiLite4 cocotb验证测试 (3个测试)

RTL端口 (来自Axi4ToAxiLite4.v, SpinalHDL生成, 纯组合逻辑, 无时钟/复位):
  AXI4 从机侧 (cocotb驱动, 模拟VexRiscv输出):
    io_axi4_aw_valid[1] / io_axi4_aw_ready[1] / io_axi4_aw_payload_addr[31:0]
    io_axi4_w_valid[1]  / io_axi4_w_ready[1]  / io_axi4_w_payload_data[31:0] / io_axi4_w_payload_strb[3:0]
    io_axi4_b_valid[1]  / io_axi4_b_ready[1]  / io_axi4_b_payload_resp[1:0]
    io_axi4_ar_valid[1] / io_axi4_ar_ready[1] / io_axi4_ar_payload_addr[31:0]
    io_axi4_r_valid[1]  / io_axi4_r_ready[1]  / io_axi4_r_payload_data[31:0] / io_axi4_r_payload_resp[1:0]
  AxiLite4 主机侧 (cocotb接收+响应, 模拟AxiInterconnect输入):
    io_axil_aw_valid[1] / io_axil_aw_ready[1] / io_axil_aw_payload_addr[31:0] / io_axil_aw_payload_prot[2:0]
    io_axil_w_valid[1]  / io_axil_w_ready[1]  / io_axil_w_payload_data[31:0]  / io_axil_w_payload_strb[3:0]
    io_axil_b_valid[1]  / io_axil_b_ready[1]  / io_axil_b_payload_resp[1:0]
    io_axil_ar_valid[1] / io_axil_ar_ready[1] / io_axil_ar_payload_addr[31:0] / io_axil_ar_payload_prot[2:0]
    io_axil_r_valid[1]  / io_axil_r_ready[1]  / io_axil_r_payload_data[31:0]  / io_axil_r_payload_resp[1:0]

纯组合适配器测试策略：
  - 无需时钟，直接驱动输入信号并在同一时间步检验输出
  - 使用 cocotb Timer(1, "ns") 等待组合逻辑稳定

测试列表:
  1. test_write_passthrough  — 驱动AXI4 AW+W，验证AxiLite4侧addr/data/strb正确；再驱动AxiLite4 B响应，验证AXI4侧resp
  2. test_read_passthrough   — 驱动AXI4 AR，验证AxiLite4 AR；驱动AxiLite4 R响应，验证AXI4 R
  3. test_burst_assertion    — 单拍事务(len=0逻辑等价)正常工作, 验证valid/ready信号直连
"""
import cocotb
from cocotb.triggers import Timer


async def settle():
    """等待1ns使组合逻辑稳定"""
    await Timer(1, units="ns")


def init_inputs(dut):
    """初始化所有输入为0/无效状态"""
    # AXI4 主侧输入
    dut.io_axi4_aw_valid.value = 0
    dut.io_axi4_aw_payload_addr.value = 0
    dut.io_axi4_w_valid.value = 0
    dut.io_axi4_w_payload_data.value = 0
    dut.io_axi4_w_payload_strb.value = 0
    dut.io_axi4_b_ready.value = 0
    dut.io_axi4_ar_valid.value = 0
    dut.io_axi4_ar_payload_addr.value = 0
    dut.io_axi4_r_ready.value = 0
    # AxiLite4 从机侧输入
    dut.io_axil_aw_ready.value = 0
    dut.io_axil_w_ready.value = 0
    dut.io_axil_b_valid.value = 0
    dut.io_axil_b_payload_resp.value = 0
    dut.io_axil_ar_ready.value = 0
    dut.io_axil_r_valid.value = 0
    dut.io_axil_r_payload_data.value = 0
    dut.io_axil_r_payload_resp.value = 0


# ===========================================================================
# 测试1: 写通道穿透验证
# ===========================================================================
@cocotb.test()
async def test_write_passthrough(dut):
    """驱动AXI4 AW+W，验证AxiLite4侧收到正确addr/data/strb；再驱动B响应往回"""
    init_inputs(dut)
    await settle()

    # --- AW 通道 ---
    TEST_ADDR = 0xDEAD_BEEF
    dut.io_axi4_aw_valid.value = 1
    dut.io_axi4_aw_payload_addr.value = TEST_ADDR
    await settle()

    assert int(dut.io_axil_aw_valid.value) == 1, \
        f"io_axil_aw_valid应为1, 实际={int(dut.io_axil_aw_valid.value)}"
    assert int(dut.io_axil_aw_payload_addr.value) == TEST_ADDR, \
        f"io_axil_aw_payload_addr应为0x{TEST_ADDR:08X}, 实际=0x{int(dut.io_axil_aw_payload_addr.value):08X}"
    assert int(dut.io_axil_aw_payload_prot.value) == 0, \
        f"io_axil_aw_payload_prot应为0, 实际={int(dut.io_axil_aw_payload_prot.value)}"

    # AxiLite4从机接受AW → AXI4侧应看到ready
    dut.io_axil_aw_ready.value = 1
    await settle()
    assert int(dut.io_axi4_aw_ready.value) == 1, \
        f"io_axi4_aw_ready应为1, 实际={int(dut.io_axi4_aw_ready.value)}"

    dut.io_axil_aw_ready.value = 0
    dut.io_axi4_aw_valid.value = 0
    await settle()

    # --- W 通道 ---
    TEST_DATA = 0x12345678
    TEST_STRB = 0xA   # 0b1010
    dut.io_axi4_w_valid.value = 1
    dut.io_axi4_w_payload_data.value = TEST_DATA
    dut.io_axi4_w_payload_strb.value = TEST_STRB
    await settle()

    assert int(dut.io_axil_w_valid.value) == 1, \
        f"io_axil_w_valid应为1, 实际={int(dut.io_axil_w_valid.value)}"
    assert int(dut.io_axil_w_payload_data.value) == TEST_DATA, \
        f"io_axil_w_payload_data应为0x{TEST_DATA:08X}, 实际=0x{int(dut.io_axil_w_payload_data.value):08X}"
    assert int(dut.io_axil_w_payload_strb.value) == TEST_STRB, \
        f"io_axil_w_payload_strb应为0x{TEST_STRB:X}, 实际=0x{int(dut.io_axil_w_payload_strb.value):X}"

    # AxiLite4从机接受W → ready穿透
    dut.io_axil_w_ready.value = 1
    await settle()
    assert int(dut.io_axi4_w_ready.value) == 1, \
        f"io_axi4_w_ready应为1, 实际={int(dut.io_axi4_w_ready.value)}"

    dut.io_axil_w_ready.value = 0
    dut.io_axi4_w_valid.value = 0
    await settle()

    # --- B 通道 (AxiLite4→AXI4 响应) ---
    TEST_RESP = 0b10   # SLVERR
    dut.io_axil_b_valid.value = 1
    dut.io_axil_b_payload_resp.value = TEST_RESP
    dut.io_axi4_b_ready.value = 1
    await settle()

    assert int(dut.io_axi4_b_valid.value) == 1, \
        f"io_axi4_b_valid应为1, 实际={int(dut.io_axi4_b_valid.value)}"
    assert int(dut.io_axi4_b_payload_resp.value) == TEST_RESP, \
        f"io_axi4_b_payload_resp应为{TEST_RESP}, 实际={int(dut.io_axi4_b_payload_resp.value)}"
    assert int(dut.io_axil_b_ready.value) == 1, \
        f"io_axil_b_ready应为1, 实际={int(dut.io_axil_b_ready.value)}"

    # 清除
    dut.io_axil_b_valid.value = 0
    dut.io_axi4_b_ready.value = 0
    await settle()
    assert int(dut.io_axi4_b_valid.value) == 0, \
        f"io_axi4_b_valid应为0 (b_valid去掉后), 实际={int(dut.io_axi4_b_valid.value)}"


# ===========================================================================
# 测试2: 读通道穿透验证
# ===========================================================================
@cocotb.test()
async def test_read_passthrough(dut):
    """驱动AXI4 AR，验证AxiLite4 AR；驱动AxiLite4 R响应，验证AXI4 R"""
    init_inputs(dut)
    await settle()

    # --- AR 通道 ---
    TEST_ADDR = 0xCAFE_BABE
    dut.io_axi4_ar_valid.value = 1
    dut.io_axi4_ar_payload_addr.value = TEST_ADDR
    await settle()

    assert int(dut.io_axil_ar_valid.value) == 1, \
        f"io_axil_ar_valid应为1, 实际={int(dut.io_axil_ar_valid.value)}"
    assert int(dut.io_axil_ar_payload_addr.value) == TEST_ADDR, \
        f"io_axil_ar_payload_addr应为0x{TEST_ADDR:08X}, 实际=0x{int(dut.io_axil_ar_payload_addr.value):08X}"
    assert int(dut.io_axil_ar_payload_prot.value) == 0, \
        f"io_axil_ar_payload_prot应为0, 实际={int(dut.io_axil_ar_payload_prot.value)}"

    # AxiLite4从机接受AR → ready穿透
    dut.io_axil_ar_ready.value = 1
    await settle()
    assert int(dut.io_axi4_ar_ready.value) == 1, \
        f"io_axi4_ar_ready应为1, 实际={int(dut.io_axi4_ar_ready.value)}"

    dut.io_axil_ar_ready.value = 0
    dut.io_axi4_ar_valid.value = 0
    await settle()

    # --- R 通道 (AxiLite4→AXI4 读响应) ---
    TEST_DATA = 0xABCDEF01
    TEST_RESP = 0b00   # OKAY
    dut.io_axil_r_valid.value = 1
    dut.io_axil_r_payload_data.value = TEST_DATA
    dut.io_axil_r_payload_resp.value = TEST_RESP
    dut.io_axi4_r_ready.value = 1
    await settle()

    assert int(dut.io_axi4_r_valid.value) == 1, \
        f"io_axi4_r_valid应为1, 实际={int(dut.io_axi4_r_valid.value)}"
    assert int(dut.io_axi4_r_payload_data.value) == TEST_DATA, \
        f"io_axi4_r_payload_data应为0x{TEST_DATA:08X}, 实际=0x{int(dut.io_axi4_r_payload_data.value):08X}"
    assert int(dut.io_axi4_r_payload_resp.value) == TEST_RESP, \
        f"io_axi4_r_payload_resp应为{TEST_RESP}, 实际={int(dut.io_axi4_r_payload_resp.value)}"
    assert int(dut.io_axil_r_ready.value) == 1, \
        f"io_axil_r_ready应为1, 实际={int(dut.io_axil_r_ready.value)}"

    # r_valid撤销后AXI4侧也应撤销
    dut.io_axil_r_valid.value = 0
    dut.io_axi4_r_ready.value = 0
    await settle()
    assert int(dut.io_axi4_r_valid.value) == 0, \
        f"io_axi4_r_valid应为0 (r_valid去掉后), 实际={int(dut.io_axi4_r_valid.value)}"


# ===========================================================================
# 测试3: 单拍事务(burst_assertion) — valid/ready直连验证
# ===========================================================================
# ===========================================================================
@cocotb.test()
async def test_burst_assertion(dut):
    """单拍事务(len=0等价): 验证valid/ready直连无死锁, 完整写+读往返"""
    init_inputs(dut)
    await settle()

    # ---- 完整写事务 ----
    # 步骤1: AXI4发AW，AxiLite4侧尚未准备好
    dut.io_axi4_aw_valid.value = 1
    dut.io_axi4_aw_payload_addr.value = 0x1000
    dut.io_axil_aw_ready.value = 0
    await settle()
    assert int(dut.io_axi4_aw_ready.value) == 0, \
        "AxiLite4 ready=0时, AXI4侧应看到ready=0"

    # 步骤2: AxiLite4接受AW
    dut.io_axil_aw_ready.value = 1
    await settle()
    assert int(dut.io_axi4_aw_ready.value) == 1, \
        "AxiLite4 ready=1时, AXI4侧应看到ready=1"
    dut.io_axil_aw_ready.value = 0
    dut.io_axi4_aw_valid.value = 0
    await settle()

    # 步骤3: AXI4发W
    dut.io_axi4_w_valid.value = 1
    dut.io_axi4_w_payload_data.value = 0xDEAD_CAFE
    dut.io_axi4_w_payload_strb.value = 0xF
    dut.io_axil_w_ready.value = 1
    await settle()
    assert int(dut.io_axil_w_valid.value) == 1, "W通道valid应穿透"
    assert int(dut.io_axi4_w_ready.value) == 1, "W通道ready应穿透"
    dut.io_axil_w_ready.value = 0
    dut.io_axi4_w_valid.value = 0
    await settle()

    # 步骤4: AxiLite4发B响应 OKAY
    dut.io_axil_b_valid.value = 1
    dut.io_axil_b_payload_resp.value = 0   # OKAY
    dut.io_axi4_b_ready.value = 1
    await settle()
    assert int(dut.io_axi4_b_valid.value) == 1, "B valid应穿透"
    assert int(dut.io_axi4_b_payload_resp.value) == 0, \
        f"B resp应为OKAY(0), 实际={int(dut.io_axi4_b_payload_resp.value)}"
    dut.io_axil_b_valid.value = 0
    dut.io_axi4_b_ready.value = 0
    await settle()

    # ---- 完整读事务 ----
    # 步骤5: AXI4发AR
    dut.io_axi4_ar_valid.value = 1
    dut.io_axi4_ar_payload_addr.value = 0x1000
    dut.io_axil_ar_ready.value = 1
    await settle()
    assert int(dut.io_axil_ar_valid.value) == 1, "AR valid应穿透"
    assert int(dut.io_axi4_ar_ready.value) == 1, "AR ready应穿透"
    dut.io_axil_ar_ready.value = 0
    dut.io_axi4_ar_valid.value = 0
    await settle()

    # 步骤6: AxiLite4发R响应
    EXPECTED_DATA = 0x0000_1234
    dut.io_axil_r_valid.value = 1
    dut.io_axil_r_payload_data.value = EXPECTED_DATA
    dut.io_axil_r_payload_resp.value = 0   # OKAY
    dut.io_axi4_r_ready.value = 1
    await settle()
    assert int(dut.io_axi4_r_valid.value) == 1, "R valid应穿透"
    assert int(dut.io_axi4_r_payload_data.value) == EXPECTED_DATA, \
        f"R data应为0x{EXPECTED_DATA:08X}, 实际=0x{int(dut.io_axi4_r_payload_data.value):08X}"
    assert int(dut.io_axi4_r_payload_resp.value) == 0, \
        f"R resp应为OKAY(0), 实际={int(dut.io_axi4_r_payload_resp.value)}"
    dut.io_axil_r_valid.value = 0
    dut.io_axi4_r_ready.value = 0
    await settle()


# ===========================================================================
# 测试4: T58 — 长突发分拆验证 (多次连续单拍事务模拟)
# ===========================================================================
@cocotb.test()
async def test_long_burst_split(dut):
    """T58: 验证AXI4到AXI-Lite适配器正确处理多次连续单拍事务

    AXI-Lite不支持burst, 所以长burst需拆分为单拍。
    本适配器是纯组合穿透, 验证连续多次单拍写+读往返:
    - 4次连续写事务(不同地址/数据)
    - 4次连续读事务
    - 所有事务valid/ready信号正确穿透且不互相干扰
    """
    init_inputs(dut)
    await settle()

    # 模拟4次连续写事务(等价于burst=4的拆分)
    addrs = [0x1000, 0x1004, 0x1008, 0x100C]
    datas = [0xDEAD_0001, 0xDEAD_0002, 0xDEAD_0003, 0xDEAD_0004]

    for i, (addr, data) in enumerate(zip(addrs, datas)):
        # AW通道
        dut.io_axi4_aw_valid.value = 1
        dut.io_axi4_aw_payload_addr.value = addr
        dut.io_axil_aw_ready.value = 1
        await settle()

        assert int(dut.io_axil_aw_valid.value) == 1, \
            f"第{i}次写: AW valid应穿透"
        assert int(dut.io_axil_aw_payload_addr.value) == addr, \
            f"第{i}次写: AW addr应为 0x{addr:08X}"
        assert int(dut.io_axi4_aw_ready.value) == 1, \
            f"第{i}次写: AW ready应穿透"

        dut.io_axi4_aw_valid.value = 0
        dut.io_axil_aw_ready.value = 0
        await settle()

        # W通道
        dut.io_axi4_w_valid.value = 1
        dut.io_axi4_w_payload_data.value = data
        dut.io_axi4_w_payload_strb.value = 0xF
        dut.io_axil_w_ready.value = 1
        await settle()

        assert int(dut.io_axil_w_valid.value) == 1, \
            f"第{i}次写: W valid应穿透"
        assert int(dut.io_axil_w_payload_data.value) == data, \
            f"第{i}次写: W data应为 0x{data:08X}"

        dut.io_axi4_w_valid.value = 0
        dut.io_axil_w_ready.value = 0
        await settle()

        # B通道响应
        dut.io_axil_b_valid.value = 1
        dut.io_axil_b_payload_resp.value = 0
        dut.io_axi4_b_ready.value = 1
        await settle()

        assert int(dut.io_axi4_b_valid.value) == 1, \
            f"第{i}次写: B valid应穿透"
        assert int(dut.io_axi4_b_payload_resp.value) == 0, \
            f"第{i}次写: B resp应为OKAY"

        dut.io_axil_b_valid.value = 0
        dut.io_axi4_b_ready.value = 0
        await settle()

    # 模拟4次连续读事务
    read_datas = [0xBEEF_0001, 0xBEEF_0002, 0xBEEF_0003, 0xBEEF_0004]

    for i, (addr, rdata) in enumerate(zip(addrs, read_datas)):
        # AR通道
        dut.io_axi4_ar_valid.value = 1
        dut.io_axi4_ar_payload_addr.value = addr
        dut.io_axil_ar_ready.value = 1
        await settle()

        assert int(dut.io_axil_ar_valid.value) == 1, \
            f"第{i}次读: AR valid应穿透"
        assert int(dut.io_axil_ar_payload_addr.value) == addr, \
            f"第{i}次读: AR addr应为 0x{addr:08X}"

        dut.io_axi4_ar_valid.value = 0
        dut.io_axil_ar_ready.value = 0
        await settle()

        # R通道响应
        dut.io_axil_r_valid.value = 1
        dut.io_axil_r_payload_data.value = rdata
        dut.io_axil_r_payload_resp.value = 0
        dut.io_axi4_r_ready.value = 1
        await settle()

        assert int(dut.io_axi4_r_valid.value) == 1, \
            f"第{i}次读: R valid应穿透"
        assert int(dut.io_axi4_r_payload_data.value) == rdata, \
            f"第{i}次读: R data应为 0x{rdata:08X}"
        assert int(dut.io_axi4_r_payload_resp.value) == 0, \
            f"第{i}次读: R resp应为OKAY"

        dut.io_axil_r_valid.value = 0
        dut.io_axi4_r_ready.value = 0
        await settle()
