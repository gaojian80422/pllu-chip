"""Phase 6: RISC-V 固件协同深度验证

Step 6.1: 固件协同验证 — 完整 boot-config-infer 流程, 多PLLU配置, 中断驱动, 广播barrier
Step 6.2: Boot 序列全路径 — IRAM加载→执行→参数表
Step 6.3: MMIO 寄存器运行时行为 — 读写一致性, 只读寄存器, 运行时更新

验证策略:
  - Python 扮演 RISC-V 固件角色, 通过 Tile/Pllu 接口模拟 MMIO 操作
  - 关注 boot→config→execute→halt→read_result 的完整路径
  - 验证 error_status 和 debug 计数器的正确累积
"""
import numpy as np
import pytest
from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.l2_sram import L2Sram
from sim.lut import make_silu_table
from sim.barrier import BarrierUnit
from sim.message import MessageUnit

pytestmark = pytest.mark.smoke


# ============================================================
# Step 6.1: 固件协同验证
# ============================================================

class TestFirmwareBootConfigInfer:
    """模拟完整 RISC-V 固件流程: 加载IRAM → 配置pllu_id → 写position → 启动 → 等halt → 读结果"""

    def test_firmware_boot_config_infer(self):
        """最完整的固件交互路径: 从零到推理结果"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        # Phase 1: RISC-V 加载 IRAM (模拟固件启动)
        # 微程序: LOAD_IMM → VEC ADD → HALT
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),     # R3 = 0 (A addr slot)
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),     # R4 = 1 (B addr slot)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=2)),     # R5 = 2 (out addr slot)
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0xFF0)),  # ADD
            encode(Instruction(Opcode.HALT)),
        ]
        tile.load_program(prog)

        # Phase 2: RISC-V 配置 pllu_id (R1) 和 position (R2)
        tile.write_pllu_ids()
        tile.write_position(42)

        # Phase 3: RISC-V 准备输入数据 (通过 L1 直接写入模拟 DMA 预加载)
        for i, pllu in enumerate(tile.pllus):
            a = np.full(8, float(i + 1), dtype=np.float16)
            b = np.full(8, 10.0, dtype=np.float16)
            pllu.l1.write_block(0 * 16, a.tobytes())
            pllu.l1.write_block(1 * 16, b.tobytes())

        # Phase 4: 验证配置
        for i, pllu in enumerate(tile.pllus):
            assert pllu.sequencer.regs[1] == i, f"PLLU {i}: R1(pllu_id) 不正确"
            assert pllu.sequencer.regs[2] == 42, f"PLLU {i}: R2(position) 不正确"

        # Phase 5: 启动执行 (run)
        cycles = tile.run(max_cycles=1000)

        # Phase 6: 等待 halt 并读取结果
        for i, pllu in enumerate(tile.pllus):
            assert pllu.sequencer.halted, f"PLLU {i} 未 halt"
            result = np.frombuffer(pllu.l1.read_block(2 * 16, 16), dtype=np.float16)
            expected = np.full(8, float(i + 1) + 10.0, dtype=np.float16)
            np.testing.assert_array_equal(result, expected,
                                          err_msg=f"PLLU {i} 结果不正确")

        assert cycles < 100, f"执行周期过多: {cycles}"

    def test_mmio_pllu_config_sequence(self):
        """RISC-V 配置多个 PLLU: 写 pllu_id/position/barrier_mask"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        # 模拟 RISC-V 逐个配置 PLLU
        for i, pllu in enumerate(tile.pllus):
            # 写 pllu_id (R1)
            pllu.sequencer.regs[1] = i
            # 写 position (R2)
            pllu.sequencer.regs[2] = 100 + i
            # 配置 DMA 基地址
            pllu.dma.set_base(0, i * 0x1000)  # WEIGHT base
            pllu.dma.set_base(1, i * 0x2000)  # KV base
            pllu.dma.set_base(2, i * 0x3000)  # ACT base

        # 配置 barrier_mask (仅前2个PLLU参与)
        tile.barrier.set_barrier_mask(0x3)

        # 验证所有配置
        for i, pllu in enumerate(tile.pllus):
            assert pllu.sequencer.regs[1] == i
            assert pllu.sequencer.regs[2] == 100 + i
            assert pllu.dma.base_regs[0] == i * 0x1000
            assert pllu.dma.base_regs[1] == i * 0x2000
            assert pllu.dma.base_regs[2] == i * 0x3000

        assert tile.barrier.barrier_mask == 0x3

    def test_interrupt_driven_completion(self):
        """PLLU halt 后检查 error_status, 模拟中断驱动读结果"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        # PLLU 0: 正常 halt
        prog_ok = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0xAB)),
            encode(Instruction(Opcode.STORE_L1, src2=3, src1=0, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        # PLLU 1: 执行非法指令后 halt
        reserved_word = 0x3E << 26  # 保留 opcode
        prog_bad = [reserved_word]

        tile.pllus[0].sequencer.load_program(prog_ok)
        tile.pllus[1].sequencer.load_program(prog_bad)
        tile.pllus[2].sequencer.load_program(prog_ok)
        tile.pllus[3].sequencer.load_program(prog_ok)

        tile.run(max_cycles=100)

        # 模拟中断处理: 检查每个 PLLU 的 halted 和 error_status
        for pllu in tile.pllus:
            pllu.sync_error_status()

        # PLLU 0, 2, 3: 正常完成, 无错误
        assert tile.pllus[0].error_status == 0
        assert tile.pllus[0].sequencer.halted

        # PLLU 1: 非法指令错误 (error_status bit 1)
        assert tile.pllus[1].error_status & 0x02, "PLLU 1 应有 illegal_inst 错误"
        assert tile.pllus[1].sequencer.halted

        # 清除错误后验证
        tile.pllus[1].clear_error()
        assert tile.pllus[1].error_status == 0

    def test_multi_pllu_broadcast_barrier(self):
        """RISC-V 广播配置 → 所有 PLLU 运行 → barrier 同步 → 收集结果"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        num_pllus = 4

        # Phase 1: RISC-V 广播配置
        tile.write_pllu_ids()
        tile.write_position(0)
        tile.barrier.set_barrier_mask((1 << num_pllus) - 1)

        # 每个 PLLU 写入不同数据, 执行 VEC ADD, barrier 同步, 再 HALT
        for i, pllu in enumerate(tile.pllus):
            a = np.full(8, float(i), dtype=np.float16)
            b = np.full(8, 1.0, dtype=np.float16)
            pllu.l1.write_block(0, a.tobytes())
            pllu.l1.write_block(16, b.tobytes())

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),  # slot 0
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),  # slot 1
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=2)),  # slot 2 = output
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4, imm=0xFF0)),  # ADD
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        tile.load_program(prog)

        cycles = tile.run(max_cycles=5000)

        # 收集结果: 每个 PLLU 应有 (i + 1.0)
        for i, pllu in enumerate(tile.pllus):
            assert pllu.sequencer.halted, f"PLLU {i} 未 halt"
            result = np.frombuffer(pllu.l1.read_block(2 * 16, 16), dtype=np.float16)
            expected = np.full(8, float(i) + 1.0, dtype=np.float16)
            np.testing.assert_array_equal(result, expected,
                                          err_msg=f"PLLU {i} barrier同步后结果不正确")

        assert cycles < 1000


# ============================================================
# Step 6.2: Boot 序列全路径
# ============================================================

class TestBootSequence:
    """Boot 序列: 从空状态到完整执行"""

    def test_boot_iram_load_execute(self):
        """加载IRAM → 执行第一条指令 → 验证结果"""
        pllu = Pllu(pllu_id=7)

        # IRAM 为空, 手动加载
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x1234 & 0x3FFF)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)

        # 验证 IRAM 内容
        assert pllu.sequencer.iram[0] == prog[0]
        assert pllu.sequencer.iram[1] == prog[1]

        # 执行
        pllu.sequencer.run()
        assert pllu.sequencer.halted
        # LOAD_IMM 加载 sign_extend_14(0x1234) 到 R3
        # 0x1234 的14位值 = 0x1234 (已在范围内)
        val = pllu.sequencer.regs[3]
        assert val == (0x1234 & 0x3FFF), f"R3 = {val}, 期望 {0x1234 & 0x3FFF}"

    def test_boot_param_table_load(self):
        """加载参数表到 L1 低地址区 → 执行微程序读取验证

        参数表约定在 0x7E00-0x7FFF, 但 LOAD_IMM 14-bit 有符号范围有限,
        这里验证参数表读取机制: 写数据到 L1, 用微程序读回。
        """
        pllu = Pllu(pllu_id=0)

        # 写入参数表数据到低地址 (模拟参数表加载)
        param_data = np.array([100, 200, 300, 400, 500, 600, 700, 800],
                              dtype=np.uint16)
        param_addr = 0x100  # 使用低地址, 可通过 LOAD_IMM 直接寻址
        pllu.l1.write_block(param_addr, param_data.tobytes())

        # LOAD_L1: addr = (R[src1] + imm) * 2
        # 0x100 / 2 = 0x80 = 128
        # 设 R3 = 128, imm=0 → addr = 128 * 2 = 0x100
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=128)),
            encode(Instruction(Opcode.LOAD_L1, dst=4, src1=3, imm=0)),
            # 读第二个 word: imm=1 → addr = (128+1)*2 = 0x102
            encode(Instruction(Opcode.LOAD_L1, dst=5, src1=3, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        assert pllu.sequencer.halted
        assert pllu.sequencer.regs[4] == 100, \
            f"参数表第1个word = {pllu.sequencer.regs[4]}, 期望 100"
        assert pllu.sequencer.regs[5] == 200, \
            f"参数表第2个word = {pllu.sequencer.regs[5]}, 期望 200"

    def test_boot_param_table_at_high_address(self):
        """参数表在 0x7E00 (spec 规定区域), 通过寄存器算术构建地址"""
        pllu = Pllu(pllu_id=0)

        param_addr = 0x7E00
        param_data = np.array([42, 99, 256, 1000, 2000, 3000, 4000, 5000],
                              dtype=np.uint16)
        pllu.l1.write_block(param_addr, param_data.tobytes())

        # 用寄存器算术构建地址: 0x7E00/2 = 0x3F00
        # R3 = 0x1000 (LOAD_IMM), R4 = 0x2F00 (LOAD_IMM 负数 0x2F00 = -0x1100 hmm)
        # 更简单: R3 = 0x1F80, SHL by 1 → 0x3F00
        # LOAD_IMM 0x1F80 (8064, 在14位无符号范围内, bit13=0 → 不会符号扩展)
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x1F80)),  # R3 = 0x1F80
            encode(Instruction(Opcode.SHL_R, dst=3, src1=3, imm=1)),  # R3 = 0x3F00
            encode(Instruction(Opcode.LOAD_L1, dst=4, src1=3, imm=0)),
            encode(Instruction(Opcode.LOAD_L1, dst=5, src1=3, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        assert pllu.sequencer.halted
        assert pllu.sequencer.regs[4] == 42, \
            f"参数表 0x7E00 word[0] = {pllu.sequencer.regs[4]}, 期望 42"
        assert pllu.sequencer.regs[5] == 99, \
            f"参数表 0x7E00 word[1] = {pllu.sequencer.regs[5]}, 期望 99"

    def test_boot_full_chain(self):
        """从空状态到完整推理的最小路径"""
        tile = Tile(rows=1, cols=1, dram_size=64 * 1024)
        pllu = tile.pllus[0]

        # Step 1: 空状态验证
        assert pllu.sequencer.pc == 0
        assert all(r == 0 for r in pllu.sequencer.regs)
        assert not pllu.sequencer.halted

        # Step 2: RISC-V 写 pllu_id 和 position
        pllu.sequencer.regs[1] = 0   # pllu_id
        pllu.sequencer.regs[2] = 0   # position

        # Step 3: 准备数据 (DRAM → L1 via DMA)
        weights = np.eye(8, dtype=np.float16)
        inputs = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        tile.dram_write_block(0, weights.tobytes())
        tile.dram_write_block(128, inputs.tobytes())

        # Step 4: 加载微程序 (IRAM)
        prog = [
            # DMA 加载权重: DRAM[0] → L1[0x100]
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),           # DRAM offset slot = 0
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x100 // 16)), # L1 slot
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=8 | (0 << 10) | (0 << 12))),  # 8*16=128B, WEIGHT, DRAM→L1
            # DMA 加载输入: DRAM[128] → L1[0x200]
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=128 // 16)),   # DRAM offset slot = 8
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x200 // 16)), # L1 slot
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=4,
                               imm=1 | (0 << 10) | (0 << 12))),  # 1*16=16B, WEIGHT, DRAM→L1
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # MAC: 权重 @ 输入
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x100 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x200 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=5, src2=6, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.dma.set_base(0, 0)  # WEIGHT base = 0

        # Step 5: 执行
        cycles = tile.run(max_cycles=1000)

        # Step 6: 验证结果 (单位矩阵 @ inputs = inputs)
        assert pllu.sequencer.halted
        result = np.frombuffer(pllu.l1.read_block(0x200, 16), dtype=np.float16)
        np.testing.assert_array_equal(result, inputs,
                                      err_msg="完整 boot chain 结果不正确")


# ============================================================
# Step 6.3: RISC-V MMIO 寄存器运行时行为
# ============================================================

class TestMmioRegisters:
    """MMIO 寄存器行为: 读写一致性, 只读约束, 运行时更新"""

    def test_read_after_write_consistency(self):
        """写寄存器后立即读回一致"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        # 写各种配置
        for i, pllu in enumerate(tile.pllus):
            # 写 R2 (position)
            pllu.sequencer.regs[2] = 500 + i
            assert pllu.sequencer.regs[2] == 500 + i

            # 写 DMA base
            pllu.dma.set_base(0, 0xDEAD0000 + i)
            assert pllu.dma.base_regs[0] == 0xDEAD0000 + i

            # 写 barrier mask
            tile.barrier.set_barrier_mask(0xA5)
            assert tile.barrier.barrier_mask == 0xA5

    def test_readonly_survives_write(self):
        """只读寄存器 (R0=零寄存器) 写入后不变"""
        pllu = Pllu(pllu_id=5)

        # R0 是硬件零寄存器, 写入应被忽略
        pllu.sequencer._write_reg(0, 12345)
        assert pllu.sequencer._read_reg(0) == 0, "R0(零寄存器)写入后应仍为0"

        # pllu_id 在创建时设定, 不可通过寄存器接口改变
        assert pllu.pllu_id == 5

        # 通过微程序验证 R0 不可写
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=0, imm=999)),  # 尝试写 R0
            encode(Instruction(Opcode.MOVE, dst=3, src1=0)),       # R3 = R0
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        assert pllu.sequencer.regs[3] == 0, "通过微程序写R0后读回应为0"

    def test_concurrent_mmio_and_execution(self):
        """PLLU 运行中写 position (R2) 生效"""
        tile = Tile(rows=1, cols=1, dram_size=64 * 1024)
        pllu = tile.pllus[0]

        # 微程序: 循环等待足够多周期, 中间读 R2
        # 用 LOOP 执行多次 NOP, 然后 MOVE R2 到 R3
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0)),  # pllu_id = 0
            encode(Instruction(Opcode.LOOP_START, imm=50)),
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.LOOP_END)),
            encode(Instruction(Opcode.MOVE, dst=3, src1=2)),  # R3 = R2
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.regs[2] = 10  # 初始 position

        # 部分执行
        for _ in range(20):
            pllu.tick()

        # 运行中更新 R2 (模拟 RISC-V MMIO 写入)
        pllu.sequencer.regs[2] = 42

        # 继续执行直到 halt
        for _ in range(500):
            if not pllu.tick():
                break

        assert pllu.sequencer.halted
        # 在 MOVE 执行时, R2 已被更新为 42
        assert pllu.sequencer.regs[3] == 42, \
            f"运行时更新的 R2 应反映在 R3 中, 实际 R3 = {pllu.sequencer.regs[3]}"

    def test_error_status_accumulation(self):
        """多种错误同时设置时 error_status 正确按位累积"""
        from sim.message import MessageUnit
        from sim.barrier import BarrierUnit

        msg_unit = MessageUnit(pllu_id=0)
        barrier = BarrierUnit(num_pllus=4)
        pllu = Pllu(pllu_id=0, message_unit=msg_unit, barrier_unit=barrier)

        # 设置多种错误
        pllu.sequencer.error_illegal_inst = True
        msg_unit.error_route_fail = True
        barrier.error_barrier_timeout = True

        pllu.sync_error_status()

        # 所有错误位应同时置位
        assert pllu.error_status & 0x02, "illegal_inst 位未设置"
        assert pllu.error_status & 0x04, "route_fail 位未设置"
        assert pllu.error_status & 0x08, "barrier_timeout 位未设置"
        # DMA bounds 未触发
        assert not (pllu.error_status & 0x01), "dma_bounds 不应被设置"

        # 清除后所有位归零
        pllu.clear_error()
        assert pllu.error_status == 0

    def test_debug_counters_accumulate(self):
        """debug 计数器在执行过程中正确累积"""
        tile = Tile(rows=1, cols=1, dram_size=64 * 1024)
        pllu = tile.pllus[0]

        prog = [
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)

        cycles = tile.run(max_cycles=100)

        assert pllu.debug.ctr_cycles == cycles
        assert pllu.debug.ctr_cycles >= 4  # 至少 3 NOP + 1 HALT

    def test_multiple_position_updates(self):
        """多次更新 R2(position) 最终值正确"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)

        # 多次写 position
        for pos in [0, 10, 20, 30, 42]:
            tile.write_position(pos)

        for pllu in tile.pllus:
            assert pllu.sequencer.regs[2] == 42, "最终 position 应为 42"

    def test_dma_base_persistence(self):
        """DMA 基地址在多次传输后保持不变"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: bytes(s),
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(0, 0x1000)
        pllu.dma.set_base(1, 0x2000)
        pllu.dma.set_base(2, 0x3000)

        # 执行多次 DMA
        for _ in range(5):
            pllu.dma.transfer(0, 0, 16, 0, 0)

        assert pllu.dma.base_regs[0] == 0x1000
        assert pllu.dma.base_regs[1] == 0x2000
        assert pllu.dma.base_regs[2] == 0x3000

    def test_pllu_id_register_convention(self):
        """R1 = pllu_id 约定: write_pllu_ids 后各 PLLU R1 与 pllu_id 一致"""
        tile = Tile(rows=4, cols=4, dram_size=64 * 1024)
        tile.write_pllu_ids()

        for pllu in tile.pllus:
            assert pllu.sequencer.regs[1] == pllu.pllu_id, \
                f"PLLU {pllu.pllu_id}: R1={pllu.sequencer.regs[1]}, 期望 {pllu.pllu_id}"

    def test_position_used_in_microcode(self):
        """微程序中使用 R2(position) 计算 L2 偏移"""
        l2 = L2Sram()
        pllu = Pllu(pllu_id=0, l2=l2)

        # 预备: 在 L2 的某个偏移写入已知数据
        # position = 5 → L2 偏移 = 5 * 16 = 80
        target_pos = 5
        test_data = np.array([1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5, 8.5],
                             dtype=np.float16)
        l2.write_block(target_pos * 16, test_data.tobytes())

        # 设置 R2 = position
        pllu.sequencer.regs[2] = target_pos

        # 微程序: L2_LOAD_V 使用 R2 作为 L2 地址
        # L2_LOAD_V: L1[R[dst]*16] <- L2[(R[src1]+sext(imm))*16]
        # 设 R3 = 0 (L1 dest slot), R[src1]=R2=5, imm=0
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0)),  # L1 dest slot
            encode(Instruction(Opcode.L2_LOAD_V, dst=3, src1=2, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for i, w in enumerate(prog):
            pllu.sequencer.iram[i] = w

        for _ in range(20):
            pllu.tick()

        assert pllu.sequencer.halted
        result = np.frombuffer(pllu.l1.read_block(0, 16), dtype=np.float16)
        np.testing.assert_array_equal(result, test_data,
                                      err_msg="R2(position)用于L2偏移计算失败")
