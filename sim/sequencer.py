"""PLLU-T1 Sequencer仿真: PC, 寄存器文件, 指令执行, 硬件循环

hardware_spec.md §4.2:
- 默认 256条×32-bit指令RAM, 2级流水线(Fetch|Decode+Execute)
- 16×16-bit寄存器文件, R0=零寄存器, R13-R15=循环计数器
- 3级硬件循环嵌套

功能仿真器不需要模拟流水线时序, 按指令逐条执行即可。
计算单元(MAC/VEC/LUT/Reduce)和DMA/消息/Barrier由外部注入回调。
"""
import numpy as np
from sim.isa import Opcode, Instruction, decode, sign_extend_14


class Sequencer:
    """PLLU Sequencer 功能仿真

    外部交互通过回调字典 callbacks:
      "mac_start": (weight_addr, input_addr, k_count) -> None
      "mac_config": (imm) -> None
      "mac_set_scale": (addr) -> None
      "vec_op": (out_addr, a_addr, b_addr, opcode, lane_mask) -> None
      "lut_exec": (out_addr, in_addr, count) -> None
      "reduce_op": (dst_reg, src_addr, op, length) -> result_tuple
      "pq_push": (src_addr, index) -> None
      "pq_pop": () -> (value, index)
      "pq_reset": (k) -> None
      "set_route": (config) -> None
      "set_lut": (addr, count) -> None
      "config_msg": (config, entry) -> None
      "dma_req": (dram_addr_info, l1_addr, length, base_sel, direction) -> None
      "dma_req_2d": (dst_val, src1_addr, src2_addr, imm) -> None
      "dma_wait": () -> None
      "swap_buffer": () -> None
      "send_msg": (src1_addr, length, target, msg_type) -> bool  # True成功, False=TX满
      "wait_msg": (msg_type) -> None
      "barrier": (imm) -> None
      "set_prec": (imm) -> None  # 设置全局精度
      "load_l1_v": (addr) -> int  # 128-bit向量读取
      "l1_read_word": (addr) -> int  # 16-bit word读取
      "l1_write_word": (addr, value) -> None  # 16-bit word写入
      "wait_done": (mask) -> None  # 等待计算完成
      "l2_load_v": (l1_addr, l2_addr) -> None  # L2→L1 128-bit传输
      "l2_store_v": (l1_addr, l2_addr) -> None  # L1→L2 128-bit传输
      "overlay_load": (l2_addr, length) -> list[int]  # L2→IRAM 代码段加载
    """

    _ASIC_IRAM_LIMIT = 4096  # ASIC 硬件 IRAM 容量上限
    IRAM_SIZE = 4096          # 功能仿真可按需扩容
    NUM_REGS = 16
    LOOP_REGS = (13, 14, 15)  # R13=LC0, R14=LC1, R15=LC2
    RAS_DEPTH = 4

    def __init__(self, callbacks: dict = None):
        self.iram = [0] * self.IRAM_SIZE
        self.regs = [0] * self.NUM_REGS
        self.pc = 0
        self.halted = False
        self.callbacks = callbacks or {}

        # 缓存高频回调引用, 避免每次 dict.get() 查找
        self._cb_l1_read = self.callbacks.get("l1_read_word")
        self._cb_l1_write = self.callbacks.get("l1_write_word")

        # 硬件循环: 3级嵌套, 每级记录(loop_start_pc, counter_reg_index)
        self._loop_stack: list[tuple[int, int]] = []

        # 返回地址栈 (CALL/RET)
        self.ras: list[int] = []

        # 栈指针 (PUSH/POP, word 地址, 默认 L1 0x7D00/2 = 0x3E80)
        self.sp = 0x3E80

        # Overlay 段表 (RISC-V 初始化时配置，跨 token 保留)
        self.overlay_table = [{"l2_addr": 0, "length": 0} for _ in range(8)]

        # 执行统计
        self.cycle_count = 0

        # Stall状态
        self.stalled = False
        self.stall_reason = None  # "wait_msg" | "barrier" | "send_busy"
        self.error_illegal_inst = False

        # 构建 opcode dispatch table
        self._build_dispatch_table()

    def load_program(self, words: list[int], base: int = 0):
        """加载微程序到IRAM。

        当 IRAM_SIZE == _ASIC_IRAM_LIMIT (默认 256) 时，允许按需扩容以支持
        功能仿真中的长程序，同时发出警告。子类若设更小 IRAM_SIZE（如 FPGA 128），
        超出时直接 IndexError。
        """
        required_size = base + len(words)
        if required_size > self.IRAM_SIZE:
            if self.IRAM_SIZE < self._ASIC_IRAM_LIMIT:
                raise IndexError(
                    f"程序 {required_size} 条超出 IRAM 容量 {self.IRAM_SIZE}")
            import warnings
            warnings.warn(
                f"IRAM 扩容: {required_size} 条超出硬件上限 {self._ASIC_IRAM_LIMIT} 条，"
                f"仅功能仿真可用",
                stacklevel=2,
            )
            # 扩容到 2 的幂，确保 CALL 的 `imm & (IRAM_SIZE-1)` 掩码正确
            new_size = 1
            while new_size < required_size:
                new_size <<= 1
            self.iram.extend([0] * (new_size - self.IRAM_SIZE))
            self.IRAM_SIZE = new_size
        for i, w in enumerate(words):
            self.iram[base + i] = w

    def reset(self):
        self.regs = [0] * self.NUM_REGS
        self.pc = 0
        self.halted = False
        self._loop_stack.clear()
        self.ras.clear()
        self.sp = 0x3E80
        self.cycle_count = 0
        self.stalled = False
        self.stall_reason = None
        self.error_illegal_inst = False

    def resume(self):
        """外部唤醒: 清除stall状态"""
        self.stalled = False
        self.stall_reason = None

    def _read_reg(self, idx: int) -> int:
        if idx == 0:
            return 0  # R0 = 零寄存器
        return self.regs[idx]

    def _read_reg_u16(self, idx: int) -> int:
        """按无符号 16-bit 解释寄存器值。

        地址/偏移类寄存器（DMA/L2/L1 向量地址）在参数表中常用 16-bit 无符号值，
        不能直接用 `_read_reg()` 的有符号解释，否则高位偏移（如 KV head7）
        会变成负数。
        """
        return self._read_reg(idx) & 0xFFFF

    def _write_reg(self, idx: int, val):
        if idx == 0:
            return  # R0 写忽略
        # float16 → 位模式 (PQ_POP 返回 np.float16)
        if isinstance(val, (np.floating, float)):
            val = int(np.float16(val).view(np.uint16))
        # 截断为16-bit有符号 (纯Python整数运算, 避免numpy分配开销)
        val = val & 0xFFFF
        if val >= 0x8000:
            val -= 0x10000
        self.regs[idx] = val

    def step(self) -> bool:
        """执行一条指令, 返回True表示还在运行"""
        self.pc %= self.IRAM_SIZE
        if self.halted or self.pc >= self.IRAM_SIZE:
            return False
        if self.stalled:
            self.cycle_count += 1
            return True  # 还在运行, 但不执行

        word = self.iram[self.pc]
        inst = decode(word)
        self.pc += 1
        self.cycle_count += 1

        self._execute(inst)
        return not self.halted

    def run(self, max_cycles: int = 100000) -> int:
        """持续执行直到HALT或超限, 返回执行周期数"""
        while self.cycle_count < max_cycles:
            if not self.step():
                break
        return self.cycle_count

    def _build_dispatch_table(self):
        """构建 opcode → handler 分发表, 替代 if-elif 链"""
        self._dispatch = {
            # 数据移动
            Opcode.NOP: self._exec_nop,
            Opcode.LOAD_IMM: self._exec_load_imm,
            Opcode.LOAD_L1: self._exec_load_l1,
            Opcode.STORE_L1: self._exec_store_l1,
            Opcode.LOAD_L1_R: self._exec_load_l1_r,
            Opcode.STORE_L1_R: self._exec_store_l1_r,
            Opcode.LOAD_IMM16: self._exec_load_imm16,
            Opcode.LOAD_L1_V: self._exec_load_l1_v,
            Opcode.MOVE: self._exec_move,
            Opcode.L2_LOAD_V: self._exec_l2_load_v,
            Opcode.L2_STORE_V: self._exec_l2_store_v,
            # 计算触发
            Opcode.MAC_START: self._exec_mac_start,
            Opcode.MAC_CONFIG: self._exec_mac_config,
            Opcode.VEC_OP: self._exec_vec_op,
            Opcode.LUT_EXEC: self._exec_lut_exec,
            Opcode.REDUCE_OP: self._exec_reduce_op,
            Opcode.PQ_PUSH: self._exec_pq_push,
            Opcode.PQ_POP: self._exec_pq_pop,
            Opcode.PQ_RESET: self._exec_pq_reset,
            # 配置
            Opcode.SET_ROUTE: self._exec_set_route,
            Opcode.SET_LUT: self._exec_set_lut,
            Opcode.SET_PREC: self._exec_set_prec,
            Opcode.CONFIG_MSG: self._exec_config_msg,
            Opcode.MAC_SET_SCALE: self._exec_mac_set_scale,
            # DMA
            Opcode.DMA_REQ: self._exec_dma_req,
            Opcode.DMA_REQ_2D: self._exec_dma_req_2d,
            Opcode.SWAP_BUFFER: self._exec_swap_buffer,
            Opcode.DMA_WAIT: self._exec_dma_wait,
            # 同步
            Opcode.WAIT_DONE: self._exec_wait_done,
            Opcode.WAIT_MSG: self._exec_wait_msg,
            Opcode.BARRIER: self._exec_barrier,
            Opcode.SEND_MSG: self._exec_send_msg,
            # 控制流
            Opcode.LOOP_START: self._exec_loop_start,
            Opcode.LOOP_END: self._exec_loop_end,
            Opcode.BRANCH_IF: self._exec_branch_if,
            Opcode.BRANCH: self._exec_branch,
            Opcode.HALT: self._exec_halt,
            # 子程序
            Opcode.CALL: self._exec_call,
            Opcode.RET: self._exec_ret,
            Opcode.PUSH: self._exec_push,
            Opcode.POP: self._exec_pop,
            # Overlay
            Opcode.OVERLAY_LOAD: self._exec_overlay_load,
            # 寄存器算术
            Opcode.ADD_R: self._exec_add_r,
            Opcode.SUB_R: self._exec_sub_r,
            Opcode.MUL_R: self._exec_mul_r,
            Opcode.SHL_R: self._exec_shl_r,
            Opcode.SHR_R: self._exec_shr_r,
            Opcode.AND_R: self._exec_and_r,
            Opcode.OR_R: self._exec_or_r,
            Opcode.CMP_R: self._exec_cmp_r,
        }

    def _execute(self, inst: Instruction):
        handler = self._dispatch.get(inst.opcode)
        if handler is not None:
            handler(inst)
        else:
            self.error_illegal_inst = True
            self.halted = True

    # --- 数据移动 handlers ---

    def _exec_nop(self, inst):
        pass

    def _exec_load_imm(self, inst):
        self._write_reg(inst.dst, sign_extend_14(inst.imm))

    def _exec_load_l1(self, inst):
        cb = self._cb_l1_read
        if cb:
            addr = (self._read_reg(inst.src1) + inst.imm) * 2
            self._write_reg(inst.dst, cb(addr))

    def _exec_store_l1(self, inst):
        cb = self._cb_l1_write
        if cb:
            addr = (self._read_reg(inst.src1) + inst.imm) * 2
            cb(addr, self._read_reg(inst.src2))

    def _exec_load_l1_r(self, inst):
        cb = self._cb_l1_read
        if cb:
            word_addr = self._read_reg(inst.src1) + self._read_reg(inst.src2)
            self._write_reg(inst.dst, cb(word_addr * 2))

    def _exec_store_l1_r(self, inst):
        cb = self._cb_l1_write
        if cb:
            word_addr = self._read_reg(inst.src1) + self._read_reg(inst.src2)
            cb(word_addr * 2, self._read_reg(inst.dst))

    def _exec_load_imm16(self, inst):
        self._write_reg(inst.dst, inst.imm16 & 0xFFFF)

    def _exec_load_l1_v(self, inst):
        cb = self.callbacks.get("load_l1_v")
        if cb:
            addr = self._read_reg_u16(inst.src1) * 16
            self._write_reg(inst.dst, cb(addr))

    def _exec_move(self, inst):
        self._write_reg(inst.dst, self._read_reg(inst.src1))

    def _exec_l2_load_v(self, inst):
        cb = self.callbacks.get("l2_load_v")
        if cb:
            l1_addr = self._read_reg_u16(inst.dst) * 16
            l2_addr = ((self._read_reg_u16(inst.src1) + sign_extend_14(inst.imm)) & 0xFFFF) * 16
            cb(l1_addr, l2_addr)
        self.stalled = True
        self.stall_reason = "l2_load_v"

    def _exec_l2_store_v(self, inst):
        cb = self.callbacks.get("l2_store_v")
        if cb:
            l1_addr = self._read_reg_u16(inst.src2) * 16
            l2_addr = ((self._read_reg_u16(inst.src1) + sign_extend_14(inst.imm)) & 0xFFFF) * 16
            cb(l1_addr, l2_addr)
        self.stalled = True
        self.stall_reason = "l2_store_v"

    # --- 计算触发 handlers ---

    def _exec_mac_start(self, inst):
        cb = self.callbacks.get("mac_start")
        if cb:
            cb(self._read_reg_u16(inst.src1) * 16,
               self._read_reg_u16(inst.src2) * 16,
               inst.imm)

    def _exec_mac_config(self, inst):
        cb = self.callbacks.get("mac_config")
        if cb:
            cb(inst.imm)

    def _exec_vec_op(self, inst):
        cb = self.callbacks.get("vec_op")
        if cb:
            imm = inst.imm
            opcode = imm & 0xF
            lane_mask = (imm >> 4) & 0xFF
            input_fp32 = bool((imm >> 12) & 0x1)
            output_fp32 = bool((imm >> 13) & 0x1)
            cb(self._read_reg_u16(inst.dst) * 16,
               self._read_reg_u16(inst.src1) * 16,
               self._read_reg_u16(inst.src2) * 16,
               opcode, lane_mask,
               input_fp32, output_fp32)

    def _exec_lut_exec(self, inst):
        cb = self.callbacks.get("lut_exec")
        if cb:
            imm = inst.imm
            count = imm & 0xFF
            input_fp32 = bool((imm >> 8) & 0x1)
            output_fp32 = bool((imm >> 9) & 0x1)
            cb(self._read_reg_u16(inst.dst) * 16,
               self._read_reg_u16(inst.src1) * 16,
               count, input_fp32, output_fp32)

    def _exec_reduce_op(self, inst):
        cb = self.callbacks.get("reduce_op")
        if cb:
            imm = inst.imm
            reduce_op = imm & 0x7
            length = (imm >> 3) & 0xF
            fp32_accum = bool((imm >> 7) & 0x1)
            input_fp32 = bool((imm >> 8) & 0x1)
            output_fp32_to_l1 = bool((imm >> 9) & 0x1)
            try:
                result = cb(inst.dst, self._read_reg_u16(inst.src1) * 16,
                            reduce_op, length, fp32_accum,
                            input_fp32=input_fp32,
                            output_fp32=output_fp32_to_l1)
            except TypeError as e:
                # 兼容旧测试/回调签名: reduce_cb(dst, src, op, len, fp32_accum)
                if "unexpected keyword argument" not in str(e):
                    raise
                result = cb(inst.dst, self._read_reg_u16(inst.src1) * 16,
                            reduce_op, length, fp32_accum)
            if result is not None:
                if isinstance(result[0], np.ndarray):
                    prefix_cb = self.callbacks.get("reduce_prefix_write")
                    if prefix_cb:
                        prefix_cb(self._read_reg_u16(inst.src1) * 16, result[0])
                else:
                    self._write_reg(inst.dst, result[0])
                    if len(result) > 1 and inst.dst + 1 < self.NUM_REGS:
                        self._write_reg(inst.dst + 1, result[1])

    def _exec_pq_push(self, inst):
        cb = self.callbacks.get("pq_push")
        if cb:
            cb(self._read_reg_u16(inst.src1) * 16, self._read_reg(inst.src1))

    def _exec_pq_pop(self, inst):
        cb = self.callbacks.get("pq_pop")
        if cb:
            value, index = cb()
            self._write_reg(inst.dst, value)
            if inst.dst + 1 < self.NUM_REGS:
                self._write_reg(inst.dst + 1, index)

    def _exec_pq_reset(self, inst):
        cb = self.callbacks.get("pq_reset")
        if cb:
            cb((inst.imm & 0x7) + 1)

    # --- 配置 handlers ---

    def _exec_set_route(self, inst):
        cb = self.callbacks.get("set_route")
        if cb:
            cb(self._read_reg(inst.src1) & 0xFF)

    def _exec_set_lut(self, inst):
        cb = self.callbacks.get("set_lut")
        if cb:
            cb(self._read_reg_u16(inst.src1) * 16, inst.imm)

    def _exec_set_prec(self, inst):
        cb = self.callbacks.get("set_prec")
        if cb:
            cb(inst.imm & 0x3)

    def _exec_config_msg(self, inst):
        cb = self.callbacks.get("config_msg")
        if cb:
            cb(self._read_reg(inst.src1), inst.imm & 0x7)

    def _exec_mac_set_scale(self, inst):
        cb = self.callbacks.get("mac_set_scale")
        if cb:
            cb(self._read_reg_u16(inst.src1) * 16)

    # --- DMA handlers ---

    def _exec_dma_req(self, inst):
        cb = self.callbacks.get("dma_req")
        if cb:
            imm = inst.imm
            base_sel = (imm >> 10) & 0x3
            direction = (imm >> 12) & 0x3
            length = (imm & 0x3FF) * 16
            cb(self._read_reg_u16(inst.src1) * 16,
               self._read_reg_u16(inst.src2) * 16,
               length, base_sel, direction)

    def _exec_dma_req_2d(self, inst):
        cb = self.callbacks.get("dma_req_2d")
        if cb:
            cb(self._read_reg(inst.dst), self._read_reg(inst.src1),
               self._read_reg(inst.src2), inst.imm)

    def _exec_swap_buffer(self, inst):
        cb = self.callbacks.get("swap_buffer")
        if cb:
            cb()

    def _exec_dma_wait(self, inst):
        cb = self.callbacks.get("dma_wait")
        if cb:
            cb()

    # --- 同步 handlers ---

    def _exec_wait_done(self, inst):
        cb = self.callbacks.get("wait_done")
        if cb:
            cb(inst.imm & 0xF)

    def _exec_wait_msg(self, inst):
        cb = self.callbacks.get("wait_msg")
        if cb:
            cb(inst.imm & 0x7)
        self.stalled = True
        self.stall_reason = "wait_msg"

    def _exec_barrier(self, inst):
        cb = self.callbacks.get("barrier")
        if cb:
            cb(inst.imm)
        self.stalled = True
        self.stall_reason = "barrier"

    def _exec_send_msg(self, inst):
        cb = self.callbacks.get("send_msg")
        if cb:
            imm = inst.imm
            target = imm & 0x3F
            msg_type = (imm >> 6) & 0x7
            result = cb(self._read_reg(inst.src1) * 16, self._read_reg(inst.src2) * 16,
                        target, msg_type)
            if result is False:
                self.stalled = True
                self.stall_reason = "send_busy"
                self.pc -= 1

    # --- 控制流 handlers ---

    def _exec_loop_start(self, inst):
        used = {reg_idx for _, reg_idx in self._loop_stack}
        lc_reg = None
        for r in self.LOOP_REGS:
            if r not in used:
                lc_reg = r
                break
        if lc_reg is None:
            raise RuntimeError("循环嵌套超过3级")
        self._write_reg(lc_reg, inst.imm)
        self._loop_stack.append((self.pc, lc_reg))

    def _exec_loop_end(self, inst):
        if not self._loop_stack:
            raise RuntimeError("LOOP_END没有匹配的LOOP_START")
        loop_pc, lc_reg = self._loop_stack[-1]
        count = self._read_reg(lc_reg) - 1
        if count > 0:
            self._write_reg(lc_reg, count)
            self.pc = loop_pc
        else:
            self._write_reg(lc_reg, 0)
            self._loop_stack.pop()

    def _exec_branch_if(self, inst):
        if self._read_reg(inst.src1) != 0:
            self.pc += sign_extend_14(inst.imm) - 1

    def _exec_branch(self, inst):
        self.pc += sign_extend_14(inst.imm) - 1

    def _exec_halt(self, inst):
        self.halted = True

    # --- 子程序 handlers ---

    def _exec_call(self, inst):
        if len(self.ras) >= self.RAS_DEPTH:
            self.error_illegal_inst = True
            self.halted = True
        else:
            self.ras.append(self.pc)
            self.pc = inst.imm & (self.IRAM_SIZE - 1)

    def _exec_ret(self, inst):
        if not self.ras:
            self.error_illegal_inst = True
            self.halted = True
        else:
            self.pc = self.ras.pop()

    def _exec_push(self, inst):
        cb = self._cb_l1_write
        if cb:
            cb(self.sp * 2, self._read_reg(inst.dst))
        self.sp += 1

    def _exec_pop(self, inst):
        self.sp -= 1
        cb = self._cb_l1_read
        if cb:
            self._write_reg(inst.dst, cb(self.sp * 2))

    # --- Overlay handler ---

    def _exec_overlay_load(self, inst):
        overlay_id = inst.imm & 0x7
        if overlay_id >= 8:
            self.error_illegal_inst = True
            self.halted = True
        else:
            entry = self.overlay_table[overlay_id]
            if entry["length"] == 0:
                self.error_illegal_inst = True
                self.halted = True
            else:
                cb = self.callbacks.get("overlay_load")
                if cb:
                    words = cb(entry["l2_addr"], entry["length"])
                    for i, w in enumerate(words):
                        self.iram[i] = w
                    self.pc = 0
                else:
                    self.error_illegal_inst = True
                    self.halted = True

    # --- 寄存器算术 handlers ---

    def _exec_add_r(self, inst):
        self._write_reg(inst.dst, self._read_reg(inst.src1) + self._read_reg(inst.src2))

    def _exec_sub_r(self, inst):
        self._write_reg(inst.dst, self._read_reg(inst.src1) - self._read_reg(inst.src2))

    def _exec_mul_r(self, inst):
        self._write_reg(inst.dst, self._read_reg(inst.src1) * self._read_reg(inst.src2))

    def _exec_shl_r(self, inst):
        self._write_reg(inst.dst, self._read_reg(inst.src1) << (inst.imm & 0xF))

    def _exec_shr_r(self, inst):
        val = self._read_reg(inst.src1) & 0xFFFF
        self._write_reg(inst.dst, val >> (inst.imm & 0xF))

    def _exec_and_r(self, inst):
        self._write_reg(inst.dst, self._read_reg(inst.src1) & self._read_reg(inst.src2))

    def _exec_or_r(self, inst):
        self._write_reg(inst.dst, self._read_reg(inst.src1) | self._read_reg(inst.src2))

    def _exec_cmp_r(self, inst):
        mode = inst.imm & 0x3
        a, b = self._read_reg(inst.src1), self._read_reg(inst.src2)
        if mode == 0:
            self._write_reg(inst.dst, 1 if a < b else 0)
        elif mode == 1:
            self._write_reg(inst.dst, 1 if a == b else 0)
        elif mode == 2:
            self._write_reg(inst.dst, max(a, b))
        elif mode == 3:
            self._write_reg(inst.dst, min(a, b))
