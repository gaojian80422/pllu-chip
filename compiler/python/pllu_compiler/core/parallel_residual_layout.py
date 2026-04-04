"""并行残差路径的共享布局常量。"""

from pllu_compiler.core.l1_layout import aligned_slice_bytes


PARALLEL_REFRESH_SLOT1_MARKER = 0x1D01
PARALLEL_REFRESH_SLOT2_MARKER = 0x1D02


def parallel_refresh_slot_stride(hidden_dim: int, ffn_dim: int) -> int:
    """返回并行残差共享槽位步长（字节）。"""
    max_dim = max(int(hidden_dim), int(ffn_dim), 1)
    return aligned_slice_bytes(max_dim)


def parallel_refresh_slot_offset(hidden_dim: int, ffn_dim: int, slot: int) -> int:
    """返回 slot 对应的 L2 input 区偏移（字节）。slot 从 0 开始。"""
    return int(slot) * parallel_refresh_slot_stride(hidden_dim, ffn_dim)


# 每个 PLLU 的 ACT/L2 私有区内，为并行残差分支保存 local hidden shard 的起始偏移。
# 0x400 之后避开 attention q/k/v head buffer (0x000/0x080/0x100)。
PARALLEL_LOCAL_SLOT_BASE = 0x400


def parallel_local_slot_stride(hidden_dim: int, num_pllus: int) -> int:
    """返回 per-PLLU local hidden shard 槽位步长（字节）。"""
    local_dim = max(1, int(hidden_dim) // max(int(num_pllus), 1))
    return aligned_slice_bytes(local_dim)


def parallel_local_slot_offset(hidden_dim: int, num_pluls: int, slot: int) -> int:
    """返回 per-PLLU ACT/L2 私有区内的 local shard 槽位偏移（字节）。"""
    return PARALLEL_LOCAL_SLOT_BASE + int(slot) * parallel_local_slot_stride(hidden_dim, num_pluls)
