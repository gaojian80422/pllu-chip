"""L1 SRAM 地址空间模型

为编译器 lowering pipeline 提供 L1 布局计算：
- 固定区域分配（LUT、层参数表、激活/输出缓冲）
- K/M 维分块参数计算（受 L1 容量和 DMA 传输上限双重约束）
"""
import math
from dataclasses import dataclass
from enum import IntEnum


class Precision(IntEnum):
    """量化精度模式 — 对应 MAC_CONFIG imm 编码 (hardware_spec.md §3.2)"""
    W4A4 = 0   # 4-bit 权重, 4-bit 激活
    W4A8 = 1   # 4-bit 权重, 8-bit 激活
    FP16 = 2   # 16-bit 浮点


@dataclass(frozen=True)
class L1Region:
    """L1 地址区域"""
    name: str
    start: int
    size: int

    @property
    def end(self) -> int:
        return self.start + self.size


@dataclass(frozen=True)
class KTileResult:
    """K 维分块结果"""
    k_tile: int          # 每块 K 大小（非最后块）
    k_tiles: int         # 总块数
    k_remainder: int     # 最后一块 K 大小
    weight_bytes_per_tile: int  # 每块权重字节数


@dataclass(frozen=True)
class MTileResult:
    """M 维分块结果"""
    m_tile: int          # 固定 = 8 (MAC 阵列宽度)
    m_tiles: int         # 总块数
    m_remainder: int     # 最后一块 M 大小


# MAC 阵列常量
MAC_WIDTH = 8   # MAC 阵列输出行数 / 输入列数 (8×8 脉动阵列)
MAC_K_WIDTH = 8  # 每 MAC 步处理的 K 维元素数


def aligned_slice_bytes(length: int, elem_bytes: int = 2, align: int = 16) -> int:
    """计算 1D 切片的 DMA 对齐字节数 (默认 FP16 × 16B 对齐)。"""
    raw = length * elem_bytes
    return ((raw + align - 1) // align) * align

# 每个原始 K 维元素的权重字节数 (一列 8 行)
# MAC 每步读 MAC_K_WIDTH=8 个 K 元素，即 8 列 × 8 行。
# 此处定义的是 单个 K 元素 (1 列 × 8 行) 的字节数。
_WEIGHT_BYTES_PER_K = {
    0: 4,     # W4A4: 8×INT4 = 4B per K element
    1: 4,     # W4A8: 同 (权重仍为 INT4)
    2: 16,    # FP16: 8×FP16 = 16B per K element
}


class L1Layout:
    """L1 SRAM 半区地址空间模型

    默认布局 (32KB 半区):
      0x0000-0x0FFF  输出缓冲        4096B
      0x1000-0x1FFF  激活缓冲        4096B
      0x2000-0x5FFF  权重缓冲        ≤16368B (DMA 约束)
      0x7000-0x7DFF  LUT 表          3584B
      0x7E00-0x7FFF  层参数表        512B
    """

    def __init__(
        self,
        total_half: int = 32 * 1024,
        layer_param_size: int = 512,
        lut_size: int = 3584,
        output_size: int = 4096,
        activation_size: int = 4096,
        dma_max_bytes: int = 1023 * 16,
    ):
        self.total_half = total_half
        self.layer_param_size = layer_param_size
        self.lut_size = lut_size
        self.output_size = output_size
        self.activation_size = activation_size
        self.dma_max_bytes = dma_max_bytes

        # 权重预算 = min(剩余空间, DMA 上限)
        reserved = layer_param_size + lut_size + output_size + activation_size
        l1_available = total_half - reserved
        self.weight_budget = min(l1_available, dma_max_bytes)

        # 固定地址分配
        self.output_start = 0x0000
        self.activation_start = self.output_start + output_size
        self.weight_start = self.activation_start + activation_size
        self.lut_start = total_half - layer_param_size - lut_size
        self.layer_param_start = total_half - layer_param_size

    def lut_table_stride(self, count: int = 256, header_bytes: int = 12) -> int:
        """单个 LUT 在 L1 中占用的对齐字节数。"""
        raw = header_bytes + count * 2
        return ((raw + 15) // 16) * 16

    def lut_addr_for(self, index: int, count: int = 256, header_bytes: int = 12) -> int:
        """返回第 `index` 个 LUT 表的起始字节地址。"""
        addr = self.lut_start + index * self.lut_table_stride(count=count, header_bytes=header_bytes)
        if addr + self.lut_table_stride(count=count, header_bytes=header_bytes) > self.layer_param_start:
            raise ValueError(f"LUT index {index} 超出 LUT 区域: 0x{addr:04X}")
        return addr

    def all_regions(self) -> list[L1Region]:
        """返回所有 L1 区域（按地址排序）"""
        return sorted([
            L1Region("output", self.output_start, self.output_size),
            L1Region("activation", self.activation_start, self.activation_size),
            L1Region("weight", self.weight_start, self.weight_budget),
            L1Region("lut", self.lut_start, self.lut_size),
            L1Region("layer_param", self.layer_param_start, self.layer_param_size),
        ], key=lambda r: r.start)

    def k_tile_max(self, precision: int) -> int:
        """给定精度模式，返回最大 K_tile (原始 K 维度单位，对齐到 MAC_K_WIDTH)"""
        wbpk = _WEIGHT_BYTES_PER_K[precision]
        raw_max = self.weight_budget // wbpk
        # 对齐到 MAC_K_WIDTH 倍数 (MAC 每步消耗 8 个 K 元素)
        return (raw_max // MAC_K_WIDTH) * MAC_K_WIDTH

    def compute_k_tiling(self, k: int, precision: int) -> KTileResult:
        """计算 K 维分块参数 (K 为原始输入维度)"""
        ktm = self.k_tile_max(precision)
        wbpk = _WEIGHT_BYTES_PER_K[precision]
        k_tile = min(k, ktm)
        # 确保 k_tile 对齐到 MAC_K_WIDTH (除非是最后余数块)
        if k_tile > MAC_K_WIDTH:
            k_tile = (k_tile // MAC_K_WIDTH) * MAC_K_WIDTH
        k_tiles = math.ceil(k / k_tile) if k_tile > 0 else 1
        k_remainder = k - k_tile * (k_tiles - 1)
        return KTileResult(
            k_tile=k_tile,
            k_tiles=k_tiles,
            k_remainder=k_remainder,
            weight_bytes_per_tile=k_tile * wbpk,
        )

    def compute_m_tiling(self, m: int) -> MTileResult:
        """计算 M 维分块参数"""
        m_tiles = math.ceil(m / MAC_WIDTH)
        m_remainder = m - MAC_WIDTH * (m_tiles - 1)
        return MTileResult(
            m_tile=MAC_WIDTH,
            m_tiles=m_tiles,
            m_remainder=m_remainder,
        )


class ParamTableLayout:
    """参数表格式定义 (L1 0x7E00-0x7FFF, 256B)

    所有值为 16-bit，DRAM 偏移以 ×16B 为单位。
    最多支持 16 个投影/层。
    """
    MAX_PROJECTIONS = 16
    WEIGHT_OFFSET_BASE = 0x00    # 投影自身 DRAM 起始偏移 [0..15], 32B
    K_TILE_BASE = 0x20           # k_tile[0..15], 32B
    K_TILES_COUNT_BASE = 0x40    # k_tiles_count[0..15], 32B
    K_REMAINDER_BASE = 0x60      # k_remainder[0..15], 32B
    STEP_UNITS_BASE = 0x80       # step_units[0..15], 32B
    M_TILE_STRIDE_BASE = 0xA0    # M-tile DRAM stride [0..15], 32B (×16B 单位)
    GAMMA_OFFSET_BASE = 0xC0     # gamma DRAM offset, 4B (2 slots × 2B)
    # slot 0: input_layernorm gamma offset (×16B 单位)
    # slot 1: post_attention_layernorm gamma offset (×16B 单位)
    KV_K_HEAD_OFFSET = 0xC4     # K-cache per-PLLU head 偏移 (×16B 单位), 2B
    KV_V_HEAD_OFFSET = 0xC6     # V-cache per-PLLU head 偏移 (×16B 单位), 2B
    KV_WRITE_SIZE = 0xC8        # 单 token KV 写入 DMA 长度 (units), 2B
    OUTPUT_BASE_UNITS = 0xCA    # per-PLLU L2 输出基址 (×16B 单位), 2B
    BIAS_OFFSET_BASE = 0xD0     # bias DRAM offset, 16B (最多 8 slots × 2B)
    # Qwen: slot 0-2 = q/k/v bias
    # Pythia: slot 0-5 = qkv_bias, dense_bias, up_bias, down_bias, ln1_bias, ln2_bias
    TOTAL_SIZE = 256

    # 各 base 的最大 slot 数（超出则地址越界）
    _MAX_SLOTS = {
        WEIGHT_OFFSET_BASE: MAX_PROJECTIONS,
        K_TILE_BASE: MAX_PROJECTIONS,
        K_TILES_COUNT_BASE: MAX_PROJECTIONS,
        K_REMAINDER_BASE: MAX_PROJECTIONS,
        STEP_UNITS_BASE: MAX_PROJECTIONS,
        M_TILE_STRIDE_BASE: MAX_PROJECTIONS,
        GAMMA_OFFSET_BASE: 2,
        BIAS_OFFSET_BASE: 8,
        KV_K_HEAD_OFFSET: 1,
        KV_V_HEAD_OFFSET: 1,
        KV_WRITE_SIZE: 1,
        OUTPUT_BASE_UNITS: 1,
    }

    @staticmethod
    def slot_index(base: int, proj_idx: int) -> int:
        """返回 load_l1 imm 参数（以 2B 为单位的索引）"""
        max_slots = ParamTableLayout._MAX_SLOTS.get(base)
        if max_slots is not None:
            assert 0 <= proj_idx < max_slots, (
                f"ParamTableLayout slot 越界: base=0x{base:02X}, "
                f"idx={proj_idx}, max={max_slots}"
            )
        result = base // 2 + proj_idx
        assert result < ParamTableLayout.TOTAL_SIZE // 2, (
            f"ParamTableLayout 地址越界: slot={result}, "
            f"max={ParamTableLayout.TOTAL_SIZE // 2}"
        )
        return result
