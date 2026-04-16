"""PlluClusterModelSim 模型级 cocotb 回归

目标:
  1. 验证新增 debug bootstrap 能力:
     - 停机态可写寄存器
     - 可通过 L1 debug 端口写/读回物理地址
  2. 验证 tiny 模型可在 4-PLLU RTL cluster 上完成单 token 前向，
     最终 hidden state 与 Python sim 参考对齐。

说明:
  - DUT 选择 `PlluClusterModelSim`，而不是默认 `PlluCluster`。
    它保留 4 PLLU 规模，但 L1 扩为 64KB，兼容模型运行时固定布局。
  - cluster 不包含 DmaController/L2Sram 顶层，因此 cocotb 侧提供
    最小外设模型:
      * DMA 请求 -> 通过 `dmaL1*` 端口搬运 DRAM/L2/L1
      * L2 直接访问 -> 简单 128-bit 读写 + done 应答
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
from cocotb.triggers import RisingEdge
from sim.isa import Opcode, decode


ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

VENV_PYTHON = ROOT / "compiler" / ".venv311" / "bin" / "python"
HAVE_MODEL_DEPS = VENV_PYTHON.exists()


NUM_PLLUS = 4
PLLU_ADDR_SPACE = 256
DBG_REG_BASE = 0x10
DBG_IRAM_ADDR = 0x80
DBG_IRAM_DATA = 0x84
DBG_L1_ADDR = 0x88
DBG_L1_DATA = 0x8C

L1_SIZE_BYTES = 64 * 1024
L1_HALF_BYTES = L1_SIZE_BYTES // 2
L1_DEBUG_HOLD_CYCLES = 8   # 覆盖完整 0..7 slot 周期，确保命中 slot7
L1_DEBUG_READ_CYCLES = 9   # 命中 slot7 后再给 1 拍 readSync

DMA_DIR_DRAM_TO_L1 = 0
DMA_DIR_L1_TO_DRAM = 1
DMA_DIR_L2_TO_L1 = 2
DMA_DIR_L1_TO_L2 = 3


def cluster_debug_addr(pllu_id: int, offset: int) -> int:
    return (pllu_id << 8) | (offset & 0xFF)


def _u32_words(data: bytes) -> list[int]:
    if len(data) % 4 != 0:
        data = data + bytes(4 - (len(data) % 4))
    return [int.from_bytes(data[i:i + 4], "little") for i in range(0, len(data), 4)]


def _u128_from_bytes(data: bytes) -> int:
    if len(data) != 16:
        data = data.ljust(16, b"\x00")
    return int.from_bytes(data, "little")


def _bytes_from_u128(value: int) -> bytes:
    return int(value).to_bytes(16, "little")


def _first_diff(expected, actual):
    limit = min(len(expected), len(actual))
    for idx in range(limit):
        if expected[idx] != actual[idx]:
            return idx, expected[idx], actual[idx]
    if len(expected) != len(actual):
        return limit, expected[limit:] if len(expected) > limit else None, actual[limit:] if len(actual) > limit else None
    return None


def _expand_16b_trace(entries):
    expanded = []
    for addr, hex_data in entries:
        raw = bytes.fromhex(hex_data)
        if not raw:
            expanded.append([addr, ""])
            continue
        if len(raw) <= 16:
            expanded.append([addr, raw.hex()])
            continue
        for offset in range(0, len(raw), 16):
            chunk = raw[offset:offset + 16]
            expanded.append([addr + offset, chunk.hex()])
    return expanded


def prepare_tiny_fixture(tmp_dir: Path, token_id: int, position: int) -> dict:
    """用项目 venv 生成 tiny-4 的 RTL 初始状态和 Python sim 参考。"""
    helper = f"""
import json
import sys
from pathlib import Path
import numpy as np

ROOT = Path({str(ROOT)!r})
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "compiler" / "python"))

from scripts.compile_model import compile_tiny
from scripts.run_inference import load_compiled_model, prepare_pllu_l1, run_single_token, setup_tile

tmp_dir = Path({str(tmp_dir)!r})
compiled_dir = tmp_dir / "compiled"
compiled_dir.mkdir(parents=True, exist_ok=True)

compile_tiny(compiled_dir, verify_target="sim", num_pllus={NUM_PLLUS})
model = load_compiled_model(compiled_dir)
embedding = model["embed"][{token_id}].astype(np.float16)

init_tile = setup_tile(model)
prepare_pllu_l1(init_tile, model, embedding, {position})

ref_tile = setup_tile(model)

trace = {{"dma_req": [], "l2_load_v": [], "l2_store_v": [], "barrier": [], "dma_instr": [], "r8_write": [], "output_write": [], "output256_write": [], "mac_trace": [], "mac_io": [], "vec_fp16": [], "slot272_write": [], "slot27x_write": [], "slot278_write": [], "reduce_trace": [], "lut_trace": [], "lut_vec_trace": [], "lut_vec_read_trace": [], "lut_lane_trace": [], "setlut_header": [], "lut_load": [], "scalar_chain": [], "scalar_state": []}}
stage_holder = {{"idx": 0}}
barrier_snapshots = []
def _wrap_trace(pllu_id, name, func):
    def inner(*args, **kwargs):
        # sim/sequencer.step() 先 pc += 1，再执行回调；故当前指令地址为 pc-1
        cur_pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
        trace[name].append([int(pllu_id), int(cur_pc)] + [int(a) for a in args])
        if name == "dma_req":
            regs = ref_tile.pllus[pllu_id].sequencer.regs
            trace["dma_instr"].append([
                int(pllu_id), int(cur_pc),
                int(regs[7]) & 0xFFFF,
                int(regs[8]) & 0xFFFF,
                int(regs[9]) & 0xFFFF,
                int(regs[12]) & 0xFFFF,
            ])
        return func(*args, **kwargs)
    return inner

for i, pllu in enumerate(ref_tile.pllus):
    callbacks = pllu.sequencer.callbacks
    callbacks["dma_req"] = _wrap_trace(i, "dma_req", callbacks["dma_req"])
    callbacks["l2_load_v"] = _wrap_trace(i, "l2_load_v", callbacks["l2_load_v"])
    callbacks["l2_store_v"] = _wrap_trace(i, "l2_store_v", callbacks["l2_store_v"])
    callbacks["barrier"] = _wrap_trace(i, "barrier", callbacks["barrier"])
    orig_set_lut = callbacks["set_lut"]
    def _make_set_lut_wrap(pllu_id, func, pllu_obj):
        def inner(addr, count):
            if pllu_id == 0:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                header = pllu_obj.l1.read_block(addr, 12).tobytes()
                trace["setlut_header"].append([
                    int(stage_holder["idx"]),
                    int(pc),
                    header[0:4].hex(),
                    header[4:8].hex(),
                    header[8:12].hex(),
                ])
                for idx in range(min(int(count), 8)):
                    word = pllu_obj.l1.read_block(addr + 12 + idx * 2, 2).tobytes()
                    trace["lut_load"].append([
                        int(stage_holder["idx"]),
                        int(pc),
                        int(idx),
                        word.hex(),
                    ])
            return func(addr, count)
        return inner
    callbacks["set_lut"] = _make_set_lut_wrap(i, orig_set_lut, pllu)
    orig_mac = callbacks["mac_start"]
    def _make_mac_wrap(pllu_id, func, pllu_obj):
        def inner(weight_addr, input_addr, k_count):
            if pllu_id == 0:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                for k_idx in range(int(k_count)):
                    act_addr = input_addr + k_idx * 16
                    act_hex = pllu_obj.l1.read_block(act_addr, 16).tobytes().hex()
                    trace["mac_io"].append([int(stage_holder["idx"]), int(pc), "act", int(k_idx), -1, int(act_addr), act_hex])
                    for row_idx in range(8):
                        w_addr = weight_addr + k_idx * 128 + row_idx * 16
                        w_hex = pllu_obj.l1.read_block(w_addr, 16).tobytes().hex()
                        trace["mac_io"].append([int(stage_holder["idx"]), int(pc), "w", int(k_idx), int(row_idx), int(w_addr), w_hex])
                ret = func(weight_addr, input_addr, k_count)
                out_raw = pllu_obj.l1.read_block(input_addr, 16).tobytes().hex()
                trace["mac_trace"].append([int(stage_holder["idx"]), int(pc), int(input_addr), out_raw])
                return ret
            return func(weight_addr, input_addr, k_count)
        return inner
    callbacks["mac_start"] = _make_mac_wrap(i, orig_mac, pllu)
    orig_lut = callbacks["lut_exec"]
    def _make_lut_wrap(pllu_id, func, pllu_obj):
        def inner(out_addr, in_addr, count, input_fp32=False, output_fp32=False):
            if pllu_id == 0 and not input_fp32 and not output_fp32 and int(count) == 1:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                in_raw = pllu_obj.l1.read_block(in_addr, 16).tobytes().hex()
                ret = func(out_addr, in_addr, count, input_fp32=input_fp32, output_fp32=output_fp32)
                out_raw = pllu_obj.l1.read_block(out_addr, 16).tobytes().hex()
                trace["lut_trace"].append([int(stage_holder["idx"]), int(pc), int(count), in_raw, out_raw])
                return ret
            if pllu_id == 0 and not input_fp32 and not output_fp32 and int(count) > 1:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                span = min(int(count) * 2, 32)
                in_raw = pllu_obj.l1.read_block(in_addr, span).tobytes().hex()
                ret = func(out_addr, in_addr, count, input_fp32=input_fp32, output_fp32=output_fp32)
                out_raw = pllu_obj.l1.read_block(out_addr, span).tobytes().hex()
                trace["lut_vec_trace"].append([int(stage_holder["idx"]), int(pc), int(count), in_raw, out_raw])
                for blk in range(min((int(count) + 7) // 8, 2)):
                    trace["lut_vec_read_trace"].append([
                        int(stage_holder["idx"]),
                        int(pc),
                        int(blk),
                        in_raw[blk * 32:(blk + 1) * 32],
                    ])
                for idx in range(min(int(count), 8)):
                    trace["lut_lane_trace"].append([
                        int(stage_holder["idx"]),
                        int(pc),
                        int(idx),
                        in_raw[idx * 4:(idx + 1) * 4],
                        out_raw[idx * 4:(idx + 1) * 4],
                    ])
                return ret
            return func(out_addr, in_addr, count, input_fp32=input_fp32, output_fp32=output_fp32)
        return inner
    callbacks["lut_exec"] = _make_lut_wrap(i, orig_lut, pllu)
    orig_reduce = callbacks["reduce_op"]
    def _make_reduce_wrap(pllu_id, func, pllu_obj):
        def inner(dst_reg, src_addr, op, length, fp32_accum=False, input_fp32=False, output_fp32=False):
            if pllu_id == 0 and not input_fp32 and not output_fp32:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                in_raw = pllu_obj.l1.read_block(src_addr, 16).tobytes().hex()
                ret = func(dst_reg, src_addr, op, length, fp32_accum=fp32_accum, input_fp32=input_fp32, output_fp32=output_fp32)
                if ret is None:
                    out_raw = ""
                elif isinstance(ret[0], np.ndarray):
                    out_raw = np.asarray(ret[0]).tobytes().hex()
                elif len(ret) == 2:
                    out_raw = int(np.asarray(ret[1], dtype=np.float16).view(np.uint16)).to_bytes(2, "little").hex()
                else:
                    out_raw = int(np.asarray(ret[0], dtype=np.float16).view(np.uint16)).to_bytes(2, "little").hex()
                trace["reduce_trace"].append([int(stage_holder["idx"]), int(pc), int(op), int(length), int(bool(fp32_accum)), in_raw, out_raw])
                return ret
            return func(dst_reg, src_addr, op, length, fp32_accum=fp32_accum, input_fp32=input_fp32, output_fp32=output_fp32)
        return inner
    callbacks["reduce_op"] = _make_reduce_wrap(i, orig_reduce, pllu)
    orig_vec = callbacks["vec_op"]
    def _make_vec_wrap(pllu_id, func, pllu_obj):
        def inner(out_addr, a_addr, b_addr, opcode, lane_mask, input_fp32=False, output_fp32=False):
            if pllu_id == 0 and not input_fp32:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                a_raw = pllu_obj.l1.read_block(a_addr, 16).tobytes().hex()
                b_raw = pllu_obj.l1.read_block(b_addr, 16).tobytes().hex()
                ret = func(out_addr, a_addr, b_addr, opcode, lane_mask, input_fp32=input_fp32, output_fp32=output_fp32)
                out_raw = pllu_obj.l1.read_block(out_addr, 16).tobytes().hex()
                trace["vec_fp16"].append([int(stage_holder["idx"]), int(pc), int(opcode), int(lane_mask), a_raw, b_raw, out_raw])
                return ret
            return func(out_addr, a_addr, b_addr, opcode, lane_mask, input_fp32=input_fp32, output_fp32=output_fp32)
        return inner
    callbacks["vec_op"] = _make_vec_wrap(i, orig_vec, pllu)
    orig_write_reg = pllu.sequencer._write_reg
    def _make_write_wrap(pllu_id, func):
        def inner(idx, val):
            pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
            if idx == 8:
                trace["r8_write"].append([int(pllu_id), int(pc), int(val) & 0xFFFF])
            if pllu_id == 0 and idx in (10, 12, 15) and 252 <= int(pc) <= 257:
                trace["scalar_chain"].append([int(stage_holder["idx"]), int(pc), int(idx), int(val) & 0xFFFF])
            return func(idx, val)
        return inner
    pllu.sequencer._write_reg = _make_write_wrap(i, orig_write_reg)
    orig_step = pllu.sequencer.step
    def _make_step_wrap(pllu_id, func, seq_obj):
        def inner():
            if pllu_id == 0 and not seq_obj.halted and not seq_obj.stalled:
                pc = seq_obj.pc % seq_obj.IRAM_SIZE
                if 240 <= int(pc) <= 258:
                    regs = seq_obj.regs
                    trace["scalar_state"].append([
                        int(stage_holder["idx"]),
                        int(pc),
                        int(regs[4]) & 0xFFFF,
                        int(regs[7]) & 0xFFFF,
                        int(regs[10]) & 0xFFFF,
                        int(regs[11]) & 0xFFFF,
                        int(regs[12]) & 0xFFFF,
                        int(regs[15]) & 0xFFFF,
                    ])
            return func()
        return inner
    pllu.sequencer.step = _make_step_wrap(i, orig_step, pllu.sequencer)
    orig_write_word = pllu.l1.write_word
    def _make_word_write_wrap(pllu_id, func):
        def inner(addr, value, is_dma=False):
            if pllu_id == 0 and 0 <= int(addr) < 32:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                trace["output_write"].append([
                    int(stage_holder["idx"]), int(pc), "word_dma" + str(int(bool(is_dma))), int(addr),
                    int(value & 0xFFFF).to_bytes(2, "little").hex(),
                ])
            if pllu_id == 0 and 0 <= int(addr) < 256:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                trace["output256_write"].append([
                    int(stage_holder["idx"]), int(pc), "word_dma" + str(int(bool(is_dma))), int(addr),
                    int(value & 0xFFFF).to_bytes(2, "little").hex(),
                ])
            if pllu_id == 0 and 4352 <= int(addr) < 4368:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                trace["slot272_write"].append([
                    int(stage_holder["idx"]), int(pc), "word_dma" + str(int(bool(is_dma))), int(addr),
                    int(value & 0xFFFF).to_bytes(2, "little").hex(),
                ])
            if pllu_id == 0 and 4368 <= int(addr) < 4608:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                trace["slot27x_write"].append([
                    int(stage_holder["idx"]), int(pc), "word_dma" + str(int(bool(is_dma))), int(addr),
                    int(value & 0xFFFF).to_bytes(2, "little").hex(),
                ])
            if pllu_id == 0 and 4448 <= int(addr) < 4464:
                pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                trace["slot278_write"].append([
                    int(stage_holder["idx"]), int(pc), "word_dma" + str(int(bool(is_dma))), int(addr),
                    int(value & 0xFFFF).to_bytes(2, "little").hex(),
                ])
            return func(addr, value, is_dma=is_dma)
        return inner
    pllu.l1.write_word = _make_word_write_wrap(i, orig_write_word)
    orig_write_block = pllu.l1.write_block
    def _make_block_write_wrap(pllu_id, func):
        def inner(addr, data, is_dma=False):
            if pllu_id == 0:
                raw = data.tobytes() if hasattr(data, "tobytes") else bytes(data)
                start = max(0, 0 - int(addr))
                end = min(len(raw), 32 - int(addr))
                if end > start:
                    pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                    trace["output_write"].append([
                        int(stage_holder["idx"]), int(pc), "block_dma" + str(int(bool(is_dma))), int(addr), raw.hex(),
                    ])
                if int(addr) < 256 and (int(addr) + len(raw)) > 0:
                    pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                    trace["output256_write"].append([
                        int(stage_holder["idx"]), int(pc), "block_dma" + str(int(bool(is_dma))), int(addr), raw.hex(),
                    ])
                if 4368 <= int(addr) < 4608:
                    pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                    trace["slot27x_write"].append([
                        int(stage_holder["idx"]), int(pc), "block_dma" + str(int(bool(is_dma))), int(addr), raw.hex(),
                    ])
                if int(addr) < 4368 and (int(addr) + len(raw)) > 4352:
                    pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                    trace["slot272_write"].append([
                        int(stage_holder["idx"]), int(pc), "block_dma" + str(int(bool(is_dma))), int(addr), raw.hex(),
                    ])
                if int(addr) < 4464 and (int(addr) + len(raw)) > 4448:
                    pc = (ref_tile.pllus[pllu_id].sequencer.pc - 1) % ref_tile.pllus[pllu_id].sequencer.IRAM_SIZE
                    trace["slot278_write"].append([
                        int(stage_holder["idx"]), int(pc), "block_dma" + str(int(bool(is_dma))), int(addr), raw.hex(),
                    ])
            return func(addr, data, is_dma=is_dma)
        return inner
    pllu.l1.write_block = _make_block_write_wrap(i, orig_write_block)

orig_barrier_reset = ref_tile.barrier.reset
def _barrier_reset_wrap():
    local_dim = model["meta"]["hidden_dim"] // {NUM_PLLUS}
    local_bytes = local_dim * 2
    barrier_snapshots.append({{
        "imm": int(ref_tile.barrier.last_imm or 0),
        "active_bufs": [int(p.l1.active_buf) for p in ref_tile.pllus],
        "shards": [
            p.l1.read_block(0x0000, local_bytes).tobytes().hex()
            for p in ref_tile.pllus
        ],
    }})
    stage_holder["idx"] += 1
    return orig_barrier_reset()
ref_tile.barrier.reset = _barrier_reset_wrap

hidden_ref, _, _ = run_single_token(ref_tile, model, embedding, {position})

(tmp_dir / "instructions.bin").write_bytes(
    np.asarray(model["instructions"], dtype=np.uint32).tobytes()
)
(tmp_dir / "dram.bin").write_bytes(bytes(init_tile.dram))
(tmp_dir / "l2.bin").write_bytes(init_tile.l2.data.tobytes())
np.save(tmp_dir / "hidden_ref.npy", hidden_ref.astype(np.float16))

meta = {{
    "num_pllus": {NUM_PLLUS},
    "hidden_dim": int(model["meta"]["hidden_dim"]),
    "ffn_dim": int(model["meta"]["ffn_dim"]),
}}
(tmp_dir / "meta.json").write_text(json.dumps(meta))
(tmp_dir / "trace.json").write_text(json.dumps(trace))
(tmp_dir / "barrier_snapshots.json").write_text(json.dumps(barrier_snapshots))

for i, pllu in enumerate(init_tile.pllus):
    (tmp_dir / f"l1_{{i}}.bin").write_bytes(pllu.l1.data.tobytes())
    np.save(
        tmp_dir / f"regs_{{i}}.npy",
        np.asarray([int(v) & 0xFFFF for v in pllu.sequencer.regs], dtype=np.uint16),
    )
    np.save(tmp_dir / f"dma_bases_{{i}}.npy", np.asarray(pllu.dma.base_regs, dtype=np.uint32))
"""

    env = os.environ.copy()
    env.pop("PYTHONPATH", None)
    subprocess.run(
        [str(VENV_PYTHON), "-c", helper],
        check=True,
        cwd=str(ROOT),
        env=env,
    )

    meta = json.loads((tmp_dir / "meta.json").read_text())
    return {
        "instructions": np.fromfile(tmp_dir / "instructions.bin", dtype=np.uint32).tolist(),
        "dram": (tmp_dir / "dram.bin").read_bytes(),
        "l2": (tmp_dir / "l2.bin").read_bytes(),
        "hidden_ref": np.load(tmp_dir / "hidden_ref.npy"),
        "meta": meta,
        "trace": json.loads((tmp_dir / "trace.json").read_text()),
        "barrier_snapshots": json.loads((tmp_dir / "barrier_snapshots.json").read_text()),
        "regs": [
            np.load(tmp_dir / f"regs_{i}.npy").astype(np.uint16).tolist()
            for i in range(NUM_PLLUS)
        ],
        "l1_images": [
            (tmp_dir / f"l1_{i}.bin").read_bytes()
            for i in range(NUM_PLLUS)
        ],
        "dma_bases": [
            np.load(tmp_dir / f"dma_bases_{i}.npy").astype(np.uint32).tolist()
            for i in range(NUM_PLLUS)
        ],
    }


def _iter_nonzero_l1_runs(raw: bytes):
    base = None
    words: list[int] = []
    for addr in range(0, len(raw), 4):
        word = int.from_bytes(raw[addr:addr + 4], "little")
        if word != 0:
            if base is None:
                base = addr
                words = [word]
            elif addr == base + len(words) * 4:
                words.append(word)
            else:
                yield base, words
                base = addr
                words = [word]
        elif base is not None:
            yield base, words
            base = None
            words = []
    if base is not None:
        yield base, words


async def reset_cluster(dut):
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())

    dut.reset.value = 1
    dut.io_plluStart.value = 0
    dut.io_plluStop.value = 0
    dut.io_debugAddr.value = 0
    dut.io_debugWrData.value = 0
    dut.io_debugWrEn.value = 0
    dut.io_barrierMask.value = 0xF
    dut.io_barrierReset.value = 0

    for i in range(NUM_PLLUS):
        getattr(dut, f"io_dmaDone_{i}").value = 0
        getattr(dut, f"io_dmaL1Req_{i}").value = 0
        getattr(dut, f"io_dmaL1Wr_{i}").value = 0
        getattr(dut, f"io_dmaL1Addr_{i}").value = 0
        getattr(dut, f"io_dmaL1WrData_{i}").value = 0
        getattr(dut, f"io_l2Done_{i}").value = 0
        getattr(dut, f"io_l2RdData_{i}").value = 0

    for _ in range(4):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_debug_word(dut, pllu_id: int, offset: int, value: int, hold_cycles: int = 1):
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, offset)
    dut.io_debugWrData.value = value & 0xFFFFFFFF
    dut.io_debugWrEn.value = 1
    for _ in range(hold_cycles):
        await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def read_debug_word(dut, pllu_id: int, offset: int) -> int:
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, offset)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)
    return int(dut.io_debugRdData.value) & 0xFFFFFFFF


async def write_reg(dut, pllu_id: int, reg_idx: int, value: int):
    await write_debug_word(
        dut, pllu_id, DBG_REG_BASE + reg_idx * 2, value & 0xFFFF, hold_cycles=1
    )


async def read_reg(dut, pllu_id: int, reg_idx: int) -> int:
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_REG_BASE + reg_idx * 2)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)
    raw = int(dut.io_debugRdData.value) & 0xFFFF
    if raw >= 0x8000:
        raw -= 0x10000
    return raw


async def load_program(dut, pllu_id: int, program: list[int]):
    await write_debug_word(dut, pllu_id, DBG_IRAM_ADDR, 0, hold_cycles=1)
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_IRAM_DATA)
    dut.io_debugWrEn.value = 1
    for word in program:
        dut.io_debugWrData.value = word & 0xFFFFFFFF
        await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def write_l1_words(dut, pllu_id: int, base_addr: int, words: list[int]):
    if not words:
        return
    for idx, word in enumerate(words):
        await write_debug_word(
            dut, pllu_id, DBG_L1_ADDR, base_addr + idx * 4, hold_cycles=1
        )
        dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_L1_DATA)
        dut.io_debugWrData.value = word & 0xFFFFFFFF
        dut.io_debugWrEn.value = 1
        for _ in range(L1_DEBUG_HOLD_CYCLES):
            await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def write_l1_image(dut, pllu_id: int, raw: bytes):
    for base_addr, words in _iter_nonzero_l1_runs(raw):
        await write_l1_words(dut, pllu_id, base_addr, words)


async def read_l1_word(dut, pllu_id: int, addr: int) -> int:
    await write_debug_word(dut, pllu_id, DBG_L1_ADDR, addr, hold_cycles=1)
    dut.io_debugAddr.value = cluster_debug_addr(pllu_id, DBG_L1_DATA)
    dut.io_debugWrEn.value = 0
    for _ in range(L1_DEBUG_READ_CYCLES):
        await RisingEdge(dut.clk)
    return int(dut.io_debugRdData.value) & 0xFFFFFFFF


async def read_l1_block(dut, pllu_id: int, base_addr: int, size: int) -> bytes:
    words = []
    for ofs in range(0, size, 4):
        words.append(await read_l1_word(dut, pllu_id, base_addr + ofs))
    data = b"".join(w.to_bytes(4, "little") for w in words)
    return data[:size]


def read_internal_l1_block(dut, pllu_id: int, phys_addr: int, size: int) -> bytes:
    """通过 Verilator 暴露的内部 memory 直接读取物理 L1 内容。"""
    pllu = getattr(dut, f"pllus_{pllu_id}")
    mem = pllu.l1Sram.mem
    start_word = phys_addr // 16
    end_word = (phys_addr + size + 15) // 16
    raw = bytearray()
    for word_idx in range(start_word, end_word):
        raw.extend(int(mem[word_idx].value).to_bytes(16, "little"))
    start = phys_addr % 16
    return bytes(raw[start:start + size])


def read_internal_l1_compute_block(dut, pllu_id: int, logical_addr: int, size: int) -> bytes:
    """按当前 activeBuf 映射读取 compute-side L1 逻辑地址。"""
    pllu = getattr(dut, f"pllus_{pllu_id}")
    active_buf = int(pllu.l1Sram.activeBuf.value)
    phys_addr = logical_addr ^ (active_buf << 15)
    return read_internal_l1_block(dut, pllu_id, phys_addr, size)


async def start_pllus(dut, mask: int = 0xF):
    dut.io_plluStart.value = mask & 0xF
    await RisingEdge(dut.clk)
    dut.io_plluStart.value = 0
    await RisingEdge(dut.clk)


async def wait_all_halted(dut, mask: int = 0xF, max_cycles: int = 50000):
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        halted = int(dut.io_plluHalted.value)
        if (halted & mask) == mask:
            return
    raise TimeoutError(
        f"cluster 未在 {max_cycles} 周期内 HALT, halted=0x{int(dut.io_plluHalted.value):X}"
    )


class ClusterRuntimeEnv:
    """PlluClusterModelSim 的最小外设环境。"""

    def __init__(self, dut, dram_image: bytes | bytearray,
                 l2_image: bytes | bytearray, dma_bases: list[list[int]],
                 hidden_dim: int, ffn_dim: int, instructions: list[int]):
        self.dut = dut
        self.dram = bytearray(dram_image)
        self.l2 = bytearray(l2_image)
        self.dma_bases = [list(bases) for bases in dma_bases]
        self.hidden_dim = int(hidden_dim)
        self.ffn_dim = int(ffn_dim)
        self.instructions = list(instructions)
        self.refresh_events: list[int] = []
        self.barrier_request_imms: list[int] = []
        self.barrier_release_count = 0
        self.dma_trace: list[list[int]] = []
        self.dma_instr_trace: list[list[int]] = []
        self.l2_load_trace: list[list[int]] = []
        self.l2_store_trace: list[list[int]] = []
        self.barrier_trace: list[list[int]] = []
        self.l2_load_instr_trace: list[list[int]] = []
        self.l2_store_instr_trace: list[list[int]] = []
        self.r8_write_trace: list[list[int]] = []
        self.output_write_trace: list[list[str | int]] = []
        self.output256_write_trace: list[list[str | int]] = []
        self.mac_trace: list[list[str | int]] = []
        self.mac_io_trace: list[list[str | int]] = []
        self.mac_req_trace: list[list[str | int]] = []
        self.mac_event_trace: list[list[int]] = []
        self.vec_fp16_trace: list[list[str | int]] = []
        self.slot272_write_trace: list[list[str | int]] = []
        self.slot27x_write_trace: list[list[str | int]] = []
        self.slot278_write_trace: list[list[str | int]] = []
        self.reduce_trace: list[list[str | int]] = []
        self.lut_trace: list[list[str | int]] = []
        self.lut_vec_trace: list[list[str | int]] = []
        self.lut_vec_read_trace: list[list[str | int]] = []
        self.lut_lane_trace: list[list[str | int]] = []
        self.setlut_header_trace: list[list[str | int]] = []
        self.lut_load_trace: list[list[str | int]] = []
        self.scalar_chain_trace: list[list[int]] = []
        self.scalar_state_trace: list[list[int]] = []
        self.barrier_snapshots: list[dict] = []

    @staticmethod
    def _read_mem(mem: bytearray, addr: int, size: int) -> bytes:
        assert 0 <= addr <= len(mem), f"addr OOB: {addr:#x}"
        assert addr + size <= len(mem), (
            f"mem read OOB: {addr:#x}+{size:#x} > {len(mem):#x}"
        )
        return bytes(mem[addr:addr + size])

    @staticmethod
    def _write_mem(mem: bytearray, addr: int, data: bytes):
        assert 0 <= addr <= len(mem), f"addr OOB: {addr:#x}"
        assert addr + len(data) <= len(mem), (
            f"mem write OOB: {addr:#x}+{len(data):#x} > {len(mem):#x}"
        )
        mem[addr:addr + len(data)] = data

    async def _dma_write_l1(self, pllu_id: int, addr: int, data: bytes):
        req = getattr(self.dut, f"io_dmaL1Req_{pllu_id}")
        wr = getattr(self.dut, f"io_dmaL1Wr_{pllu_id}")
        l1addr = getattr(self.dut, f"io_dmaL1Addr_{pllu_id}")
        wrdata = getattr(self.dut, f"io_dmaL1WrData_{pllu_id}")
        grant = getattr(self.dut, f"io_dmaL1Grant_{pllu_id}")

        req.value = 1
        wr.value = 1
        l1addr.value = addr & 0xFFFF
        wrdata.value = _u128_from_bytes(data)
        while True:
            await RisingEdge(self.dut.clk)
            if int(grant.value):
                break
        if pllu_id == 0 and 0 <= (addr & 0xFFFF) < 32:
            self.output_write_trace.append([
                len(self.barrier_snapshots),
                -1,
                "dma_block",
                addr & 0xFFFF,
                data.hex(),
            ])
        if pllu_id == 0 and 0 <= (addr & 0xFFFF) < 256:
            self.output256_write_trace.append([
                len(self.barrier_snapshots),
                -1,
                "dma_block",
                addr & 0xFFFF,
                data.hex(),
            ])
        if pllu_id == 0 and 4352 <= (addr & 0xFFFF) < 4368:
            self.slot272_write_trace.append([
                len(self.barrier_snapshots),
                -1,
                "dma_block",
                addr & 0xFFFF,
                data.hex(),
            ])
        if pllu_id == 0 and 4368 <= (addr & 0xFFFF) < 4608:
            self.slot27x_write_trace.append([
                len(self.barrier_snapshots),
                -1,
                "dma_block",
                addr & 0xFFFF,
                data.hex(),
            ])
        if pllu_id == 0 and 4448 <= (addr & 0xFFFF) < 4464:
            self.slot278_write_trace.append([
                len(self.barrier_snapshots),
                -1,
                "dma_block",
                addr & 0xFFFF,
                data.hex(),
            ])
        req.value = 0
        wr.value = 0
        await RisingEdge(self.dut.clk)

    async def _dma_read_l1(self, pllu_id: int, addr: int) -> bytes:
        req = getattr(self.dut, f"io_dmaL1Req_{pllu_id}")
        wr = getattr(self.dut, f"io_dmaL1Wr_{pllu_id}")
        l1addr = getattr(self.dut, f"io_dmaL1Addr_{pllu_id}")
        rddata = getattr(self.dut, f"io_dmaL1RdData_{pllu_id}")
        grant = getattr(self.dut, f"io_dmaL1Grant_{pllu_id}")

        req.value = 1
        wr.value = 0
        l1addr.value = addr & 0xFFFF
        while True:
            await RisingEdge(self.dut.clk)
            if int(grant.value):
                break
        req.value = 0
        await RisingEdge(self.dut.clk)  # readSync 数据返回
        return _bytes_from_u128(int(rddata.value))

    async def _do_dma_transfer(self, pllu_id: int, read_offset: int,
                               write_offset: int, length: int,
                               base_sel: int, direction: int):
        assert length % 16 == 0, f"dma length must be 16B aligned: {length}"
        base = self.dma_bases[pllu_id][base_sel] if base_sel < 3 else 0

        if direction == DMA_DIR_DRAM_TO_L1:
            dram_addr = base + read_offset if base_sel < 3 else read_offset
            for ofs in range(0, length, 16):
                data = self._read_mem(self.dram, dram_addr + ofs, 16)
                await self._dma_write_l1(pllu_id, write_offset + ofs, data)
            return

        if direction == DMA_DIR_L1_TO_DRAM:
            dram_addr = base + write_offset if base_sel < 3 else write_offset
            for ofs in range(0, length, 16):
                data = await self._dma_read_l1(pllu_id, read_offset + ofs)
                self._write_mem(self.dram, dram_addr + ofs, data)
            return

        if direction == DMA_DIR_L2_TO_L1:
            l2_addr = base + read_offset if base_sel < 3 else read_offset
            for ofs in range(0, length, 16):
                data = self._read_mem(self.l2, l2_addr + ofs, 16)
                await self._dma_write_l1(pllu_id, write_offset + ofs, data)
            return

        if direction == DMA_DIR_L1_TO_L2:
            l2_addr = base + write_offset if base_sel < 3 else write_offset
            for ofs in range(0, length, 16):
                data = await self._dma_read_l1(pllu_id, read_offset + ofs)
                self._write_mem(self.l2, l2_addr + ofs, data)
            return

        raise AssertionError(f"unsupported DMA direction: {direction}")

    async def dma_service(self, pllu_id: int):
        req = getattr(self.dut, f"io_dmaReq_{pllu_id}")
        req2d = getattr(self.dut, f"io_dmaReq2d_{pllu_id}")
        src_ofs = getattr(self.dut, f"io_dmaSrcOfs_{pllu_id}")
        dst_addr = getattr(self.dut, f"io_dmaDstAddr_{pllu_id}")
        length = getattr(self.dut, f"io_dmaLen_{pllu_id}")
        base_sel = getattr(self.dut, f"io_dmaBaseSel_{pllu_id}")
        direction = getattr(self.dut, f"io_dmaDir_{pllu_id}")
        done = getattr(self.dut, f"io_dmaDone_{pllu_id}")

        done.value = 0
        while True:
            await RisingEdge(self.dut.clk)
            done.value = 0
            if int(req2d.value):
                raise AssertionError("tiny-4 路径不应发出 DMA_REQ_2D")
            if int(req.value):
                self.dma_trace.append([
                    pllu_id,
                    int(src_ofs.value),
                    int(dst_addr.value),
                    int(length.value) * 16,
                    int(base_sel.value),
                    int(direction.value),
                ])
                await self._do_dma_transfer(
                    pllu_id=pllu_id,
                    read_offset=int(src_ofs.value),
                    write_offset=int(dst_addr.value),
                    length=int(length.value) * 16,
                    base_sel=int(base_sel.value),
                    direction=int(direction.value),
                )
                done.value = 1
                await RisingEdge(self.dut.clk)
                done.value = 0

    async def l2_service(self, pllu_id: int):
        req = getattr(self.dut, f"io_l2Req_{pllu_id}")
        wr = getattr(self.dut, f"io_l2Wr_{pllu_id}")
        addr = getattr(self.dut, f"io_l2Addr_{pllu_id}")
        wrdata = getattr(self.dut, f"io_l2WrData_{pllu_id}")
        rddata = getattr(self.dut, f"io_l2RdData_{pllu_id}")
        done = getattr(self.dut, f"io_l2Done_{pllu_id}")
        pllu = getattr(self.dut, f"pllus_{pllu_id}")

        done.value = 0
        rddata.value = 0
        while True:
            await RisingEdge(self.dut.clk)
            done.value = 0
            if int(req.value):
                byte_addr = int(addr.value)
                seq = pllu.seq
                if int(wr.value):
                    self.l2_store_trace.append([pllu_id, int(seq.l2WrSrcAddrReg.value), byte_addr])
                    self._write_mem(self.l2, byte_addr, _bytes_from_u128(int(wrdata.value)))
                else:
                    self.l2_load_trace.append([pllu_id, int(seq.l2L1AddrReg.value), byte_addr])
                    rddata.value = _u128_from_bytes(self._read_mem(self.l2, byte_addr, 16))
                done.value = 1
                await RisingEdge(self.dut.clk)
                done.value = 0

    async def barrier_refresh_service(self):
        """复现 Python Tile 的 barrier-release input refresh 行为。"""
        last_released = 0
        last_req = 0
        pending_imm: int | None = None
        current_barrier_imm: int | None = None
        need_reset = False
        while True:
            await RisingEdge(self.dut.clk)
            req = int(self.dut.pllus_0_io_barrierReq.value)
            if req and not last_req:
                pc = int(self.dut.pllus_0.seq_io_debugPc.value)
                imm = 0
                for cand_pc in (pc, max(pc - 1, 0)):
                    inst = decode(int(self.instructions[cand_pc]))
                    if inst.opcode == Opcode.BARRIER:
                        imm = int(inst.imm)
                        break
                self.barrier_request_imms.append(imm)
                self.barrier_trace.append([0, imm])
                pending_imm = imm
                current_barrier_imm = imm
            released = int(self.dut.barrier_io_released.value)
            if released and not last_released:
                self.barrier_release_count += 1
                need_reset = True
                if pending_imm in {self.hidden_dim, self.ffn_dim} and pending_imm % NUM_PLLUS == 0:
                    self.refresh_events.append(int(pending_imm))
                    local_dim = int(pending_imm) // NUM_PLLUS
                    shard_bytes = local_dim * 2
                    shards = []
                    for pllu_id in range(NUM_PLLUS):
                        shard = read_internal_l1_compute_block(self.dut, pllu_id, 0x0000, shard_bytes)
                        shards.append(shard)
                        # 诊断: 打印每个 PLLU 读到的值 + 物理地址两半区
                        import numpy as _np
                        vals = _np.frombuffer(shard, dtype=_np.float16)
                        pllu_mod = getattr(self.dut, f"pllus_{pllu_id}")
                        ab = int(pllu_mod.l1Sram.activeBuf.value)
                        # 读物理 word 0 和 word 2048 (两半区)
                        w0 = int(pllu_mod.l1Sram.mem[0].value)
                        w2048 = int(pllu_mod.l1Sram.mem[2048].value)
                        cocotb.log.info(
                            f"  [refresh-read] rel#{self.barrier_release_count} "
                            f"imm={pending_imm} pllu{pllu_id} ab={ab} "
                            f"first4={vals[:4].tolist()} nz={int(_np.count_nonzero(vals))}/{len(vals)} "
                            f"phys_w0=0x{w0:032x} phys_w2048=0x{w2048:032x}")
                    full_vec = b"".join(shards)
                    self._write_mem(self.l2, 0x000000, full_vec)
            if released and need_reset and self._all_barrier_resumed():
                local_dim = self.hidden_dim // NUM_PLLUS
                local_bytes = local_dim * 2
                self.barrier_snapshots.append({
                    "imm": int(current_barrier_imm or 0),
                    "active_bufs": [
                        int(getattr(self.dut, f"pllus_{pllu_id}").l1Sram.activeBuf.value)
                        for pllu_id in range(NUM_PLLUS)
                    ],
                    "shards": [
                        read_internal_l1_compute_block(self.dut, pllu_id, 0x0000, local_bytes).hex()
                        for pllu_id in range(NUM_PLLUS)
                    ],
                })
                self.dut.io_barrierReset.value = 1
                await RisingEdge(self.dut.clk)
                self.dut.io_barrierReset.value = 0
                need_reset = False
                pending_imm = None
                current_barrier_imm = None
            last_released = released
            last_req = req

    def _all_barrier_resumed(self) -> bool:
        for pllu_id in range(NUM_PLLUS):
            pllu = getattr(self.dut, f"pllus_{pllu_id}")
            stalled = int(pllu.seq_io_stalled.value)
            stall_type = int(pllu.seq_io_stallType.value)
            if stalled and stall_type == 4:
                return False
        return True

    async def instruction_trace_service(self):
        """记录 RTL 中实际进入执行阶段的 L2_LOAD_V / L2_STORE_V 指令。"""
        prev = [0] * NUM_PLLUS
        prev_load = [0] * NUM_PLLUS
        lut_load_words: list[str] = []
        lut_load_stage: int | None = None
        lut_load_pc: int | None = None
        while True:
            await RisingEdge(self.dut.clk)
            for pllu_id in range(NUM_PLLUS):
                pllu = getattr(self.dut, f"pllus_{pllu_id}")
                cur = int(pllu.seq.decoder_io_decoded_isL2StoreV.value)
                cur_load = int(pllu.seq.decoder_io_decoded_isL2LoadV.value)
                de_valid = int(pllu.seq.deValid.value)
                stalled = int(pllu.seq_io_stalled.value)
                if cur_load and de_valid and not stalled and not prev_load[pllu_id]:
                    pc = int(pllu.seq_io_debugPc.value)
                    self.l2_load_instr_trace.append([pllu_id, pc])
                if cur and de_valid and not stalled and not prev[pllu_id]:
                    pc = int(pllu.seq_io_debugPc.value)
                    self.l2_store_instr_trace.append([pllu_id, pc])
                prev[pllu_id] = cur
                prev_load[pllu_id] = cur_load
                cur_dma = int(pllu.seq.decoder_io_decoded_isDmaReq.value)
                if cur_dma and de_valid and not stalled:
                    self.dma_instr_trace.append([
                        pllu_id,
                        int(pllu.seq_io_debugPc.value),
                        int(pllu.seq_io_debugRegs_7.value),
                        int(pllu.seq_io_debugRegs_8.value),
                        int(pllu.seq_io_debugRegs_9.value),
                        int(pllu.seq_io_debugRegs_12.value),
                    ])
                if pllu_id == 0 and de_valid and not stalled:
                    pc = int(pllu.seq_io_debugPc.value)
                    if 240 <= pc <= 258:
                        self.scalar_state_trace.append([
                            len(self.barrier_snapshots),
                            pc,
                            int(pllu.seq_io_debugRegs_4.value) & 0xFFFF,
                            int(pllu.seq_io_debugRegs_7.value) & 0xFFFF,
                            int(pllu.seq_io_debugRegs_10.value) & 0xFFFF,
                            int(pllu.seq_io_debugRegs_11.value) & 0xFFFF,
                            int(pllu.seq_io_debugRegs_12.value) & 0xFFFF,
                            int(pllu.seq_io_debugRegs_15.value) & 0xFFFF,
                        ])
                if int(pllu.seq.regFile_io_wen.value) and int(pllu.seq.regFile_io_waddr.value) == 8:
                    self.r8_write_trace.append([
                        pllu_id,
                        int(pllu.seq_io_debugPc.value),
                        int(pllu.seq.regFile_io_wdata.value),
                    ])
                if pllu_id == 0 and int(pllu.seq.regFile_io_wen.value):
                    pc = int(pllu.seq_io_debugPc.value)
                    reg = int(pllu.seq.regFile_io_waddr.value)
                    if reg in (10, 12, 15) and 252 <= pc <= 257:
                        self.scalar_chain_trace.append([
                            len(self.barrier_snapshots),
                            pc,
                            reg,
                            int(pllu.seq.regFile_io_wdata.value) & 0xFFFF,
                        ])
                if pllu_id == 0 and int(pllu.vecFp16WriteDone.value):
                    self.vec_fp16_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        int(pllu.vecOpcodeReg.value),
                        int(pllu.vecLaneMaskReg.value),
                        int(pllu.vecALo.value).to_bytes(16, "little").hex(),
                        int(pllu.vecBLo.value).to_bytes(16, "little").hex(),
                        int(pllu.vecFp16Result.value).to_bytes(16, "little").hex(),
                    ])
                if pllu_id == 0 and int(pllu.reduceUnit_4_io_done.value):
                    self.reduce_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        int(pllu.reduceOpReg.value),
                        int(pllu.reduceLengthReg.value),
                        int(bool(pllu.reduceFp32AccumReg.value)),
                        int(pllu.reduceInputReg.value).to_bytes(16, "little").hex(),
                        (int(pllu.reduceUnit_4_io_result.value) & 0xFFFF).to_bytes(2, "little").hex(),
                    ])
                if pllu_id == 0 and int(pllu.lutWriteDone.value):
                    self.lut_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        1,
                        int(pllu.lutInputWordReg.value).to_bytes(2, "little").hex(),
                        int(pllu.lutResultWordReg.value).to_bytes(2, "little").hex(),
                    ])
                if pllu_id == 0 and int(pllu.macWriteDone.value):
                    self.mac_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        int(pllu.macWriteAddrReg.value),
                        int(pllu.macResultReg.value).to_bytes(16, "little").hex(),
                    ])
                if pllu_id == 0 and int(pllu.l1Sram_io_macGrant.value):
                    state_val = int(pllu.macFp16State_1.value)
                    if state_val == 1:
                        self.mac_req_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "act",
                            int(pllu.macFp16KIdxReg.value),
                            -1,
                            int(pllu.l1Sram_io_macRdAddr.value),
                            int(pllu.l1Sram_io_slotCounter.value),
                        ])
                    if state_val == 3:
                        self.mac_req_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "w",
                            int(pllu.macFp16KIdxReg.value),
                            int(pllu.macFp16RowIdxReg.value),
                            int(pllu.l1Sram_io_macRdAddr.value),
                            int(pllu.l1Sram_io_slotCounter.value),
                        ])
                if pllu_id == 0 and int(pllu.macFp16ActReadGrantPrev.value):
                    act_addr = int(pllu.macInputAddrReg.value) + int(pllu.macFp16KIdxReg.value) * 16
                    self.mac_io_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        "act",
                        int(pllu.macFp16KIdxReg.value),
                        -1,
                        act_addr,
                        int(pllu.l1Sram_io_macRdData.value).to_bytes(16, "little").hex(),
                    ])
                if pllu_id == 0 and int(pllu.macFp16WeightReadGrantPrev.value):
                    w_addr = int(pllu.macWeightAddrReg.value) + int(pllu.macFp16KIdxReg.value) * 128 + int(pllu.macFp16RowIdxReg.value) * 16
                    self.mac_io_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        "w",
                        int(pllu.macFp16KIdxReg.value),
                        int(pllu.macFp16RowIdxReg.value),
                        w_addr,
                        int(pllu.l1Sram_io_macRdData.value).to_bytes(16, "little").hex(),
                    ])
                if pllu_id == 0 and int(pllu.macArray_io_done.value):
                    self.mac_event_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        int(bool(pllu.macWriteEnableReg.value)),
                        int(bool(pllu.macWritePending.value)),
                        int(pllu.macWriteAddrReg.value),
                    ])
                if pllu_id == 0 and int(pllu.lutVecDone.value):
                    span = min(int(pllu.lutCountReg.value) * 2, 32)
                    out_addr = int(pllu.lutOutAddrReg.value)
                    self.lut_vec_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        int(pllu.lutCountReg.value),
                        read_internal_l1_compute_block(self.dut, 0, out_addr, span).hex(),
                    ])
                if pllu_id == 0 and int(pllu.lutVecReadGrantPrev.value):
                    self.lut_vec_read_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        int(pllu.lutVecCurInAddrReg.value),
                        int(pllu.l1Sram_io_macRdData.value).to_bytes(16, "little").hex(),
                    ])
                if pllu_id == 0 and int(pllu.lutVecState_1.value) == 2 and int(pllu.lutUnit_4_io_exec_done.value):
                    self.lut_lane_trace.append([
                        len(self.barrier_snapshots),
                        int(pllu.seq_io_debugPc.value),
                        int(pllu.lutVecLaneIdxReg.value),
                        int(pllu.lutVecInputWordReg.value).to_bytes(2, "little").hex(),
                        int(pllu.lutUnit_4_io_exec_out.value).to_bytes(2, "little").hex(),
                    ])
                if pllu_id == 0 and int(pllu.lutLoadState_1.value) != 0 and lut_load_stage is None:
                    lut_load_stage = len(self.barrier_snapshots)
                    lut_load_pc = int(pllu.seq_io_debugPc.value)
                if pllu_id == 0 and int(pllu.lutUnit_4_io_load_en.value):
                    load_addr = int(pllu.lutUnit_4_io_load_addr.value)
                    load_data = int(pllu.lutUnit_4_io_load_data.value).to_bytes(2, "little").hex()
                    if load_addr < 8:
                        self.lut_load_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            load_addr,
                            load_data,
                        ])
                    if len(lut_load_words) < 8:
                        lut_load_words.append(load_data)
                if pllu_id == 0 and int(pllu.lutLoadDone.value):
                    self.setlut_header_trace.append([
                        lut_load_stage if lut_load_stage is not None else len(self.barrier_snapshots),
                        (lut_load_pc if lut_load_pc is not None else int(pllu.seq_io_debugPc.value)),
                        int(pllu.lutRangeMin.value).to_bytes(4, "little").hex(),
                        int(pllu.lutRangeMax.value).to_bytes(4, "little").hex(),
                        int(pllu.lutRangeInv.value).to_bytes(4, "little").hex(),
                        list(lut_load_words),
                    ])
                    lut_load_words = []
                    lut_load_stage = None
                    lut_load_pc = None
                if pllu_id == 0 and int(pllu.l1Sram_io_seqGrant.value):
                    seq_addr = int(pllu.l1Sram_io_seqAddr.value)
                    if int(pllu.l1Sram_io_seqWrVec.value) and seq_addr < 32:
                        self.output_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "vec",
                            seq_addr,
                            int(pllu.l1Sram_io_seqWrVecData.value).to_bytes(16, "little").hex(),
                        ])
                    if int(pllu.l1Sram_io_seqWrVec.value) and seq_addr < 256:
                        self.output256_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "vec",
                            seq_addr,
                            int(pllu.l1Sram_io_seqWrVecData.value).to_bytes(16, "little").hex(),
                        ])
                    if int(pllu.seq_io_l1_writeWord.value) and seq_addr < 32:
                        self.output_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "word",
                            seq_addr,
                            (int(pllu.l1Sram_io_seqWrData.value) & 0xFFFF).to_bytes(2, "little").hex(),
                        ])
                    if int(pllu.seq_io_l1_writeWord.value) and seq_addr < 256:
                        self.output256_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "word",
                            seq_addr,
                            (int(pllu.l1Sram_io_seqWrData.value) & 0xFFFF).to_bytes(2, "little").hex(),
                        ])
                    if int(pllu.l1Sram_io_seqWrVec.value) and 4352 <= seq_addr < 4368:
                        self.slot272_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "vec",
                            seq_addr,
                            int(pllu.l1Sram_io_seqWrVecData.value).to_bytes(16, "little").hex(),
                        ])
                    if int(pllu.l1Sram_io_seqWrVec.value) and 4368 <= seq_addr < 4608:
                        self.slot27x_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "vec",
                            seq_addr,
                            int(pllu.l1Sram_io_seqWrVecData.value).to_bytes(16, "little").hex(),
                        ])
                    if int(pllu.seq_io_l1_writeWord.value) and 4352 <= seq_addr < 4368:
                        self.slot272_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "word",
                            seq_addr,
                            (int(pllu.l1Sram_io_seqWrData.value) & 0xFFFF).to_bytes(2, "little").hex(),
                        ])
                    if int(pllu.seq_io_l1_writeWord.value) and 4368 <= seq_addr < 4608:
                        self.slot27x_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "word",
                            seq_addr,
                            (int(pllu.l1Sram_io_seqWrData.value) & 0xFFFF).to_bytes(2, "little").hex(),
                        ])
                    if int(pllu.l1Sram_io_seqWrVec.value) and 4448 <= seq_addr < 4464:
                        self.slot278_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "vec",
                            seq_addr,
                            int(pllu.l1Sram_io_seqWrVecData.value).to_bytes(16, "little").hex(),
                        ])
                    if int(pllu.seq_io_l1_writeWord.value) and 4448 <= seq_addr < 4464:
                        self.slot278_write_trace.append([
                            len(self.barrier_snapshots),
                            int(pllu.seq_io_debugPc.value),
                            "word",
                            seq_addr,
                            (int(pllu.l1Sram_io_seqWrData.value) & 0xFFFF).to_bytes(2, "little").hex(),
                        ])


@cocotb.test()
async def test_debug_bootstrap_smoke(dut):
    """寄存器写 + L1 物理地址写回读冒烟。"""
    await reset_cluster(dut)

    # 1. 寄存器写回读
    await write_reg(dut, pllu_id=1, reg_idx=3, value=0x1234)
    r3 = await read_reg(dut, pllu_id=1, reg_idx=3)
    assert r3 == 0x1234, f"R3 readback mismatch: {r3:#x}"

    # 2. L1 物理地址写回读（同一 128-bit word 内两个 32-bit lane）
    await write_debug_word(dut, pllu_id=1, offset=DBG_L1_ADDR, value=0x0200, hold_cycles=1)
    l1_addr = await read_debug_word(dut, pllu_id=1, offset=DBG_L1_ADDR)
    assert l1_addr == 0x0200, f"L1_ADDR readback mismatch: {l1_addr:#x}"
    await write_l1_words(dut, pllu_id=1, base_addr=0x0200,
                         words=[0x11223344, 0x55667788])
    probe = int(dut.pllus_1.l1Sram.mem[0x20].value)
    cocotb.log.info(f"internal mem[0x20]=0x{probe:032x}")
    word0 = probe & 0xFFFFFFFF
    word1 = (probe >> 32) & 0xFFFFFFFF
    assert word0 == 0x11223344, f"L1 word0 mismatch: {word0:#x}"
    assert word1 == 0x55667788, f"L1 word1 mismatch: {word1:#x}"


@cocotb.test(skip=(not HAVE_MODEL_DEPS or os.environ.get("SIM", "").lower() == "icarus"))
async def test_tiny_single_token_matches_python_sim(dut):
    """tiny(num_pllus=4) 单 token 前向: RTL cluster 输出与 Python sim 对齐。"""
    token_id = 7
    position = 0

    with tempfile.TemporaryDirectory(prefix="pllu_tiny4_rtl_") as tmp:
        fixture = prepare_tiny_fixture(Path(tmp), token_id=token_id, position=position)
        ref_hidden = fixture["hidden_ref"]

        await reset_cluster(dut)

        env = ClusterRuntimeEnv(
            dut,
            dram_image=fixture["dram"],
            l2_image=fixture["l2"],
            dma_bases=fixture["dma_bases"],
            hidden_dim=fixture["meta"]["hidden_dim"],
            ffn_dim=fixture["meta"]["ffn_dim"],
            instructions=fixture["instructions"],
        )
        for i in range(NUM_PLLUS):
            cocotb.start_soon(env.dma_service(i))
            cocotb.start_soon(env.l2_service(i))
        cocotb.start_soon(env.barrier_refresh_service())
        cocotb.start_soon(env.instruction_trace_service())

        # 1. 加载程序、寄存器和 L1 初始镜像
        for pllu_id in range(NUM_PLLUS):
            await load_program(dut, pllu_id, fixture["instructions"])

            regs = fixture["regs"][pllu_id]
            for reg_idx, val in enumerate(regs):
                if val != 0:
                    await write_reg(dut, pllu_id, reg_idx, val)

            await write_l1_image(dut, pllu_id, fixture["l1_images"][pllu_id])

        # 2. 启动全部 PLLU
        await start_pllus(dut, 0xF)
        await wait_all_halted(dut, 0xF, max_cycles=50000)

        for i in range(NUM_PLLUS):
            error = int(getattr(dut, f"io_plluError_{i}").value)
            assert error == 0, f"PLLU[{i}] error != 0: 0x{error:02x}"

        # 3. 读回最终 hidden state（compute-side 逻辑地址 0x0000）
        local_dim = fixture["meta"]["hidden_dim"] // NUM_PLLUS
        local_bytes = local_dim * 2
        rtl_parts = []
        for pllu_id in range(NUM_PLLUS):
            rtl_parts.append(
                np.frombuffer(
                    read_internal_l1_compute_block(dut, pllu_id, 0x0000, local_bytes),
                    dtype=np.float16,
                ).copy()
            )

        rtl_hidden = np.concatenate(rtl_parts).astype(np.float16)
        cocotb.log.info(
            f"barrier_request_imms={env.barrier_request_imms}, "
            f"barrier_release_count={env.barrier_release_count}, "
            f"refresh_events={env.refresh_events}, "
            f"dma_req_count={len(env.dma_trace)}, "
            f"l2_store_count={len(env.l2_store_trace)}, "
            f"l2_load_count={len(env.l2_load_trace)}"
        )
        try:
            np.testing.assert_allclose(
                rtl_hidden.astype(np.float32),
                ref_hidden.astype(np.float32),
                rtol=0.0,
                atol=5e-3,
            )
            cocotb.log.info("pre-trace hidden allclose passed")
        except AssertionError as exc:
            cocotb.log.info(f"pre-trace hidden allclose failed: {exc}")
        exp_barrier_snaps = list(fixture["barrier_snapshots"])
        while len(exp_barrier_snaps) > len(env.barrier_snapshots) and exp_barrier_snaps and int(exp_barrier_snaps[0]["imm"]) == 0:
            exp_barrier_snaps = exp_barrier_snaps[1:]
        compare_count = min(len(exp_barrier_snaps), len(env.barrier_snapshots))
        for idx in range(compare_count):
            exp_snap = exp_barrier_snaps[idx]
            got_snap = env.barrier_snapshots[idx]
            if int(exp_snap["imm"]) != int(got_snap["imm"]):
                raise AssertionError(
                    f"barrier snapshot imm mismatch at {idx}: expected={exp_snap['imm']}, got={got_snap['imm']}"
                )
            if exp_snap.get("active_bufs") != got_snap.get("active_bufs"):
                raise AssertionError(
                    f"barrier snapshot active_buf mismatch at {idx}: "
                    f"expected={exp_snap.get('active_bufs')}, got={got_snap.get('active_bufs')}"
                )
            for pllu_id, (exp_hex, got_hex) in enumerate(zip(exp_snap["shards"], got_snap["shards"])):
                exp_arr = np.frombuffer(bytes.fromhex(exp_hex), dtype=np.float16).astype(np.float32)
                got_arr = np.frombuffer(bytes.fromhex(got_hex), dtype=np.float16).astype(np.float32)
                if not np.allclose(exp_arr, got_arr, rtol=0.0, atol=5e-3):
                    raise AssertionError(
                        f"barrier snapshot mismatch at stage={idx} imm={exp_snap['imm']} pllu={pllu_id}: "
                        f"expected={exp_arr.tolist()} got={got_arr.tolist()}"
                    )
        exp_barrier_snaps = list(fixture["barrier_snapshots"])
        while len(exp_barrier_snaps) > len(env.barrier_snapshots) and exp_barrier_snaps and int(exp_barrier_snaps[0]["imm"]) == 0:
            exp_barrier_snaps = exp_barrier_snaps[1:]
        if len(exp_barrier_snaps) != len(env.barrier_snapshots):
            cocotb.log.info(
                f"barrier snapshot count differs: expected={len(exp_barrier_snaps)}, "
                f"got={len(env.barrier_snapshots)}"
            )
        compare_count = min(len(exp_barrier_snaps), len(env.barrier_snapshots))
        for idx in range(compare_count):
            exp_snap = exp_barrier_snaps[idx]
            got_snap = env.barrier_snapshots[idx]
            if int(exp_snap["imm"]) != int(got_snap["imm"]):
                raise AssertionError(
                    f"barrier snapshot imm mismatch at {idx}: expected={exp_snap['imm']}, got={got_snap['imm']}"
                )
            if exp_snap.get("active_bufs") != got_snap.get("active_bufs"):
                raise AssertionError(
                    f"barrier snapshot active_buf mismatch at {idx}: "
                    f"expected={exp_snap.get('active_bufs')}, got={got_snap.get('active_bufs')}"
                )
            for pllu_id, (exp_hex, got_hex) in enumerate(zip(exp_snap["shards"], got_snap["shards"])):
                exp_arr = np.frombuffer(bytes.fromhex(exp_hex), dtype=np.float16).astype(np.float32)
                got_arr = np.frombuffer(bytes.fromhex(got_hex), dtype=np.float16).astype(np.float32)
                if not np.allclose(exp_arr, got_arr, rtol=0.0, atol=5e-3):
                    raise AssertionError(
                        f"barrier snapshot mismatch at stage={idx} imm={exp_snap['imm']} pllu={pllu_id}: "
                        f"expected={exp_arr.tolist()} got={got_arr.tolist()}"
                    )
        exp_l2_store_instr = [item[:2] for item in fixture["trace"]["l2_store_v"]]
        diff = _first_diff(exp_l2_store_instr, env.l2_store_instr_trace)
        if diff is not None:
            idx, exp, got = diff
            raise AssertionError(
                f"l2_store instruction trace mismatch at {idx}: expected={exp}, got={got}"
            )
        exp_l2_load_instr = [item[:2] for item in fixture["trace"]["l2_load_v"]]
        diff = _first_diff(exp_l2_load_instr, env.l2_load_instr_trace)
        if diff is not None:
            idx, exp, got = diff
            raise AssertionError(
                f"l2_load instruction trace mismatch at {idx}: expected={exp}, got={got}"
            )
        diff = _first_diff(fixture["trace"]["dma_instr"], env.dma_instr_trace)
        if diff is not None:
            idx, exp, got = diff
            raise AssertionError(
                f"dma instruction trace mismatch at {idx}: expected={exp}, got={got}"
            )
        exp_r8 = [[item[0], item[2]] for item in fixture["trace"]["r8_write"]]
        got_r8 = [[item[0], item[2]] for item in env.r8_write_trace]
        diff = _first_diff(exp_r8, got_r8)
        if diff is not None:
            idx, exp, got = diff
            raise AssertionError(
                f"r8 write trace mismatch at {idx}: expected={exp}, got={got}"
            )
        for key, actual in [
            ("l2_store_v", env.l2_store_trace),
            ("dma_req", env.dma_trace),
        ]:
            expected = [[item[0]] + item[2:] for item in fixture["trace"][key]]
            diff = _first_diff(expected, actual)
            if diff is not None:
                idx, exp, got = diff
                raise AssertionError(
                    f"{key} trace mismatch at {idx}: expected={exp}, got={got}"
                )
        exp_l2_load_addrs = [[item[0], item[3]] for item in fixture["trace"]["l2_load_v"]]
        got_l2_load_addrs = [[item[0], item[2]] for item in env.l2_load_trace]
        diff = _first_diff(exp_l2_load_addrs, got_l2_load_addrs)
        if diff is not None:
            idx, exp, got = diff
            raise AssertionError(
                f"l2_load_v addr trace mismatch at {idx}: expected={exp}, got={got}"
            )
        np.testing.assert_allclose(
            rtl_hidden.astype(np.float32),
            ref_hidden.astype(np.float32),
            rtol=0.0,
            atol=5e-3,
        )
        cocotb.log.info(f"tiny-4 RTL hidden match, refresh_events={env.refresh_events}")
