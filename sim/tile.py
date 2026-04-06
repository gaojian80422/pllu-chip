"""PLLU-T1 Tile仿真: 64 PLLU + Mesh + L2 + DRAM

模拟完整 Tile 硬件, 暴露 RISC-V 固件视角接口。
Python 测试代码充当 RISC-V 固件角色。
"""
import warnings
import numpy as np
from sim.pllu import Pllu
from sim.l2_sram import L2Sram
from sim.mesh import MeshNetwork
from sim.barrier import BarrierUnit
from pllu_compiler.core.attention_layout import (
    ATTN_Q_HEAD_REMAP_MARKER,
    ATTN_K_HEAD_REMAP_MARKER,
    ATTN_V_HEAD_REMAP_MARKER,
    ATTN_OUTPUT_CONCAT_MARKER,
    active_attention_pllu,
    head_bytes,
    k_head_buf_offset,
    kv_head_for_pllu,
    q_head_buf_offset,
    q_head_for_pllu,
    v_head_buf_offset,
)


class Tile:
    """完整 Tile: 64 PLLU + 8×8 Mesh + 8MB L2 + DRAM"""

    def __init__(self, rows: int = 8, cols: int = 8,
                 dram_size: int = 1 * 1024 * 1024):
        self.rows = rows
        self.cols = cols
        self.num_pllus = rows * cols
        self.dram = bytearray(dram_size)
        self.l2 = L2Sram()
        self.barrier = BarrierUnit(num_pllus=self.num_pllus)
        self.mesh = MeshNetwork(rows, cols)
        self._barrier_release_cycle = None
        self._input_refresh_src_addr = 0x0000
        self._input_refresh_l2_base = 0x000000
        self._input_refresh_vector_dims: set[int] = set()
        self._attention_phase_cfg: dict | None = None
        self.pllus = [
            Pllu(i,
                 dram_read=self._dram_read,
                 dram_write=self._dram_write,
                 message_unit=self.mesh.units[i],
                 barrier_unit=self.barrier,
                 l2=self.l2)
            for i in range(self.num_pllus)
        ]

    def configure_input_refresh(self, vector_dims: set[int] | list[int],
                                src_addr: int = 0x0000,
                                l2_base: int = 0x000000,
                                extra_markers: dict[int, tuple[int, int]] | None = None) -> None:
        """配置 barrier-release 后的 full-input gather。"""
        self._input_refresh_vector_dims = {int(v) for v in vector_dims if int(v) > 0}
        self._input_refresh_src_addr = src_addr
        self._input_refresh_l2_base = l2_base
        self._input_refresh_extra_markers = dict(extra_markers or {})

    def configure_attention_phase(self, num_heads: int, num_kv_heads: int,
                                  head_dim: int,
                                  src_addr: int = 0x0000,
                                  input_l2_base: int = 0x000000) -> None:
        """配置 attention 阶段的 head remap / concat 行为。"""
        self._attention_phase_cfg = {
            "num_heads": int(num_heads),
            "num_kv_heads": int(num_kv_heads),
            "head_dim": int(head_dim),
            "src_addr": int(src_addr),
            "input_l2_base": int(input_l2_base),
        }

    def _refresh_input_broadcast(self, full_dim: int, l2_offset: int = 0) -> None:
        """把各 PLLU 当前本地 shard 精确 gather 到 L2 input_base + offset。"""
        if full_dim <= 0 or full_dim % self.num_pllus != 0:
            return
        local_dim = full_dim // self.num_pllus
        shard_bytes = local_dim * 2
        for i, pllu in enumerate(self.pllus):
            shard = pllu.l1.read_block(self._input_refresh_src_addr, shard_bytes)
            self.l2.write_block(self._input_refresh_l2_base + int(l2_offset) + i * shard_bytes, shard)

    def _gather_l1_vector(self, full_dim: int, src_addr: int) -> np.ndarray | None:
        """从各 PLLU 的 L1 本地 shard 重建完整向量。"""
        if full_dim <= 0 or full_dim % self.num_pllus != 0:
            return None
        local_dim = full_dim // self.num_pllus
        shard_bytes = local_dim * 2
        shards = []
        for pllu in self.pllus:
            shard = np.frombuffer(
                pllu.l1.read_block(src_addr, shard_bytes), dtype=np.float16).copy()
            shards.append(shard)
        return np.concatenate(shards)

    def _write_attention_head_buffer(self, pllu: Pllu, offset: int,
                                     head_vec: np.ndarray) -> None:
        """写入 per-PLLU ACT L2 区的 head buffer。"""
        cfg = self._attention_phase_cfg
        if cfg is None:
            return
        aligned_bytes = head_bytes(cfg["head_dim"])
        buf = np.zeros(aligned_bytes // 2, dtype=np.float16)
        buf[:cfg["head_dim"]] = head_vec.astype(np.float16)
        headbuf_bases = getattr(self, "_attention_headbuf_base_per_pllu", None)
        if headbuf_bases is not None:
            act_base = headbuf_bases[pllu.pllu_id]
        else:
            output_bases = getattr(self, "_output_base_per_pllu", None)
            act_base = output_bases[pllu.pllu_id] if output_bases is not None else pllu.dma.base_regs[2]
        self.l2.write_block(act_base + offset, buf.tobytes())

    def _remap_attention_projection(self, kind: str) -> None:
        """把分布式 q/k/v 投影结果重排到 per-PLLU head buffer。"""
        cfg = self._attention_phase_cfg
        if cfg is None:
            return

        src_addr = cfg["src_addr"]
        num_heads = cfg["num_heads"]
        num_kv_heads = cfg["num_kv_heads"]
        hd = cfg["head_dim"]

        if kind == "q":
            full_dim = num_heads * hd
            full_vec = self._gather_l1_vector(full_dim, src_addr)
            if full_vec is None:
                return
            heads = full_vec.reshape(num_heads, hd)
            zero = np.zeros(hd, dtype=np.float16)
            for pllu in self.pllus:
                q_head = q_head_for_pllu(pllu.pllu_id, num_heads)
                head_vec = heads[q_head] if q_head is not None else zero
                self._write_attention_head_buffer(
                    pllu, q_head_buf_offset(hd), head_vec)
            return

        full_dim = num_kv_heads * hd
        full_vec = self._gather_l1_vector(full_dim, src_addr)
        if full_vec is None:
            return
        heads = full_vec.reshape(num_kv_heads, hd)
        offset = k_head_buf_offset(hd) if kind == "k" else v_head_buf_offset(hd)
        for pllu in self.pllus:
            kv_head = kv_head_for_pllu(pllu.pllu_id, num_heads, num_kv_heads)
            self._write_attention_head_buffer(pllu, offset, heads[kv_head])

    def _concat_attention_outputs(self) -> None:
        """把活跃 PLLU 的 head 输出拼回 hidden 向量，写到 L2 input_base。"""
        cfg = self._attention_phase_cfg
        if cfg is None:
            return
        num_heads = cfg["num_heads"]
        hd = cfg["head_dim"]
        src_addr = cfg["src_addr"]
        head_bytes_raw = hd * 2
        heads = []
        for pllu_id in range(min(num_heads, len(self.pllus))):
            shard = np.frombuffer(
                self.pllus[pllu_id].l1.read_block(src_addr, head_bytes_raw),
                dtype=np.float16,
            ).copy()
            heads.append(shard[:hd])
        if not heads:
            return
        full_vec = np.concatenate(heads).astype(np.float16)
        self.l2.write_block(cfg["input_l2_base"], full_vec.tobytes())

    def _dram_read(self, addr: int, size: int) -> bytes:
        addr = addr % len(self.dram)
        return bytes(self.dram[addr:addr + size])

    def _dram_write(self, addr: int, data) -> None:
        addr = addr % len(self.dram)
        if isinstance(data, np.ndarray):
            data = data.tobytes()
        self.dram[addr:addr + len(data)] = data

    def dram_write_block(self, addr: int, data) -> None:
        """Host/RISC-V 写入 DRAM"""
        if isinstance(data, np.ndarray):
            data = data.tobytes()
        self.dram[addr:addr + len(data)] = data

    def dram_read_block(self, addr: int, size: int) -> bytes:
        """Host/RISC-V 从 DRAM 读取"""
        return bytes(self.dram[addr:addr + size])

    def load_program(self, program: list) -> None:
        """加载微程序到所有 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.load_program(program)

    def set_dma_bases(self, weight: int = 0, kv: int = 0, act: int = 0) -> None:
        """配置所有 PLLU 的 DMA 基地址"""
        for pllu in self.pllus:
            pllu.dma.set_base(0, weight)
            pllu.dma.set_base(1, kv)
            pllu.dma.set_base(2, act)

    def write_pllu_ids(self) -> None:
        """写 R1=pllu_id 到各 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.regs[1] = pllu.pllu_id

    def write_position(self, pos: int) -> None:
        """写 R2=current_position 到所有 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.regs[2] = pos

    def run(self, max_cycles: int = 1_000_000) -> int:
        """顶层 tick 驱动循环, 返回执行周期数"""
        # 本地化热路径变量, 减少属性查找开销
        pllus = self.pllus
        mesh_tick = self.mesh.tick
        barrier = self.barrier
        barrier_tick = barrier.tick
        barrier_is_released = barrier.is_released
        barrier_reset = barrier.reset
        input_refresh_dims = self._input_refresh_vector_dims
        input_refresh_extra = getattr(self, "_input_refresh_extra_markers", {})

        for cycle in range(max_cycles):
            all_halted = True
            # 合并: step + step_debug 为一个循环
            for pllu in pllus:
                if pllu.sequencer.step():
                    all_halted = False
                pllu.step_debug()
            mesh_tick()
            barrier_tick()
            # 合并: check_wakeup + sync_error_status (须在 barrier.tick 之后)
            for pllu in pllus:
                pllu.check_wakeup()
                pllu.sync_error_status()
            # barrier 自动 reset (含超时保护)
            if barrier_is_released():
                if self._barrier_release_cycle is None:
                    self._barrier_release_cycle = cycle
                    imm = barrier.last_imm
                    if imm == ATTN_Q_HEAD_REMAP_MARKER:
                        self._remap_attention_projection("q")
                    elif imm == ATTN_K_HEAD_REMAP_MARKER:
                        self._remap_attention_projection("k")
                    elif imm == ATTN_V_HEAD_REMAP_MARKER:
                        self._remap_attention_projection("v")
                    elif imm == ATTN_OUTPUT_CONCAT_MARKER:
                        self._concat_attention_outputs()
                    elif imm in input_refresh_extra:
                        full_dim, l2_offset = input_refresh_extra[imm]
                        self._refresh_input_broadcast(full_dim, l2_offset)
                    elif imm in input_refresh_dims:
                        self._refresh_input_broadcast(imm)
                all_resumed = True
                for p in pllus:
                    if p.sequencer.stalled and p.sequencer.stall_reason == "barrier":
                        all_resumed = False
                        break
                if all_resumed:
                    barrier_reset()
                    self._barrier_release_cycle = None
                elif (cycle - self._barrier_release_cycle) > 1000:
                    warnings.warn(
                        "Barrier timeout: >1000 cycles since release, "
                        "not all PLLUs resumed. Forcing reset.",
                        RuntimeWarning,
                        stacklevel=2,
                    )
                    barrier_reset()
                    self._barrier_release_cycle = None
            if all_halted:
                return cycle + 1
        return max_cycles
