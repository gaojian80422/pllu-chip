"""L2 SRAM bank 地址译码 — cocotb fullsim 测试 helper 专用。

权威定义参见 RTL 源 ``rtl/src/main/scala/pllu/L2Sram.scala`` 的 ``toBankIdx`` /
``toBankWordAddr``: 8MB L2 / 32 banks / 16384 words per bank (**sectored** 布局,
每 bank 连续 16K words, 而不是 word 粒度交错 / interleaved)。

    - 总容量 = 8MB, 单 word = 128-bit (16 字节), 总 word 数 = 524288
    - bank_bits       = 5      (log2(32))
    - bank_addr_bits  = 14     (log2(16384))
    - byte_addr[3:0]  = word 内 byte offset (16 字节)
    - byte_addr[17:4] = word_in_bank (14 bits)
    - byte_addr[22:18] = bank_idx (5 bits)

换算:
    - ``word_idx     = byte_addr >> 4``
    - ``bank_idx     = (word_idx >> 14) & 0x1F``
    - ``word_in_bank = word_idx & 0x3FFF``

本模块 **不 import cocotb** — 纯函数, 方便在 sim/test/ pytest 套件里做单元测试。
cocotb 测试 helper (``test/cocotb_tests/test_model_rtl.py`` 的 ``_write_l2`` /
``_write_l2_block`` / ``_read_l2_bytes``) 共享本模块以保证三者用同一译码, 避免
写入 / 读回 bank 错位 (历史 bug 见 devlog/findings/step81-rt-full-15-phase3-findings.md,
Step 83 修复)。
"""
from __future__ import annotations

from typing import Iterator, Tuple


# ─────────────────────────────────────────────────────────────
# 常量 (必须与 RTL PlluConfig 一致: 8MB / 32 banks)
# ─────────────────────────────────────────────────────────────

L2_SIZE_BYTES = 8 * 1024 * 1024
L2_N_BANKS = 32
L2_WORDS_PER_BANK = (L2_SIZE_BYTES // L2_N_BANKS) // 16
L2_BANK_BITS = 5        # log2(L2_N_BANKS)
L2_BANK_ADDR_BITS = 14  # log2(L2_WORDS_PER_BANK)

# 掩码 (便于位运算)
_BANK_ADDR_MASK = (1 << L2_BANK_ADDR_BITS) - 1   # 0x3FFF
_BANK_IDX_MASK = (1 << L2_BANK_BITS) - 1         # 0x1F


# ─────────────────────────────────────────────────────────────
# 核心译码函数
# ─────────────────────────────────────────────────────────────


def decode_l2_word_addr(word_idx: int) -> Tuple[int, int]:
    """把 128-bit word 索引拆成 (bank_idx, word_in_bank), 匹配 RTL sectored 布局。

    Args:
        word_idx: byte_addr >> 4 后的 word 索引。

    Returns:
        (bank_idx, word_in_bank): bank 号 ∈ [0, 32), bank 内 word 号 ∈ [0, 16384)。
    """
    if word_idx < 0:
        raise ValueError(f"word_idx must be non-negative, got {word_idx}")
    max_word = L2_N_BANKS * L2_WORDS_PER_BANK
    if word_idx >= max_word:
        raise ValueError(
            f"word_idx {word_idx} exceeds L2 capacity (max {max_word - 1})"
        )
    bank_idx = (word_idx >> L2_BANK_ADDR_BITS) & _BANK_IDX_MASK
    word_in_bank = word_idx & _BANK_ADDR_MASK
    return bank_idx, word_in_bank


def iter_l2_symbol_writes(
    byte_offset: int,
    data: bytes,
    skip_zero_words: bool = False,
) -> Iterator[Tuple[int, int, int, int]]:
    """枚举 L2 写入时应更新的 (bank, word_in_bank, symbol, byte_value)。

    行为:
        - 把 ``data`` 按 16 字节对齐拆成 128-bit word; 不足 16 字节的末尾 word
          用 0x00 右填充 (与旧 ``_write_l2_block`` 保持一致)。
        - 每个 word 对应 16 个 symbol (s=0..15), symbol s 存放 chunk[s] 字节。
        - ``skip_zero_words=True`` 时, 全零 word 整体跳过 (与旧 ``_write_l2``
          优化一致, 避免预加载 8MB L2 时逐 symbol 写 0 带来的仿真开销)。

    Yields:
        (bank_idx, word_in_bank, symbol, byte_value)。

    Raises:
        ValueError: byte_offset 非 16 字节对齐, 或落在 L2 容量外。
    """
    if byte_offset < 0 or (byte_offset & 0xF) != 0:
        raise ValueError(
            f"byte_offset must be 16-byte aligned and non-negative, got {byte_offset}"
        )

    for word_start in range(0, len(data), 16):
        chunk = data[word_start:word_start + 16]
        if len(chunk) < 16:
            chunk = chunk + bytes(16 - len(chunk))
        if skip_zero_words and chunk == bytes(16):
            continue

        addr_base = byte_offset + word_start
        word_idx = addr_base >> 4
        bank_idx, word_in_bank = decode_l2_word_addr(word_idx)
        for s, byte_val in enumerate(chunk):
            yield bank_idx, word_in_bank, s, byte_val
