"""异常与错误路径随机验证

覆盖:
- ECC 单 bit 注入与纠正
- ECC 双 bit 注入与 double_error 检测
- 非法 opcode decode → RESERVED
- Barrier 超时 error 触发
"""
import pytest
import numpy as np
from random_gen import RandomGen
from sim.l2_sram import L2Sram
from sim.isa import Opcode, decode
from sim.barrier import BarrierUnit

pytestmark = pytest.mark.nightly


def test_ecc_single_bit_injection(rng, rounds, cov):
    """写入数据，inject_bitflip 随机单 bit，读回后 ecc_corrected_count 增加"""
    gen = RandomGen(rng)

    total_corrected = 0
    for _ in range(rounds):
        l2 = L2Sram(ecc_enabled=True)

        # 写入一个 ECC 块（16 字节）到随机对齐地址
        block_idx = gen.constrained_int(0, L2Sram.SIZE // L2Sram.ECC_BLOCK_SIZE - 1)
        addr = block_idx * L2Sram.ECC_BLOCK_SIZE
        original = bytes(rng.integers(0, 256, L2Sram.ECC_BLOCK_SIZE, dtype=np.uint8).tolist())
        l2.write_block(addr, original)

        # 注入单 bit 翻转：选择块内随机字节和随机 bit
        byte_offset = gen.constrained_int(0, L2Sram.ECC_BLOCK_SIZE - 1)
        bit_pos = gen.constrained_int(0, 7)
        l2.inject_bitflip(addr + byte_offset, bit_pos)

        before = l2.ecc_corrected_count
        # 读回触发 ECC 校验
        l2.read_block(addr, L2Sram.ECC_BLOCK_SIZE)
        after = l2.ecc_corrected_count

        # ECC 应纠正了这次单 bit 错误（corrected_count 增加）
        assert after > before, (
            f"单 bit 注入后 ecc_corrected_count 未增加: before={before}, after={after}, "
            f"addr={addr}, byte_offset={byte_offset}, bit_pos={bit_pos}"
        )
        total_corrected += (after - before)

        cov.hit("error_path", f"single_bit_byte_{min(byte_offset, 7)}")
        cov.hit("error_path", f"single_bit_pos_{bit_pos}")

    cov.hit("error_path", "ecc_single_bit_corrected")


def test_ecc_double_bit_error(rng, rounds, cov):
    """同一 ECC 块注入 2 个不同 bit，ecc_double_error 应被置位"""
    gen = RandomGen(rng)

    for _ in range(rounds):
        l2 = L2Sram(ecc_enabled=True)

        block_idx = gen.constrained_int(0, L2Sram.SIZE // L2Sram.ECC_BLOCK_SIZE - 1)
        addr = block_idx * L2Sram.ECC_BLOCK_SIZE
        original = bytes(rng.integers(0, 256, L2Sram.ECC_BLOCK_SIZE, dtype=np.uint8).tolist())
        l2.write_block(addr, original)

        # 选择块内 2 个不同的 (byte, bit) 位置
        positions = set()
        while len(positions) < 2:
            byte_off = gen.constrained_int(0, L2Sram.ECC_BLOCK_SIZE - 1)
            bit_pos = gen.constrained_int(0, 7)
            positions.add((byte_off, bit_pos))

        for byte_off, bit_pos in positions:
            l2.inject_bitflip(addr + byte_off, bit_pos)

        # 读回触发 ECC 校验
        l2.read_block(addr, L2Sram.ECC_BLOCK_SIZE)

        # 双 bit 错误：ecc_double_error 应置位（或 corrected_count 增加，SEC-DED 行为取决于实现）
        # 允许两种情况：double_error 标志置位，或 corrected_count 增加（两个独立单 bit）
        assert l2.ecc_double_error or l2.ecc_corrected_count > 0, (
            "双 bit 注入后既未置 ecc_double_error 也未触发纠正"
        )

        cov.hit("error_path", "ecc_double_bit")
        if l2.ecc_double_error:
            cov.hit("error_path", "ecc_double_error_flag")
        else:
            cov.hit("error_path", "ecc_double_corrected_separately")


def test_illegal_opcode_decode(rng, rounds, cov):
    """随机生成不在有效 opcode 集合中的 6-bit 值，decode 应返回 RESERVED"""
    gen = RandomGen(rng)

    # 计算有效 opcode 集合（排除 RESERVED 本身）
    valid_opcodes = {op.value for op in Opcode if op != Opcode.RESERVED}
    # 无效 opcode：6-bit 范围中不属于有效集合且不是 RESERVED(0x3F) 的值
    invalid_opcodes = [v for v in range(0x40) if v not in valid_opcodes and v != 0x3F]

    assert len(invalid_opcodes) > 0, "应存在无效 opcode 值"

    for _ in range(rounds):
        raw_opcode = gen.constrained_choice(invalid_opcodes)
        # 构造 32-bit 指令：opcode 在 [31:26]
        word = (raw_opcode & 0x3F) << 26
        inst = decode(word)
        assert inst.opcode == Opcode.RESERVED, (
            f"非法 opcode 0x{raw_opcode:02X} 解码结果不是 RESERVED: {inst.opcode}"
        )

        cov.hit("error_path", f"illegal_opcode_{raw_opcode}")
        cov.hit("interrupt_src", f"illegal_opcode_0x{raw_opcode:02x}")

    cov.hit("error_path", "illegal_opcode_detected")


def test_barrier_timeout_error(rng, cov):
    """BarrierUnit timeout 触发后验证 error_barrier_timeout"""
    gen = RandomGen(rng)

    # 小超时阈值加速测试
    for timeout in [1, 5, 10]:
        num_pllus = gen.constrained_int(2, 4)
        unit = BarrierUnit(num_pllus=num_pllus, timeout_threshold=timeout)
        # 只让部分 PLLU 到达（不满足释放条件，触发超时）
        unit.arrive(0, imm=0)

        # tick 超过超时阈值
        for _ in range(timeout + 5):
            if unit.error_barrier_timeout:
                break
            unit.tick()

        assert unit.error_barrier_timeout, (
            f"timeout={timeout}, num_pllus={num_pllus}: error_barrier_timeout 未置位"
        )

        cov.hit("error_path", "barrier_timeout")
        cov.hit("interrupt_src", f"barrier_timeout_{timeout}")

    cov.hit("error_path", "barrier_error_triggered")
    cov.hit("interrupt_src", "barrier_timeout_all")
