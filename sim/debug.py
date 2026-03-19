"""PLLU-T1 Debug Unit 仿真: 性能计数器 + 错误状态

hardware_spec.md §4.7:
- 5个32-bit性能计数器: cycles, mac, stall_dma, stall_msg, stall_barrier
- alive_counter: 每执行1条指令+1
- error_status: 8-bit (由 pllu.py 中的 sync_error_status 管理)

功能仿真不模拟单步/断点(FPGA调试功能)。
"""


class DebugUnit:
    """最小 Debug 仿真 — 性能计数器"""

    def __init__(self):
        self.ctr_cycles = 0         # 总周期
        self.ctr_mac = 0            # MAC 活跃周期
        self.ctr_stall_dma = 0      # 等 DMA 周期
        self.ctr_stall_msg = 0      # 等消息周期
        self.ctr_stall_barrier = 0  # 等 Barrier 周期
        self.alive_counter = 0      # 每条指令 +1

    def reset(self):
        self.ctr_cycles = 0
        self.ctr_mac = 0
        self.ctr_stall_dma = 0
        self.ctr_stall_msg = 0
        self.ctr_stall_barrier = 0
        self.alive_counter = 0

    def tick(self, stall_reason=None, is_mac_active=False):
        """每个 Sequencer step 调用一次

        Args:
            stall_reason: None(正常执行), "wait_msg", "barrier", "send_busy", "dma_wait"
            is_mac_active: MAC 是否在计算中
        """
        self.ctr_cycles += 1

        if stall_reason is None:
            self.alive_counter += 1  # 非 stall 周期 = 执行了一条指令
        elif stall_reason in ("wait_msg", "send_busy"):
            self.ctr_stall_msg += 1
        elif stall_reason == "barrier":
            self.ctr_stall_barrier += 1
        elif stall_reason == "dma_wait":
            self.ctr_stall_dma += 1

        if is_mac_active:
            self.ctr_mac += 1

    def add_dma_stall_estimate(self, transfer_bytes):
        """DMA_WAIT 概念性计数: 根据传输长度估算等待周期

        策略: length_bytes / 16 周期 (每周期传输 128-bit = 16B)
        """
        estimated_cycles = max(1, transfer_bytes // 16)
        self.ctr_stall_dma += estimated_cycles
