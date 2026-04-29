"""PlluFullSimTop 64-PLLU 模型级 RTL 回归

目标:
  在 64-PLLU 全配置 RTL (PlluFullSimTop) 上跑通所有已验证模型，
  实现与 Python sim 的 hidden state + token 输出 + 多 token 自回归完全一致。

DUT: PlluFullSimTop — 完整 SoC (64 PLLU + L2 + DMA + SimDram + RISC-V + 外设)
DRAM: 内部 SimDram, cocotb 通过 Verilator 内部数组直接预加载权重。

运行:
  make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \\
       SIM_BUILD=sim_build_fullsim

  # 单模型:
  make ... TESTCASE=test_pythia_70m_single_token
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

import cocotb
import numpy as np
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, First, RisingEdge, Timer

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

# 共享 L2 sectored bank 地址译码 (与 RTL L2Sram.scala 匹配, 见模块 docstring)
_COCOTB_HELPER_DIR = str(Path(__file__).resolve().parent)
if _COCOTB_HELPER_DIR not in sys.path:
    sys.path.insert(0, _COCOTB_HELPER_DIR)
from l2_bank_addressing import (  # noqa: E402
    L2_N_BANKS,
    L2_WORDS_PER_BANK,
    decode_l2_word_addr,
    iter_l2_symbol_writes,
)

NUM_PLLUS = 64
VENV_PYTHON = ROOT / "compiler" / ".venv311" / "bin" / "python"

# ── 信号路径 (Step 56 验证通过) ──
# SimDram: dut.simDram_0.mem[word_idx]
# L1:      dut.socCore.plluCluster_1.pllus_{i}.l1Sram.mem[word_idx]
# IRAM:    dut.socCore.plluCluster_1.pllus_{i}.seq.iram[idx]
# halted:  dut.socCore.plluCluster_1.pllus_{i}.io_halted
# L2:      dut.socCore.l2Sram_1.mem[word_idx]  (需验证)


def _pllu(dut, i):
    return getattr(dut.socCore.plluCluster_1, f"pllus_{i}")


def _write_mem(mem, offset_words, data: bytes):
    """直接写入 Verilator 内部 Mem, 128-bit (16 字节) per word"""
    for i in range(0, len(data), 16):
        chunk = data[i:i + 16]
        if len(chunk) < 16:
            chunk = chunk + bytes(16 - len(chunk))
        mem[offset_words + i // 16].value = int.from_bytes(chunk, "little")


# L2Sram 用 byte-wide symbol 实现 (32 banks, 每 bank 16 symbols × 16384 words)
# 地址映射参见 l2_bank_addressing 模块 (sectored, 与 RTL L2Sram.scala 对齐)。


def _write_l2(dut, byte_offset: int, data: bytes):
    """写入 L2Sram 内部存储 (bank-aware, symbol-level, sectored)。跳过全零 128-bit words。"""
    l2 = dut.socCore.l2Sram_1
    # 缓存 bank mem 引用，避免重复 getattr
    bank_mems = {}
    for b in range(L2_N_BANKS):
        for s in range(16):
            bank_mems[(b, s)] = getattr(l2, f"banks_{b}_mem_symbol{s}")

    last_word_key = None
    written = 0
    for bank_idx, word_in_bank, sym, byte_val in iter_l2_symbol_writes(
        byte_offset, data, skip_zero_words=True,
    ):
        bank_mems[(bank_idx, sym)][word_in_bank].value = byte_val
        word_key = (bank_idx, word_in_bank)
        if word_key != last_word_key:
            written += 1
            last_word_key = word_key

    cocotb.log.info(f"  L2: wrote {written} non-zero 128-bit words")


def _read_mem(mem, offset_words, size_bytes: int) -> bytes:
    """直接读取 Verilator 内部 Mem"""
    raw = bytearray()
    nwords = (size_bytes + 15) // 16
    for w in range(offset_words, offset_words + nwords):
        raw.extend(int(mem[w].value).to_bytes(16, "little"))
    return bytes(raw[:size_bytes])


def _read_l1_compute(dut, pllu_id: int, logical_byte_addr: int, size_bytes: int) -> bytes:
    """从某 PLLU 的 L1 compute-side 读取逻辑地址数据 (应用 activeBuf XOR)。"""
    pllu = _pllu(dut, pllu_id)
    active_buf = int(pllu.l1Sram.activeBuf.value)
    # 逻辑 byte → 物理 byte：bit15 ^= active_buf
    phys_byte_addr = logical_byte_addr ^ (active_buf << 15)
    word_start = phys_byte_addr >> 4
    word_offset = phys_byte_addr & 0xF
    assert word_offset == 0, "目前仅支持 16B 对齐访问"
    return _read_mem(pllu.l1Sram.mem, word_start, size_bytes)


def _write_l2_block(dut, byte_offset: int, data: bytes):
    """写入 L2Sram (bank-aware, sectored)。小块写入 — barrier refresh 用。

    与 _write_l2 的区别: 不跳过全零 word (barrier refresh 需要确保零值也落盘)。
    """
    l2 = dut.socCore.l2Sram_1
    for bank_idx, word_in_bank, sym, byte_val in iter_l2_symbol_writes(
        byte_offset, data, skip_zero_words=False,
    ):
        getattr(l2, f"banks_{bank_idx}_mem_symbol{sym}")[word_in_bank].value = byte_val


# ── DUT 控制 ──

async def reset_dut(dut):
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    dut.inReset.value = 1
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0
    try:
        dut.io_barrierReset.value = 0
    except AttributeError:
        pass
    for _ in range(10):
        await RisingEdge(dut.clk)
    dut.inReset.value = 0
    # 在 inReset 释放后立即设置 barrier mask, 避免 mask=0 导致 BarrierTree 空转 release
    # (GlobalCtrl.barrierReg 默认 0, 导致 allArrived = (0 & 0) == 0 = True 永真)
    try:
        dut.socCore.globalCtrl_1.barrierReg.value = 0xFFFFFFFFFFFFFFFF
    except AttributeError:
        cocotb.log.warning("无法设置 barrierReg — GlobalCtrl 信号不可达")
    for _ in range(5):
        await RisingEdge(dut.clk)


async def start_pllus(dut, num_pllus: int = NUM_PLLUS):
    """直接设置 Sequencer.running 启动 PLLU。

    smoke test 验证: running.value=1 在 posedge 后生效且持续。
    """
    for i in range(num_pllus):
        _pllu(dut, i).seq.running.value = 1
    await RisingEdge(dut.clk)
    started = sum(1 for i in range(min(num_pllus, 4))
                  if int(_pllu(dut, i).seq.running.value))
    cocotb.log.info(f"  start check: {started}/4 first PLLUs running")
    await RisingEdge(dut.clk)


async def reset_pllu_state_for_next_layer(dut, num_pllus: int = NUM_PLLUS):
    """逐层之间重置 Sequencer/BarrierTree 状态，保留 L1/IRAM/L2/DRAM/activeBuf。

    对应 Python sim run_inference.py:1162-1176 的"between layers 重置"，
    匹配 `tile.barrier.reset()` + per-PLLU sequencer 字段清零。
    """
    cluster = dut.socCore.plluCluster_1
    for i in range(num_pllus):
        seq = _pllu(dut, i).seq
        seq.pc.value = 0
        seq.haltedReg.value = 0
        seq.running.value = 0
        seq.errorReg.value = 0
        seq.deValid.value = 0
        seq.flushNext.value = 0
        seq.stallWait.value = 0
        seq.stallWaitMask.value = 0
        seq.l1LoadPending.value = 0
        seq.l1StorePending.value = 0
        seq.waitDmaLatched.value = 0
        seq.waitDoneLatched.value = 0
        seq.waitMsgLatched.value = 0
        seq.barrierLatched.value = 0
        seq.l2ReqReg.value = 0
        seq.l2WrReg.value = 0
        seq.l2PendingL1Write.value = 0
        seq.l2WrDataLatched.value = 0
        seq.l2WrReadPending.value = 0
        seq.l1LoadGrantPend.value = 0
        seq.argWritePending.value = 0
        seq.rasPtr.value = 0
        # SeqLoopStack depth: 清零确保 LOOP_START 从空栈开始
        try:
            seq.loopStack.depthReg.value = 0
        except AttributeError:
            pass
    # BarrierTree: 通过 io.barrierReset 端口脉冲 1 拍复位
    _pulse_barrier_reset(dut)
    await RisingEdge(dut.clk)
    dut.io_barrierReset.value = 0
    await RisingEdge(dut.clk)


def _pulse_barrier_reset(dut):
    """脉冲 io.barrierReset (PlluSimTop 测试 hook 端口) 一个 cycle。

    正规做法 (RT-FULL-5): PlluSimTop 的 `io.barrierReset` 被连到 PlluSocCore 的
    `io.testBarrierReset` (in Bool)，内部与 `globalCtrl.plluStop.orR` 做 OR 送到
    `plluCluster.io.barrierReset`。外部脉冲一拍即可清空 BarrierTree 所有状态。

    注意: 调用方需要自行 `await RisingEdge(dut.clk)` 让脉冲生效 + 再写回 0。
    """
    dut.io_barrierReset.value = 1


async def update_dma_bases_for_layer(dut, fixture: dict, layer_idx: int,
                                      num_pllus: int = NUM_PLLUS):
    """更新 per-PLLU DMA base regs 到指定层的基址。

    对应 Python sim `_set_attention_layer_bases`。
    """
    dma_bases_per_layer = fixture.get("dma_bases_per_layer")
    if dma_bases_per_layer is None:
        return
    cluster = dut.socCore.plluCluster_1
    bases_for_layer = dma_bases_per_layer[layer_idx]  # [num_pllus, 3]
    for i in range(num_pllus):
        for sel in range(3):
            getattr(cluster, f"plluDmaBaseRegs_{i}_{sel}").value = (
                int(bases_for_layer[i, sel]) & 0xFFFFFFFF)
    await RisingEdge(dut.clk)


def _safe_int(sig):
    try:
        return int(sig.value)
    except Exception:
        return None


def _dump_barrier_tree(dut):
    """Dump BarrierTree internal state (arrivedReg / releasePipe / releasedReg / holdCountdown)."""
    try:
        barrier = dut.socCore.plluCluster_1.barrier
    except AttributeError:
        cocotb.log.error("  [barrier dump] barrier not accessible")
        return None
    state = {
        "arrivedReg": _safe_int(barrier.arrivedReg),
        "releasePipe": _safe_int(barrier.releasePipe),
        "releasedReg": _safe_int(barrier.releasedReg),
        "holdCountdown": _safe_int(barrier.holdCountdown),
        "activeReg": _safe_int(barrier.activeReg),
        "timeoutCnt": _safe_int(barrier.timeoutCnt),
    }
    try:
        mask = _safe_int(dut.socCore.globalCtrl_1.barrierReg)
        state["barrierMask"] = mask
    except AttributeError:
        pass
    cocotb.log.error(
        f"  [BarrierTree] arrivedReg=0x{state['arrivedReg']:016x} "
        f"released={state['releasedReg']} "
        f"releasePipe=0x{state['releasePipe']:02x} "
        f"holdCountdown={state['holdCountdown']} "
        f"active={state['activeReg']} "
        f"timeoutCnt={state['timeoutCnt']}")
    if "barrierMask" in state and state["barrierMask"] is not None:
        cocotb.log.error(f"  [BarrierTree] barrierMask=0x{state['barrierMask']:016x}")
    if state["arrivedReg"] is not None:
        missing = []
        for i in range(NUM_PLLUS):
            if not ((state["arrivedReg"] >> i) & 1):
                missing.append(i)
        if missing:
            cocotb.log.error(f"  [BarrierTree] arrivedReg MISSING bits: {missing[:16]}"
                             f"{'...' if len(missing) > 16 else ''} (total={len(missing)})")
        else:
            cocotb.log.error(f"  [BarrierTree] arrivedReg ALL 64 bits set")
    return state


def _dump_all_pllu_state(dut, num_pllus: int, label: str = "STUCK"):
    """Dump per-PLLU stall state for deadlock analysis."""
    cocotb.log.error(f"==== {label}: dumping all {num_pllus} PLLU states ====")
    # 按 (pc, stallWait, barrierLatched, l2WrReg, l2WrDataLatched, l2WrReadPending) 分组
    groups: dict[tuple, list[int]] = {}
    for i in range(num_pllus):
        pllu = _pllu(dut, i)
        seq = pllu.seq
        pc = _safe_int(seq.pc)
        sw = _safe_int(seq.stallWait)
        bl = _safe_int(seq.barrierLatched)
        l1lp = _safe_int(seq.l1LoadPending)
        l1sp = _safe_int(seq.l1StorePending)
        wdma = _safe_int(seq.waitDmaLatched)
        l2rq = _safe_int(seq.l2ReqReg)
        l2wr = _safe_int(seq.l2WrReg)
        l2wrdl = _safe_int(seq.l2WrDataLatched)
        l2wrrp = _safe_int(seq.l2WrReadPending)
        l2addr = _safe_int(seq.l2AddrReg)
        halted = _safe_int(pllu.io_halted)
        breq = _safe_int(pllu.io_barrierReq)
        key = (pc, sw, bl, halted, l1lp, l1sp, wdma, l2rq, l2wr, l2wrdl, l2wrrp, breq)
        groups.setdefault(key, []).append((i, l2addr))
    # 打印每组 (紧凑)
    for key, entries in sorted(groups.items(), key=lambda kv: -len(kv[1])):
        (pc, sw, bl, halted, l1lp, l1sp, wdma, l2rq, l2wr, l2wrdl, l2wrrp, breq) = key
        ids = [e[0] for e in entries]
        ids_str = ",".join(str(x) for x in ids[:8])
        if len(ids) > 8:
            ids_str += f",...(+{len(ids) - 8})"
        sample_addrs = [f"0x{e[1]:x}" if e[1] is not None else "?" for e in entries[:4]]
        cocotb.log.error(
            f"  [GROUP {len(ids):2d} PLLUs=({ids_str})] "
            f"pc={pc} stallWait={sw} barLatched={bl} halted={halted} "
            f"l1Load={l1lp} l1Store={l1sp} waitDma={wdma} "
            f"l2Req={l2rq} l2Wr={l2wr} l2WrDataLatched={l2wrdl} l2WrReadPending={l2wrrp} "
            f"barReq={breq} l2Addrs={sample_addrs}")
    _dump_barrier_tree(dut)
    # L2Bridge / L2Sram 状态
    try:
        cluster = dut.socCore.plluCluster_1
        l2bridge = dut.socCore.l2Bridge
        arb = l2bridge.arb
        cocotb.log.error(
            f"  [L2Bridge.arb] selId={_safe_int(arb.selId)} "
            f"winId={_safe_int(arb.winId)} "
            f"rrPtr={_safe_int(arb.rrPtr)} "
            f"anyReq={_safe_int(arb.io_anyReq)} "
            f"done={_safe_int(arb.io_done)}")
    except AttributeError as e:
        cocotb.log.error(f"  [L2Bridge] 信号不可达: {e}")
    try:
        l2sram = dut.socCore.l2Sram_1
        cocotb.log.error(
            f"  [L2Sram] plluReq={_safe_int(l2sram.io_plluReq)} "
            f"plluGrant={_safe_int(l2sram.io_plluGrant)} "
            f"plluAddr={_safe_int(l2sram.io_plluAddr)} "
            f"dmaReq={_safe_int(l2sram.io_dmaReq)} "
            f"dmaGrant={_safe_int(l2sram.io_dmaGrant)}")
    except AttributeError as e:
        cocotb.log.error(f"  [L2Sram] 信号不可达: {e}")
    cocotb.log.error(f"==== end {label} dump ====")


async def _dma_ctrl_internal_monitor(dut, pllu_id=0, pc_window=(240, 345),
                                     max_cycles=700000, max_events=2000):
    """RT-FFN-2 (Step 113): DmaController + L2 bus cycle-level probe.

    Step 111 锁定 portB DMA 写 phys1 的数据 = phys 0 baseline (不是 L2[0]).
    Step 112 静态审未找到 obvious bug. 本 step 监听 DmaController internals
    在 V MAC region 每 cycle dump:
      - state (DmaState enum)
      - readDataBuf (write data 源头, 应 = L2 read result)
      - l2AddrReg (L2 read addr)
      - readPhase

    + L2Sram bus level:
      - l2Sram.io_dmaAddr (本 cycle 选中的 ch addr)
      - l2Sram.io_dmaRdData (本 cycle bus data, 1 cycle 滞后)
      - l2ArbPtr (arbiter pointer)

    pllu 0 由 ch 0 处理, ctrl 实例 = `dut.socCore.dmaController_4`.
    """
    pllu = _pllu(dut, pllu_id)
    pc_sig = pllu.seq.pc
    clk = dut.clk
    try:
        ctrl = dut.socCore.dmaController_4
        rdbuf_sig = ctrl.readDataBuf
        l2addr_sig = ctrl.l2AddrReg
        state_sig = ctrl.state_3  # SpinalHDL enum, Verilator names it state_3
        readphase_sig = ctrl.readPhase
    except AttributeError as e:
        cocotb.log.warning(f"[dma-int] DmaController 信号不可达: {e}")
        return
    try:
        l2dut = dut.socCore.l2Sram_1
        bus_addr_sig = l2dut.io_dmaAddr
        bus_data_sig = l2dut.io_dmaRdData
    except AttributeError as e:
        cocotb.log.warning(f"[dma-int] L2 bus 信号不可达: {e}")
        bus_addr_sig = bus_data_sig = None
    last_state = None
    last_rdbuf = None
    events = 0
    for _ in range(max_cycles):
        await RisingEdge(clk)
        try:
            pc = int(pc_sig.value)
        except Exception:
            continue
        if not (pc_window[0] <= pc <= pc_window[1]):
            continue
        try:
            state = int(state_sig.value)
            rdbuf = int(rdbuf_sig.value) & ((1 << 128) - 1)
            l2addr = int(l2addr_sig.value)
            readphase = int(readphase_sig.value)
        except Exception:
            continue
        # 仅在 state 变化或 readDataBuf 变化时 log (减少 noise)
        if state == last_state and rdbuf == last_rdbuf:
            continue
        rdbuf_fp16 = np.frombuffer(rdbuf.to_bytes(16, "little"), dtype=np.float16)
        bus_info = ""
        if bus_addr_sig is not None:
            try:
                bus_addr = int(bus_addr_sig.value)
                bus_data = int(bus_data_sig.value) & ((1 << 128) - 1)
                bus_data_fp16 = np.frombuffer(bus_data.to_bytes(16, "little"), dtype=np.float16)
                bus_info = (f" l2bus[addr=0x{bus_addr:06x}]={[round(float(x),4) for x in bus_data_fp16]}")
            except Exception:
                pass
        cocotb.log.warning(
            f"[dma-int] pc={pc} state={state} rp={readphase} "
            f"l2addr=0x{l2addr:06x} rdbuf={[round(float(x),4) for x in rdbuf_fp16]}{bus_info}"
        )
        last_state = state
        last_rdbuf = rdbuf
        events += 1
        if events >= max_events:
            cocotb.log.warning(f"[dma-int] reached max_events={max_events}, stopping")
            return
    cocotb.log.warning(f"[dma-int] captured {events} state/data changes in pc_window={pc_window}")


async def _dma_write_event_monitor(dut, pllu_id=0, pc_window=(240, 345),
                                   max_cycles=700000, max_events=4000):
    """RT-FFN-2 (Step 111 v5): raw L1 portA write event 监视器.

    Step 110 v4 验证 HZ-B/HZ-C 排除 (L2[0]=[0.2776] 正确). HZ-A 强烈支持
    但缺直接证据 (value diff probe 漏写入相同值的事件). v5 切换到 raw write
    event monitor: 每 cycle 检查 L1SramDualPort.portA_wrEn=1, 触发则 dump
    (pc, ab, portA_addr, portA_wrData[:16]). 这能 100% 确证 phys1 word 0
    是否被 DMA 写入 (即使写入值 == 旧值).

    portA_addr 是 12-bit word index (4096 words = 64KB / 16B). word 0..2047
    = phys 0, word 2048..4095 = phys 1.
    """
    pllu = _pllu(dut, pllu_id)
    pc_sig = pllu.seq.pc
    clk = dut.clk
    try:
        # portA: MAC/VEC/Sequencer/DMA-arbiter 共享端口写
        wrA_en_sig = pllu.l1Sram.portA_wrEn
        wrA_addr_sig = pllu.l1Sram.portA_addr
        wrA_data_sig = pllu.l1Sram.portA_wrData
        ab_sig = pllu.l1Sram.activeBuf
    except AttributeError as e:
        cocotb.log.warning(f"[l1-wr] L1 portA 信号不可达, 监听放弃: {e}")
        return
    # portB: scatter DMA 专用端口
    try:
        wrB_req_sig = pllu.l1Sram.io_dmaB_req
        wrB_wr_sig = pllu.l1Sram.io_dmaB_wr
        wrB_addr_sig = pllu.l1Sram.portB_wordAddr  # 经 mapAddr 映射后的 word addr
        wrB_data_sig = pllu.l1Sram.io_dmaB_wrData
        portb_avail = True
    except AttributeError as e:
        cocotb.log.warning(f"[l1-wr] L1 portB scatter 信号不可达 ({e}), 仅监听 portA")
        portb_avail = False

    # L2 word 0 (sectored bank 0 word 0)
    l2dut = dut.socCore.l2Sram_1
    try:
        l2_bank0_syms = [getattr(l2dut, f"banks_0_mem_symbol{s}") for s in range(16)]
    except AttributeError as e:
        cocotb.log.warning(f"[l1-wr] L2 bank 信号不可达, L2 dump 跳过: {e}")
        l2_bank0_syms = None

    events = 0
    l2_dumped = False
    for _ in range(max_cycles):
        await RisingEdge(clk)
        try:
            pc = int(pc_sig.value)
        except Exception:
            continue
        if not (pc_window[0] <= pc <= pc_window[1]):
            continue
        try:
            ab = int(ab_sig.value)
        except Exception:
            continue
        if l2_bank0_syms is not None and 320 <= pc <= 330 and not l2_dumped:
            try:
                l2_bytes = bytes(int(sym[0].value) & 0xFF for sym in l2_bank0_syms)
                fp16 = np.frombuffer(l2_bytes, dtype=np.float16)
                cocotb.log.warning(
                    f"[l2-dump] pc={pc} L2[0..16] (bank 0 word 0) "
                    f"fp16={[round(float(x), 4) for x in fp16]}"
                )
                l2_dumped = True
            except Exception as e:
                cocotb.log.warning(f"[l2-dump] failed: {e}")
        # 检查 port A write
        try:
            wrA_en = int(wrA_en_sig.value)
        except Exception:
            wrA_en = 0
        if wrA_en:
            try:
                wrA_addr = int(wrA_addr_sig.value) & 0xFFF
                wrA_data = int(wrA_data_sig.value) & ((1 << 128) - 1)
                if wrA_addr < 16 or 2048 <= wrA_addr < 2064:
                    half = "phys1" if wrA_addr >= 2048 else "phys0"
                    word_idx = wrA_addr - 2048 if wrA_addr >= 2048 else wrA_addr
                    fp16 = np.frombuffer(wrA_data.to_bytes(16, "little"), dtype=np.float16)
                    cocotb.log.warning(
                        f"[l1-wr] portA pc={pc} ab={ab} {half}[word {word_idx}] ← "
                        f"fp16={[round(float(x), 4) for x in fp16]}"
                    )
                    events += 1
            except Exception:
                pass
        # 检查 port B (scatter DMA) write
        if portb_avail:
            try:
                wrB_req = int(wrB_req_sig.value)
                wrB_wr = int(wrB_wr_sig.value)
            except Exception:
                wrB_req = wrB_wr = 0
            if wrB_req and wrB_wr:
                try:
                    wrB_addr = int(wrB_addr_sig.value) & 0xFFF
                    wrB_data = int(wrB_data_sig.value) & ((1 << 128) - 1)
                    if wrB_addr < 16 or 2048 <= wrB_addr < 2064:
                        half = "phys1" if wrB_addr >= 2048 else "phys0"
                        word_idx = wrB_addr - 2048 if wrB_addr >= 2048 else wrB_addr
                        fp16 = np.frombuffer(wrB_data.to_bytes(16, "little"), dtype=np.float16)
                        cocotb.log.warning(
                            f"[l1-wr] portB pc={pc} ab={ab} {half}[word {word_idx}] ← "
                            f"fp16={[round(float(x), 4) for x in fp16]}"
                        )
                        events += 1
                except Exception:
                    pass
        if events >= max_events:
            cocotb.log.warning(f"[l1-wr] reached max_events={max_events}, stopping")
            return
    cocotb.log.warning(f"[l1-wr] captured {events} raw write events in pc_window={pc_window}")


async def _multi_pc_trace_probe(dut, pllu_id=0,
                                trace_pcs=(10, 13, 130, 143, 144, 150, 182,
                                           225, 227, 231, 233, 234, 235, 237,
                                           239, 240, 242, 244, 247, 1198, 1219,
                                           # RT-FFN-1 (Step 95) FFN + residual
                                           # 探针: pc=710..1088 各算子阶段 1-2 点.
                                           713, 727, 858, 942, 950, 963,
                                           971, 1028, 1062, 1078, 1088,
                                           # RT-FFN-2 (Step 96) attention 后半 probe
                                           # 盲区 pc=300..713 插 7 个关键阶段采点:
                                           #  310  = V MAC SWAP_BUFFER (V-MAC 入口)
                                           #  342  = BARRIER 7683 (V MAC first head 完成)
                                           #  501  = REDUCE_OP softmax denom (softmax 核心)
                                           #  624  = 单 seq iter 末最后 head 累加 (attn_out
                                           #         × V 累加, pre branch-183 回跳)
                                           #  694  = BARRIER 7684 (多头 concat 完成, pre O-proj)
                                           #  705  = MAC_START R8, R9, 64 (O-proj Wo × attn_out)
                                           #  712  = BARRIER 7426 (O-proj 完成, pre-residual)
                                           310, 342, 501, 624, 694, 705, 712,
                                           # RT-FFN-6 (Step 100) FFN-MUL 细粒度 probe
                                           # pc=1008..1027 SiLU(gate)*up 段 (见 Step 95
                                           # 反汇编 pc=992..1028). Step 99 PlluUnit
                                           # 已排除单元级 H3, 定位到 fullsim 多 PLLU +
                                           # DMA + L2 组合. 8 个 pc 覆盖 4 个 VEC_MUL +
                                           # 4 个 copy-back, 重点观察 chunk 3 (scratch
                                           # slot 275 → output slot 3) 被 0x3C00×8 污
                                           # 染的阶段:
                                           # 1008 = 1st VEC_MUL (chunk 0) R6 ×= R5
                                           # 1011 = 2nd VEC_MUL (chunk 1) scratch[273]
                                           # 1014 = 3rd VEC_MUL (chunk 2) scratch[274]
                                           # 1017 = 4th VEC_MUL (chunk 3) scratch[275]
                                           # 1018 = copy-back entry (VEC_OP R5,R6,R6,4)
                                           # 1021 = chunk 1 copy-back
                                           # 1024 = chunk 2 copy-back
                                           # 1027 = chunk 3 copy-back (LAST — 写 L1[R12=3*16])
                                           1008, 1011, 1014, 1017,
                                           1018, 1021, 1024, 1027,
                                           # RT-FFN-2 (Step 102) V MAC 细粒度 probe:
                                           # Step 100 定位 pc=310 OK / pc=342 L1[0] 首发散,
                                           # 盲区 pc=310..342 插 4 个关键阶段:
                                           #  324 = SWAP_BUFFER (V tile DMA_WAIT 后) —
                                           #        pc=322 `DMA_REQ R5,R12,13320` 结果应已到 L1
                                           #  328 = MOVE R11,R12 (attn_weights DMA_WAIT 后) —
                                           #        pc=326 `DMA_REQ R12,R9,11328` 结果应已到 L1
                                           #  340 = LOAD_IMM R12,2320 (MAC_START 后 5 指令) —
                                           #        pc=335 `MAC_START R8,R9,64` FP16 MAC 应完成
                                           #  341 = VEC_OP R5,R5,R12,0 (pre-执行采样) —
                                           #        slot 2320 状态 (MAC 输出 / VEC_OP 输入)
                                           324, 328, 340, 341,
                                           # RT-FFN-2 (Step 104) H1' 累加器残留 vs H2' scatter DMA
                                           # 污染 判定 probe. Step 103 证明 H1 writeback 竞争
                                           # RTL 级不成立. 本组 probe 聚焦 pc=335 MAC_START
                                           # 前后的 MAC 内部状态:
                                           #  332 = 前 (V × attn_weights) pc=331 DMA_REQ 完成前:
                                           #        baseline L1[DMA dst=attn_weights tile 底]
                                           #  333 = LOAD_L1 R12,R3,66 (MAC_CONFIG imm 载入点后
                                           #        第 1 指令) — dump Sequencer macModeReg /
                                           #        macAccumReg / macOutputModeReg 判定 MAC_CONFIG
                                           #        是否按预期设置
                                           #  334 = MAC_CONFIG 之后 MAC_START 之前 —
                                           #        dump macFp16AccumRegs(0..7) 若非 0 则 H1'
                                           #        (累加器残留, 编译器 accum bit 错或 RTL
                                           #        clear 条件错). Step 103 已确认 RTL
                                           #        `when(!seq.io.mac.accum) { clear }` 存在,
                                           #        故若 mode/accum=FP16+clear 但 accumRegs
                                           #        非 0 → Fp16Start 时点错位
                                           332, 333, 334,
                                           # RT-FFN-2 (Step 107) H6 phys-half 1 验证 probe:
                                           # 根因锁定 (Step 106): RTL pc=334 L1[0] = Python sim
                                           # pc=310 phys1 残留, attn_weights 未写入 phys1 L1[0..16].
                                           # 在 softmax 前/中/后 捕获 **phys1 L1[0..128]** (不走
                                           # activeBuf XOR) 区分 H6a 地址/H6b 值/H6c 时序:
                                           #  280 = softmax 开始前 phys1 baseline
                                           #  326 = attn_weights DMA/VEC_OP 区段
                                           #  330 = softmax 最后 VEC_OP 写回后
                                           280, 326, 330),
                                ref_npz: str | None = None, max_cycles=700000):
    """RT-FULL-6 Step 70: 多点 trace 探针 — 监听 pllu0 PC, 命中 trace_pcs 中
    任意值则 dump regs + L1[0..16] + L1[R8*16..+128] + L1[R3*2..+128].
    每个 pc 只采集一次. 全部命中后, 与 Python sim 参考 npz 做差异打印.

    RT-FFN-1 (Step 95): max_cycles 从 200k → 700k 以覆盖 FFN + residual 路径
    (pc=1088 在 Step 93 实测出现在 cycle ~590k, 700k 给余量).

    RT-FFN-2 (Step 96): 新增 7 个 attn 后半 pc (310/342/501/624/694/705/712),
    首次发散应在 pc=713 之前, 这 7 个点覆盖 V MAC / softmax / concat / O-proj.
    """
    pllu = _pllu(dut, pllu_id)
    pc_sig = pllu.seq.pc
    rf = pllu.seq.regFile
    l1 = pllu.l1Sram
    clk = dut.clk

    ref = np.load(ref_npz) if ref_npz and Path(ref_npz).exists() else None
    if ref is None:
        cocotb.log.warning(f"[trace] ref npz not found: {ref_npz}")

    # Dump plluDmaBaseRegs for the probed PLLU + a few others
    cluster = dut.socCore.plluCluster_1
    try:
        for i in [0, 1, 2, 15, 16, 32]:
            for sel in range(3):
                v = int(getattr(cluster, f"plluDmaBaseRegs_{i}_{sel}").value)
                cocotb.log.warning(f"[trace] plluDmaBaseRegs_{i}_{sel} = 0x{v:08x}")
    except Exception as e:
        cocotb.log.warning(f"[trace] plluDmaBaseRegs dump failed: {e}")

    captured = {}  # pc → dict
    last_pc = -1

    def _read_regs():
        out = []
        for r in range(16):
            try:
                out.append(int(getattr(rf, f"regs_{r}").value))
            except Exception:
                out.append(0)
        return out

    def _read_l1_phys(byte_addr: int, nbytes: int) -> bytes:
        """直接读物理 L1 (不应用 activeBuf XOR)"""
        word_start = byte_addr >> 4
        nwords = (nbytes + 15) // 16
        raw = bytearray()
        for w in range(word_start, word_start + nwords):
            raw.extend(int(l1.mem[w].value).to_bytes(16, "little"))
        return bytes(raw[:nbytes])

    def _read_l1_compute_local(logical_byte: int, nbytes: int, ab: int) -> bytes:
        phys = logical_byte ^ (ab << 15)
        return _read_l1_phys(phys, nbytes)

    def _read_l2_bytes(byte_offset: int, nbytes: int) -> bytes:
        """读 L2Sram (sectored: bank = byteAddr[22:18], inner = byteAddr[17:4])。

        权威定义参见 rtl/src/main/scala/pllu/L2Sram.scala (toBankIdx/toBankWordAddr)
        与 test/cocotb_tests/l2_bank_addressing.py::decode_l2_word_addr 共享译码,
        确保 _write_l2 / _write_l2_block / _read_l2_bytes 三者一致。
        """
        l2dut = dut.socCore.l2Sram_1
        raw = bytearray()
        word_start = byte_offset >> 4
        nwords = (nbytes + 15) // 16
        for w in range(word_start, word_start + nwords):
            bank_idx, word_in_bank = decode_l2_word_addr(w)
            for s in range(16):
                mem = getattr(l2dut, f"banks_{bank_idx}_mem_symbol{s}")
                raw.append(int(mem[word_in_bank].value) & 0xFF)
        return bytes(raw[:nbytes])

    for _ in range(max_cycles):
        await RisingEdge(clk)
        try:
            pc = int(pc_sig.value)
        except Exception:
            continue
        if pc == last_pc:
            continue  # 同一 pc 多 cycle (stall) 不重复采
        last_pc = pc
        if pc not in trace_pcs or pc in captured:
            if len(captured) == len(trace_pcs):
                break
            continue

        regs = _read_regs()
        ab = int(l1.activeBuf.value)
        r8_byte = (regs[8] * 16) & 0xFFFF
        r3_byte = (regs[3] * 2) & 0xFFFF
        r12_byte = (regs[12] * 16) & 0xFFFF
        l1_0 = _read_l1_compute_local(0x0000, 16, ab)
        l1_r8 = _read_l1_compute_local(r8_byte, 128, ab)
        l1_r3 = _read_l1_compute_local(r3_byte & ~0xF, 128, ab)
        l1_r12 = _read_l1_compute_local(r12_byte, 16, ab)
        # RT-FULL-15 Phase 2: _SCRATCH_VEC_BASE (slot 0x110 = byte 0x1100) 区
        # RMSNorm global sum/rsqrt 标量 + prescale 常量集中在此 256B
        l1_scratch = _read_l1_compute_local(0x1100, 256, ab)
        # 直接读物理 word 2320 = byte 37120 (LayerNorm gamma/bias 槽位)
        l1_phys_2320 = _read_l1_phys(2320 * 16, 16)
        # RT-FFN-2 (Step 107) H6 验证: 捕获 **phys-half 0 和 phys-half 1** 的 L1[0..128]
        # (不走 activeBuf XOR). Step 106 根因锁定需要对比 RTL phys1 L1[0..128] 与 Python
        # sim ref, 判定 attn_weights 是否实际写入 phys1 L1 MAC 读取区。
        l1_phys0_first128 = _read_l1_phys(0x0000, 128)
        l1_phys1_first128 = _read_l1_phys(0x8000, 128)
        cocotb.log.info(
            f"    [trace pc={pc}] raw_phys_word_2320 "
            f"= {[round(float(x),4) for x in np.frombuffer(l1_phys_2320, dtype=np.float16)]}")
        # scratch lane0 (global sum/rsqrt 标量) 打印
        scratch_fp16 = np.frombuffer(l1_scratch[:16], dtype=np.float16)
        cocotb.log.info(
            f"    [trace pc={pc}] l1_scratch_slot_0x110 "
            f"fp16={[round(float(x),6) for x in scratch_fp16]}")
        entry = {
            "regs": regs, "ab": ab,
            "l1_0": l1_0, "l1_r8": l1_r8, "l1_r3": l1_r3, "l1_r12": l1_r12,
            "l1_scratch": l1_scratch,
            # RT-FFN-2 (Step 107) H6 验证字段
            "l1_phys0_first128": l1_phys0_first128,
            "l1_phys1_first128": l1_phys1_first128,
        }
        # Step 107 H6 核心观察: 在 pc=280/310/326/330/334 直接打印 phys1 L1[0..8] fp16,
        # 与 Python sim ref 对比以区分 attn_weights 写入路径何时分歧
        if pc in (280, 310, 326, 330, 334):
            phys1_head = np.frombuffer(l1_phys1_first128[:16], dtype=np.float16)
            phys0_head = np.frombuffer(l1_phys0_first128[:16], dtype=np.float16)
            cocotb.log.warning(
                f"[trace pc={pc}] phys1 L1[0..8] fp16="
                f"{[round(float(x),4) for x in phys1_head]}"
            )
            cocotb.log.warning(
                f"[trace pc={pc}] phys0 L1[0..8] fp16="
                f"{[round(float(x),4) for x in phys0_head]}"
            )
        # RT-FFN-2 (Step 104) MAC 内部状态 probe — 仅 pc=332/333/334 需要
        # 目的:
        #   H1' 判定: pc=334 macFp16AccumRegs(0..7) 应全 0 (V × attn_weights 是
        #     独立 MAC, 不应 accumulate). 若非 0 → 累加器残留 (可能是 Fp16Start
        #     条件 / accum bit 路径问题).
        #   MAC_CONFIG 比对: pc=333 Sequencer macModeReg/macAccumReg/macOutputModeReg
        #     是 MAC_CONFIG imm 解码后的持久寄存器. Step 102 反汇编 pc=332 是
        #     MAC_CONFIG, 故 pc=333 应读到 mode=2 (FP16), accum=0, outputMode=按
        #     编译器 mac_imm 生成. 与编译器 _lower_tiled_gemm 的
        #     `mac_imm = PRECISION_TO_MAC_IMM[FP16] | (accum<<2) | (last_k<<4)`
        #     比对.
        if pc in (332, 333, 334):
            try:
                # Sequencer 侧 MAC_CONFIG 持久寄存器 (Sequencer.scala L115-118)
                mac_mode = int(pllu.seq.macModeReg.value)
                mac_accum = int(pllu.seq.macAccumReg.value)
                mac_outmode = int(pllu.seq.macOutputModeReg.value)
                entry["mac_mode"] = mac_mode
                entry["mac_accum"] = mac_accum
                entry["mac_outmode"] = mac_outmode
                cocotb.log.warning(
                    f"[trace pc={pc}] Sequencer macConfig: "
                    f"mode={mac_mode} accum={mac_accum} outMode={mac_outmode}"
                )
            except Exception as e:
                cocotb.log.warning(
                    f"[trace pc={pc}] Sequencer MAC reg access failed: {e}")
            try:
                # PlluUnit 侧 FP16 MAC 累加器 (PlluUnit.scala L163)
                # macFp16AccumRegs 是 SpinalHDL Vec(Reg(Bits(32 bits)), 8),
                # Verilator 展开为 macFp16AccumRegs_0 .. macFp16AccumRegs_7
                accum_regs = []
                for i in range(8):
                    try:
                        v = int(getattr(pllu, f"macFp16AccumRegs_{i}").value)
                    except Exception:
                        v = -1  # 信号不可达
                    accum_regs.append(v)
                entry["mac_fp16_accum"] = accum_regs
                any_nonzero = any(v not in (0, -1) for v in accum_regs)
                marker = "NON-ZERO (H1' SUSPECT)" if any_nonzero else "zero"
                cocotb.log.warning(
                    f"[trace pc={pc}] macFp16AccumRegs[0..7] = "
                    f"{[hex(v) if v >= 0 else 'N/A' for v in accum_regs]} "
                    f"→ {marker}"
                )
            except Exception as e:
                cocotb.log.warning(
                    f"[trace pc={pc}] macFp16AccumRegs access failed: {e}")
            try:
                # PlluUnit 侧 MAC FSM 关键寄存器
                mac_pllu_mode = int(pllu.macModeReg.value)
                mac_pllu_kcount = int(pllu.macFp16KCountReg.value)
                mac_pllu_write_en = int(pllu.macWriteEnableReg.value)
                entry["mac_pllu_mode"] = mac_pllu_mode
                entry["mac_pllu_kcount"] = mac_pllu_kcount
                entry["mac_pllu_write_en"] = mac_pllu_write_en
                cocotb.log.warning(
                    f"[trace pc={pc}] PlluUnit mac: mode={mac_pllu_mode} "
                    f"kCount={mac_pllu_kcount} writeEnable={mac_pllu_write_en}"
                )
            except Exception as e:
                cocotb.log.warning(
                    f"[trace pc={pc}] PlluUnit MAC reg access failed: {e}")
        # RT-FULL-15 Phase 3 探针:
        # - pc=1198 (post-BARRIER 0x1e10): dump L2[0..+64*16]
        #   L2_STORE_V 直接用 src1+imm, 不过 plluDmaBaseRegs — RTL 与 Python sim
        #   都写到 L2[pllu_id*16] 原始地址.
        # - pc=1219 (pre-tree-reduce): dump L1 slot 346..353 = byte 0x15A0..+160
        if pc == 1198:
            l2_reduce = _read_l2_bytes(0x00000000, 64 * 16)
            entry["l2_reduce"] = l2_reduce
            lane0_bytes = b"".join(l2_reduce[i * 16:i * 16 + 2] for i in range(64))
            lane0 = np.frombuffer(lane0_bytes, dtype=np.float16)
            cocotb.log.info(
                f"    [trace pc=1198] L2 lane0 (64 pllu local sums) "
                f"first8_fp16={[round(float(x), 7) for x in lane0[:8]]} "
                f"last4={[round(float(x), 7) for x in lane0[-4:]]}")
        if pc == 1219:
            l1_packed = _read_l1_compute_local(0x15A0, 160, ab)
            entry["l1_packed"] = l1_packed
            packed_fp = np.frombuffer(l1_packed[:128], dtype=np.float16)
            cocotb.log.info(
                f"    [trace pc=1219] L1 packed[slot 346..353] "
                f"first8_fp16={[round(float(x), 7) for x in packed_fp[:8]]} "
                f"last4={[round(float(x), 7) for x in packed_fp[60:64]]}")
        captured[pc] = entry
        cocotb.log.warning(
            f"[trace] pc={pc:3d} ab={ab} R7={regs[7]} R8={regs[8]} "
            f"R11={regs[11]} R12={regs[12]}")

        if len(captured) == len(trace_pcs):
            break

    cocotb.log.warning(
        f"[trace] captured {len(captured)}/{len(trace_pcs)} pcs")

    # 对比 ref
    if ref is None:
        return
    for pc in sorted(captured.keys()):
        rtl = captured[pc]
        prefix = f"trace_{pc}_"
        if (prefix + "regs") not in ref:
            cocotb.log.warning(f"[trace] pc={pc} ref missing")
            continue
        ref_regs = list(ref[prefix + "regs"])
        ref_ab = int(ref[prefix + "ab"])
        ref_l1_0 = bytes(ref[prefix + "l1_0"])
        ref_l1_r8 = bytes(ref[prefix + "l1_r8"])
        ref_l1_r3 = bytes(ref[prefix + "l1_r3"])
        ref_l1_r12 = bytes(ref[prefix + "l1_r12"]) if (prefix + "l1_r12") in ref else None
        ref_l1_scratch = bytes(ref[prefix + "l1_scratch"]) if (prefix + "l1_scratch") in ref else None
        # RT-FFN-2 (Step 107) H6 验证: phys0 / phys1 对比
        ref_phys0 = bytes(ref[prefix + "l1_phys0_first128"]) if (prefix + "l1_phys0_first128") in ref else None
        ref_phys1 = bytes(ref[prefix + "l1_phys1_first128"]) if (prefix + "l1_phys1_first128") in ref else None

        reg_diff = [i for i in range(16) if rtl["regs"][i] != ref_regs[i]]
        l1_0_match = (rtl["l1_0"] == ref_l1_0)
        l1_r8_match = (rtl["l1_r8"] == ref_l1_r8)
        l1_r3_match = (rtl["l1_r3"] == ref_l1_r3)
        l1_r12_match = (rtl["l1_r12"] == ref_l1_r12) if ref_l1_r12 is not None else True
        l1_scratch_match = (
            rtl.get("l1_scratch") == ref_l1_scratch) if ref_l1_scratch is not None else True
        phys0_match = (rtl.get("l1_phys0_first128") == ref_phys0) if ref_phys0 is not None else True
        phys1_match = (rtl.get("l1_phys1_first128") == ref_phys1) if ref_phys1 is not None else True

        marker = "OK" if (not reg_diff and l1_0_match and l1_r8_match and l1_r3_match
                          and l1_r12_match and l1_scratch_match
                          and phys0_match and phys1_match) else "DIFF"
        cocotb.log.warning(
            f"[trace] pc={pc:3d} {marker}  ab(rtl/ref)={rtl['ab']}/{ref_ab}  "
            f"reg_diff={reg_diff}  L1[0]={l1_0_match} L1[R8]={l1_r8_match} "
            f"L1[R3]={l1_r3_match} L1[R12]={l1_r12_match} "
            f"L1[scratch]={l1_scratch_match} "
            f"phys0[0..128]={phys0_match} phys1[0..128]={phys1_match}")
        # H6 诊断: 若 phys0 或 phys1 不一致, 打印 first8 FP16
        if ref_phys0 is not None and not phys0_match:
            rtl_fp = np.frombuffer(rtl["l1_phys0_first128"][:16], dtype=np.float16)
            ref_fp = np.frombuffer(ref_phys0[:16], dtype=np.float16)
            cocotb.log.warning(
                f"    phys0 L1[0..8] RTL={[round(float(x),4) for x in rtl_fp]}")
            cocotb.log.warning(
                f"    phys0 L1[0..8] ref={[round(float(x),4) for x in ref_fp]}")
        if ref_phys1 is not None and not phys1_match:
            rtl_fp = np.frombuffer(rtl["l1_phys1_first128"][:16], dtype=np.float16)
            ref_fp = np.frombuffer(ref_phys1[:16], dtype=np.float16)
            cocotb.log.warning(
                f"    phys1 L1[0..8] RTL={[round(float(x),4) for x in rtl_fp]}")
            cocotb.log.warning(
                f"    phys1 L1[0..8] ref={[round(float(x),4) for x in ref_fp]}")
        if reg_diff:
            for i in reg_diff:
                cocotb.log.warning(
                    f"    R{i}: RTL={rtl['regs'][i]} ref={ref_regs[i]}")
        if not l1_0_match:
            rtl_fp = np.frombuffer(rtl["l1_0"], dtype=np.float16)
            ref_fp = np.frombuffer(ref_l1_0, dtype=np.float16)
            cocotb.log.warning(
                f"    L1[0] RTL={[round(float(x),4) for x in rtl_fp]}")
            cocotb.log.warning(
                f"    L1[0] ref={[round(float(x),4) for x in ref_fp]}")
        if not l1_r8_match:
            rtl_fp = np.frombuffer(rtl["l1_r8"][:16], dtype=np.float16)
            ref_fp = np.frombuffer(ref_l1_r8[:16], dtype=np.float16)
            nz_rtl = sum(1 for b in rtl["l1_r8"] if b != 0)
            nz_ref = sum(1 for b in ref_l1_r8 if b != 0)
            cocotb.log.warning(
                f"    L1[R8={rtl['regs'][8]}] nz RTL={nz_rtl}/128 ref={nz_ref}/128")
            cocotb.log.warning(
                f"    L1[R8] first8 RTL={[round(float(x),4) for x in rtl_fp]}")
            cocotb.log.warning(
                f"    L1[R8] first8 ref={[round(float(x),4) for x in ref_fp]}")
        if not l1_r3_match:
            rtl_fp = np.frombuffer(rtl["l1_r3"][:16], dtype=np.float16)
            ref_fp = np.frombuffer(ref_l1_r3[:16], dtype=np.float16)
            nz_rtl = sum(1 for b in rtl["l1_r3"] if b != 0)
            nz_ref = sum(1 for b in ref_l1_r3 if b != 0)
            cocotb.log.warning(
                f"    L1[R3={rtl['regs'][3]}] nz RTL={nz_rtl}/128 ref={nz_ref}/128")
            cocotb.log.warning(
                f"    L1[R3] first8 RTL={[round(float(x),4) for x in rtl_fp]}")
            cocotb.log.warning(
                f"    L1[R3] first8 ref={[round(float(x),4) for x in ref_fp]}")
        if not l1_r12_match:
            rtl_fp = np.frombuffer(rtl["l1_r12"], dtype=np.float16)
            ref_fp = np.frombuffer(ref_l1_r12, dtype=np.float16)
            cocotb.log.warning(
                f"    L1[R12={rtl['regs'][12]}*16] RTL={[round(float(x),4) for x in rtl_fp]}")
            cocotb.log.warning(
                f"    L1[R12={rtl['regs'][12]}*16] ref={[round(float(x),4) for x in ref_fp]}")
        if ref_l1_scratch is not None and not l1_scratch_match:
            # l1_scratch 长度 256B = 128 fp16, 只打印 slot 0x110..0x118 (8 slots × 8 lanes)
            rtl_fp = np.frombuffer(rtl["l1_scratch"], dtype=np.float16)
            ref_fp = np.frombuffer(ref_l1_scratch, dtype=np.float16)
            # slot 0x110 lane 0 即 global sum/rsqrt scalar
            cocotb.log.warning(
                f"    L1[scratch slot0x110 lane0] RTL={float(rtl_fp[0]):.6f} "
                f"ref={float(ref_fp[0]):.6f} "
                f"diff={float(rtl_fp[0]) - float(ref_fp[0]):+.6f}")
            # 列出前 16 lane 差异
            diff_idxs = [i for i in range(min(len(rtl_fp), len(ref_fp)))
                         if rtl["l1_scratch"][i * 2:i * 2 + 2] != ref_l1_scratch[i * 2:i * 2 + 2]]
            cocotb.log.warning(
                f"    L1[scratch] {len(diff_idxs)}/128 fp16 lanes differ, "
                f"first8 idx={diff_idxs[:8]}")
        # RT-FULL-15 Phase 3: L2 64-slot local sum dump 差异
        if (prefix + "l2_reduce") in ref and "l2_reduce" in rtl:
            rtl_l2 = bytes(rtl["l2_reduce"])
            ref_l2 = bytes(ref[prefix + "l2_reduce"])
            rtl_lane0 = np.frombuffer(
                b"".join(rtl_l2[i * 16:i * 16 + 2] for i in range(64)), dtype=np.float16)
            ref_lane0 = np.frombuffer(
                b"".join(ref_l2[i * 16:i * 16 + 2] for i in range(64)), dtype=np.float16)
            diff_pllu = [i for i in range(64)
                         if rtl_l2[i * 16:i * 16 + 2] != ref_l2[i * 16:i * 16 + 2]]
            cocotb.log.warning(
                f"    L2[64 pllu local sums] diff={len(diff_pllu)}/64 slots, "
                f"sum(RTL)={float(np.sum(rtl_lane0.astype(np.float32))):.6f} "
                f"sum(ref)={float(np.sum(ref_lane0.astype(np.float32))):.6f}")
            if diff_pllu:
                for pllu_id_diff in diff_pllu[:8]:
                    cocotb.log.warning(
                        f"      L2[pllu{pllu_id_diff:2d}] RTL={float(rtl_lane0[pllu_id_diff]):.7e} "
                        f"ref={float(ref_lane0[pllu_id_diff]):.7e}")
        if (prefix + "l1_packed") in ref and "l1_packed" in rtl:
            rtl_pk = bytes(rtl["l1_packed"])
            ref_pk = bytes(ref[prefix + "l1_packed"])
            rtl_fp = np.frombuffer(rtl_pk[:128], dtype=np.float16)  # 64 fp16 = 128B
            ref_fp = np.frombuffer(ref_pk[:128], dtype=np.float16)
            diff_lane = [i for i in range(64)
                         if rtl_pk[i * 2:i * 2 + 2] != ref_pk[i * 2:i * 2 + 2]]
            cocotb.log.warning(
                f"    L1[packed_scalar 64 lanes] diff={len(diff_lane)}/64, "
                f"sum(RTL)={float(np.sum(rtl_fp.astype(np.float32))):.6f} "
                f"sum(ref)={float(np.sum(ref_fp.astype(np.float32))):.6f}")
            if diff_lane:
                for lane_id in diff_lane[:8]:
                    cocotb.log.warning(
                        f"      packed[{lane_id:2d}] RTL={float(rtl_fp[lane_id]):.7e} "
                        f"ref={float(ref_fp[lane_id]):.7e}")
            for i in diff_idxs[:4]:
                cocotb.log.warning(
                    f"      lane[{i}] slot={0x110 + i // 8:#x} ofs={i % 8}  "
                    f"RTL={float(rtl_fp[i]):.6f}  ref={float(ref_fp[i]):.6f}")


async def _pre_q_mac_probe(dut, pllu_id=0, target_pc=247,
                           ref_npz: str | None = None, max_cycles=100000):
    """pc=target_pc hook: 当 pllu_id 即将执行 target_pc 时, snap 整个 L1 +
    R0-R15, 与 Python sim 参考 npz 对比, 打印差异摘要。

    RT-FULL-6 Step 69: 验证 Q 投影 MAC_START 前的 weight/activation L1 区域
    是否已被 DMA 正确加载。
    """
    pllu = _pllu(dut, pllu_id)
    pc_sig = pllu.seq.pc
    l1 = pllu.l1Sram
    clk = dut.clk

    # 加载参考
    ref = None
    if ref_npz and Path(ref_npz).exists():
        ref = np.load(ref_npz)
        cocotb.log.info(f"[pre-q] loaded reference from {ref_npz}")
    else:
        cocotb.log.warning(f"[pre-q] reference npz not found: {ref_npz}")

    for _ in range(max_cycles):
        await RisingEdge(clk)
        try:
            pc = int(pc_sig.value)
        except Exception:
            continue
        if pc != target_pc:
            continue

        # 命中! dump
        # 寄存器
        rf = pllu.seq.regFile
        regs = []
        for r in range(16):
            try:
                regs.append(int(getattr(rf, f"regs_{r}").value))
            except Exception:
                regs.append(0)
        ab = int(l1.activeBuf.value)
        # L1 整体
        l1_bytes = bytearray()
        for w in range(4096):
            l1_bytes.extend(int(l1.mem[w].value).to_bytes(16, "little"))
        l1_arr = np.frombuffer(bytes(l1_bytes), dtype=np.uint8)

        cocotb.log.warning(f"[pre-q] HIT pllu{pllu_id} pc={target_pc} ab={ab}")
        cocotb.log.warning(
            f"[pre-q] RTL regs R2..R12={regs[2:13]}")

        if ref is None:
            cocotb.log.warning("[pre-q] no reference, dump only")
            return

        ref_regs = list(ref["regs"])
        ref_l1 = np.array(ref["l1"], dtype=np.uint8)
        ref_ab = int(ref["active_buf"])
        cocotb.log.warning(
            f"[pre-q] REF regs R2..R12={ref_regs[2:13]} ab={ref_ab}")

        # 寄存器对比
        reg_diff = [i for i in range(16) if regs[i] != ref_regs[i]]
        if reg_diff:
            cocotb.log.error(
                f"[pre-q] REG MISMATCH: idxs={reg_diff}  "
                f"RTL={[regs[i] for i in reg_diff]}  "
                f"ref={[ref_regs[i] for i in reg_diff]}")
        else:
            cocotb.log.warning("[pre-q] regs MATCH")

        # L1 活动半区 (compute 面) 对比
        half = 0x8000
        if ab == 1:
            rtl_compute = l1_arr[half:]
        else:
            rtl_compute = l1_arr[:half]
        if ref_ab == 1:
            ref_compute = ref_l1[half:]
        else:
            ref_compute = ref_l1[:half]
        diff_mask = rtl_compute != ref_compute
        n_diff = int(diff_mask.sum())
        cocotb.log.warning(
            f"[pre-q] L1 compute-side diff bytes: {n_diff}/{half}")

        def _region(name, byte_off, nbytes):
            rtl_region = rtl_compute[byte_off:byte_off + nbytes]
            ref_region = ref_compute[byte_off:byte_off + nbytes]
            rtl_fp = np.frombuffer(bytes(rtl_region), dtype=np.float16)
            ref_fp = np.frombuffer(bytes(ref_region), dtype=np.float16)
            nd = int(np.sum(rtl_region != ref_region))
            cocotb.log.warning(
                f"[pre-q] {name} @0x{byte_off:04x}+{nbytes}: "
                f"diff_bytes={nd}/{nbytes}")
            cocotb.log.warning(
                f"    RTL first8={[round(float(x),4) for x in rtl_fp[:8]]}")
            cocotb.log.warning(
                f"    ref first8={[round(float(x),4) for x in ref_fp[:8]]}")

        r8_byte = (ref_regs[8] * 16) & 0xFFFF
        r9_byte = (ref_regs[9] * 16) & 0xFFFF
        _region("R9(activation)", r9_byte, 16)
        _region("R8(weight_row0)", r8_byte, 16)
        _region("R8(weight_block 8x8 k=0)", r8_byte, 128)
        _region("R8+1024(weight_block k=8)", (r8_byte + 1024) & 0xFFFF, 128)
        _region("R8+8064(weight_block k=63)", (r8_byte + 63 * 128) & 0xFFFF, 128)
        # 也 dump L1[0] 首个 word, 用于核对 hidden state
        _region("L1[0]", 0x0000, 16)

        # 找第一个差异 word 的地址
        if n_diff > 0:
            first_diff = int(np.argmax(diff_mask))
            cocotb.log.warning(
                f"[pre-q] first diff byte at compute-side 0x{first_diff:04x}")

        return

    cocotb.log.error(
        f"[pre-q] did not hit pc={target_pc} within {max_cycles} cycles")


async def _l1_write_probe(dut, pllu_id=0, max_cycles=800000):
    """两阶段 L1 word 0 写入探针: 稀疏采样 + 触发精确追踪。

    Phase 1 (稀疏): 每 SAMPLE_INTERVAL 周期读 mem[0], 检测变化区间。
    Phase 2 (精确): 检测到变化后, 记录 mem[0] 的后续变化和 portA 写信号。
    因为 Phase 1 已给出 ~SAMPLE_INTERVAL 周期的大致区间, Phase 2 从该区间内
    继续 per-cycle 追踪, 记录所有后续 mem[0] 写入。

    性能: Phase 1 每 SAMPLE_INTERVAL 个 cycle 1 次 VPI 读, 不拖累 ClockCycles。
    """
    SAMPLE_INTERVAL = 128  # Phase 1: 每 128 cycles 采样一次
    PHASE2_WINDOW = 4000   # Phase 2: 检测到清零后 per-cycle 继续追踪
    MAX_DETAILED = 40      # Phase 2 最多记录 N 次变化后停止
    pllu = _pllu(dut, pllu_id)
    l1 = pllu.l1Sram
    clk = dut.clk

    prev_mem0 = None
    prev_mem2048 = None
    last_nonzero_mem0 = None
    cycle = 0
    change_log = []  # (cycle, pc, ab, old, new)

    # ── Phase 1: 稀疏采样, 持续记录所有 mem[0] 变化, 直到检测到全零 ──
    while cycle < max_cycles:
        await ClockCycles(clk, SAMPLE_INTERVAL)
        cycle += SAMPLE_INTERVAL

        try:
            cur_mem0 = int(l1.mem[0].value)
        except Exception:
            continue

        if prev_mem0 is not None and cur_mem0 != prev_mem0:
            pc0 = int(pllu.seq.pc.value)
            ab = int(l1.activeBuf.value)
            cocotb.log.warning(
                f"[L1-PROBE] mem[0] changed (phase1) "
                f"cycle~{cycle} (±{SAMPLE_INTERVAL}) pc={pc0} ab={ab} "
                f"old=0x{prev_mem0:032x} new=0x{cur_mem0:032x}")
            change_log.append((cycle, pc0, ab, prev_mem0, cur_mem0))

            if prev_mem0 != 0 and cur_mem0 == 0:
                # ★ 检测到从非零到全零 → 这就是腐蚀事件
                cocotb.log.warning(
                    f"[L1-PROBE] ★ mem[0] ZEROED! cycle~{cycle} (±{SAMPLE_INTERVAL}) "
                    f"pc={pc0} ab={ab} — entering phase2 per-cycle tracking")
                last_nonzero_mem0 = prev_mem0
                prev_mem0 = cur_mem0
                break
            elif cur_mem0 != 0:
                last_nonzero_mem0 = cur_mem0

        prev_mem0 = cur_mem0
    else:
        cocotb.log.info(f"[L1-PROBE] phase1 done at cycle {cycle}. "
                        f"Total mem[0] changes: {len(change_log)}")
        for c, p, a, o, n in change_log:
            cocotb.log.info(f"  cycle~{c} pc={p} ab={a} 0x{o:032x}→0x{n:032x}")
        return

    # ── Phase 2: per-cycle 精确追踪 (找到清零后, 记录后续变化确认行为) ──
    cocotb.log.info(f"[L1-PROBE] phase2 starts from cycle {cycle}")
    change_count = 0
    for _ in range(PHASE2_WINDOW):
        await RisingEdge(clk)
        cycle += 1

        try:
            cur_mem0 = int(l1.mem[0].value)
        except Exception:
            continue

        if cur_mem0 != prev_mem0:
            pc0 = int(pllu.seq.pc.value)
            slot = _safe_int(l1.slotCounter)
            ab = int(l1.activeBuf.value)
            wr_en = _safe_int(l1.portA_wrEn) or 0
            wr_addr = _safe_int(l1.portA_addr) if wr_en else -1
            wr_data = int(l1.portA_wrData.value) if wr_en else 0
            rmw = _safe_int(l1.seqRmwPending) or 0

            src_parts = []
            if wr_en:
                for name in ('vecFp32WrActive', 'macWrActive', 'vecFp16WrActive',
                             'lutVecWrActive', 'lutWrWordActive', 'lutWrVecActive'):
                    try:
                        if int(getattr(pllu, name).value):
                            src_parts.append(name.replace('Active', ''))
                    except AttributeError:
                        pass
                try:
                    if int(l1.dmaGrantReg.value) and int(l1.io_dmaWr.value):
                        src_parts.append("DMA_A")
                except AttributeError:
                    pass
                if rmw:
                    src_parts.append("seqRMW")

            cocotb.log.warning(
                f"[L1-PROBE] mem[0] changed (phase2) "
                f"cycle={cycle} pc={pc0} slot={slot} ab={ab} "
                f"wrEn={wr_en} wrAddr={wr_addr} "
                f"wrData=0x{wr_data:032x} "
                f"src={'+'.join(src_parts) or 'n/a'} rmw={rmw} "
                f"old=0x{prev_mem0:032x} new=0x{cur_mem0:032x}")
            change_count += 1
            prev_mem0 = cur_mem0

            if change_count >= MAX_DETAILED:
                break

    cocotb.log.info(
        f"[L1-PROBE] phase2 ended at cycle {cycle}, "
        f"{change_count} changes. Change history:")
    for c, p, a, o, n in change_log:
        cocotb.log.info(f"  cycle~{c} pc={p} ab={a} 0x{o:032x}→0x{n:032x}")


async def wait_all_halted(dut, num_pllus: int, max_cycles: int = 2_000_000,
                           barrier_service: "BarrierRefreshService | None" = None):
    """等待所有 PLLU HALT。

    性能设计: 主循环用 `ClockCycles` 批量推进 halt_check_interval 个周期, 不再
    per-cycle tick barrier service。BarrierRefreshService 现在是事件驱动的
    (`RisingEdge(barrier_req/rel)` watcher), 在主循环的 ClockCycles 期间由
    cocotb 事件系统自动唤醒执行。相比 step 62 的 per-cycle 串行设计,
    64-PLLU fullSim 吞吐提升显著。

    Stuck detection (RT-HALT-1 增强, Step 92 → Step 94 修复):
      1) 精确 stuck: 所有 PLLU 的 pc 严格未变化 ≥ stuck_window cycles → raise.
      2) 窄循环 stuck (Step 94 重新启用): pc_spread <= narrow_window 且
         barrier release count (bar_rel) 在 narrow_stall_window cycles 内无推进
         → raise. barrier 推进作为集群 liveness signal (方向 C), 不依赖程序布局,
         避免 Step 93 发现的 max_pc_seen 被 subroutine 池 (pc=1215+) 锁死问题
         — 合法 tight loop 即使 max_pc_seen 不变, 只要 barrier 继续 release
         就证明集群整体在前进, 不是死锁.
      3) 周期性 detailed dump: 每 dump_interval cycles 按 (pc, stall, waitDma,
         barrierLatched) 分组 dump 全 PLLU 状态, 快速诊断 halt 卡点.
    环境变量 RT_HALT_DEBUG=1 → 每 progress_report_interval cycles 额外打印分组快照.

    纯函数等价实现: `sim/test/test_narrow_stall_logic.py::check_narrow_stall_new`
    (附带场景测试验证 legacy 逻辑在 subroutine 布局下误报, 新逻辑不误报).
    """
    report_interval = 50000        # 每 50K cycles 报告一次
    halt_check_interval = 5000     # 批量推进 (L1 probe 在 FallingEdge 独立运行)
    stuck_window = 200000          # 精确 PC 无变化窗口
    narrow_window = 32             # PC 窗口视为"窄循环"的跨度
    # Step 94: 窄循环 liveness 从 max_pc_seen 改为 bar_rel. 阈值选 400000:
    #   - Step 93 1-layer fullsim 实测 rel#14→rel#15 间隔 ~184504 cycles
    #     (FFN-down 4-iter K-tile + post-loop VEC/SILU/LUT). 400k 给 ~2x 余量.
    #   - 若后续更大模型/更深循环出现 >400k 单 barrier 间隔, 需再评估.
    #   - 若 barrier_service=None (如单 PLLU smoke), 自动退化为禁用, 只靠
    #     stuck_window 兜底.
    narrow_stall_window = 400000
    dump_interval = 100000         # 周期性详细 dump 间隔
    debug_mode = bool(os.environ.get("RT_HALT_DEBUG", "0") != "0")
    cycle = 0
    clk = dut.clk

    def _pc_snapshot():
        return tuple(int(_pllu(dut, i).seq.pc.value) for i in range(num_pllus))

    def _count_stalled():
        n_stalled = 0
        n_wait_dma = 0
        n_bar_latched = 0
        for i in range(num_pllus):
            seq = _pllu(dut, i).seq
            try:
                if int(seq.stallWait.value) != 0:
                    n_stalled += 1
                if int(seq.waitDmaLatched.value):
                    n_wait_dma += 1
                if int(seq.barrierLatched.value):
                    n_bar_latched += 1
            except AttributeError:
                pass
        return n_stalled, n_wait_dma, n_bar_latched

    last_snap = None
    last_snap_cycle = 0
    # 窄循环 stuck 检测: 用 bar_rel 推进作为 liveness (Step 94 方向 C).
    # max_pc_seen 仍保留用于信息性 dump, 但不再作为 liveness judge.
    max_pc_seen = 0
    last_max_pc_advance_cycle = 0
    last_bar_rel_seen = (barrier_service.release_count
                         if barrier_service is not None else 0)
    last_bar_rel_advance_cycle = 0
    last_dump_cycle = 0

    while cycle < max_cycles:
        # 批量推进 halt_check_interval 个时钟
        await ClockCycles(clk, halt_check_interval)
        cycle += halt_check_interval

        # 检查是否全部 halted
        all_halted = True
        for i in range(num_pllus):
            if not int(_pllu(dut, i).io_halted.value):
                all_halted = False
                break
        if all_halted:
            cocotb.log.info(f"  all {num_pllus} PLLUs halted at cycle ~{cycle}")
            return cycle

        snap = _pc_snapshot()
        cur_max_pc = max(snap)
        cur_min_pc = min(snap)
        pc_spread = cur_max_pc - cur_min_pc

        # 更新 max_pc 推进时间戳 (只在 max_pc 真正跃变时刷新, 仅信息性)
        if cur_max_pc > max_pc_seen:
            max_pc_seen = cur_max_pc
            last_max_pc_advance_cycle = cycle

        # Step 94: bar_rel 推进作为窄循环检测的 liveness signal.
        if barrier_service is not None:
            cur_bar_rel = barrier_service.release_count
            if cur_bar_rel > last_bar_rel_seen:
                last_bar_rel_seen = cur_bar_rel
                last_bar_rel_advance_cycle = cycle

        # 精确 stuck 检测
        if snap != last_snap:
            last_snap = snap
            last_snap_cycle = cycle
        elif cycle - last_snap_cycle >= stuck_window:
            cocotb.log.error(
                f"STUCK (exact) at cycle {cycle}: PC snapshot unchanged for "
                f"{cycle - last_snap_cycle} cycles")
            _dump_all_pllu_state(dut, num_pllus, label=f"STUCK@cycle{cycle}")
            if barrier_service is not None:
                cocotb.log.error(
                    f"  [barrier_service] req_count={barrier_service.req_count} "
                    f"release_count={barrier_service.release_count} "
                    f"refreshes={len(barrier_service.refresh_events)}")
                if barrier_service.release_log:
                    cocotb.log.error(f"  [release_log] last 8 events:")
                    for evt in barrier_service.release_log[-8:]:
                        cocotb.log.error(f"    {evt}")
            raise RuntimeError(f"PLLUs stuck (exact) at cycle {cycle}")

        # Step 94: 窄循环 stuck 检测 - pc 范围 <= narrow_window 且 bar_rel
        # 在 narrow_stall_window cycles 内未推进 → 集群 liveness 缺失, 判定 stuck.
        # barrier_service 未启用时自动跳过 (此情况只靠 stuck_window 兜底).
        if (barrier_service is not None
                and pc_spread <= narrow_window
                and cycle - last_bar_rel_advance_cycle >= narrow_stall_window):
            cocotb.log.error(
                f"STUCK (narrow loop, bar_rel-liveness) at cycle {cycle}: "
                f"all PCs in [{cur_min_pc}..{cur_max_pc}] (spread={pc_spread} "
                f"<= {narrow_window}), bar_rel unchanged for "
                f"{cycle - last_bar_rel_advance_cycle} cycles (>= "
                f"{narrow_stall_window}), last_bar_rel={last_bar_rel_seen}, "
                f"max_pc_seen={max_pc_seen} (informational)")
            _dump_all_pllu_state(dut, num_pllus,
                                 label=f"NARROW_STUCK@cycle{cycle}")
            cocotb.log.error(
                f"  [barrier_service] req_count={barrier_service.req_count} "
                f"release_count={barrier_service.release_count} "
                f"refreshes={len(barrier_service.refresh_events)}")
            if barrier_service.release_log:
                cocotb.log.error(f"  [release_log] last 8 events:")
                for evt in barrier_service.release_log[-8:]:
                    cocotb.log.error(f"    {evt}")
            raise RuntimeError(
                f"PLLUs stuck (narrow loop [{cur_min_pc}..{cur_max_pc}], "
                f"bar_rel={last_bar_rel_seen}) at cycle {cycle}")

        # 周期性详细 dump (独立于 report_interval, 更低频)
        if cycle - last_dump_cycle >= dump_interval:
            last_dump_cycle = cycle
            n_stalled, n_wait_dma, n_bar_latched = _count_stalled()
            cocotb.log.info(
                f"  [DETAILED cycle {cycle}] pc_range=[{cur_min_pc},{cur_max_pc}] "
                f"spread={pc_spread} max_seen={max_pc_seen} "
                f"stalled={n_stalled}/{num_pllus} "
                f"waitDma={n_wait_dma}/{num_pllus} "
                f"barLatched={n_bar_latched}/{num_pllus}")
            if debug_mode:
                _dump_all_pllu_state(dut, num_pllus,
                                     label=f"PROGRESS@cycle{cycle}")

        # 周期性进度报告
        if cycle % report_interval == 0:
            n_halted = sum(1 for i in range(num_pllus)
                          if int(_pllu(dut, i).io_halted.value))
            pcs = [int(_pllu(dut, i).seq.pc.value) for i in [0, 1, 16, 32, 48, 63]]
            extra = ""
            if barrier_service is not None:
                extra = (f" bar_req={barrier_service.req_count}"
                         f" bar_rel={barrier_service.release_count}"
                         f" refresh={len(barrier_service.refresh_events)}")
            n_stalled, n_wait_dma, n_bar_latched = _count_stalled()
            cocotb.log.info(
                f"  cycle {cycle}: {n_halted}/{num_pllus} halted, "
                f"PCs=[{pcs[0]},{pcs[1]},{pcs[2]},{pcs[3]},{pcs[4]},{pcs[5]}]"
                f" pc_range=[{cur_min_pc},{cur_max_pc}] max_seen={max_pc_seen} "
                f"stall={n_stalled} waitDma={n_wait_dma} barLatched={n_bar_latched}"
                f"{extra}")

    # 超时诊断
    _dump_all_pllu_state(dut, num_pllus, label=f"TIMEOUT@cycle{cycle}")
    raise TimeoutError(f"PLLUs did not halt within {max_cycles} cycles")


# ── Fixture 生成与加载 ──

def generate_fixture(model_id: str, prompt: str, max_tokens: int,
                     output_dir: Path, chat: bool = False):
    """在 venv 子进程中生成 RTL fixture"""
    cmd = [
        str(VENV_PYTHON),
        str(ROOT / "scripts" / "prepare_rtl_fixture.py"),
        "--model-id", model_id,
        "--prompt", prompt,
        "--max-tokens", str(max_tokens),
        "--output-dir", str(output_dir),
    ]
    if chat:
        cmd.append("--chat")
    env = os.environ.copy()
    env.pop("PYTHONPATH", None)
    subprocess.run(cmd, check=True, cwd=str(ROOT), env=env)


def load_fixture(fixture_dir: Path) -> dict:
    meta = json.loads((fixture_dir / "meta.json").read_text())
    n = meta["num_pllus"]
    dma_bases_per_layer_path = fixture_dir / "dma_bases_per_layer.npy"
    fixture = {
        "meta": meta,
        "dram": (fixture_dir / "dram.bin").read_bytes(),
        "l2": (fixture_dir / "l2.bin").read_bytes(),
        "iram": np.fromfile(fixture_dir / "iram.bin", dtype=np.uint32).tolist(),
        "l1_images": [(fixture_dir / f"l1_{i}.bin").read_bytes() for i in range(n)],
        "regs": [np.load(fixture_dir / f"regs_{i}.npy").tolist() for i in range(n)],
        "dma_bases": [np.load(fixture_dir / f"dma_bases_{i}.npy").tolist() for i in range(n)],
        "ref_tokens": meta["ref_tokens"],
        "fixture_dir": fixture_dir,
    }
    if dma_bases_per_layer_path.exists():
        # shape: [num_layers, num_pllus, 3]
        fixture["dma_bases_per_layer"] = np.load(dma_bases_per_layer_path)
    # 逐层参考 hidden states
    ref_layer_hidden = {}
    for layer_idx in range(meta.get("num_layers", 0)):
        p = fixture_dir / f"ref_hidden_layer_{layer_idx}.npy"
        if p.exists():
            ref_layer_hidden[layer_idx] = np.load(p)
    fixture["ref_layer_hidden"] = ref_layer_hidden
    return fixture


# ── 预加载 ──

async def preload_all(dut, fixture: dict):
    """零时钟预加载所有内存 + 1 个 clock edge 刷新"""
    n = fixture["meta"]["num_pllus"]

    # DRAM — 4× SimDram, 每个通道写入相同权重数据
    # (编译器尚未实现 per-chip 分片, 所有通道暂时加载相同数据)
    for sd_name in ["simDram_0", "simDram_1_1", "simDram_2_1", "simDram_3_1"]:
        try:
            sd = getattr(dut, sd_name)
            _write_mem(sd.mem, 0, fixture["dram"])
        except AttributeError:
            # 旧版单 SimDram
            _write_mem(dut.simDram_0.mem, 0, fixture["dram"])
            break

    # L2 (bank-aware symbol write)
    cocotb.log.info(f"  writing L2 ({len(fixture['l2'])} bytes)...")
    _write_l2(dut, 0, fixture["l2"])

    # Per-PLLU: IRAM + L1
    for i in range(n):
        pllu = _pllu(dut, i)
        # IRAM
        for idx, word in enumerate(fixture["iram"]):
            pllu.seq.iram[idx].value = int(word)
        # L1
        _write_mem(pllu.l1Sram.mem, 0, fixture["l1_images"][i])

    # 刷新
    await RisingEdge(dut.clk)


async def preload_regs(dut, fixture: dict):
    """通过直接信号访问设置寄存器 (SeqRegFile 展开 regs_0..15)
    同时初始化 per-PLLU DMA 基地址 (plluDmaBaseRegs)。
    """
    n = fixture["meta"]["num_pllus"]
    cluster = dut.socCore.plluCluster_1
    for i in range(n):
        pllu = _pllu(dut, i)
        regs = fixture["regs"][i]
        rf = pllu.seq.regFile
        for r_idx, val in enumerate(regs):
            if r_idx == 0:
                continue  # R0 = 0 (硬件)
            getattr(rf, f"regs_{r_idx}").value = int(val) & 0xFFFF
        # Per-PLLU DMA base regs (WEIGHT=0, KV=1, ACT=2)
        # fixture["dma_bases"][i] = [weight_base, kv_base, act_base]
        dma_bases = fixture["dma_bases"][i]
        for sel in range(3):
            if sel < len(dma_bases):
                getattr(cluster, f"plluDmaBaseRegs_{i}_{sel}").value = int(dma_bases[sel]) & 0xFFFFFFFF
    await RisingEdge(dut.clk)
    cocotb.log.info(f"  regs + DMA bases loaded for {n} PLLUs")
    # 预加载验证: 读回 PLLU 0 的 L1 word 0 确认 XMR 写入正确
    verify_word = int(_pllu(dut, 0).l1Sram.mem[0].value)
    expected = int.from_bytes(fixture["l1_images"][0][:16], "little")
    if verify_word == expected:
        cocotb.log.info(f"  L1 preload verify OK: mem[0]=0x{verify_word:032x}")
    else:
        cocotb.log.error(
            f"  L1 preload MISMATCH: mem[0]=0x{verify_word:032x} "
            f"expected=0x{expected:032x}")


# ── Barrier refresh service（模拟 Python Tile 的 host 端 barrier hooks）──

# ATTN 运行时 marker (compiler/python/pllu_compiler/core/attention_layout.py)
_ATTN_Q_HEAD_REMAP_MARKER = 0x1E01
_ATTN_K_HEAD_REMAP_MARKER = 0x1E02
_ATTN_V_HEAD_REMAP_MARKER = 0x1E03
_ATTN_OUTPUT_CONCAT_MARKER = 0x1E04
# GPT-NeoX parallel residual (少数模型用; Pythia-70m 就是 gpt_neox 但非 parallel)
_PARALLEL_REFRESH_SLOT1_MARKER = 0x1E11
_PARALLEL_REFRESH_SLOT2_MARKER = 0x1E12


def _decode_barrier_imm(instruction_word: int) -> int | None:
    """仅解 BARRIER 指令的 imm 字段 (opcode=0x1E, imm 在低 14 bit)。"""
    opcode = (instruction_word >> 26) & 0x3F
    if opcode != 0x1E:
        return None
    return instruction_word & 0x3FFF


class BarrierRefreshService:
    """事件驱动的 host 端 barrier hooks。

    职责：
      1) 监听 `pllus_0_io_barrierReq` 上升沿 → 解码 PC 处的 BARRIER 指令得到 imm
      2) 监听 `barrier.io_released` 上升沿 → 基于 imm 执行 host 操作：
         - hidden_dim / ffn_dim → 从各 PLLU L1[0x0000] gather shard 写回 L2[0x000000]
         - ATTN_Q/K/V_REMAP → （TODO: Pythia 目前不触发, Qwen/SmolLM2 才会需要）

    设计: 用两个 `RisingEdge(signal)` 协程, 事件驱动 — 只在信号变化时被唤醒。
    主循环 `wait_all_halted` 用 `ClockCycles` 批量推进, 不再 per-cycle tick。
    相比 step 62 的 per-cycle tick 设计, 事件驱动使 PyPython 主循环仅在 halt
    check 和 barrier 事件时被唤醒, 64-PLLU fullSim 吞吐提升约 10-50x。
    """

    def __init__(self, dut, instructions: list[int], hidden_dim: int, ffn_dim: int,
                 num_pllus: int = NUM_PLLUS, debug: bool = False,
                 num_heads: int = 0, num_kv_heads: int = 0, head_dim: int = 0):
        self.dut = dut
        self.instructions = instructions
        self.hidden_dim = int(hidden_dim)
        self.ffn_dim = int(ffn_dim)
        self.num_pllus = num_pllus
        self.debug = debug
        # Attention remap config (RT-FULL-6)
        self.num_heads = int(num_heads)
        self.num_kv_heads = int(num_kv_heads) or self.num_heads
        self.head_dim = int(head_dim)
        self.refresh_events: list[tuple[int, int]] = []  # (wall_t, imm) — wall_t 是占位
        self.release_log: list[str] = []  # 诊断: 每次 release 的上下文 (仅 debug)
        self.release_count = 0
        self.req_count = 0
        self._pending_imm: int | None = None
        # 热路径信号句柄
        cluster = dut.socCore.plluCluster_1
        self._cluster = cluster
        self._req_sig = cluster.pllus_0_io_barrierReq
        self._rel_sig = cluster.barrier_io_released
        self._pc_sig = _pllu(dut, 0).seq.pc
        # 诊断: BarrierTree 内部 Reg (可选)
        try:
            self._barrier_arrived_sig = cluster.barrier.arrivedReg
        except AttributeError:
            self._barrier_arrived_sig = None
        # 后台 watcher tasks
        self._req_task = None
        self._rel_task = None
        self._stop = False
        # 初始化 barrierReset 为 0
        try:
            dut.io_barrierReset.value = 0
        except AttributeError:
            cocotb.log.warning("dut.io_barrierReset 不存在 — 需要 RT-FULL-5 Scala 改动 + Verilog regen")

    def start(self):
        """启动 req/rel 两个事件驱动的 watcher 协程。"""
        self._stop = False
        self._req_task = cocotb.start_soon(self._req_watcher())
        self._rel_task = cocotb.start_soon(self._rel_watcher())

    def stop(self):
        """停止 watcher。"""
        self._stop = True
        for t in (self._req_task, self._rel_task):
            if t is not None:
                try:
                    t.kill()
                except Exception:
                    pass

    def _do_input_refresh(self, full_dim: int, l2_offset: int = 0):
        if full_dim <= 0 or full_dim % self.num_pllus != 0:
            return
        local_dim = full_dim // self.num_pllus
        shard_bytes = local_dim * 2
        if shard_bytes == 0:
            return
        full = bytearray()
        for i in range(self.num_pllus):
            full.extend(_read_l1_compute(self.dut, i, 0x0000, shard_bytes))
        if self.debug and self.release_count <= 6:
            arr = np.frombuffer(bytes(full), dtype=np.float16)
            # 诊断: 读对面半区看数据是否在另一侧
            alt_full = bytearray()
            abufs = []
            for i in range(min(4, self.num_pllus)):
                pllu = _pllu(self.dut, i)
                ab = int(pllu.l1Sram.activeBuf.value)
                abufs.append(ab)
                # 读 OTHER side: 翻转 activeBuf
                alt_phys = 0x0000 ^ ((1 - ab) << 15)
                alt_word = alt_phys >> 4
                alt_full.extend(_read_mem(pllu.l1Sram.mem, alt_word, shard_bytes))
            alt_arr = np.frombuffer(bytes(alt_full), dtype=np.float16)
            # 直接读 raw physical words 确认 compute 输出
            pllu0 = _pllu(self.dut, 0)
            raw_w0 = int(pllu0.l1Sram.mem[0].value)
            raw_w2048 = int(pllu0.l1Sram.mem[2048].value)
            # dump 关键 word: output, gamma/bias (R12=2320→byte37120→word2320), residual
            # VEC_OP addr = Reg * 16; mapAddr(byte_addr) → word_addr = byte >> 4
            # R5 = output addr (likely 0 → word 0)
            # R12 = 2320 → byte 37120 → word 2320 (gamma/bias for rmsnorm)
            for w, label in [(0,"output"),(256,"residual"),
                             (2320,"gamma_R12_2320"),(2321,"gamma+1"),
                             (272,"scratch"),(512,"weight_start")]:
                if w < 4096:
                    v = int(pllu0.l1Sram.mem[w].value)
                    cocotb.log.info(f"    PLLU0 mem[{w}]({label})=0x{v:032x} {'ZERO' if v==0 else ''}")
            # Also dump R5 output area neighbors
            for w in [1, 2, 3, 4]:
                v = int(pllu0.l1Sram.mem[w].value)
                if v != 0:
                    cocotb.log.info(f"    PLLU0 mem[{w}]=0x{v:032x}")
            nz_first = 0
            nz_second = 0
            for w in range(2048):
                if int(pllu0.l1Sram.mem[w].value) != 0:
                    nz_first += 1
            for w in range(2048, 4096):
                if int(pllu0.l1Sram.mem[w].value) != 0:
                    nz_second += 1
            cocotb.log.info(f"    PLLU0 half summary: first_half nonzero={nz_first}/2048, second_half nonzero={nz_second}/2048")
            cocotb.log.info(
                f"  [refresh] dim={full_dim} rel#{self.release_count} "
                f"compute_side first8={arr[:8].tolist()} nonzero={np.count_nonzero(arr)}/{len(arr)} "
                f"activeBufs={abufs} "
                f"OTHER_side first8={alt_arr[:8].tolist()} nonzero={np.count_nonzero(alt_arr)}/{len(alt_arr)} "
                f"raw_mem[0]=0x{raw_w0:032x} raw_mem[2048]=0x{raw_w2048:032x}")
        _write_l2_block(self.dut, l2_offset, bytes(full))

    async def _req_watcher(self):
        """监听 PLLU 0 的 barrierReq 上升沿, 解码 imm 并记录。"""
        req_sig = self._req_sig
        pc_sig = self._pc_sig
        instr = self.instructions
        while not self._stop:
            await RisingEdge(req_sig)
            self.req_count += 1
            pc = int(pc_sig.value)
            for cand_pc in (pc, max(pc - 1, 0), max(pc - 2, 0)):
                if 0 <= cand_pc < len(instr):
                    dec = _decode_barrier_imm(int(instr[cand_pc]))
                    if dec is not None:
                        self._pending_imm = dec
                        break

    async def _rel_watcher(self):
        """监听 BarrierTree.io_released 上升沿, 执行 host 端 refresh。"""
        rel_sig = self._rel_sig
        while not self._stop:
            await RisingEdge(rel_sig)
            self.release_count += 1
            pending = self._pending_imm
            if self.debug:
                pllu0 = _pllu(self.dut, 0)
                w0 = int(pllu0.l1Sram.mem[0].value)
                ab = int(pllu0.l1Sram.activeBuf.value)
                _attn_markers = {_ATTN_Q_HEAD_REMAP_MARKER: 'Q',
                                 _ATTN_K_HEAD_REMAP_MARKER: 'K',
                                 _ATTN_V_HEAD_REMAP_MARKER: 'V',
                                 _ATTN_OUTPUT_CONCAT_MARKER: 'CONCAT'}
                if pending in (self.hidden_dim, self.ffn_dim):
                    refresh_label = 'YES'
                elif pending in _attn_markers:
                    refresh_label = f'ATTN_{_attn_markers[pending]}'
                else:
                    refresh_label = 'no'
                msg = (f"rel#{self.release_count} imm=0x{(pending or 0):04x} "
                       f"pllu0_pc={int(self._pc_sig.value)} "
                       f"activeBuf={ab} mem[0]=0x{w0:032x}"
                       f" refresh={refresh_label}")
                self.release_log.append(msg)
                cocotb.log.info(f"  [barrier] {msg}")
            if pending is not None:
                self.refresh_events.append((self.release_count, pending))
                if pending == self.hidden_dim and self.hidden_dim % self.num_pllus == 0:
                    self._do_input_refresh(self.hidden_dim, 0)
                elif pending == self.ffn_dim and self.ffn_dim % self.num_pllus == 0:
                    self._do_input_refresh(self.ffn_dim, 0)
                elif pending == _ATTN_Q_HEAD_REMAP_MARKER:
                    self._remap_attention_projection("q")
                elif pending == _ATTN_K_HEAD_REMAP_MARKER:
                    self._remap_attention_projection("k")
                elif pending == _ATTN_V_HEAD_REMAP_MARKER:
                    self._remap_attention_projection("v")
                elif pending == _ATTN_OUTPUT_CONCAT_MARKER:
                    self._concat_attention_outputs()
                self._pending_imm = None


    # ── Attention remap / concat (RT-FULL-6, 移植自 sim/tile.py) ──

    def _aligned16(self, n: int) -> int:
        return ((n + 15) // 16) * 16

    def _head_bytes(self) -> int:
        return self._aligned16(self.head_dim * 2)

    def _gather_l1_vector(self, full_dim: int, src_addr: int = 0) -> np.ndarray:
        """从各 PLLU 的 L1 compute-side 重建完整向量 (与 tile._gather_l1_vector 对等)。"""
        local_dim = full_dim // self.num_pllus
        shard_bytes = local_dim * 2
        shards = []
        for i in range(self.num_pllus):
            shard = _read_l1_compute(self.dut, i, src_addr, shard_bytes)
            shards.append(np.frombuffer(shard, dtype=np.float16).copy())
        return np.concatenate(shards)

    def _write_attn_head_buf(self, pllu_id: int, buf_offset: int, head_vec: np.ndarray):
        """写入 per-PLLU L2 attention head buffer (与 tile._write_attention_head_buffer 对等)。

        L2Layout: attention_headbuf_base = 0x0F0000, stride = 1024 per PLLU
        """
        hb = self._head_bytes()
        buf = np.zeros(hb // 2, dtype=np.float16)
        buf[:self.head_dim] = head_vec.astype(np.float16)
        # 使用 L2Layout 的 attention headbuf 地址, 不是 dma.base_regs[2]
        ATTN_HEADBUF_BASE = 0x0F0000
        ATTN_HEADBUF_STRIDE = 1024
        headbuf_base = ATTN_HEADBUF_BASE + pllu_id * ATTN_HEADBUF_STRIDE
        _write_l2_block(self.dut, headbuf_base + buf_offset, buf.tobytes())

    def _remap_attention_projection(self, kind: str):
        """把分布式 q/k/v 投影结果重排到 per-PLLU L2 head buffer。"""
        if self.num_heads == 0 or self.head_dim == 0:
            return
        hd = self.head_dim
        hb = self._head_bytes()
        src_addr = 0  # 投影输出在 L1[0x0000]

        if kind == "q":
            full_dim = self.num_heads * hd
            full_vec = self._gather_l1_vector(full_dim, src_addr)
            heads = full_vec.reshape(self.num_heads, hd)
            zero = np.zeros(hd, dtype=np.float16)
            for pid in range(self.num_pllus):
                q_head = pid if pid < self.num_heads else None
                head_vec = heads[q_head] if q_head is not None else zero
                self._write_attn_head_buf(pid, 0, head_vec)  # Q at offset 0
        elif kind == "k":
            full_dim = self.num_kv_heads * hd
            full_vec = self._gather_l1_vector(full_dim, src_addr)
            heads = full_vec.reshape(self.num_kv_heads, hd)
            group = max(1, self.num_heads // self.num_kv_heads)
            for pid in range(self.num_pllus):
                kv_head = min(pid // group, self.num_kv_heads - 1) if pid < self.num_heads else 0
                self._write_attn_head_buf(pid, hb, heads[kv_head])  # K at offset hb
        elif kind == "v":
            full_dim = self.num_kv_heads * hd
            full_vec = self._gather_l1_vector(full_dim, src_addr)
            heads = full_vec.reshape(self.num_kv_heads, hd)
            group = max(1, self.num_heads // self.num_kv_heads)
            for pid in range(self.num_pllus):
                kv_head = min(pid // group, self.num_kv_heads - 1) if pid < self.num_heads else 0
                self._write_attn_head_buf(pid, 2 * hb, heads[kv_head])  # V at offset 2*hb

        if self.debug:
            cocotb.log.info(f"  [attn] remap {kind} done (heads={self.num_heads}, "
                            f"kv={self.num_kv_heads}, hd={hd})")
            # RT-FULL-6 调试: 在每个 remap 点 dump pllu0 L1[0] + scratch@0x11e0
            try:
                h0 = _read_l1_compute(self.dut, 0, 0, 128)
                h0_fp16 = np.frombuffer(h0, dtype=np.float16)
                nz = int(np.count_nonzero(h0_fp16))
                cocotb.log.info(
                    f"    [pllu0 head0@0x0000 post-{kind}] nz={nz}/64 "
                    f"w0={[round(float(x),4) for x in h0_fp16[:8]]}")
                sc = _read_l1_compute(self.dut, 0, 0x011e * 16, 128)
                sc_fp16 = np.frombuffer(sc, dtype=np.float16)
                nz_s = int(np.count_nonzero(sc_fp16))
                cocotb.log.info(
                    f"    [pllu0 scratch@0x011e post-{kind}] nz={nz_s}/64 "
                    f"w0={[round(float(x),4) for x in sc_fp16[:8]]}")
            except Exception as e:
                cocotb.log.warning(f"    [rt-full-6 diag fail] {e}")

    def _concat_attention_outputs(self):
        """把活跃 PLLU 的 head 输出拼回 hidden 向量, 写到 L2[0]。"""
        if self.num_heads == 0 or self.head_dim == 0:
            return
        hd = self.head_dim
        heads = []
        for pid in range(min(self.num_heads, self.num_pllus)):
            shard = _read_l1_compute(self.dut, pid, 0, hd * 2)
            arr = np.frombuffer(shard, dtype=np.float16).copy()[:hd]
            heads.append(arr)
            # 诊断: 打印每个 head 的摘要
            nz = int(np.count_nonzero(arr))
            pllu = _pllu(self.dut, pid)
            ab = int(pllu.l1Sram.activeBuf.value)
            cocotb.log.info(
                f"  [attn-concat] pllu{pid} activeBuf={ab} "
                f"first4={arr[:4].tolist()} nonzero={nz}/{hd}")
            # RT-FULL-6 调试: pllu0 word-level dump + 关键 scratch 区
            if pid == 0:
                # 8 words × 8 FP16 = 64 elements
                for w in range(8):
                    w_bytes = shard[w*16:(w+1)*16]
                    w_fp16 = np.frombuffer(w_bytes, dtype=np.float16).tolist()
                    nz_w = int(np.count_nonzero(w_fp16))
                    cocotb.log.info(
                        f"    [head0 word{w}] nz={nz_w}/8 vals={[round(x,4) for x in w_fp16]}")
                # 读取 scratch 区 0x011e-0x012e (FP32 中间累加), 16 words
                scratch = _read_l1_compute(self.dut, 0, 0x011e * 16, 16 * 16)
                scratch_fp32 = np.frombuffer(scratch, dtype=np.float32)
                nz_s = int(np.count_nonzero(scratch_fp32))
                cocotb.log.info(
                    f"    [scratch@0x011e 32xFP32] nz={nz_s}/32 "
                    f"first8={[round(x,4) for x in scratch_fp32[:8].tolist()]} "
                    f"last8={[round(x,4) for x in scratch_fp32[-8:].tolist()]}")
                # R14 scale factor 地址 0x0110
                r14 = _read_l1_compute(self.dut, 0, 0x0110 * 16, 16)
                r14_fp16 = np.frombuffer(r14, dtype=np.float16).tolist()
                cocotb.log.info(
                    f"    [scale@0x0110 8xFP16] vals={[round(x,4) for x in r14_fp16]}")
                # V DMA 目标诊断: v_dma_slot_base=0x116, 8 chunks
                # DMA 侧 (compute 地址 = dma_visible = 0x116^0x800=0x916)
                for vc in range(min(2, 8)):  # 只看前 2 chunks
                    dma_slot = 0x116 + vc
                    comp_slot = dma_slot ^ 0x800  # _dma_visible_slot
                    v_comp = _read_l1_compute(self.dut, 0, comp_slot * 16, 16)
                    v_fp16 = np.frombuffer(v_comp, dtype=np.float16).tolist()
                    nz_v = int(np.count_nonzero(v_fp16))
                    cocotb.log.info(
                        f"    [v_dma compute@0x{comp_slot:04x} (dma@0x{dma_slot:04x})] "
                        f"nz={nz_v}/8 vals={[round(x,4) for x in v_fp16]}")
                # 全 scratch 区域: 0x110-0x130 (DMA + compute 双侧)
                for probe_base, label in [(0x110, "compute"), (0x110 ^ 0x800, "dma_vis")]:
                    full = _read_l1_compute(self.dut, 0, probe_base * 16, 4 * 16)
                    full_fp16 = np.frombuffer(full, dtype=np.float16)
                    nz_f = int(np.count_nonzero(full_fp16))
                    cocotb.log.info(
                        f"    [scratch_full@0x{probe_base:04x} ({label})] "
                        f"nz={nz_f}/{len(full_fp16)} "
                        f"first8={[round(x,4) for x in full_fp16[:8].tolist()]}")
        if not heads:
            return
        full_vec = np.concatenate(heads).astype(np.float16)
        nz_total = int(np.count_nonzero(full_vec))
        _write_l2_block(self.dut, 0, full_vec.tobytes())
        cocotb.log.info(
            f"  [attn] concat done ({len(heads)} heads → {len(full_vec)} elems, "
            f"nonzero={nz_total}/{len(full_vec)})")


# ── Hidden state 读回 ──

def read_hidden_state(dut, num_pllus: int, hidden_dim: int) -> np.ndarray:
    """从各 PLLU L1[0x0000] (逻辑地址) 读回 hidden state 并拼接

    L1 双缓冲: 逻辑地址 0x0000 → 物理地址 0x0000 ^ (active_buf << 15)
    必须根据 activeBuf 映射到正确的半区 (compute side)。
    """
    local_dim = hidden_dim // num_pllus
    hidden = np.zeros(hidden_dim, dtype=np.float16)
    for i in range(num_pllus):
        pllu = _pllu(dut, i)
        active_buf = int(pllu.l1Sram.activeBuf.value)
        # 逻辑地址 0 → 物理 word 地址: bit15 ^ active_buf
        # 物理 word 索引 = (active_buf << 11) (0 或 0x800, 因为 L1=64KB=4096 words)
        phys_word_base = active_buf << 11  # 32KB 半区 = 2048 words = 0x800
        data = _read_mem(pllu.l1Sram.mem, phys_word_base, local_dim * 2)
        hidden[i * local_dim:(i + 1) * local_dim] = np.frombuffer(data, dtype=np.float16)
    return hidden


# ── Smoke tests ──

@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_reset(dut):
    """Smoke: PlluFullSimTop 能正常复位"""
    await reset_dut(dut)
    assert int(dut.io_led.value) == 0
    cocotb.log.info("smoke reset PASS")


@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_start_pllu(dut):
    """Smoke: 验证 PLLU 可以启动并 HALT"""
    await reset_dut(dut)

    # 加载一条 HALT 指令到 PLLU 0
    _pllu(dut, 0).seq.iram[0].value = 0  # NOP 或看 HALT opcode
    await RisingEdge(dut.clk)

    # HALT opcode (opcode=0x3F, 全 1 的 6-bit opcode)
    from sim.isa import Opcode, Instruction, encode
    halt_word = encode(Instruction(opcode=Opcode.HALT, dst=0, src1=0, src2=0, imm=0))
    _pllu(dut, 0).seq.iram[0].value = int(halt_word)
    await RisingEdge(dut.clk)

    # 方法 1: 直接写 running
    seq0 = _pllu(dut, 0).seq
    cocotb.log.info(f"before: running={int(seq0.running.value)} halted={int(seq0.haltedReg.value)}")
    seq0.running.value = 1
    await RisingEdge(dut.clk)
    cocotb.log.info(f"after 1 edge: running={int(seq0.running.value)} halted={int(seq0.haltedReg.value)}")
    await RisingEdge(dut.clk)
    cocotb.log.info(f"after 2 edges: running={int(seq0.running.value)} halted={int(seq0.haltedReg.value)}")
    await RisingEdge(dut.clk)
    cocotb.log.info(f"after 3 edges: running={int(seq0.running.value)} halted={int(seq0.haltedReg.value)}")


@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_dma_diag(dut):
    """Smoke: 诊断 DMA 链路 — 检查 DmaController 和 SimDram 交互"""
    await reset_dut(dut)

    # 预加载 DRAM 一些数据
    dut.simDram_0.mem[0].value = 0xAAAABBBBCCCCDDDD_1111222233334444
    await RisingEdge(dut.clk)

    # 检查 DmaController 和 SimDram 信号
    soc = dut.socCore
    cocotb.log.info("DMA/SimDram 信号诊断:")
    for sig_name in ["dmaController_1_io_dramReq", "dmaController_1_io_dramWr",
                     "dmaController_1_io_dramAddr", "dmaController_1_io_dramGrant",
                     "simDram_1_io_dmaReq", "simDram_1_io_dmaGrant"]:
        try:
            val = int(getattr(soc, sig_name).value)
            cocotb.log.info(f"  {sig_name} = {val:#x}")
        except AttributeError:
            cocotb.log.warning(f"  {sig_name} NOT FOUND")

    # 检查是否存在信号连接问题
    # PlluSocCore 中: io.dram.req → simDram.io.dmaReq
    # 但 PlluSimTop 用 Mux(inReset, ...) 包装了
    try:
        cocotb.log.info(f"  socCore.io_dram_req exists: checking top-level wires")
        for attr in dir(soc):
            if "dram" in attr.lower() and ("req" in attr.lower() or "grant" in attr.lower()):
                cocotb.log.info(f"    {attr}")
    except Exception as e:
        cocotb.log.error(f"  exploration failed: {e}")

    # 加载一个简单的 DMA_REQ 指令到 PLLU 0
    from sim.isa import Opcode, Instruction, encode
    # DMA_REQ: src1=R7(srcOffset), src2=R8(dstAddr), imm=length
    # 先设置 DMA base 寄存器
    # 但这需要通过 DmaController MMIO...

    # 更简单: 启动 PLLU 跑一小段程序，观察 DMA 信号
    pllu0 = _pllu(dut, 0)
    # HALT 指令
    halt = encode(Instruction(opcode=Opcode.HALT, dst=0, src1=0, src2=0, imm=0))
    # NOP (LOAD_IMM R0, 0)
    nop = encode(Instruction(opcode=Opcode.LOAD_IMM, dst=0, src1=0, src2=0, imm=0))
    pllu0.seq.iram[0].value = int(nop)
    pllu0.seq.iram[1].value = int(halt)
    await RisingEdge(dut.clk)

    # 启动 PLLU 0
    pllu0.seq.running.value = 1
    for _ in range(20):
        await RisingEdge(dut.clk)

    cocotb.log.info(f"PLLU 0: running={int(pllu0.seq.running.value)}, "
                    f"halted={int(pllu0.io_halted.value)}, "
                    f"pc={int(pllu0.seq.pc.value)}")

    # 现在用实际的 Pythia 微程序，看前几条指令能不能跑
    # 先看 DMA 相关信号的中间状态
    cocotb.log.info("DMA after NOP+HALT test:")
    for sig_name in ["dmaController_1_io_dramReq", "dmaController_1_io_dramGrant"]:
        try:
            val = int(getattr(soc, sig_name).value)
            cocotb.log.info(f"  {sig_name} = {val}")
        except AttributeError:
            pass

    # 手动测试 SimDram DMA 端口: 发一个 req，看 grant 是否返回
    cocotb.log.info("Manual SimDram DMA test:")
    sd = dut.simDram_1
    # 读请求
    sd.io_dmaReq.value = 1
    sd.io_dmaWr.value = 0
    sd.io_dmaAddr.value = 0
    await RisingEdge(dut.clk)
    grant = int(sd.io_dmaGrant.value)
    rddata = int(sd.io_dmaRdData.value)
    cocotb.log.info(f"  req=1: grant={grant}, rddata={rddata:#034x}")
    sd.io_dmaReq.value = 0
    await RisingEdge(dut.clk)
    grant2 = int(sd.io_dmaGrant.value)
    cocotb.log.info(f"  req=0: grant={grant2}")

    # 检查 DmaController FSM 状态
    dc = soc.dmaController_1
    for sig in ["io_dramReq", "io_dramGrant", "io_dramAddr", "io_l2Req", "io_l2Grant",
                "io_l1Req_0", "io_l1Grant_0"]:
        try:
            cocotb.log.info(f"  DC.{sig} = {int(getattr(dc, sig).value)}")
        except AttributeError:
            cocotb.log.warning(f"  DC.{sig} NOT FOUND")

    # 检查 DmaRequestArbiter
    try:
        arb = soc.dmaRequestArbiter_1
        cocotb.log.info(f"  DmaArb: io_out_req={int(arb.io_out_req.value)}")
    except AttributeError:
        cocotb.log.warning("  DmaRequestArbiter not accessible")

    cocotb.log.info("DMA diag DONE")


@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_signal_paths(dut):
    """Smoke: 验证 Verilator 内部信号路径可达"""
    await reset_dut(dut)

    # SimDram
    test_val = 0xDEADBEEF_CAFEBABE_12345678_9ABCDEF0
    dut.simDram_0.mem[0].value = test_val
    await RisingEdge(dut.clk)
    assert int(dut.simDram_0.mem[0].value) == test_val
    cocotb.log.info("SimDram OK")

    # L1
    pllu0 = _pllu(dut, 0)
    pllu0.l1Sram.mem[0].value = test_val
    await RisingEdge(dut.clk)
    assert int(pllu0.l1Sram.mem[0].value) == test_val
    cocotb.log.info("L1 OK")

    # IRAM
    pllu0.seq.iram[0].value = 0xDEADBEEF
    await RisingEdge(dut.clk)
    assert int(pllu0.seq.iram[0].value) == 0xDEADBEEF
    cocotb.log.info("IRAM OK")

    # halted
    cocotb.log.info(f"halted={int(pllu0.io_halted.value)}")
    cocotb.log.info("signal paths PASS")


# ── 模型测试 ──

@cocotb.test(timeout_time=25200, timeout_unit="sec")  # 7h (RT-FFN-1 Step 95)
async def test_pythia_70m_single_token(dut):
    """Pythia-70m: 单 token RTL vs Python sim 对齐

    Pythia-70m 是 attention 模型, 编译器只产出单层微码 (参考
    compile_model.py:1091)。本测试按 Python sim run_inference.py 的 per-layer
    loop 模式驱动：每层 = reset sequencer state + 更新 DMA base + start + wait_halt。
    层内多轮 BARRIER 由 BarrierRefreshService 后台协程处理 (见其 docstring)。
    """
    if not VENV_PYTHON.exists():
        cocotb.log.warning("compiler venv not found, skipping")
        return

    await reset_dut(dut)

    # Step 138: 支持 RTL_FIXTURE_DIR 环境变量复用已生成 fixture (避免重复 compile)
    import contextlib as _contextlib
    _preexisting = os.environ.get("RTL_FIXTURE_DIR")
    _ctx = (_contextlib.nullcontext(_preexisting) if _preexisting
            else tempfile.TemporaryDirectory())
    with _ctx as tmp:
        if _preexisting:
            fixture_dir = Path(tmp)
            cocotb.log.info(f"reusing fixture from {fixture_dir} (RTL_FIXTURE_DIR)")
        else:
            fixture_dir = Path(tmp) / "fixture"
            cocotb.log.info("generating fixture for Pythia-70m...")
            generate_fixture(
                "EleutherAI/pythia-70m",
                prompt="The capital of France is",
                max_tokens=1,
                output_dir=fixture_dir)
        fixture = load_fixture(fixture_dir)
        meta = fixture["meta"]
        num_pllus = meta["num_pllus"]
        num_layers = meta["num_layers"]

        cocotb.log.info(f"preloading {num_pllus} PLLUs, "
                        f"dram={len(fixture['dram'])/1024/1024:.1f}MB")
        await preload_all(dut, fixture)
        await preload_regs(dut, fixture)

        # Barrier refresh service: 事件驱动 watcher 协程, start() 挂起后自动监听
        service = BarrierRefreshService(
            dut, fixture["iram"],
            hidden_dim=meta["hidden_dim"], ffn_dim=meta.get("ffn_dim", 0),
            num_pllus=num_pllus, debug=True,
            num_heads=meta.get("num_heads", 0),
            num_kv_heads=meta.get("num_kv_heads", 0),
            head_dim=meta.get("head_dim", 0))
        service.start()

        # L1 write probe: FallingEdge 采样精确定位 word 0 覆写源 (RT-FULL-2)
        probe_task = cocotb.start_soon(_l1_write_probe(dut, pllu_id=0, max_cycles=25000))

        # RT-FULL-6 Step 69: pre-Q MAC L1 snapshot + ref 对比
        pre_q_ref = os.environ.get("PRE_Q_REF_NPZ", "/tmp/q_mac_ref.npz")
        pre_q_task = cocotb.start_soon(
            _pre_q_mac_probe(dut, pllu_id=0, target_pc=247,
                             ref_npz=pre_q_ref, max_cycles=200000))
        # RT-FULL-6 Step 70: 多点 trace 探针 (LayerNorm + DMA 上游)
        # RT-FFN-1 (Step 95): max_cycles 扩到 700k 覆盖 FFN + residual (pc=1088)
        trace_task = cocotb.start_soon(
            _multi_pc_trace_probe(dut, pllu_id=0,
                                  ref_npz=pre_q_ref, max_cycles=700000))
        # RT-FFN-2 (Step 109) DMA write event monitor: 证据缺口 — Step 108 测试
        # 证伪了 SWAP guard 假设 (HA). 现在 dump pllu0 在 pc=280..345 (V MAC 区)
        # 的每个 DMA L1 写事件 (req && wr), 看 attn_weights DMA (pc=324) 实际写
        # 到哪个物理地址, 区分:
        #   (a) DMA 写丢失 — 完全无事件
        #   (b) DMA 写错地址 — phys 不是预期
        #   (c) DMA 完成但数据源错 — phys 正确但 data != [0.2776,...]
        dma_task = cocotb.start_soon(
            _dma_write_event_monitor(dut, pllu_id=0,
                                     pc_window=(280, 345),
                                     max_cycles=700000))
        # Step 113: DmaController internal cycle-level probe
        # 缩窄到 V MAC region 的 DMA 区 (pc=320..332), 即 attn_weights DMA + DMA_WAIT
        # 大窗口 (e.g., 240..345) 会在 layer setup DMA 触发千个事件耗光 max_events,
        # 而 V MAC region 在 cycle 110k 附近, 更晚才到.
        dma_int_task = cocotb.start_soon(
            _dma_ctrl_internal_monitor(dut, pllu_id=0,
                                       pc_window=(320, 332),
                                       max_cycles=700000,
                                       max_events=5000))

        # 环境变量控制层数 (快速调试: FULLSIM_MAX_LAYERS=1)
        max_layers_env = os.environ.get("FULLSIM_MAX_LAYERS")
        run_layers = int(max_layers_env) if max_layers_env else num_layers
        run_layers = min(run_layers, num_layers)

        ref_layer_hidden = fixture.get("ref_layer_hidden", {})

        total_cycles = 0
        layer_diffs = []
        try:
            for layer in range(run_layers):
                if layer > 0:
                    cocotb.log.info(f"layer {layer}: resetting sequencer state...")
                    await reset_pllu_state_for_next_layer(dut, num_pllus)
                cocotb.log.info(f"layer {layer}: updating DMA base regs...")
                await update_dma_bases_for_layer(dut, fixture, layer, num_pllus)

                cocotb.log.info(f"layer {layer}: starting PLLUs...")
                await start_pllus(dut, num_pllus)

                cocotb.log.info(f"layer {layer}: waiting for HALT...")
                layer_cycles = await wait_all_halted(
                    dut, num_pllus, max_cycles=1_500_000,
                    barrier_service=service)
                total_cycles += layer_cycles
                cocotb.log.info(
                    f"layer {layer}/{num_layers}: {layer_cycles} cycles, "
                    f"refresh_events={len(service.refresh_events)}, "
                    f"release_count={service.release_count}")

                # 逐层比较
                if layer in ref_layer_hidden:
                    rtl_hidden = read_hidden_state(dut, num_pllus, meta["hidden_dim"])
                    # Step 122: dump RTL layer hidden state 到 /tmp 让外部脚本可对比
                    # HF numpy reference (绕过 Python sim ref)
                    np.save(f"/tmp/rtl_layer_{layer}_hidden.npy", rtl_hidden)
                    cocotb.log.info(
                        f"  [layer {layer}] dumped RTL hidden to /tmp/rtl_layer_{layer}_hidden.npy")
                    ref_h = ref_layer_hidden[layer]
                    if np.array_equal(rtl_hidden, ref_h):
                        cocotb.log.info(f"  [layer {layer}] hidden state MATCH!")
                        layer_diffs.append(0.0)
                    else:
                        diff = np.abs(rtl_hidden.astype(np.float32) - ref_h.astype(np.float32))
                        max_d = float(np.max(diff))
                        n_diff = int(np.sum(rtl_hidden != ref_h))
                        mean_d = float(np.mean(diff))
                        layer_diffs.append(max_d)
                        cocotb.log.warning(
                            f"  [layer {layer}] MISMATCH: {n_diff}/{len(rtl_hidden)} "
                            f"max_diff={max_d:.4f} mean_diff={mean_d:.6f}")
                        # 打印前 5 个差异
                        diff_idxs = np.where(rtl_hidden != ref_h)[0][:5]
                        for idx in diff_idxs:
                            cocotb.log.warning(
                                f"    [{idx}] RTL={rtl_hidden[idx]:.6f} "
                                f"ref={ref_h[idx]:.6f}")
        finally:
            service.stop()
            try:
                probe_task.kill()
            except Exception:
                pass
            try:
                pre_q_task.kill()
            except Exception:
                pass
            try:
                trace_task.kill()
            except Exception:
                pass
            try:
                dma_task.kill()
            except Exception:
                pass
            try:
                dma_int_task.kill()
            except Exception:
                pass

        # 逐层比较摘要
        if layer_diffs:
            cocotb.log.info(
                f"per-layer max_diff: {['%.4f' % d for d in layer_diffs]}")
        cocotb.log.info(f"all layers done, total_cycles={total_cycles}")
        cycles = total_cycles

        # 部分层模式: 只报告逐层比较结果, 不做最终 assert
        if run_layers < num_layers:
            cocotb.log.info(
                f"partial run ({run_layers}/{num_layers} layers), "
                f"skipping final comparison")
            cocotb.log.info(
                f"Pythia-70m partial run done ({total_cycles} cycles)")
            return

        hidden = read_hidden_state(dut, num_pllus, meta["hidden_dim"])
        ref_hidden = np.load(fixture_dir / "ref_hidden_0.npy")

        # 比较
        if np.array_equal(hidden, ref_hidden):
            cocotb.log.info("hidden state bit-exact MATCH!")
        else:
            diff_mask = hidden != ref_hidden
            n_diff = diff_mask.sum()
            max_diff = float(np.max(np.abs(
                hidden.astype(np.float32) - ref_hidden.astype(np.float32))))
            cocotb.log.error(
                f"hidden state MISMATCH: {n_diff}/{len(hidden)} elements, "
                f"max_diff={max_diff}")
            # 打印前几个差异
            for idx in np.where(diff_mask)[0][:10]:
                cocotb.log.error(
                    f"  [{idx}] RTL={hidden[idx]:.6f} ref={ref_hidden[idx]:.6f}")

        np.testing.assert_array_equal(
            hidden, ref_hidden,
            err_msg="RTL hidden state != Python sim reference")

        # LM Head
        lm_head = np.load(fixture_dir / "compiled" / "lm_head.npy").astype(np.float32)
        logits = hidden.astype(np.float32) @ lm_head.T
        rtl_token = int(np.argmax(logits))
        ref_token = fixture["ref_tokens"][0]

        cocotb.log.info(f"RTL token={rtl_token}, ref={ref_token}")
        assert rtl_token == ref_token, f"token mismatch: RTL={rtl_token} ref={ref_token}"

    cocotb.log.info(f"Pythia-70m single token PASS ({cycles} cycles)")
