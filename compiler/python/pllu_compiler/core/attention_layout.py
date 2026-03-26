"""Attention 阶段的运行时 remap 常量与辅助函数。"""


ATTN_Q_HEAD_REMAP_MARKER = 0x1E01
ATTN_K_HEAD_REMAP_MARKER = 0x1E02
ATTN_V_HEAD_REMAP_MARKER = 0x1E03
ATTN_OUTPUT_CONCAT_MARKER = 0x1E04


def _aligned16(n: int) -> int:
    return ((int(n) + 15) // 16) * 16


def head_bytes(head_dim: int) -> int:
    """单个 head 的 FP16 字节数（16B 对齐）。"""
    return _aligned16(int(head_dim) * 2)


def q_head_buf_offset(head_dim: int) -> int:
    return 0


def k_head_buf_offset(head_dim: int) -> int:
    return head_bytes(head_dim)


def v_head_buf_offset(head_dim: int) -> int:
    return 2 * head_bytes(head_dim)


def attention_group_size(num_heads: int, num_kv_heads: int) -> int:
    """GQA group_size = num_heads / num_kv_heads。"""
    nh = max(int(num_heads), 1)
    nkv = max(int(num_kv_heads), 1)
    return max(1, nh // nkv)


def active_attention_pllu(pllu_id: int, num_heads: int) -> bool:
    return 0 <= int(pllu_id) < int(num_heads)


def q_head_for_pllu(pllu_id: int, num_heads: int) -> int | None:
    pid = int(pllu_id)
    if not active_attention_pllu(pid, num_heads):
        return None
    return pid


def kv_head_for_pllu(pllu_id: int, num_heads: int, num_kv_heads: int) -> int:
    """返回 PLLU 对应的 KV head；非活跃 PLLU 默认映射到 head 0。"""
    q_head = q_head_for_pllu(pllu_id, num_heads)
    if q_head is None:
        return 0
    group = attention_group_size(num_heads, num_kv_heads)
    nkv = max(int(num_kv_heads), 1)
    return min(q_head // group, nkv - 1)
