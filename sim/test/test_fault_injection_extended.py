"""扩展异常注入与错误处理测试

覆盖 ISA / MAC / VEC / LUT / DMA / PLLU 错误标志 共 15 个测试场景。
"""
import numpy as np
import pytest
from sim.isa import Opcode, Instruction, encode, decode
from sim.mac import MacArray, MacMode
from sim.vec import VecOp, vec_execute, LANES
from sim.lut import LutUnit, make_silu_table, make_exp_table
from sim.l1_sram import L1Sram
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.reduce import reduce_execute, ReduceOp
from sim.sequencer import Sequencer
from sim.pllu import Pllu

pytestmark = pytest.mark.smoke


# ===== ISA 异常处理 =====

class TestIsaFaultHandling:
    """ISA 层面的异常指令处理"""

    def test_all_reserved_opcodes_halt_gracefully(self):
        """执行 RESERVED opcode → sequencer 应停机并置 error_illegal_inst 标志"""
        seq = Sequencer()
        # 构造一条 RESERVED opcode (0x3F) 指令
        reserved_word = encode(Instruction(opcode=Opcode.RESERVED))
        seq.load_program([reserved_word])
        seq.run(max_cycles=10)
        assert seq.halted, "执行 RESERVED 指令后 sequencer 应停机"
        assert seq.error_illegal_inst, "执行 RESERVED 指令后 error_illegal_inst 应置位"

    def test_decode_all_64_opcodes(self):
        """遍历 0-63 所有原始 opcode, 验证有效值正确解码、无效值映射为 RESERVED"""
        valid_opcodes = {op.value for op in Opcode if op != Opcode.RESERVED}
        for raw in range(64):
            word = raw << 26  # opcode 位于 bit[31:26]
            inst = decode(word)
            if raw in valid_opcodes:
                assert inst.opcode.value == raw, (
                    f"有效 opcode {raw:#04x} 应正确解码, 实际得到 {inst.opcode}")
            else:
                assert inst.opcode == Opcode.RESERVED, (
                    f"无效 opcode {raw:#04x} 应解码为 RESERVED, 实际得到 {inst.opcode}")

    def test_nop_does_nothing(self):
        """NOP 指令不修改任何状态 (寄存器 / PC 仅正常+1 / 不停机)"""
        seq = Sequencer()
        # 加载: NOP + HALT
        nop_word = encode(Instruction(opcode=Opcode.NOP))
        halt_word = encode(Instruction(opcode=Opcode.HALT))
        seq.load_program([nop_word, halt_word])

        # 预设寄存器为非零值, 确认 NOP 不会修改
        for i in range(1, 16):
            seq.regs[i] = i * 100

        regs_before = list(seq.regs)
        seq.run(max_cycles=100)

        assert seq.halted, "程序应在 HALT 处正常停机"
        assert not seq.error_illegal_inst, "NOP 不应触发非法指令错误"
        # R0 永远是 0; 其余寄存器应保持不变
        for i in range(1, 16):
            assert seq.regs[i] == regs_before[i], (
                f"NOP 不应修改 R{i}: 期望 {regs_before[i]}, 实际 {seq.regs[i]}")


# ===== MAC 异常场景 =====

class TestMacFaultScenarios:
    """MAC 阵列在异常输入下的行为"""

    def test_mac_nan_weight_propagation(self):
        """权重含 NaN → FP16 MAC 输出包含 NaN"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16, 不累加, 不 dequant
        weights = np.ones((1, 8, 8), dtype=np.float16)
        weights[0, 0, 0] = np.float16('nan')  # 第一行会命中 NaN
        activations = np.ones((1, 8), dtype=np.float16)
        result = mac.compute(weights, activations, k_count=1)
        # 至少第 0 行应为 NaN (因为 weights[0,0,0]*act[0] = NaN)
        assert np.isnan(result[0]), "权重含 NaN 时对应输出行应为 NaN"

    def test_mac_inf_activation(self):
        """激活含 Inf → FP16 MAC 输出是 Inf 而非崩溃"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16
        weights = np.ones((1, 8, 8), dtype=np.float16)
        activations = np.full((1, 8), np.float16('inf'), dtype=np.float16)
        result = mac.compute(weights, activations, k_count=1)
        # 8×Inf求和 = Inf, 不应崩溃
        for i in range(8):
            assert np.isinf(result[i]) or np.isnan(result[i]), (
                f"Inf 激活输入后第 {i} 行输出应为 Inf 或 NaN, 实际 {result[i]}")

    def test_mac_w4a4_extreme_values(self):
        """W4A4 极端值: max_w4(7) × max_a4(7) × 8 lane 累加, 验证 INT32 不溢出"""
        mac = MacArray()
        mac.configure(0b00000)  # W4A4, 不累加, 不 dequant → 输出 INT32
        weights = np.full((1, 8, 8), 7, dtype=np.int8)
        activations = np.full((1, 8), 7, dtype=np.int8)
        result = mac.compute(weights, activations, k_count=1)
        # 每行: 8 × (7 × 7) = 392, INT32 可轻松容纳
        expected = 7 * 7 * 8
        for i in range(8):
            assert result[i] == expected, (
                f"行 {i}: 期望 {expected}, 实际 {result[i]}")

    def test_mac_zero_k_count(self):
        """k_count=0 → 不执行任何乘累加, 输出应为零 (累加器清零模式)"""
        mac = MacArray()
        mac.configure(0b00000)  # W4A4, 无累加
        weights = np.zeros((0, 8, 8), dtype=np.int8)
        activations = np.zeros((0, 8), dtype=np.int8)
        result = mac.compute(weights, activations, k_count=0)
        for i in range(8):
            assert result[i] == 0, (
                f"k_count=0 时行 {i} 应为 0, 实际 {result[i]}")


# ===== VEC 异常场景 =====

class TestVecFaultScenarios:
    """VEC ALU 在特殊浮点值下的行为"""

    def test_vec_nan_propagation(self):
        """NaN + 正常值 → 结果为 NaN"""
        a = np.full(LANES, np.float16('nan'), dtype=np.float16)
        b = np.full(LANES, np.float16(1.0), dtype=np.float16)
        result = vec_execute(VecOp.ADD, a, b)
        for i in range(LANES):
            assert np.isnan(result[i]), (
                f"NaN + 1.0 在 lane {i} 应为 NaN, 实际 {result[i]}")

    def test_vec_inf_minus_inf(self):
        """Inf - Inf → NaN (IEEE 754 规定)"""
        a = np.full(LANES, np.float16('inf'), dtype=np.float16)
        b = np.full(LANES, np.float16('inf'), dtype=np.float16)
        result = vec_execute(VecOp.SUB, a, b)
        for i in range(LANES):
            assert np.isnan(result[i]), (
                f"Inf - Inf 在 lane {i} 应为 NaN, 实际 {result[i]}")

    def test_vec_zero_times_inf(self):
        """0 × Inf → NaN (IEEE 754 规定)"""
        a = np.full(LANES, np.float16(0.0), dtype=np.float16)
        b = np.full(LANES, np.float16('inf'), dtype=np.float16)
        result = vec_execute(VecOp.MUL, a, b)
        for i in range(LANES):
            assert np.isnan(result[i]), (
                f"0 × Inf 在 lane {i} 应为 NaN, 实际 {result[i]}")

    def test_vec_denormal_handling(self):
        """非规格化数 (denormal) 输入不应导致崩溃"""
        # FP16 最小正 denormal ≈ 5.96e-8
        denormal = np.float16(5.96e-8)
        a = np.full(LANES, denormal, dtype=np.float16)
        b = np.full(LANES, denormal, dtype=np.float16)
        # denormal + denormal 应能正常运算
        result = vec_execute(VecOp.ADD, a, b)
        for i in range(LANES):
            assert np.isfinite(result[i]), (
                f"denormal 相加在 lane {i} 应为有限值, 实际 {result[i]}")
        # denormal * denormal → 接近零 (可能 flush 为 0)
        result_mul = vec_execute(VecOp.MUL, a, b)
        for i in range(LANES):
            assert not np.isnan(result_mul[i]), (
                f"denormal 相乘在 lane {i} 不应为 NaN, 实际 {result_mul[i]}")


# ===== LUT 异常场景 =====

class TestLutFaultScenarios:
    """LUT 单元在异常输入下的行为"""

    def test_lut_out_of_range_clamp(self):
        """输入超出 LUT 配置范围 → 应被钳位到边界值"""
        lut = LutUnit()
        # 加载一个简单的线性表: table[i] = i (范围 0~255)
        table = np.arange(256, dtype=np.float16)
        lut.load_table(table, input_min=0.0, input_max=10.0)

        # 远超最大值 → 应钳位到表尾附近 (插值可能返回 254 或 255)
        far_above = np.array([100.0], dtype=np.float16)
        result_high = lut.lookup(far_above)
        assert float(result_high[0]) >= 253.0, (
            f"超出上界应钳位到表尾附近, 实际 {result_high[0]}")

        # 远低于最小值 → 应钳位到表头 (≈0)
        far_below = np.array([-100.0], dtype=np.float16)
        result_low = lut.lookup(far_below)
        assert result_low[0] == np.float16(0.0), (
            f"超出下界应钳位到表头 0, 实际 {result_low[0]}")

    def test_lut_nan_input(self):
        """NaN 输入不应导致崩溃 (可返回任意有限值或 NaN, 但不得异常退出)"""
        lut = LutUnit()
        table_data, x_min, x_max = make_silu_table()
        lut.load_table(table_data, x_min, x_max)

        nan_input = np.array([np.float16('nan')], dtype=np.float16)
        # 不应抛出异常
        result = lut.lookup(nan_input)
        # 结果存在且长度为 1 即可 (NaN 经 clip 后行为依赖 numpy 版本)
        assert len(result) == 1, "NaN 输入不应导致崩溃, 应返回长度正确的结果"


# ===== DMA 异常场景 =====

class TestDmaFaultScenarios:
    """DMA 控制器在异常参数下的行为"""

    def test_dma_zero_length_transfer(self):
        """length=0 的 DMA 传输不应崩溃"""
        l1 = L1Sram()
        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: b'\x00' * s,
            dram_write=lambda a, d: None,
        )
        # 零长度传输: 不应崩溃, 也不应越界
        result = dma.transfer(0, 0, 0, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        # 只要不崩溃即通过; result 为 None 表示成功也可接受
        assert result is None or isinstance(result, str), (
            "零长度 DMA 传输应正常返回 (None 或错误字符串)")


# ===== PLLU 综合错误标志 =====

class TestPlluErrorFlags:
    """PLLU 综合错误标志测试: 非法指令 / 路由失败 / barrier 超时"""

    def test_pllu_error_flags_comprehensive(self):
        """依次触发 3 种错误类型, 验证 error_status 各位独立正确

        error_status 位定义:
          [0] = dma_bounds
          [1] = illegal_inst
          [2] = route_fail
          [3] = barrier_timeout
        """
        from sim.message import MessageUnit
        from sim.barrier import BarrierUnit

        # --- 场景 1: 非法指令 (bit[1]) ---
        pllu1 = Pllu(pllu_id=0)
        reserved_word = encode(Instruction(opcode=Opcode.RESERVED))
        halt_word = encode(Instruction(opcode=Opcode.HALT))
        pllu1.sequencer.load_program([reserved_word, halt_word])
        pllu1.sequencer.run(max_cycles=10)
        pllu1.sync_error_status()
        assert pllu1.error_status & 0x02, (
            "执行 RESERVED 指令后 error_status[1] (illegal_inst) 应置位")

        # --- 场景 2: 路由失败 (bit[2]) ---
        msg_unit = MessageUnit(pllu_id=0)
        pllu2 = Pllu(pllu_id=0, message_unit=msg_unit)
        # 未配置路由表, 直接发送消息 → route_fail
        l1 = pllu2.l1
        # send 需要 L1 数据, 写入 16 字节 payload
        l1.write_block(0, b'\x00' * 16)
        msg_unit.send(payload_addr=0, length=16, target_id=5,
                      msg_type=0, l1_sram=l1)
        pllu2.sync_error_status()
        assert pllu2.error_status & 0x04, (
            "未配置路由表发送消息后 error_status[2] (route_fail) 应置位")

        # --- 场景 3: barrier 超时 (bit[3]) ---
        # 使用极小的超时阈值以便快速触发
        barrier = BarrierUnit(num_pllus=2, timeout_threshold=10)
        barrier.set_barrier_mask(0b11)  # 需要 PLLU 0 和 PLLU 1 同时到达
        pllu3 = Pllu(pllu_id=0, barrier_unit=barrier)
        # 只有 PLLU 0 到达, PLLU 1 永远不到达 → 超时
        barrier.arrive(0, imm=0)
        for _ in range(20):
            barrier.tick()
        pllu3.sync_error_status()
        assert pllu3.error_status & 0x08, (
            "barrier 超时后 error_status[3] (barrier_timeout) 应置位")
