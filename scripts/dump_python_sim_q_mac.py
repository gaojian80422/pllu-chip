"""诊断脚本: 运行 Python sim Pythia-70m 直到 pllu0 到达 Q 投影 MAC_START (pc=247),
dump L1 R8/R9 邻域 + 寄存器, 供 RT-FULL-6 与 RTL fullSim 对比使用。

用法:
    source compiler/.venv311/bin/activate
    python scripts/dump_python_sim_q_mac.py \
        --model-id EleutherAI/pythia-70m \
        --prompt "The capital of France is" \
        --out /tmp/q_mac_ref.npz
"""
from __future__ import annotations

import argparse
import sys
import tempfile
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "compiler" / "python"))


Q_MAC_PC = 247  # 经 iram 反汇编确认: 第一个 MAC_START (Q 投影)

# 多点 trace: pc → label, 用于 RT-FULL-6 Step 70 LayerNorm/DMA 上游分叉
# RT-FULL-15 Phase 2 新增 pc=100/130/144/150/182, 聚焦 RMSNorm global sum/rsqrt 链
# RT-FULL-15 Phase 3 新增 pc=143 (pre-CALL local sum) / pc=1198 (post-barrier L2 dump)
TRACE_PCS = {
    10:  "pre_call_reduce",     # REDUCE_OP R11, R6, 192 — 局部 sum
    13:  "post_call_rmsnorm",   # STORE_L1 R11, R0, 2200 — 子程序返回后
    100: "rms_prescale_branch", # RMSNorm prescale 分支区段 (CMP_R/BRANCH_IF 依赖 global max)
    130: "rms_prescale_tail",   # prescale case 尾部 / sum prescale 常量写入
    143: "pre_call_local_sum",  # CALL 1194 — R11 此刻 = pllu0 local sum(x²)×sum_prescale
    144: "rms_post_global_sum", # L2 global sum(x²) 归约完成 → L1[scratch_vec] 写标量
    150: "rms_pre_lut",         # SET_LUT(rsqrt) 加载前后
    182: "rms_post_rsqrt",      # LUT 输出 + normalized rsqrt 归一化位运算完成
    1198: "post_barrier_l2",    # BARRIER 0x1e10 释放后, 64 PLLU 局部 sum 已写入 L2[input_base..]
    1219: "pre_tree_reduce",    # L2→L1 packed loop 完成, 准备进入 fp32 tree reduce
    225: "pre_dma_gamma",       # DMA_REQ R7, R4, 1 — pllu0 gamma load
    227: "post_dma_gamma",      # LOAD_IMM R12, 2320 — gamma 应该已在 L1[word 2320]
    231: "pre_dma_bias",        # DMA_REQ R7, R4, 1 — pllu0 bias load
    233: "post_dma_bias",       # MOVE R12, R12 — bias 应该已在 L1[word 2320] (覆盖 gamma)
    234: "pre_layernorm_add",   # PRE VEC_OP R5, R5, R12, 0 — final 写 L1[0..16]
    235: "post_layernorm_add",  # 刚 ADD 完, 下一条是 BARRIER
    237: "pre_broadcast_dma",   # DMA_REQ R12, R9, 11328 之前
    239: "post_broadcast_dma",  # DMA_WAIT 已过
    240: "pre_param_lookup",    # LOAD_L1 R7, R3, 0 — 读权重 base 表
    242: "pre_weight_dma",      # DMA_REQ R7, R8, 512 — Q weight L2→L1
    244: "post_weight_dma",     # SWAP_BUFFER — DMA_WAIT 已通过, weight 应在 L1
    247: "q_mac_start",         # MAC_START R8, R9, 64 — Q 投影计算开始
    # RT-FFN-1 (Step 95) 新增 FFN + residual 探针:
    # 覆盖 pc=710..1089, 每个算子阶段 1-2 点. 目的: 在 layer 0 max_diff=7.29
    # 的首发散 pc 定位到具体阶段 (post-attn RMSNorm / FFN-gate/up / SiLU /
    # FFN-down / residual).
    713: "post_attn_o_proj",       # attention O-projection + residual add 完成后首指令
    727: "ffn_pre_rmsnorm_gsum",   # post-attn RMSNorm: pre-CALL 1090 (global sum)
    858: "ffn_pre_rmsnorm_gsum2",  # post-attn RMSNorm: pre-CALL 1194 (global sum x2)
    942: "ffn_post_rmsnorm",       # post-attn RMSNorm gamma/bias 加载后, VEC_OP 最终
    950: "ffn_barrier_entry",      # BARRIER 512 前, FFN 入口 hidden
    963: "ffn_gate_up_mac0",       # FFN-gate/up LOOP iter 0 第一次 MAC_START
    971: "ffn_gate_up_done",       # LOOP 4 iter 完成, gate/up 累积结果 pre-SiLU
    1028: "ffn_mid_barrier",       # BARRIER 2048 前, SiLU(gate) * up 完成
    1062: "ffn_down_final_mac",    # FFN-down 最终 MAC_START (MAC_CONFIG 22)
    1078: "ffn_post_residual",     # post-FFN residual add + writeback, pre 最终 BARRIER
    1088: "ffn_pre_halt",          # BARRIER 512 前最后一指令 (pre-HALT layer 0 state)
    # RT-FFN-2 (Step 96) attention 后半 probe: pc=300..713 盲区分 7 个采点
    310: "attn_v_mac_swap",        # V MAC 入口 SWAP_BUFFER (V-MAC start)
    342: "attn_v_mac_barrier",     # BARRIER 7683: V MAC first head 完成
    501: "attn_softmax_reduce",    # REDUCE_OP R4, R12, 960 (softmax denom)
    624: "attn_head_acc_tail",     # 单 seq iter 末最后 head 累加 (pre branch-183)
    694: "attn_concat_barrier",    # BARRIER 7684: 多头 concat 完成 (pre O-proj)
    705: "attn_o_proj_mac",        # MAC_START R8, R9, 64 (O-proj Wo × attn_out)
    712: "attn_o_proj_done",       # BARRIER 7426: O-proj 完成 (pre-residual)
    # RT-FFN-6 (Step 100) FFN-MUL 细粒度 probe: pc=1008..1027 的 4 个 VEC_MUL +
    # 4 个 copy-back. Step 95 实测 pc=1028 chunk 3 (L1[R12=3*16]) = 0x3C00×8
    # 饱和. Step 99 PlluUnit 单元级复现 PASS, H3 单元级排除, 根因必在多 PLLU +
    # DMA + L2 组合. 这 8 个细粒度采点逐阶段定位何时 chunk 3 被污染.
    1008: "ffn_mul_chunk0",        # 1st VEC_MUL (chunk 0): R6 ×= R5 (sigmoid)
    1011: "ffn_mul_chunk1",        # 2nd VEC_MUL (chunk 1): scratch[273] × sigmoid[1]
    1014: "ffn_mul_chunk2",        # 3rd VEC_MUL (chunk 2): scratch[274] × sigmoid[2]
    1017: "ffn_mul_chunk3",        # 4th VEC_MUL (chunk 3): scratch[275] × sigmoid[3]
    1018: "ffn_copyback_entry",    # copy-back 入口 VEC_OP R5,R6,R6,4
    1021: "ffn_copyback_chunk1",   # chunk 1 copy-back
    1024: "ffn_copyback_chunk2",   # chunk 2 copy-back
    1027: "ffn_copyback_chunk3",   # chunk 3 copy-back (LAST — 写 L1[R12=3*16])
    # RT-FFN-2 (Step 102) V MAC 细粒度 probe: pc=310..342 盲区
    # Step 100 定位 pc=310 全 bit-exact → pc=342 L1[0] 首发散, 中间 4 关键点:
    324: "attn_v_tile_dma_done",      # V tile 13320B L2→L1 DMA_WAIT 后 (SWAP_BUFFER)
    328: "attn_weights_dma_done",     # attn_weights 11328B DMA_WAIT 后 (MOVE R11,R12)
    340: "attn_v_mac_done",           # V × attn_weights MAC_START 完成后 (LOAD_IMM R12,2320)
    341: "attn_v_mac_pre_vecop",      # pre VEC_OP R5,R5,R12,0 (slot 2320 MAC 输出快照)
    # RT-FFN-2 (Step 104) H1' 累加器残留 vs H2' scatter DMA 污染 判定 probe:
    # Python sim 只能提供 L1 baseline (RTL 特有信号 macFp16AccumRegs /
    # Sequencer.macAccumReg 仅在 RTL probe 读出). 但 L1[R12 (attn_weights)] 基线
    # 仍然有价值, 用来对比 Step 103 排除后残留的 L1 侧污染可能.
    332: "attn_pre_mac_config",       # pc=331 DMA_REQ (1B) 完成后, MAC_CONFIG 前 L1 baseline
    333: "attn_post_mac_config",      # MAC_CONFIG 后 1 指令, Sequencer macModeReg 应 = FP16
    334: "attn_pre_mac_start",        # MAC_START 前一指令, macFp16AccumRegs 应全 0
    # RT-FFN-2 (Step 107) H6 验证 phys-half 1 L1[0..128] 捕获点:
    # Step 106 锁定 RTL pc=334 phys1 L1[0..16] = Python sim pc=310 stale 数据.
    # 在 softmax 计算前/DMA后/最后 VEC_OP 后 3 点捕获 phys1 baseline, 判定 attn_weights
    # 写入路径何时分歧。
    280: "attn_softmax_pre",           # softmax 开始前 phys1 baseline
    326: "attn_weights_dma_post",      # attn_weights DMA_REQ 后 (pc=326 `DMA_REQ R12,R9,11328`)
    330: "attn_weights_vec_post",      # softmax 最后 VEC_OP 写回 attn_weights 后
}

# RT-FULL-15 Phase 2: _SCRATCH_VEC_BASE = 0x110 VEC slot, 存 RMSNorm global sum/rsqrt 标量
# byte_addr = slot * 16 = 0x1100, 对应 STORE_L1 imm = 0x110 * 8 = 0x880
_SCRATCH_BYTE_ADDR = 0x1100

# RT-FULL-15 Phase 3: 64 PLLU 的 local sum(x²) 以 fp16 写入 L2 各 pllu 槽位 lane 0
# - Python sim: L2_STORE_V 无 DMA base-reg 偏移, 直接写 L2[pllu_id*16]
# - RTL:        DMA base reg sel=1 = 0x00100000, 写 L2[0x00100000 + pllu_id*16]
# 两侧数据内容应一致 (64 × fp16), 只是物理 L2 地址不同。
_L2_INPUT_BASE_SIM = 0x00000000
_L2_REDUCE_DUMP_BYTES = 64 * 16  # 64 slots × 16B

# 另外也 dump packed scalar 区 L1 slot 346..353 (= byte 0x15A0..0x1620, 160B)
# — 这是 pllu0 从 L2 读回后重新打包的 64 个 fp16, 对应 pc=1219+ 打包树输入。
_PACKED_SCALAR_BYTE_ADDR = 0x15A0
_PACKED_SCALAR_BYTES = 160  # 10 slots × 16B 足够覆盖 64 fp16 lanes


def _snapshot_pllu0(tile) -> dict:
    """捕获 pllu0 的寄存器 + L1 full snapshot + pre-refresh shard"""
    p0 = tile.pllus[0]
    regs = [int(v) for v in p0.sequencer.regs]
    l1 = bytes(p0.l1.data)  # 全 L1 拷贝 (64KB)
    ab = int(p0.l1.active_buf) if hasattr(p0.l1, "active_buf") else 0
    return {
        "regs": regs,
        "l1": l1,
        "active_buf": ab,
        "cycle": int(p0.sequencer.cycle_count),
    }


def _snapshot_pllu0_at_barrier_236(tile, snap_holder):
    """诊断 hook: 在 pllu0 pc==236 时捕获 (pc=236 = BARRIER 512 后第一指令).
    用来对比 RTL 同点的 rel#5 dump。"""
    p0 = tile.pllus[0]
    if p0.sequencer.pc != 236 or snap_holder["taken"]:
        return
    snap_holder["taken"] = True
    snap_holder["regs"] = [int(v) for v in p0.sequencer.regs]
    snap_holder["l1_compute_first16"] = bytes(p0.l1.read_block(0, 16))
    snap_holder["active_buf"] = int(p0.l1.active_buf)


def _maybe_capture_trace(tile, trace_dict, cycle):
    """在每个 tick 前检查 pllu0.pc 是否命中 TRACE_PCS, 命中则 snapshot.
    BARRIER 停顿在 pc=235, 允许 stalled=barrier 时仍然采样 (取 stall 第一拍)."""
    p0 = tile.pllus[0]
    pc = p0.sequencer.pc
    if pc not in TRACE_PCS or pc in trace_dict:
        return
    if p0.sequencer.halted:
        return
    regs = [int(v) for v in p0.sequencer.regs]
    ab = int(p0.l1.active_buf)
    # L1[0..16] (compute side via read_block)
    l1_0 = bytes(p0.l1.read_block(0, 16))
    # L1[R8*16..+128] (weight area via read_block)
    r8_byte = (regs[8] * 16) & 0xFFFF
    l1_r8 = bytes(p0.l1.read_block(r8_byte, 128))
    # L1[R3*2..+128] (LOAD_L1 hword 表; R3 是 hword 索引)
    r3_byte = (regs[3] * 2) & 0xFFFF
    l1_r3 = bytes(p0.l1.read_block(r3_byte & ~0xF, 128))  # 16-byte 对齐读
    # L1[R12*16..+16] (VEC_OP src2 area, LayerNorm bias/gamma)
    r12_byte = (regs[12] * 16) & 0xFFFF
    l1_r12 = bytes(p0.l1.read_block(r12_byte, 16))
    # RT-FULL-15 Phase 2: _SCRATCH_VEC_BASE 区 (0x1100..+256) — RMSNorm global sum(x²)
    # 标量、prescale 常量、eps/post_lut 常量等集中在此
    l1_scratch = bytes(p0.l1.read_block(_SCRATCH_BYTE_ADDR, 256))
    # RT-FFN-2 (Step 107) H6 验证: 直接读 **物理** L1 半区 0/1 的 L1[0..128]
    # 不走 read_block 的 activeBuf XOR. Python sim 的 `p0.l1.data` 就是 64KB
    # 物理 SRAM (低 32KB = half 0, 高 32KB = half 1).
    l1_phys0_first128 = bytes(p0.l1.data[0x0000:0x0080])
    l1_phys1_first128 = bytes(p0.l1.data[0x8000:0x8080])
    entry = {
        "label": TRACE_PCS[pc],
        "cycle": cycle,
        "regs": regs,
        "ab": ab,
        "l1_0": l1_0,
        "l1_r8": l1_r8,
        "l1_r3": l1_r3,
        "l1_r12": l1_r12,
        "l1_scratch": l1_scratch,
        # Step 107 H6 字段
        "l1_phys0_first128": l1_phys0_first128,
        "l1_phys1_first128": l1_phys1_first128,
    }
    # RT-FULL-15 Phase 3 探针:
    # - pc=1198 (post-BARRIER): 64 PLLU 已写 L2, dump L2 验证 store 是否完整
    # - pc=1219 (pre-tree-reduce): L2→L1 packed loop 完成, dump L1 slot 346..353
    if pc == 1198:
        entry["l2_reduce"] = bytes(
            tile.l2.data[_L2_INPUT_BASE_SIM:_L2_INPUT_BASE_SIM + _L2_REDUCE_DUMP_BYTES])
    if pc == 1219:
        entry["l1_packed"] = bytes(
            p0.l1.read_block(_PACKED_SCALAR_BYTE_ADDR, _PACKED_SCALAR_BYTES))
    trace_dict[pc] = entry
    print(f"[trace] pc={pc:3d} ({TRACE_PCS[pc]}) cycle={cycle} "
          f"R7={regs[7]} R8={regs[8]} R11={regs[11]} R12={regs[12]}",
          file=sys.stderr)


def run_and_capture(model_id: str, prompt: str,
                    compiled_dir_override: Path | None = None) -> dict:
    from scripts.compile_model import compile_hf
    from scripts.run_inference import (
        load_compiled_model, setup_tile, prepare_pllu_l1,
    )

    if compiled_dir_override is not None:
        compiled_dir = Path(compiled_dir_override)
        print(f"[dump] reusing compiled dir {compiled_dir}", file=sys.stderr)
    else:
        compiled_dir = Path(tempfile.mkdtemp(prefix="q_mac_ref_")) / "compiled"
        compiled_dir.mkdir(parents=True, exist_ok=True)
        print(f"[dump] compiling {model_id} into {compiled_dir}...",
              file=sys.stderr)
        compile_hf(model_id, compiled_dir, verify_target="sim")
    model = load_compiled_model(compiled_dir)

    from transformers import AutoTokenizer
    tok = AutoTokenizer.from_pretrained(model_id)
    token_ids = tok.encode(prompt)
    print(f"[dump] tokens={token_ids}", file=sys.stderr)

    tile = setup_tile(model)
    meta = model["meta"]
    num_layers = meta["num_layers"]
    num_kv_heads = meta["num_kv_heads"]
    head_dim = meta["head_dim"]
    kv_max_seq = meta.get("kv_max_seq_len", meta["max_seq_len"])

    from pllu_compiler.core.l2_layout import L2Layout
    l2 = L2Layout()
    kv = l2.kv_cache_layout(
        num_kv_heads=num_kv_heads,
        head_dim=head_dim,
        max_seq_len=kv_max_seq,
        num_layers=num_layers)

    # 与 prepare_rtl_fixture.py 完全对齐: 用第一个 prompt token, position=0
    # (RTL 的初始 fixture 是在 prepare_pllu_l1(init_tile, model, first_embed, 0) 之后采的)
    first_tok = token_ids[0]
    embedding = model["embed"][first_tok].astype(np.float16)
    position = 0

    prepare_pllu_l1(tile, model, embedding, position)

    # 重置 sequencer
    for pllu in tile.pllus:
        pllu.sequencer.pc = 0
        pllu.sequencer.halted = False
        pllu.sequencer.stalled = False
        pllu.sequencer.stall_reason = None
        pllu.sequencer._loop_stack.clear()
        pllu.sequencer.ras.clear()
        pllu.sequencer.sp = 0x3E80
        pllu.sequencer.cycle_count = 0
        pllu.reset_lut_cycle()
    tile.barrier.reset()

    # 层 0 DMA base
    from scripts.run_inference import _set_attention_layer_bases
    kv_base = l2.kv_cache_base + 0 * kv["layer_stride"]
    _set_attention_layer_bases(tile, 0, kv_base)

    # 自定义 tick 循环: pllu0 在 step 前 pc==Q_MAC_PC 即捕获
    pllus = tile.pllus
    mesh_tick = tile.mesh.tick
    barrier = tile.barrier
    barrier_tick = barrier.tick
    barrier_is_released = barrier.is_released
    barrier_reset = barrier.reset
    input_refresh_dims = tile._input_refresh_vector_dims
    input_refresh_extra = getattr(tile, "_input_refresh_extra_markers", {})

    # attention marker 常量 (tile 模块里定义过, 但这里重用 tile 的 hook 处理)
    snapshot = None
    rel236_holder = {"taken": False}
    trace = {}  # pc → snapshot dict
    # RT-FFN-1 (Step 95): Python sim 单层 Pythia-70m 典型 ~3000-5000 cycles
    # 跑到 HALT. 扩到 200k 即可覆盖到 pc=1088 (FFN + residual + writeback).
    max_cycles = 200_000

    for cycle in range(max_cycles):
        # 执行前检测 pllu0 pc=236 (BARRIER 512 之后, pre-refresh)
        _snapshot_pllu0_at_barrier_236(tile, rel236_holder)
        # 多点 trace 捕获 (LayerNorm + DMA 上游路径 + RT-FFN-1 FFN/residual)
        _maybe_capture_trace(tile, trace, cycle)
        # 执行前检测 pllu0 pc=247 (Q MAC_START): 捕获 snapshot, 但不 break
        # (继续跑让 FFN 探针也能命中 pc=713..1088).
        if (not pllus[0].sequencer.halted
                and not pllus[0].sequencer.stalled
                and pllus[0].sequencer.pc == Q_MAC_PC
                and snapshot is None):
            snapshot = _snapshot_pllu0(tile)
            snapshot["hit_cycle"] = cycle
            print(f"[dump] hit Q MAC_START at cycle={cycle}, "
                  f"regs R2..R12={snapshot['regs'][2:13]}", file=sys.stderr)
            if rel236_holder["taken"]:
                pre = np.frombuffer(rel236_holder["l1_compute_first16"], dtype=np.float16)
                print(f"[dump] pre-refresh pllu0 L1[0..16] (compute side, ab={rel236_holder['active_buf']}): "
                      f"{[round(float(x),4) for x in pre]}", file=sys.stderr)
                print(f"[dump] pre-refresh regs R2..R12={rel236_holder['regs'][2:13]}",
                      file=sys.stderr)

        # RT-FFN-1: 所有 TRACE_PCS 已捕获 → 提前 break (效率)
        if snapshot is not None and len(trace) == len(TRACE_PCS):
            print(f"[dump] all {len(TRACE_PCS)} trace points captured by cycle={cycle}",
                  file=sys.stderr)
            snapshot["trace"] = trace
            break

        all_halted = True
        for pllu in pllus:
            if pllu.sequencer.step():
                all_halted = False
            pllu.step_debug()
        mesh_tick()
        barrier_tick()
        for pllu in pllus:
            pllu.check_wakeup()
            pllu.sync_error_status()
        if barrier_is_released():
            if tile._barrier_release_cycle is None:
                tile._barrier_release_cycle = cycle
                imm = barrier.last_imm
                # 复制 tile.run 的 dispatch 逻辑
                from sim.tile import (
                    ATTN_Q_HEAD_REMAP_MARKER, ATTN_K_HEAD_REMAP_MARKER,
                    ATTN_V_HEAD_REMAP_MARKER, ATTN_OUTPUT_CONCAT_MARKER)
                if imm == ATTN_Q_HEAD_REMAP_MARKER:
                    tile._remap_attention_projection("q")
                elif imm == ATTN_K_HEAD_REMAP_MARKER:
                    tile._remap_attention_projection("k")
                elif imm == ATTN_V_HEAD_REMAP_MARKER:
                    tile._remap_attention_projection("v")
                elif imm == ATTN_OUTPUT_CONCAT_MARKER:
                    tile._concat_attention_outputs()
                elif imm in input_refresh_extra:
                    full_dim, l2_offset = input_refresh_extra[imm]
                    tile._refresh_input_broadcast(full_dim, l2_offset)
                elif imm in input_refresh_dims:
                    tile._refresh_input_broadcast(imm)
            all_resumed = True
            for p in pllus:
                if p.sequencer.stalled and p.sequencer.stall_reason == "barrier":
                    all_resumed = False
                    break
            if all_resumed:
                barrier_reset()
                tile._barrier_release_cycle = None
        if all_halted:
            break

    if snapshot is None:
        raise RuntimeError(
            f"未能在 {max_cycles} cycles 内捕获 pllu0 pc=={Q_MAC_PC}")
    # RT-FFN-1: 如果因 all_halted 或 max_cycles 退出 (而非 trace 全采集 break),
    # 也要把当前 trace 挂上. Python sim 单层应 < 10k cycles 走完,
    # 未命中的 pc 可能是微程序从未到达该 pc (例如 pc=1198/1219 是 subroutine 池,
    # 仅在被 CALL 时命中).
    if "trace" not in snapshot:
        snapshot["trace"] = trace
    missing = [pc for pc in TRACE_PCS.keys() if pc not in trace]
    if missing:
        print(f"[dump] WARNING: {len(missing)} trace points MISSED: {sorted(missing)}",
              file=sys.stderr)
    return snapshot


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model-id", default="EleutherAI/pythia-70m")
    ap.add_argument("--prompt", default="The capital of France is")
    ap.add_argument("--out", default="/tmp/q_mac_ref.npz")
    ap.add_argument("--compiled-dir", default=None,
                    help="可选: 复用已有的 compiled/ 目录")
    args = ap.parse_args()

    compiled_dir = Path(args.compiled_dir) if args.compiled_dir else None
    snap = run_and_capture(args.model_id, args.prompt, compiled_dir)
    out_path = Path(args.out)
    save_dict = {
        "regs": np.array([v & 0xFFFF for v in snap["regs"]], dtype=np.uint32),
        "l1": np.frombuffer(snap["l1"], dtype=np.uint8),
        "active_buf": np.uint8(snap["active_buf"]),
        "hit_cycle": np.uint32(snap["hit_cycle"]),
    }
    # 多点 trace
    trace = snap.get("trace", {})
    for pc, data in trace.items():
        prefix = f"trace_{pc}_"
        # regs 是 16-bit signed; 存为 uint32 前 mask 到 uint16 以便与 RTL 无符号寄存器直接比对
        save_dict[prefix + "regs"] = np.array(
            [v & 0xFFFF for v in data["regs"]], dtype=np.uint32)
        save_dict[prefix + "ab"] = np.uint8(data["ab"])
        save_dict[prefix + "l1_0"] = np.frombuffer(data["l1_0"], dtype=np.uint8)
        save_dict[prefix + "l1_r8"] = np.frombuffer(data["l1_r8"], dtype=np.uint8)
        save_dict[prefix + "l1_r3"] = np.frombuffer(data["l1_r3"], dtype=np.uint8)
        save_dict[prefix + "l1_r12"] = np.frombuffer(data["l1_r12"], dtype=np.uint8)
        if "l1_scratch" in data:
            save_dict[prefix + "l1_scratch"] = np.frombuffer(data["l1_scratch"], dtype=np.uint8)
        # RT-FFN-2 (Step 107) H6 验证字段
        if "l1_phys0_first128" in data:
            save_dict[prefix + "l1_phys0_first128"] = np.frombuffer(
                data["l1_phys0_first128"], dtype=np.uint8)
        if "l1_phys1_first128" in data:
            save_dict[prefix + "l1_phys1_first128"] = np.frombuffer(
                data["l1_phys1_first128"], dtype=np.uint8)
        if "l2_reduce" in data:
            save_dict[prefix + "l2_reduce"] = np.frombuffer(data["l2_reduce"], dtype=np.uint8)
        if "l1_packed" in data:
            save_dict[prefix + "l1_packed"] = np.frombuffer(data["l1_packed"], dtype=np.uint8)
        save_dict[prefix + "cycle"] = np.uint32(data["cycle"])
    np.savez(out_path, **save_dict)
    print(f"[dump] saved snapshot + {len(trace)} trace points to {out_path}")

    # 打印可读摘要
    r = snap["regs"]
    print(f"  cycle={snap['hit_cycle']}  active_buf={snap['active_buf']}")
    print(f"  R2={r[2]}  R3={r[3]}  R5={r[5]}  R8={r[8]}  R9={r[9]}  R12={r[12]}")
    # L1 at R8*16 ~ R9*16 (word addr → byte offset *16)
    # 计算侧映射: phys = logical XOR (active_buf << 15)
    l1 = snap["l1"]
    ab = snap["active_buf"]
    half_mask = ab << 15
    r8_byte_logical = (r[8] * 16) & 0xFFFF
    r9_byte_logical = (r[9] * 16) & 0xFFFF
    r8_phys = r8_byte_logical ^ half_mask
    r9_phys = r9_byte_logical ^ half_mask
    print(f"  R8_byte_logical=0x{r8_byte_logical:04x} phys=0x{r8_phys:04x}")
    print(f"  R9_byte_logical=0x{r9_byte_logical:04x} phys=0x{r9_phys:04x}")
    # 8 FP16 at R8 (first weight row), R9 (activation vec)
    act_bytes = l1[r9_phys:r9_phys + 16]
    w0_bytes = l1[r8_phys:r8_phys + 16]
    act_fp16 = np.frombuffer(bytes(act_bytes), dtype=np.float16)
    w0_fp16 = np.frombuffer(bytes(w0_bytes), dtype=np.float16)
    print(f"  activation[0..7] = {[round(float(x),4) for x in act_fp16]}")
    print(f"  weight_row0[0..7] = {[round(float(x),4) for x in w0_fp16]}")
    # 也 dump 前 8×8 weight matrix (k=0 iteration = 64 FP16)
    w_block = np.frombuffer(bytes(l1[r8_phys:r8_phys + 128]), dtype=np.float16)
    print(f"  weight_block[0..8,0] = {[round(float(w_block[i*8]),4) for i in range(8)]}")


if __name__ == "__main__":
    main()
