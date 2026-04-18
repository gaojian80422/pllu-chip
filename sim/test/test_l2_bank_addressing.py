"""纯 Python 单元测试: L2 SRAM bank 地址译码函数

用例覆盖 sectored 布局 (RTL ``rtl/src/main/scala/pllu/L2Sram.scala``
``toBankIdx`` / ``toBankWordAddr``):
    - 8MB L2 / 32 banks / 16384 words per bank / 128-bit per word
    - word_idx    = byte_addr >> 4
    - bank_idx    = (word_idx >> 14) & 0x1F   (= byteAddr[22:18])
    - word_in_bank = word_idx & 0x3FFF        (= byteAddr[17:4])

这些用例同时验证 cocotb fullsim 测试辅助 `_write_l2` / `_write_l2_block` /
`_read_l2_bytes` 共享的译码函数正确匹配 RTL 行为。历史 bug (Step 81 发现):
前两者曾使用 interleaved `word_idx % 32` 布局, 只有 bank 0 / word 0 恰好与
sectored 译码 match, 掩盖了 bug; 大模型 / 多 bank 场景会暴露。
见 devlog/findings/step81-rt-full-15-phase3-findings.md。
"""
from __future__ import annotations

import os
import sys

import pytest

# 纯函数模块放在 test/cocotb_tests 下 (靠近 cocotb helper 实际使用位置),
# 但本身不 import cocotb, 所以可以被 sim/test 的 pytest 收集。
_PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
_COCOTB_HELPER_DIR = os.path.join(_PROJECT_ROOT, "test", "cocotb_tests")
if _COCOTB_HELPER_DIR not in sys.path:
    sys.path.insert(0, _COCOTB_HELPER_DIR)

from l2_bank_addressing import (  # noqa: E402
    L2_BANK_ADDR_BITS,
    L2_BANK_BITS,
    L2_N_BANKS,
    L2_WORDS_PER_BANK,
    decode_l2_word_addr,
    iter_l2_symbol_writes,
)


# ─────────────────────────────────────────────────────────────
# 常量: 与 RTL L2Sram.scala 匹配 (8MB / 32 banks)
# ─────────────────────────────────────────────────────────────


def test_constants_match_rtl():
    """常量必须匹配 RTL: 8MB / 32 banks / 16384 words per bank"""
    assert L2_N_BANKS == 32
    assert L2_WORDS_PER_BANK == 16384
    assert L2_BANK_BITS == 5            # log2(32)
    assert L2_BANK_ADDR_BITS == 14      # log2(16384)


# ─────────────────────────────────────────────────────────────
# decode_l2_word_addr: 逐 word_idx 验证 sectored 布局
# ─────────────────────────────────────────────────────────────


def test_word0_in_bank0():
    """byte_addr 0 → bank 0 / word 0"""
    assert decode_l2_word_addr(0) == (0, 0)


def test_word_boundary_within_bank0():
    """word_idx < 16384 全部落在 bank 0"""
    assert decode_l2_word_addr(1) == (0, 1)
    assert decode_l2_word_addr(100) == (0, 100)
    assert decode_l2_word_addr(16383) == (0, 16383)


def test_first_word_of_bank1():
    """word_idx = 16384 (256KB) → bank 1 / word 0 (sectored 首个跨 bank 边界)

    在 interleaved `% 32` 错误公式下, 16384 % 32 == 0 会映射到 bank 0 的
    word 512, 覆盖 bank 0 内合法数据。这是暴露 bug 的关键用例。
    """
    assert decode_l2_word_addr(16384) == (1, 0)


def test_first_word_of_bank4():
    """sectored bank 4 首 word = word_idx 65536; interleaved 会错到 bank 0 / word 2048"""
    assert decode_l2_word_addr(65536) == (4, 0)


def test_all_banks_reachable():
    """每个 bank 的首个 word 都能用 word_idx = b * 16384 命中 (sectored 定义)"""
    for b in range(L2_N_BANKS):
        word_idx = b * L2_WORDS_PER_BANK
        assert decode_l2_word_addr(word_idx) == (b, 0), \
            f"bank {b} expected word_idx {word_idx} → ({b}, 0)"


def test_last_word_of_l2_sram():
    """最后一个 word (byte_addr 0x7FFFF0, word_idx 0x7FFFF) → bank 31 / word 16383"""
    assert decode_l2_word_addr((L2_N_BANKS * L2_WORDS_PER_BANK) - 1) == (31, 16383)


def test_cross_bank_sequence():
    """word_idx 16383, 16384, 16385 必须分别在 (bank0 word16383), (bank1 word0), (bank1 word1)
    ——interleaved 公式下会乱序 (bank31 word511), (bank0 word512), (bank1 word512)。
    """
    assert decode_l2_word_addr(16383) == (0, 16383)
    assert decode_l2_word_addr(16384) == (1, 0)
    assert decode_l2_word_addr(16385) == (1, 1)


def test_sectored_differs_from_interleaved_at_bank_boundary():
    """TDD RED 护栏: 若回退到 interleaved (`word_idx % 32`),
    decode_l2_word_addr(16384) 会返回 (0, 512), 此用例将失败。
    """
    word_idx = 16384
    sectored = decode_l2_word_addr(word_idx)
    interleaved = (word_idx % L2_N_BANKS, word_idx // L2_N_BANKS)
    assert sectored == (1, 0)
    assert interleaved == (0, 512)
    assert sectored != interleaved


# ─────────────────────────────────────────────────────────────
# iter_l2_symbol_writes: 覆盖 _write_l2 / _write_l2_block 写入行为
# ─────────────────────────────────────────────────────────────


def test_iter_writes_word0():
    """byte_offset 0, 16 字节 → 1 个 128-bit word 拆成 16 个 symbol 全落 bank 0 word 0"""
    data = bytes(range(16))
    writes = list(iter_l2_symbol_writes(byte_offset=0, data=data, skip_zero_words=False))
    assert len(writes) == 16
    for s, (b, w, sym, val) in enumerate(writes):
        assert (b, w, sym) == (0, 0, s)
        assert val == s


def test_iter_writes_crosses_bank_boundary():
    """byte_offset 从 bank 0 末尾 16 字节 开始写 32 字节 → 跨越 bank 0 / bank 1

    byte_offset = (16384 - 1) * 16 = 262128 → word_idx 16383 (bank 0 / word 16383)
    第二个 word: word_idx 16384 (bank 1 / word 0)
    """
    byte_offset = (16384 - 1) * 16
    data = b"\xAA" * 32
    writes = list(iter_l2_symbol_writes(byte_offset=byte_offset, data=data, skip_zero_words=False))
    assert len(writes) == 32

    for s in range(16):
        b, w, sym, val = writes[s]
        assert (b, w, sym) == (0, 16383, s), \
            f"sectored bank/word mismatch at symbol {s}: got ({b},{w})"

    for s in range(16):
        b, w, sym, val = writes[16 + s]
        assert (b, w, sym) == (1, 0, s), \
            f"sectored bank/word mismatch at symbol {16+s}: got ({b},{w})"


def test_iter_writes_skip_zero_words():
    """skip_zero_words=True (旧 _write_l2 行为) 必须跳过全零 word 但保留非零 word"""
    data = bytes(16) + bytes([0x11] * 16) + bytes(16)
    writes = list(iter_l2_symbol_writes(byte_offset=0, data=data, skip_zero_words=True))
    assert len(writes) == 16
    for s, (b, w, sym, val) in enumerate(writes):
        assert (b, w, sym) == (0, 1, s)
        assert val == 0x11


def test_iter_writes_pad_partial_word_with_zero():
    """_write_l2_block 对末尾不足 16B 的块零填充; iter_l2_symbol_writes 同样行为"""
    data = bytes([0xFF] * 4)  # 4 字节, 非零
    writes = list(iter_l2_symbol_writes(byte_offset=0, data=data, skip_zero_words=False))
    assert len(writes) == 16
    for s in range(4):
        assert writes[s][:3] == (0, 0, s)
        assert writes[s][3] == 0xFF
    for s in range(4, 16):
        assert writes[s][:3] == (0, 0, s)
        assert writes[s][3] == 0x00


def test_iter_writes_attn_headbuf_last_pllu():
    """真实场景: pllu_id=63 attention head buffer @ 0x0F0000 + 63*1024 = 0xFFC00

    word_idx = 0xFFC00 >> 4 = 0xFFC0 = 65472
    sectored: bank = (65472 >> 14) & 0x1F = 3, word_in_bank = 65472 & 0x3FFF = 16320
    interleaved (错): bank = 65472 % 32 = 0, word = 65472 // 32 = 2046
    """
    byte_offset = 0x0F0000 + 63 * 1024
    data = bytes([0xAB] * 16)
    writes = list(iter_l2_symbol_writes(byte_offset=byte_offset, data=data, skip_zero_words=False))
    assert len(writes) == 16
    expected_bank = 3
    expected_word_in_bank = 16320
    for s in range(16):
        b, w, sym, val = writes[s]
        assert (b, w) == (expected_bank, expected_word_in_bank), \
            f"pllu63 attn headbuf: expected sectored " \
            f"({expected_bank},{expected_word_in_bank}), got ({b},{w}) — " \
            f"are we still using interleaved `% 32`?"


# ─────────────────────────────────────────────────────────────
# Roundtrip: _write_l2 后 _read_l2_bytes 共用同一译码 → bit-exact 一致
# ─────────────────────────────────────────────────────────────


class _MockSymbolMem:
    """模拟 banks_{b}_mem_symbol{s}[word_in_bank] 的最小 stub。"""
    def __init__(self):
        self._store: dict[tuple[int, int, int], int] = {}

    def write(self, bank, word_in_bank, sym, val):
        self._store[(bank, word_in_bank, sym)] = val

    def read(self, bank, word_in_bank, sym):
        return self._store.get((bank, word_in_bank, sym), 0)


def _do_write(mem: _MockSymbolMem, byte_offset: int, data: bytes):
    for b, w, sym, val in iter_l2_symbol_writes(byte_offset, data, skip_zero_words=False):
        mem.write(b, w, sym, val)


def _do_read(mem: _MockSymbolMem, byte_offset: int, nbytes: int) -> bytes:
    raw = bytearray()
    word_start = byte_offset >> 4
    nwords = (nbytes + 15) // 16
    for w in range(word_start, word_start + nwords):
        bank, word_in_bank = decode_l2_word_addr(w)
        for s in range(16):
            raw.append(mem.read(bank, word_in_bank, s))
    return bytes(raw[:nbytes])


@pytest.mark.parametrize("byte_offset,payload", [
    (0, b"\x01\x02\x03\x04" * 4),                              # bank 0 / word 0
    (16 * 100, bytes(range(16))),                              # bank 0 / word 100
    (16 * 16384, b"\xAA" * 16),                                # bank 1 / word 0 (关键)
    (16 * 65536, b"\xCC" * 16),                                # bank 4 / word 0
    (0x0F0000 + 63 * 1024, bytes([0xAB] * 16)),                # pllu 63 attn headbuf
    (16 * 16383, b"\x11" * 32),                                # 跨 bank 0/1 边界
])
def test_write_then_read_roundtrip(byte_offset, payload):
    """写入后读回必须 bit-exact 一致 (同一译码下自洽)"""
    mem = _MockSymbolMem()
    _do_write(mem, byte_offset, payload)
    got = _do_read(mem, byte_offset, len(payload))
    assert got == payload, \
        f"roundtrip mismatch @ byte_offset 0x{byte_offset:x}: " \
        f"wrote {payload.hex()} got {got.hex()}"


def test_interleaved_write_sectored_read_fails_cross_bank():
    """显式复现历史 bug: interleaved 写 + sectored 读在跨 bank 时不一致。

    确保我们不再回退到 interleaved 写。
    """
    mem = _MockSymbolMem()
    byte_offset = 16 * 16384  # sectored: bank 1 / word 0
    payload = b"\xDE\xAD\xBE\xEF" + bytes(12)

    # 用错误的 interleaved 公式写入
    for word_start in range(0, len(payload), 16):
        chunk = payload[word_start:word_start + 16]
        if len(chunk) < 16:
            chunk = chunk + bytes(16 - len(chunk))
        addr_base = byte_offset + word_start
        word_idx = addr_base >> 4
        bad_bank = word_idx % L2_N_BANKS
        bad_word = word_idx // L2_N_BANKS
        for s, byte_val in enumerate(chunk):
            mem.write(bad_bank, bad_word, s, byte_val)

    # 用 sectored (正确) 读取 — 应读不到
    got = _do_read(mem, byte_offset, len(payload))
    assert got != payload, \
        "interleaved 写 + sectored 读若 match 则说明没真的落地到 bank 1 — 假阳性"
    assert got == bytes(16), f"bank 1 / word 0 应全零, got {got.hex()}"
