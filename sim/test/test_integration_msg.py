"""消息+Barrier端到端集成测试"""
import numpy as np
import pytest
from sim.isa import Opcode, Instruction, encode
from sim.pllu import Pllu
from sim.mesh import MeshNetwork
from sim.barrier import BarrierUnit

pytestmark = pytest.mark.smoke


def run_system(nodes: list[Pllu], mesh: MeshNetwork,
               barrier: BarrierUnit, max_cycles: int = 1000) -> int:
    """顶层tick驱动循环"""
    for cycle in range(max_cycles):
        # 1. 每个node执行一步
        all_halted = True
        for node in nodes:
            if node.sequencer.step():
                all_halted = False
        # 2. Mesh转发
        mesh.tick()
        # 3. Barrier推进
        barrier.tick()
        # 4. 检查唤醒条件
        for node in nodes:
            node.check_wakeup()
        # 5. Barrier释放后自动重置(支持多轮barrier)
        if barrier.is_released():
            all_resumed = all(
                not n.sequencer.stalled or n.sequencer.stall_reason != "barrier"
                for n in nodes
            )
            if all_resumed:
                barrier.reset()
        if all_halted:
            return cycle + 1
    return max_cycles


class TestSendRecv2x2:
    """2×2 Mesh 消息收发集成测试"""

    def test_send_wait_msg(self):
        """PLLU0发消息, PLLU1等待接收"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)

        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier) for i in range(2)]

        # PLLU0: 准备数据, 配置路由, 发送消息, HALT
        # 路由: type=1, target=1 → port East(1)
        config_val = (1 << 12) | (1 << 9) | (1 << 3) | 1  # match_id=1(目标PLLU)
        nodes[0].sequencer.regs[1] = config_val & 0x7FFF  # 路由配置值
        nodes[0].l1.write_block(0x200, bytes([0xAB] * 16))
        nodes[0].sequencer.regs[2] = 0x200 // 16  # L1地址
        nodes[0].sequencer.regs[3] = 16 // 16     # 长度=1(×16)

        prog0 = [
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),  # 配置路由表
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 1)),  # target=1, type=1
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: WAIT_MSG type=1, 然后HALT
        prog1 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),  # 等type=1消息
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        cycles = run_system(nodes, mesh, barrier)

        # PLLU1应该收到消息并恢复执行
        assert nodes[1].sequencer.halted is True
        assert nodes[1].last_received_msg is not None
        assert nodes[1].last_received_msg.msg_type == 1


class TestBarrierIntegration:
    """Barrier集成测试"""

    def test_global_barrier_2_pllus(self):
        """2个PLLU全局barrier同步"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier) for i in range(2)]

        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        for node in nodes:
            assert node.sequencer.halted is True

    def test_global_barrier_64_pllus(self):
        """64个PLLU全局barrier"""
        mesh = MeshNetwork(rows=8, cols=8)
        barrier = BarrierUnit(num_pllus=64)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier) for i in range(64)]

        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        for node in nodes:
            assert node.sequencer.halted is True
        # 第1周期BARRIER→stall→arrive→countdown=6→tick()→countdown=5
        # 再5个tick()周期(cycle 2-6)倒计时到0释放, cycle 6 check_wakeup resume
        # cycle 7执行HALT→all_halted=True → 共7周期
        assert cycles == 7
