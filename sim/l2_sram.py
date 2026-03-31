"""PLLU-T1 L2 SRAM仿真: 8MB 共享存储

hardware_spec.md §4.6:
- 8MB SRAM, 32-bank, 4端口
- 功能仿真不模拟bank冲突, 直接读写

ECC仿真 (SEC-DED):
- 每个16B(128-bit)数据块关联9-bit ECC校验(8-bit Hamming + 1-bit overall parity)
- 写入时自动计算并存储ECC
- 读取时自动校验: 单bit错误纠正, 双bit错误检测
- ecc_double_error 标志在检测到不可纠正错误时置位
"""
import numpy as np


def _ecc_compute_syndrome(data_16bytes: np.ndarray) -> int:
    """对16字节(128-bit)数据计算8-bit Hamming syndrome + 1-bit overall parity

    简化的SEC-DED方案:
    - 8-bit syndrome: 每个syndrome bit覆盖数据bit的不同子集
    - 1-bit overall parity: 覆盖所有数据bit
    返回 9-bit 值: [8]=overall_parity, [7:0]=syndrome
    """
    # 将16字节展开为128个bit
    bits = np.unpackbits(data_16bytes, bitorder='big')  # 128 bits

    # 8-bit syndrome: 第i个syndrome bit = XOR(所有data bit j, 其中 j的bit i为1)
    syndrome = 0
    for i in range(8):
        mask_bit = 0
        for j in range(128):
            if (j >> i) & 1:
                mask_bit ^= int(bits[j])
        syndrome |= (mask_bit << i)

    # overall parity: XOR all 128 data bits
    overall = int(np.bitwise_xor.reduce(bits))

    return (overall << 8) | syndrome


class L2Sram:
    """8MB L2 共享SRAM, 带SEC-DED ECC仿真

    ECC粒度: 每16字节(128-bit)一个ECC码字
    - 写入时自动计算ECC并存储
    - 读取时自动校验, 单bit纠正/双bit检测
    - ecc_double_error: 不可纠正错误标志
    - ecc_corrected_count: 已纠正的单bit错误次数
    """

    SIZE = 8 * 1024 * 1024  # 8MB
    ECC_BLOCK_SIZE = 16     # 16 bytes per ECC codeword

    def __init__(self, ecc_enabled: bool = False):
        self.data = np.zeros(self.SIZE, dtype=np.uint8)
        self.ecc_enabled = ecc_enabled
        # ECC存储: 每16字节一个9-bit ECC值, 共 SIZE/16 个条目
        num_ecc_entries = self.SIZE // self.ECC_BLOCK_SIZE
        self.ecc_store = np.zeros(num_ecc_entries, dtype=np.uint16)
        self.ecc_double_error = False
        self.ecc_corrected_count = 0

    def _block_index(self, addr: int) -> int:
        """地址到ECC块索引"""
        return addr // self.ECC_BLOCK_SIZE

    def _update_ecc(self, addr: int, size: int) -> None:
        """更新受影响的ECC块"""
        start_block = self._block_index(addr)
        end_block = self._block_index(addr + size - 1)
        for bi in range(start_block, end_block + 1):
            base = bi * self.ECC_BLOCK_SIZE
            block_data = self.data[base:base + self.ECC_BLOCK_SIZE]
            self.ecc_store[bi] = _ecc_compute_syndrome(block_data)

    def _check_ecc(self, addr: int, size: int) -> None:
        """校验受影响的ECC块, 单bit纠正/双bit检测"""
        start_block = self._block_index(addr)
        end_block = self._block_index(addr + size - 1)
        for bi in range(start_block, end_block + 1):
            base = bi * self.ECC_BLOCK_SIZE
            block_data = self.data[base:base + self.ECC_BLOCK_SIZE]
            current = _ecc_compute_syndrome(block_data)
            stored = int(self.ecc_store[bi])

            if current == stored:
                # 无错误
                continue

            # 计算差异
            diff = current ^ stored
            diff_syndrome = diff & 0xFF
            diff_parity = (diff >> 8) & 1

            if diff_syndrome != 0 and diff_parity != 0:
                # 单bit错误: syndrome非零 + overall parity变化
                # syndrome值指示出错bit的位置
                error_bit_pos = diff_syndrome  # 0-127
                if error_bit_pos < 128:
                    # 纠正: 翻转该bit
                    byte_idx = base + (error_bit_pos // 8)
                    bit_in_byte = 7 - (error_bit_pos % 8)  # big-endian bit order
                    self.data[byte_idx] ^= (1 << bit_in_byte)
                    # 同时更新ECC
                    self.ecc_store[bi] = _ecc_compute_syndrome(
                        self.data[base:base + self.ECC_BLOCK_SIZE]
                    )
                    self.ecc_corrected_count += 1
            elif diff_syndrome != 0 and diff_parity == 0:
                # 双bit错误: syndrome非零 + overall parity不变
                self.ecc_double_error = True
            # diff_syndrome==0 and diff_parity!=0: ECC bit本身错误, 忽略

    def read_block(self, addr: int, size: int) -> np.ndarray:
        """读取连续字节块, ecc_enabled 时自动 ECC 校验"""
        addr = addr % self.SIZE
        assert addr + size <= self.SIZE, f"L2 read_block OOB: {addr}+{size} > {self.SIZE}"
        if self.ecc_enabled:
            self._check_ecc(addr, size)
        return self.data[addr:addr + size].copy()

    def write_block(self, addr: int, data: bytes | np.ndarray) -> None:
        """写入连续字节块, ecc_enabled 时自动计算 ECC"""
        addr = addr % self.SIZE
        d = np.frombuffer(data, dtype=np.uint8) if isinstance(data, bytes) else data
        assert addr + len(d) <= self.SIZE, f"L2 write_block OOB: {addr}+{len(d)} > {self.SIZE}"
        self.data[addr:addr + len(d)] = d
        if self.ecc_enabled:
            self._update_ecc(addr, len(d))

    def inject_bitflip(self, addr: int, bit_position: int) -> None:
        """注入单bit翻转(测试用), 绕过ECC更新

        Args:
            addr: 字节地址
            bit_position: 该字节内的bit位置 (0=LSB, 7=MSB)
        """
        addr = addr % self.SIZE
        self.data[addr] ^= (1 << bit_position)
