"""L2 SRAM 地址空间常量 (8MB, 对齐 hardware_spec.md §4.6)"""
from dataclasses import dataclass


@dataclass(frozen=True)
class L2Region:
    name: str
    start: int
    size: int

    @property
    def end(self) -> int:
        return self.start + self.size


class L2Layout:
    """L2 地址空间模型

    0x000000 - 0x0FFFFF  输入广播区 (1MB)
    0x100000 - 0x6FFFFF  KV Cache (6MB)
    0x700000 - 0x77FFFF  RoPE cos/sin 表 (512KB)
    0x780000 - 0x7EFFFF  输出/临时汇聚区 (448KB)
    0x7F0000 - 0x7FFFFF  Logits 缓冲 (64KB, RISC-V)
    """
    TOTAL = 8 * 1024 * 1024  # 8MB

    def __init__(self):
        self.input_base = 0x000000
        self.input_size = 1 * 1024 * 1024
        # attention head buffer 放在 input 区高地址，避免占用 DMA base2。
        # 64 个 PLLU × 1KB = 64KB，满足 q/k/v 三个 head buffer 的对齐需求。
        self.attention_headbuf_base = 0x0F0000
        self.attention_headbuf_stride = 1024
        self.attention_headbuf_size = 64 * self.attention_headbuf_stride
        self.kv_cache_base = 0x100000
        self.kv_cache_size = 6 * 1024 * 1024
        self.rope_base = 0x700000
        self.rope_size = 512 * 1024
        self.output_base = 0x780000
        self.output_size = 448 * 1024
        self.logits_base = 0x7F0000
        self.logits_size = 64 * 1024

    def all_regions(self) -> list[L2Region]:
        return sorted([
            L2Region("input", self.input_base, self.input_size),
            L2Region("kv_cache", self.kv_cache_base, self.kv_cache_size),
            L2Region("rope", self.rope_base, self.rope_size),
            L2Region("output", self.output_base, self.output_size),
            L2Region("logits", self.logits_base, self.logits_size),
        ], key=lambda r: r.start)

    def pllu_output_offset(self, pllu_id: int) -> int:
        """Per-PLLU output area offset within L2."""
        per_pllu = self.output_size // 64
        return self.output_base + pllu_id * per_pllu

    def attention_headbuf_offset(self, pllu_id: int) -> int:
        """Per-PLLU attention head buffer base within low L2 input area."""
        return self.attention_headbuf_base + int(pllu_id) * self.attention_headbuf_stride

    def kv_cache_layout(self, num_kv_heads: int, head_dim: int,
                        max_seq_len: int, num_layers: int) -> dict:
        """计算 KV cache 结构化布局参数。

        返回字节粒度和 ×16B 单位粒度的步长，供 DMA 地址计算使用。
        断言总字节数不超过 kv_cache_size。
        """
        v_offset = max_seq_len * head_dim * 2        # FP16 bytes (K-cache 大小 = V-cache 大小)
        head_stride = 2 * v_offset                   # K + V per head
        layer_stride = num_kv_heads * head_stride    # 每层所有 KV heads
        total_bytes = num_layers * layer_stride
        assert total_bytes <= self.kv_cache_size, (
            f"KV cache {total_bytes} 超出 L2 区域 {self.kv_cache_size}"
        )
        return {
            "kv_cache_base": self.kv_cache_base,
            "v_offset": v_offset,
            "head_stride": head_stride,
            "layer_stride": layer_stride,
            "total_bytes": total_bytes,
            "v_offset_units": v_offset // 16,
            "head_stride_units": head_stride // 16,
            "layer_stride_units": layer_stride // 16,
        }
