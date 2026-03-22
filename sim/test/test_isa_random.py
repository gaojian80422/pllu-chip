"""ISA随机编解码往返测试

42条opcode × N轮随机字段值, 验证 encode→decode→re-encode 完全一致。
补充 test_isa.py 的定向测试, 提高字段边界覆盖率。
"""
import numpy as np
import pytest

from sim.isa import Opcode, Instruction, encode, decode, INST_META


# 所有有效 opcode (排除哨兵 RESERVED)
VALID_OPCODES = [op for op in Opcode if op != Opcode.RESERVED]


def _random_instruction(rng: np.random.Generator, opcode: Opcode) -> Instruction:
    """根据 INST_META 中声明的操作数, 随机生成合法 Instruction。

    未使用的字段设为 0, 与汇编器/硬件行为一致。
    """
    meta = INST_META[opcode]
    used = set(meta.operands)
    return Instruction(
        opcode=opcode,
        dst=int(rng.integers(0, 16)) if "dst" in used else 0,
        src1=int(rng.integers(0, 16)) if "src1" in used else 0,
        src2=int(rng.integers(0, 16)) if "src2" in used else 0,
        imm=int(rng.integers(0, 0x4000)) if "imm" in used else 0,
    )


# ---------------------------------------------------------------------------
# Smoke: 每个 opcode 做一次往返
# ---------------------------------------------------------------------------

@pytest.mark.smoke
def test_all_opcodes_roundtrip_once(rng):
    """每个有效 opcode 随机生成一条指令, encode→decode 往返"""
    for op in VALID_OPCODES:
        inst = _random_instruction(rng, op)
        word = encode(inst)
        decoded = decode(word)
        assert decoded == inst, (
            f"往返失败: {op.name} inst={inst} "
            f"word=0x{word:08X} decoded={decoded}"
        )


# ---------------------------------------------------------------------------
# Nightly: N轮 × 全opcode, encode→decode→re-encode
# ---------------------------------------------------------------------------

@pytest.mark.nightly
def test_random_roundtrip_all_opcodes(rng, rounds, cov):
    """N轮随机指令往返, 同时收集 opcode 覆盖率"""
    for _ in range(rounds):
        for op in VALID_OPCODES:
            inst = _random_instruction(rng, op)
            word = encode(inst)
            decoded = decode(word)

            # 1) decode 结果与原始指令一致
            assert decoded == inst, (
                f"decode不一致: {op.name} inst={inst} "
                f"word=0x{word:08X} decoded={decoded}"
            )

            # 2) re-encode 与首次编码一致
            word2 = encode(decoded)
            assert word2 == word, (
                f"re-encode不一致: {op.name} "
                f"word=0x{word:08X} word2=0x{word2:08X}"
            )

            cov.hit("isa_opcode", op.name)

    # 验证所有 opcode 都被覆盖
    covered = cov._hits.get("isa_opcode", set())
    expected = {op.name for op in VALID_OPCODES}
    assert covered == expected, (
        f"未覆盖 opcode: {expected - covered}"
    )


# ---------------------------------------------------------------------------
# Nightly: 字段边界值测试
# ---------------------------------------------------------------------------

@pytest.mark.nightly
def test_random_field_boundaries(rng, rounds):
    """对每个字段的边界值 (0 和 max) 做往返测试"""
    # 字段名 → (最小值, 最大值)
    field_bounds = {
        "dst":  (0, 15),
        "src1": (0, 15),
        "src2": (0, 15),
        "imm":  (0, 0x3FFF),
    }

    for _ in range(rounds):
        op = VALID_OPCODES[int(rng.integers(0, len(VALID_OPCODES)))]
        meta = INST_META[op]
        used = set(meta.operands)

        for field_name, (lo, hi) in field_bounds.items():
            if field_name not in used:
                continue

            for boundary_val in (lo, hi):
                # 构造: 目标字段取边界值, 其余使用字段随机
                kwargs = {"opcode": op}
                for f in ("dst", "src1", "src2", "imm"):
                    if f not in used:
                        kwargs[f] = 0
                    elif f == field_name:
                        kwargs[f] = boundary_val
                    else:
                        f_lo, f_hi = field_bounds[f]
                        kwargs[f] = int(rng.integers(f_lo, f_hi + 1))

                inst = Instruction(**kwargs)
                word = encode(inst)
                decoded = decode(word)
                assert decoded == inst, (
                    f"边界值往返失败: {op.name}.{field_name}={boundary_val} "
                    f"inst={inst} decoded={decoded}"
                )
