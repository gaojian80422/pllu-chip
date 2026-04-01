"""消息传递+Barrier 扩展集成测试

覆盖多跳消息、双向通信、广播、中继链、多种规模Barrier、
消息+Barrier混合场景、以及边界情况。
"""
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


def _setup_send(node: Pllu, target_id: int, msg_type: int,
                payload_data: bytes, l1_addr: int = 0x200):
    """辅助函数: 配置PLLU的消息发送所需寄存器和L1数据

    - R1: 路由配置值
    - R2: L1数据地址(16B对齐单位)
    - R3: 数据长度(16B对齐单位)
    """
    config_val = (1 << 12) | (1 << 9) | (target_id << 3) | msg_type
    node.sequencer.regs[1] = config_val & 0x7FFF
    node.l1.write_block(l1_addr, payload_data)
    node.sequencer.regs[2] = l1_addr // 16
    node.sequencer.regs[3] = max(1, len(payload_data) // 16)


# =============================================================================
# 消息发送模式测试
# =============================================================================

class TestMessagePatterns:
    """消息传递模式集成测试"""

    def test_send_recv_1x4(self):
        """1x4网格中PLLU0→PLLU3多跳消息传递(经过PLLU1和PLLU2)"""
        mesh = MeshNetwork(rows=1, cols=4)
        barrier = BarrierUnit(num_pllus=4)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(4)]

        # 配置XY路由: PLLU0→PLLU3, 经 PLLU1 和 PLLU2
        mesh.setup_xy_route(0, 3, msg_type=1)

        # PLLU0: 准备数据并发送
        payload = bytes([0xAA] * 16)
        _setup_send(nodes[0], target_id=3, msg_type=1, payload_data=payload)
        prog0 = [
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 3)),  # type=1, target=3
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1, PLLU2: 仅HALT(中间节点自动转发)
        prog_idle = [encode(Instruction(Opcode.HALT))]
        nodes[1].sequencer.load_program(prog_idle)
        nodes[2].sequencer.load_program(prog_idle)

        # PLLU3: 等待type=1消息
        prog3 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[3].sequencer.load_program(prog3)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: PLLU3成功接收到消息
        assert nodes[3].sequencer.halted is True
        assert nodes[3].last_received_msg is not None
        assert nodes[3].last_received_msg.msg_type == 1
        assert nodes[3].last_received_msg.src_id == 0
        assert nodes[3].last_received_msg.target_id == 3

    def test_bidirectional_send(self):
        """PLLU0→PLLU1 和 PLLU1→PLLU0 同时双向发送"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(2)]

        # 配置双向路由
        mesh.setup_xy_route(0, 1, msg_type=1)
        mesh.setup_xy_route(1, 0, msg_type=2)

        # PLLU0: 发送type=1给PLLU1, 等待type=2消息
        payload0 = bytes([0xAA] * 16)
        _setup_send(nodes[0], target_id=1, msg_type=1, payload_data=payload0)
        prog0 = [
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 1)),  # type=1, target=1
            encode(Instruction(Opcode.WAIT_MSG, imm=2)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: 发送type=2给PLLU0, 等待type=1消息
        config_val1 = (1 << 12) | (3 << 9) | (0 << 3) | 2  # port=West(3), id=0, type=2
        nodes[1].sequencer.regs[1] = config_val1 & 0x7FFF
        payload1 = bytes([0xBB] * 16)
        nodes[1].l1.write_block(0x200, payload1)
        nodes[1].sequencer.regs[2] = 0x200 // 16
        nodes[1].sequencer.regs[3] = 1
        prog1 = [
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(2 << 6) | 0)),  # type=2, target=0
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: 双方都收到对方的消息
        assert nodes[0].last_received_msg is not None
        assert nodes[0].last_received_msg.msg_type == 2
        assert nodes[0].last_received_msg.src_id == 1
        assert nodes[1].last_received_msg is not None
        assert nodes[1].last_received_msg.msg_type == 1
        assert nodes[1].last_received_msg.src_id == 0

    def test_broadcast_from_pllu0(self):
        """PLLU0向1x4网格中其余所有PLLU广播消息"""
        mesh = MeshNetwork(rows=1, cols=4)
        barrier = BarrierUnit(num_pllus=4)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(4)]

        # 配置PLLU0到PLLU1/PLLU2/PLLU3的路由
        for target in [1, 2, 3]:
            mesh.setup_xy_route(0, target, msg_type=1)

        # PLLU0: 用不同路由条目向3个目标分别发送
        # 需要为每个目标配置独立的路由条目
        payload = bytes([0xCC] * 16)
        nodes[0].l1.write_block(0x200, payload)
        nodes[0].sequencer.regs[2] = 0x200 // 16
        nodes[0].sequencer.regs[3] = 1  # 长度=1×16B

        prog0_instrs = []
        # 为每个目标分别发送(路由表已经由setup_xy_route配好)
        for target in [1, 2, 3]:
            prog0_instrs.append(
                encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                                   imm=(1 << 6) | target))  # type=1, target=N
            )
        prog0_instrs.append(encode(Instruction(Opcode.HALT)))
        nodes[0].sequencer.load_program(prog0_instrs)

        # PLLU1/2/3: 等待type=1消息
        for i in [1, 2, 3]:
            prog = [
                encode(Instruction(Opcode.WAIT_MSG, imm=1)),
                encode(Instruction(Opcode.HALT)),
            ]
            nodes[i].sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: 所有接收者都收到消息
        for i in [1, 2, 3]:
            assert nodes[i].sequencer.halted is True, f"PLLU{i}未HALT"
            assert nodes[i].last_received_msg is not None, f"PLLU{i}未收到消息"
            assert nodes[i].last_received_msg.msg_type == 1
            assert nodes[i].last_received_msg.src_id == 0

    def test_chain_relay(self):
        """PLLU0→1→2→3中继链: 每个节点接收后触发向下一节点的发送"""
        mesh = MeshNetwork(rows=1, cols=4)
        barrier = BarrierUnit(num_pllus=4)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(4)]

        # 配置路由: 每个PLLU到下一个PLLU
        for src in range(3):
            mesh.setup_xy_route(src, src + 1, msg_type=1)

        # PLLU0: 发送初始消息给PLLU1
        payload = bytes([0xDD] * 16)
        _setup_send(nodes[0], target_id=1, msg_type=1, payload_data=payload)
        prog0 = [
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 1)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: 等消息→转发给PLLU2
        config_val1 = (1 << 12) | (1 << 9) | (2 << 3) | 1  # port=East, id=2, type=1
        nodes[1].sequencer.regs[1] = config_val1 & 0x7FFF
        nodes[1].l1.write_block(0x200, payload)
        nodes[1].sequencer.regs[2] = 0x200 // 16
        nodes[1].sequencer.regs[3] = 1
        prog1 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 2)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        # PLLU2: 等消息→转发给PLLU3
        config_val2 = (1 << 12) | (1 << 9) | (3 << 3) | 1  # port=East, id=3, type=1
        nodes[2].sequencer.regs[1] = config_val2 & 0x7FFF
        nodes[2].l1.write_block(0x200, payload)
        nodes[2].sequencer.regs[2] = 0x200 // 16
        nodes[2].sequencer.regs[3] = 1
        prog2 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 3)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[2].sequencer.load_program(prog2)

        # PLLU3: 等消息→HALT
        prog3 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[3].sequencer.load_program(prog3)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: 每个接收节点都收到了消息
        assert nodes[1].last_received_msg is not None, "PLLU1未收到消息"
        assert nodes[2].last_received_msg is not None, "PLLU2未收到消息"
        assert nodes[3].last_received_msg is not None, "PLLU3未收到消息"
        # 验证链路完整: PLLU3收到的消息源自PLLU2的转发
        assert nodes[3].last_received_msg.src_id == 2
        assert nodes[3].sequencer.halted is True


# =============================================================================
# Barrier模式测试
# =============================================================================

class TestBarrierPatterns:
    """Barrier同步模式测试"""

    def test_barrier_4_pllus_2x2(self):
        """2x2网格4个PLLU全局barrier同步"""
        mesh = MeshNetwork(rows=2, cols=2)
        barrier = BarrierUnit(num_pllus=4)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(4)]

        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        for node in nodes:
            assert node.sequencer.halted is True
        # 与64 PLLU相同的7周期模式:
        # cycle 1: BARRIER→stall+arrive, 4个全到→countdown=6
        # cycle 2-6: countdown 5→0
        # cycle 6: countdown=0→release, check_wakeup→resume
        # cycle 7: 执行HALT→all_halted
        assert cycles == 7

    def test_barrier_8_pllus_2x4(self):
        """2x4网格8个PLLU全局barrier同步"""
        mesh = MeshNetwork(rows=2, cols=4)
        barrier = BarrierUnit(num_pllus=8)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(8)]

        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        for node in nodes:
            assert node.sequencer.halted is True
        assert cycles == 7

    def test_barrier_16_pllus_4x4(self):
        """4x4网格16个PLLU全局barrier同步"""
        mesh = MeshNetwork(rows=4, cols=4)
        barrier = BarrierUnit(num_pllus=16)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(16)]

        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        for node in nodes:
            assert node.sequencer.halted is True
        assert cycles == 7

    def test_double_barrier(self):
        """两次连续barrier: 验证barrier重置后可再次使用"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(2)]

        prog = [
            encode(Instruction(Opcode.BARRIER, imm=0)),  # 第一次barrier
            encode(Instruction(Opcode.BARRIER, imm=0)),  # 第二次barrier
            encode(Instruction(Opcode.HALT)),
        ]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        for node in nodes:
            assert node.sequencer.halted is True
        # 第一次barrier: 7周期(同单次), 第二次barrier: 再7周期
        # 但第二次barrier的arrive发生在resume后的下一步,
        # 总周期数取决于reset时序; 至少要完成两次同步
        assert cycles < 1000, "双barrier应在合理周期内完成"

    def test_barrier_with_computation(self):
        """LOAD_IMM→BARRIER→LOAD_IMM→HALT: 验证barrier前后寄存器正确设置"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(2)]

        # PLLU0: R3=42, BARRIER, R4=99, HALT
        prog0 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=42)),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=99)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: R3=7, BARRIER, R4=13, HALT
        prog1 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=7)),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=13)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: barrier前的寄存器值保留, barrier后的赋值也执行了
        assert nodes[0].sequencer.regs[3] == 42, "PLLU0 R3应为barrier前设置的42"
        assert nodes[0].sequencer.regs[4] == 99, "PLLU0 R4应为barrier后设置的99"
        assert nodes[1].sequencer.regs[3] == 7, "PLLU1 R3应为barrier前设置的7"
        assert nodes[1].sequencer.regs[4] == 13, "PLLU1 R4应为barrier后设置的13"


# =============================================================================
# 消息+Barrier混合场景测试
# =============================================================================

class TestMsgBarrierCombined:
    """消息传递和Barrier同步的混合场景测试"""

    def test_send_then_barrier(self):
        """先发送消息, 然后所有PLLU做barrier同步"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(2)]

        mesh.setup_xy_route(0, 1, msg_type=1)

        # PLLU0: 发送消息→barrier→HALT
        payload = bytes([0xEE] * 16)
        _setup_send(nodes[0], target_id=1, msg_type=1, payload_data=payload)
        prog0 = [
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 1)),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: 等消息→barrier→HALT
        prog1 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: 消息已收到, barrier后都HALT
        assert nodes[1].last_received_msg is not None
        assert nodes[1].last_received_msg.msg_type == 1
        for node in nodes:
            assert node.sequencer.halted is True

    def test_barrier_then_send(self):
        """先barrier同步, 然后PLLU0发送消息"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(2)]

        mesh.setup_xy_route(0, 1, msg_type=1)

        # PLLU0: barrier→发送消息→HALT
        payload = bytes([0xFF] * 16)
        _setup_send(nodes[0], target_id=1, msg_type=1, payload_data=payload)
        prog0 = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 1)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: barrier→等消息→HALT
        prog1 = [
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: barrier同步后消息正确传递
        assert nodes[1].last_received_msg is not None
        assert nodes[1].last_received_msg.msg_type == 1
        for node in nodes:
            assert node.sequencer.halted is True

    def test_barrier_between_sends(self):
        """发送→barrier→发送: 用barrier在两次消息之间做同步"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(2)]

        mesh.setup_xy_route(0, 1, msg_type=1)
        mesh.setup_xy_route(0, 1, msg_type=2)

        # PLLU0: 发送type=1→barrier→发送type=2→HALT
        payload = bytes([0xAB] * 16)
        _setup_send(nodes[0], target_id=1, msg_type=1, payload_data=payload)

        # 为type=2也配路由 — 使用不同的路由条目
        config_val_t2 = (1 << 12) | (1 << 9) | (1 << 3) | 2  # port=East, id=1, type=2
        nodes[0].sequencer.regs[4] = config_val_t2 & 0x7FFF

        prog0 = [
            # 第一次发送
            encode(Instruction(Opcode.CONFIG_MSG, src1=1, imm=0)),  # type=1路由
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(1 << 6) | 1)),  # type=1, target=1
            # barrier同步
            encode(Instruction(Opcode.BARRIER, imm=0)),
            # 第二次发送(使用type=2)
            encode(Instruction(Opcode.CONFIG_MSG, src1=4, imm=1)),  # type=2路由, 条目1
            encode(Instruction(Opcode.SEND_MSG, src1=2, src2=3,
                               imm=(2 << 6) | 1)),  # type=2, target=1
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: 等type=1→barrier→等type=2→HALT
        prog1 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=1)),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.WAIT_MSG, imm=2)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: 两次消息都成功传递, 最后收到的是type=2
        assert nodes[1].last_received_msg is not None
        assert nodes[1].last_received_msg.msg_type == 2
        for node in nodes:
            assert node.sequencer.halted is True


# =============================================================================
# 边界情况测试
# =============================================================================

class TestEdgeCases:
    """边界情况和特殊场景测试"""

    def test_all_pllus_halt_independently(self):
        """4个PLLU无barrier无消息, 各自独立执行HALT"""
        mesh = MeshNetwork(rows=2, cols=2)
        barrier = BarrierUnit(num_pllus=4)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(4)]

        prog = [encode(Instruction(Opcode.HALT))]
        for node in nodes:
            node.sequencer.load_program(prog)

        cycles = run_system(nodes, mesh, barrier)

        # 所有PLLU第1周期就HALT
        for node in nodes:
            assert node.sequencer.halted is True
        assert cycles == 1, "所有PLLU应在第1周期同时HALT"

    def test_wait_msg_timeout(self):
        """PLLU等待永远不会到来的消息 → 达到max_cycles, 未HALT"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(2)]

        # PLLU0: 等待type=3消息(没有人会发送)
        prog0 = [
            encode(Instruction(Opcode.WAIT_MSG, imm=3)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: 直接HALT(不发送任何消息)
        prog1 = [encode(Instruction(Opcode.HALT))]
        nodes[1].sequencer.load_program(prog1)

        max_cyc = 50
        cycles = run_system(nodes, mesh, barrier, max_cycles=max_cyc)

        # PLLU0应该一直stall, 不会HALT
        assert cycles == max_cyc, "应达到max_cycles超时"
        assert nodes[0].sequencer.stalled is True
        assert nodes[0].sequencer.stall_reason == "wait_msg"
        assert nodes[0].sequencer.halted is False
        # PLLU1正常HALT
        assert nodes[1].sequencer.halted is True

    def test_barrier_preserves_registers(self):
        """验证barrier stall期间寄存器值不被破坏"""
        mesh = MeshNetwork(rows=1, cols=2)
        barrier = BarrierUnit(num_pllus=2)
        nodes = [Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)
                 for i in range(2)]

        # PLLU0: 设置多个寄存器→barrier→HALT
        prog0 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=100)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=200)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=300)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=400)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=500)),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[0].sequencer.load_program(prog0)

        # PLLU1: 设置不同的寄存器值→barrier→HALT
        prog1 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=11)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=22)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=33)),
            encode(Instruction(Opcode.BARRIER, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        nodes[1].sequencer.load_program(prog1)

        cycles = run_system(nodes, mesh, barrier)

        # 验证: barrier stall不影响寄存器值
        assert nodes[0].sequencer.regs[3] == 100
        assert nodes[0].sequencer.regs[4] == 200
        assert nodes[0].sequencer.regs[5] == 300
        assert nodes[0].sequencer.regs[6] == 400
        assert nodes[0].sequencer.regs[7] == 500

        assert nodes[1].sequencer.regs[3] == 11
        assert nodes[1].sequencer.regs[4] == 22
        assert nodes[1].sequencer.regs[5] == 33

        for node in nodes:
            assert node.sequencer.halted is True
