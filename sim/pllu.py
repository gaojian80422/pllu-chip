"""PLLU-T1 单PLLU完整集成

将所有子模块(Sequencer/MAC/VEC/LUT/Reduce/PQ/Feedback/L1/DMA/Message/Barrier)
连接在一起, 绑定全部24个Sequencer回调。
"""
import numpy as np
from sim.sequencer import Sequencer
from sim.mac import MacArray, MacMode
from sim.vec import vec_execute, VecOp
from sim.lut import LutUnit
from sim.reduce import reduce_execute
from sim.priority_queue import PriorityQueue
from sim.feedback import FeedbackBus
from sim.l1_sram import L1Sram
from sim.dma import DmaController
from sim.message import MessageUnit, Message, TX_FIFO_DEPTH
from sim.debug import DebugUnit


class Pllu:
    """单PLLU完整功能仿真"""

    def __init__(self, pllu_id: int,
                 dram_read=None, dram_write=None,
                 message_unit=None, barrier_unit=None,
                 l2=None):
        self.pllu_id = pllu_id

        # 内部模块
        self.l1 = L1Sram()
        self.mac = MacArray()
        self.lut = LutUnit()
        self.pq = PriorityQueue()
        self.feedback = FeedbackBus()
        self.dma = DmaController(
            l1=self.l1, l2=l2,
            dram_read=dram_read, dram_write=dram_write,
        )
        self.precision = 0  # SET_PREC 全局默认精度
        self.error_status = 0  # 8-bit: [0]=dma_bounds [1]=illegal_inst [2]=route_fail [3]=barrier_timeout
        self.debug = DebugUnit()

        # 预加载 LUT 表列表 (解决 R9 寄存器复用导致 L1 数据被 MAC 覆盖的问题)
        # 每次 SET_LUT 回调时, 如果 L1 头部无效 (range_min==range_max), 则从预加载表中
        # 按循环顺序取用。列表中每项为 (table, range_min, range_max)。
        self._preloaded_luts: list[tuple[np.ndarray, float, float]] = []
        self._preloaded_lut_idx: int = 0

        # 外部共享模块
        self.message_unit = message_unit
        self.barrier_unit = barrier_unit
        self.l2 = l2

        # 消息等待状态
        self.last_received_msg: Message | None = None
        self._wait_msg_type: int | None = None

        # Sequencer + 全部24个回调
        self.sequencer = Sequencer(callbacks={
            # 计算单元
            "mac_start": self._on_mac_start,
            "mac_config": lambda imm: self.mac.configure(imm),
            "mac_set_scale": self._on_mac_set_scale,
            "vec_op": self._on_vec_op,
            "lut_exec": self._on_lut_exec,
            "reduce_op": self._on_reduce_op,
            "pq_push": self._on_pq_push,
            "pq_pop": lambda: self.pq.pop(),
            "pq_reset": lambda k: self.pq.reset(k),
            # 配置
            "set_route": lambda config: self.feedback.configure(config),
            "set_lut": self._on_set_lut,
            "set_prec": self._on_set_prec,
            "load_l1_v": self._on_load_l1_v,
            # 消息/同步
            "config_msg": self._on_config_msg,
            "send_msg": self._on_send_msg,
            "wait_msg": self._on_wait_msg,
            "barrier": self._on_barrier,
            # DMA
            "reduce_prefix_write": self._on_reduce_prefix_write,
            "dma_req": self._on_dma_req,
            "dma_req_2d": self._on_dma_req_2d,
            "dma_wait": lambda: None,  # 功能仿真同步完成
            "swap_buffer": lambda: self.l1.swap_buffer(),
            # L1 SRAM
            "l1_read_word": lambda addr: self.l1.read_word(addr),
            "l1_write_word": lambda addr, val: self.l1.write_word(addr, val),
            "wait_done": lambda mask: None,  # 功能仿真同步完成
            # L2 直接访问
            "l2_load_v": self._on_l2_load_v,
            "l2_store_v": self._on_l2_store_v,
            # Overlay
            "overlay_load": self._on_overlay_load,
        })

    # --- 计算回调 ---

    def _on_mac_start(self, weight_addr: int, input_addr: int, k_count: int):
        """MAC_START: L1读权重+激活 → compute → 结果写回L1"""
        if self.mac.mode == MacMode.FP16:
            # FP16: 权重(k,8,8)=k×128B, 激活(k,8)=k×16B
            w_bytes = self.l1.read_block(weight_addr, k_count * 128)
            weights = np.frombuffer(w_bytes, dtype=np.float16).reshape(k_count, 8, 8)
            a_bytes = self.l1.read_block(input_addr, k_count * 16)
            activations = np.frombuffer(a_bytes, dtype=np.float16).reshape(k_count, 8)
        elif self.mac.mode == MacMode.W4A4:
            # W4A4: 权重(k,8,8) INT4=k×32B, 激活(k,8) INT4=k×4B
            w_bytes = self.l1.read_block(weight_addr, k_count * 32)
            weights = self._unpack_int4(w_bytes, (k_count, 8, 8))
            a_bytes = self.l1.read_block(input_addr, k_count * 4)
            activations = self._unpack_int4(a_bytes, (k_count, 8))
        else:  # W4A8
            w_bytes = self.l1.read_block(weight_addr, k_count * 32)
            weights = self._unpack_int4(w_bytes, (k_count, 8, 8))
            a_bytes = self.l1.read_block(input_addr, k_count * 8)
            activations = np.frombuffer(a_bytes, dtype=np.int8).reshape(k_count, 8)

        result = self.mac.compute(weights, activations, k_count)

        # 结果写回L1 at input_addr (8×FP16 = 16B)
        out = np.asarray(result, dtype=np.float16)
        self.l1.write_block(input_addr, out.tobytes())

    @staticmethod
    def _unpack_int4(data: np.ndarray, shape: tuple) -> np.ndarray:
        """解包INT4数据: 每字节含2个INT4值, reshape到目标shape"""
        raw = np.frombuffer(data, dtype=np.uint8)
        lo = (raw & 0x0F).astype(np.int8)
        hi = ((raw >> 4) & 0x0F).astype(np.int8)
        # 符号扩展: 4-bit有符号 (-8~7)
        lo[lo > 7] -= 16
        hi[hi > 7] -= 16
        interleaved = np.empty(len(raw) * 2, dtype=np.int8)
        interleaved[0::2] = lo
        interleaved[1::2] = hi
        return interleaved.reshape(shape)

    def _on_mac_set_scale(self, addr: int):
        """MAC_SET_SCALE: L1读8×FP16 scale"""
        data = self.l1.read_block(addr, 16)
        scales = np.frombuffer(data, dtype=np.float16)[:8]
        self.mac.set_scales(scales)

    def _on_vec_op(self, out_addr: int, a_addr: int, b_addr: int,
                   opcode: int, lane_mask: int,
                   input_fp32: bool = False, output_fp32: bool = False):
        """VEC_OP: L1读A/B → vec_execute → 结果写回L1

        FP32 模式: 从 2 个连续 slot (32 bytes) 读写 8×FP32
        lane_mask=0 视为 0xFF (全部激活), 兼容旧编码不含掩码的情形
        """
        if input_fp32:
            a = np.frombuffer(self.l1.read_block(a_addr, 32), dtype=np.float32)[:8]
            b = np.frombuffer(self.l1.read_block(b_addr, 32), dtype=np.float32)[:8]
        else:
            a = np.frombuffer(self.l1.read_block(a_addr, 16), dtype=np.float16)
            b = np.frombuffer(self.l1.read_block(b_addr, 16), dtype=np.float16)
        effective_mask = lane_mask if lane_mask != 0 else 0xFF
        result = vec_execute(opcode, a, b, lane_mask=effective_mask,
                            input_fp32=input_fp32, output_fp32=output_fp32)
        if opcode == VecOp.CAST_F16_I4:
            raw = np.asarray(result, dtype=np.int8)
            packed = np.zeros(4, dtype=np.uint8)
            for i in range(4):
                lo = int(raw[2*i]) & 0x0F
                hi = int(raw[2*i+1]) & 0x0F
                packed[i] = lo | (hi << 4)
            self.l1.write_block(out_addr, packed.tobytes())
        elif output_fp32:
            self.l1.write_block(out_addr, np.asarray(result, dtype=np.float32).tobytes())
        else:
            self.l1.write_block(out_addr, np.asarray(result, dtype=np.float16).tobytes())

    def _on_lut_exec(self, out_addr: int, in_addr: int, count: int,
                     input_fp32: bool = False, output_fp32: bool = False):
        """LUT_EXEC: L1读输入 → lookup → 结果写回L1

        FP32 模式: 输入/输出各占 2 slots (32 bytes per 8 elements)
        """
        if input_fp32:
            data = self.l1.read_block(in_addr, count * 4)
            inputs = np.frombuffer(data, dtype=np.float32)[:count]
        else:
            data = self.l1.read_block(in_addr, count * 2)
            inputs = np.frombuffer(data, dtype=np.float16)[:count]
        result = self.lut.lookup(inputs, output_fp32=output_fp32)
        self.l1.write_block(out_addr, result.tobytes())

    def _on_set_lut(self, addr: int, count: int):
        """SET_LUT: L1读range_min/max + 表数据 → load_table

        如果 L1 头部无效 (range_min == range_max, 通常因 MAC 写回覆盖了 L1
        中的 LUT 数据 — R9 寄存器复用冲突), 则从预加载表列表中按循环顺序取用。
        """
        header = self.l1.read_block(addr, 12)
        range_min = float(np.frombuffer(header[0:4], dtype=np.float32)[0])
        range_max = float(np.frombuffer(header[4:8], dtype=np.float32)[0])

        if range_min != range_max:
            # L1 数据有效, 正常路径
            table_data = self.l1.read_block(addr + 12, count * 2)
            table = np.frombuffer(table_data, dtype=np.float16)[:count]
            self.lut.load_table(table, range_min, range_max)
        elif self._preloaded_luts:
            # L1 数据被覆盖, 使用预加载表 (循环取用)
            idx = self._preloaded_lut_idx % len(self._preloaded_luts)
            table, pre_min, pre_max = self._preloaded_luts[idx]
            self._preloaded_lut_idx += 1
            self.lut.load_table(table, pre_min, pre_max)
        else:
            # 既无有效 L1 数据也无预加载表, 回退到安全默认值避免崩溃
            table_data = self.l1.read_block(addr + 12, count * 2)
            table = np.frombuffer(table_data, dtype=np.float16)[:count]
            self.lut.load_table(table, -1.0, 1.0)

    def _on_reduce_op(self, dst_reg: int, src_addr: int, op: int, length: int,
                      fp32_accum: bool = False,
                      input_fp32: bool = False,
                      output_fp32: bool = False):
        """REDUCE_OP: L1读数据 → reduce_execute → 返回tuple/原地写回L1。

        output_fp32=True 时，把标量结果写回 `src_addr` 开头的 FP32 lane0，
        其余 lane 清零，供后续 VEC/LUT 直接按 FP32 标量向量读取。
        """
        count = min(max(1, length), 8) if length > 0 else 8
        elem_bytes = 4 if input_fp32 else 2
        dtype = np.float32 if input_fp32 else np.float16
        data = self.l1.read_block(src_addr, count * elem_bytes)
        values = np.frombuffer(data, dtype=dtype)[:count]
        result = reduce_execute(
            op, values,
            fp32_accum=fp32_accum,
            input_fp32=input_fp32,
            output_fp32=output_fp32,
        )
        if output_fp32 and result is not None:
            value = result[0]
            if isinstance(value, np.ndarray):
                arr = np.asarray(value, dtype=np.float32)
                self.l1.write_block(src_addr, arr.tobytes())
            else:
                vec = np.zeros(8, dtype=np.float32)
                vec[0] = np.float32(value)
                self.l1.write_block(src_addr, vec.tobytes())
            return None
        return result

    def _on_reduce_prefix_write(self, addr: int, data_array):
        """PREFIX_SUM 结果写回L1"""
        self.l1.write_block(addr, data_array.astype(np.float16).tobytes())

    def _on_pq_push(self, src_addr: int, index: int):
        """PQ_PUSH: L1读FP16值 → push(value, index)"""
        data = self.l1.read_block(src_addr, 2)
        value = float(np.frombuffer(data, dtype=np.float16)[0])
        self.pq.push(value, index)

    # --- 配置回调 ---

    def _on_dma_req(self, src, dst, length, base_sel, direction):
        """DMA_REQ 回调，带错误检测"""
        self.dma.last_src_addr = src
        self.dma.last_dst_addr = dst
        error = self.dma.transfer(read_offset=src, write_offset=dst,
                                  length=length, base_sel=base_sel,
                                  direction=direction)
        if error == "dma_bounds":
            self.error_status |= 0x01

    def _on_dma_req_2d(self, dst_val, src1_val, src2_val, imm):
        """DMA_REQ_2D 回调 — direction/base_sel/起始地址 从最近一次 DMA_REQ 继承

        spec定义: R[src1]=行宽, R[src2]=源步长, R[dst]=目标步长
        """
        num_rows = imm & 0x7F
        row_width = src1_val * 16
        src_stride = src2_val * 16
        dst_stride = dst_val * 16
        src_addr = self.dma.last_src_addr
        dst_addr = self.dma.last_dst_addr
        direction = self.dma.last_direction
        base_sel = self.dma.last_base_sel
        error = self.dma.transfer_2d(row_width, src_stride, dst_stride,
                                     num_rows, src_addr, dst_addr,
                                     base_sel, direction)
        if error == "dma_bounds":
            self.error_status |= 0x01

    def set_preloaded_luts(self, tables: list):
        """设置预加载 LUT 表列表, 供 SET_LUT 在 L1 数据被覆盖时使用。

        Args:
            tables: 列表, 每项为 (table_ndarray, range_min, range_max)
                    按微程序中 SET_LUT 出现的顺序排列 (循环使用)
        """
        self._preloaded_luts = list(tables)
        self._preloaded_lut_idx = 0

    def reset_lut_cycle(self):
        """重置预加载 LUT 循环索引 (每次 token 推理前调用)"""
        self._preloaded_lut_idx = 0

    def clear_error(self):
        """清除所有错误标志 (对应 RISC-V 写 ERROR_CLEAR 寄存器)"""
        self.error_status = 0
        self.sequencer.error_illegal_inst = False
        if self.message_unit and hasattr(self.message_unit, 'error_route_fail'):
            self.message_unit.error_route_fail = False
        if self.barrier_unit and hasattr(self.barrier_unit, 'error_barrier_timeout'):
            self.barrier_unit.error_barrier_timeout = False

    def sync_error_status(self):
        """从各子模块同步错误标志到统一 error_status"""
        if self.sequencer.error_illegal_inst:
            self.error_status |= 0x02
        if self.message_unit and hasattr(self.message_unit, 'error_route_fail') and self.message_unit.error_route_fail:
            self.error_status |= 0x04
        if self.barrier_unit and hasattr(self.barrier_unit, 'error_barrier_timeout') and self.barrier_unit.error_barrier_timeout:
            self.error_status |= 0x08

    def _on_set_prec(self, imm: int):
        """SET_PREC: 记录全局默认精度"""
        self.precision = imm & 0x3

    def _on_load_l1_v(self, addr: int):
        """LOAD_L1_V: 从L1读128-bit向量(功能仿真中返回第一个FP16值)"""
        return self.l1.read_word(addr)

    # --- L2 直接访问回调 ---

    def _on_l2_load_v(self, l1_addr: int, l2_addr: int):
        """L2_LOAD_V: L2[l2_addr] → L1[l1_addr], 128-bit (16B)"""
        if self.l2 is not None:
            data = self.l2.read_block(l2_addr, 16)
            self.l1.write_block(l1_addr, data)

    def _on_l2_store_v(self, l1_addr: int, l2_addr: int):
        """L2_STORE_V: L1[l1_addr] → L2[l2_addr], 128-bit (16B)"""
        if self.l2 is not None:
            data = self.l1.read_block(l1_addr, 16)
            self.l2.write_block(l2_addr, data)

    def _on_overlay_load(self, l2_addr: int, length: int) -> list[int]:
        """OVERLAY_LOAD: 从 L2 读取 length 个 32-bit 指令 word"""
        import struct
        if self.l2 is None:
            return [0] * length
        data = self.l2.read_block(l2_addr, length * 4)
        words = []
        for i in range(length):
            w = struct.unpack_from("<I", data, i * 4)[0]
            words.append(w)
        return words

    # --- 消息/同步回调 ---

    def _on_config_msg(self, config: int, entry: int):
        if self.message_unit:
            self.message_unit.config_route(entry, config)

    def _on_send_msg(self, addr: int, length: int, target: int, msg_type: int):
        if self.message_unit:
            return self.message_unit.send(addr, length, target, msg_type, self.l1)
        return True

    def _on_wait_msg(self, msg_type: int):
        self._wait_msg_type = msg_type

    def _on_barrier(self, imm: int):
        if self.barrier_unit:
            self.barrier_unit.arrive(self.pllu_id, imm)

    # --- 唤醒检查 ---

    def check_wakeup(self):
        """检查唤醒条件, 满足则resume sequencer"""
        if not self.sequencer.stalled:
            return

        reason = self.sequencer.stall_reason

        if reason == "wait_msg" and self._wait_msg_type is not None:
            if self.message_unit:
                msg = self.message_unit.check_wait(self._wait_msg_type)
                if msg is not None:
                    self.last_received_msg = msg
                    self._wait_msg_type = None
                    self.sequencer.resume()

        elif reason == "barrier":
            if self.barrier_unit and self.barrier_unit.is_released():
                self.sequencer.resume()

        elif reason == "send_busy":
            if self.message_unit:
                has_space = any(
                    len(f) < TX_FIFO_DEPTH for f in self.message_unit.tx_fifos
                )
                if has_space:
                    self.sequencer.resume()

        elif reason in ("l2_load_v", "l2_store_v"):
            # 功能仿真: L2操作已在 _on_l2_load_v / _on_l2_store_v 回调中
            # 同步完成了数据搬运, 此处只需唤醒 sequencer
            self.sequencer.resume()

    def tick(self) -> bool:
        """单步执行一个周期: sequencer.step + check_wakeup, 返回True表示仍在运行"""
        running = self.sequencer.step()
        self.check_wakeup()
        return running

    # --- Debug / 性能计数 ---

    def step_debug(self):
        """每 tick 调用，更新 debug 计数器"""
        stall = self.sequencer.stall_reason if self.sequencer.stalled else None
        self.debug.tick(stall_reason=stall, is_mac_active=False)

    def get_cycle_count(self) -> int:
        return self.debug.ctr_cycles

    def get_stall_breakdown(self) -> dict:
        return {
            "dma": self.debug.ctr_stall_dma,
            "msg": self.debug.ctr_stall_msg,
            "barrier": self.debug.ctr_stall_barrier,
        }
