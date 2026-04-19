"""Step 97 RT-FFN-4: Python sim SiLU + VEC_MUL + copy-back baseline

目标: 复现 Step 95 pc=1028 反汇编对应的指令序列 (SiLU 分解 +
copy-back 到 output 区), 确认 Python sim 在同一输入下 **不** 产出
[1.0]×8 饱和结果, 排除 "Python sim 本身有 bug" 嫌疑, 为 RTL 侧
根因定位建立 baseline。

对照反汇编 (Step 95 iram md5=3d019673):
  pc=992-1002: _emit_chunked_map_from_output("max") 把 output[0..3]
               备份到 scratch[272..275] (32 lanes)
  pc=1003-1004: SET_LUT 加载 sigmoid LUT (slot 1891)
  pc=1005: LUT_EXEC R5, R5, 32 (就地覆盖 output[0..3] = sigmoid(x))
  pc=1008-1017: MUL scratch = scratch * output (SiLU = x * sigmoid(x))
  pc=1018-1027: copy-back scratch -> output (通过 VEC_MAX(a,a)=a)
  pc=1028: BARRIER 2048 (probe 点)

期望: output slot 3 = SiLU(gate[24..32]), 不是全 1.0。
"""
import numpy as np
import pytest
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_sigmoid_table


_LUT_SLOT = 1891
_SCRATCH_BASE = 272  # _SCRATCH_VEC_BASE in op_lowering.py


def _build_silu_decompose_program():
    """严格按 Step 95 pc=992-1027 指令序列构造"""
    prog = [
        # pc=992 MOVE R6, R4 简化为 LOAD_IMM
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=_SCRATCH_BASE)),
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=_SCRATCH_BASE)),
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),

        # pc=993-1002: backup output 0..3 -> scratch 272..275
        encode(Instruction(Opcode.VEC_OP, dst=6, src1=5, src2=5, imm=4)),  # MAX=copy
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=_SCRATCH_BASE + 1)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=1)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=7, src2=7, imm=4)),
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=_SCRATCH_BASE + 2)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=2)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=7, src2=7, imm=4)),
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=_SCRATCH_BASE + 3)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=3)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=7, src2=7, imm=4)),

        # pc=1003-1005: SET_LUT + LUT_EXEC 32 lane 覆盖 output
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=_LUT_SLOT)),
        encode(Instruction(Opcode.SET_LUT, src1=12, imm=256)),
        # SET_LUT 可能覆盖 R12 之外的寄存器语义, 保险起见重设 R5/R6 确保
        # 指令序列与反汇编 pc=1005 一致 (LUT_EXEC R5,R5,32 需要 R5=0 即 output 基址)
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),
        encode(Instruction(Opcode.LUT_EXEC, dst=5, src1=5, imm=32)),

        # pc=1008-1017: MUL scratch = scratch * output
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=_SCRATCH_BASE)),
        encode(Instruction(Opcode.VEC_OP, dst=6, src1=6, src2=5, imm=2)),  # MUL
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=_SCRATCH_BASE + 1)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=1)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=12, src2=7, imm=2)),
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=_SCRATCH_BASE + 2)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=2)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=12, src2=7, imm=2)),
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=_SCRATCH_BASE + 3)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=3)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=12, src2=7, imm=2)),

        # pc=1018-1027: copy-back scratch -> output via VEC_MAX
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=_SCRATCH_BASE)),
        encode(Instruction(Opcode.VEC_OP, dst=5, src1=6, src2=6, imm=4)),
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=1)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=_SCRATCH_BASE + 1)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=7, src2=7, imm=4)),
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=2)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=_SCRATCH_BASE + 2)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=7, src2=7, imm=4)),
        encode(Instruction(Opcode.LOAD_IMM, dst=12, imm=3)),
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=_SCRATCH_BASE + 3)),
        encode(Instruction(Opcode.VEC_OP, dst=12, src1=7, src2=7, imm=4)),

        # HALT 替代 pc=1028 BARRIER
        encode(Instruction(Opcode.HALT)),
    ]
    return prog


def _prepare_lut(pllu):
    """在 pllu.l1 预装 sigmoid LUT 到 slot _LUT_SLOT (compute side)"""
    table, xmin, xmax = make_sigmoid_table(256, -12.0, 12.0)
    lut_inv = np.float32(1.0 / (xmax - xmin))
    header = np.array([xmin, xmax, lut_inv], dtype=np.float32).tobytes()
    lut_data = header + table.tobytes()
    pllu.l1.active_buf = 1  # 统一 compute side, 避免后续写 output 时切换半区导致 LUT 失效
    pllu.l1.write_block(_LUT_SLOT * 16, lut_data, is_dma=False)


def _write_output(pllu, gate32):
    """写 gate 32 lane 到 L1 compute side output slot 0..3"""
    # active_buf 已由 _prepare_lut 设为 1, 保持 compute side 写
    pllu.l1.write_block(0, gate32.tobytes(), is_dma=False)


def _run_pllu(tile, max_cycles=5000):
    tile.load_program(_build_silu_decompose_program())
    tile.write_pllu_ids()
    tile.barrier.set_barrier_mask(1)
    tile.run(max_cycles=max_cycles)


def _silu_ref(gate32: np.ndarray) -> np.ndarray:
    g32 = gate32.astype(np.float32)
    return (g32 / (1.0 + np.exp(-g32))).astype(np.float16)


def test_silu_decompose_normal_gate():
    """正常 gate 值 ([-3, 3] 内) SiLU LUT 分解结果与 numpy ref 高匹配"""
    tile = Tile(rows=1, cols=1, dram_size=32 * 1024)
    p = tile.pllus[0]
    _prepare_lut(p)

    gate = np.random.default_rng(42).standard_normal(32).astype(np.float16)
    # 覆盖 pc=971 观察的 gate[0..8]
    gate[0:8] = [1.21, 0.6055, 0.4734, -0.0629,
                 -0.2429, -0.0566, -0.0445, -0.2705]
    _write_output(p, gate)
    _run_pllu(tile)

    out = np.frombuffer(p.l1.read_block(0, 64), dtype=np.float16)
    ref = _silu_ref(gate)
    # LUT 插值误差 < 0.02
    max_err = float(np.max(np.abs(out.astype(np.float32) - ref.astype(np.float32))))
    assert max_err < 0.02, (
        f"SiLU LUT 分解误差 {max_err:.4f} 超过 0.02, out={out}, ref={ref}"
    )
    # output slot 3 不应全 1.0 (RTL bug 复现点)
    slot3 = out[24:32]
    assert not np.all(slot3 == np.float16(1.0)), (
        f"output slot 3 全 1.0 饱和, 不符合 SiLU 范围 (-0.278, +inf), slot3={slot3}"
    )


def test_silu_decompose_large_positive_gate_lut_not_saturating():
    """验证 H1 排除: 极大 gate 值 (> LUT 范围 [-12, 12]) 下 LUT 不会让 output 变全 1.0"""
    tile = Tile(rows=1, cols=1, dram_size=32 * 1024)
    p = tile.pllus[0]
    _prepare_lut(p)

    # 构造 gate[24..32] 全部很大 (+20), 触发 sigmoid LUT 输入饱和 (clamp 到 12)
    gate = np.random.default_rng(43).standard_normal(32).astype(np.float16) * 0.3
    gate[24:32] = [20.0, 18.0, 15.0, 25.0, 30.0, 50.0, 12.5, 13.0]
    _write_output(p, gate)
    _run_pllu(tile)

    out = np.frombuffer(p.l1.read_block(0, 64), dtype=np.float16)
    slot3 = out[24:32]
    # SiLU(x) 对 x>12 约等于 x 本身 (sigmoid(x)~1), 所以 slot3 约等于 gate[24:32]
    expected = gate[24:32].astype(np.float32)
    # slot3 应保持接近 gate (不是全 1.0)
    mean_err = float(np.mean(np.abs(slot3.astype(np.float32) - expected)))
    assert mean_err < 2.0, (
        f"极大 gate 值 SiLU 分解偏差过大, mean_err={mean_err}, slot3={slot3}, expected={expected}"
    )
    # 关键: 不应全 1.0
    assert not np.all(slot3 == np.float16(1.0)), (
        f"output slot 3 即使极大 gate 也不应全 1.0, slot3={slot3}"
    )


def test_silu_decompose_all_zero_gate():
    """zero gate -> SiLU(0)=0, 不会出现 1.0 饱和"""
    tile = Tile(rows=1, cols=1, dram_size=32 * 1024)
    p = tile.pllus[0]
    _prepare_lut(p)
    gate = np.zeros(32, dtype=np.float16)
    _write_output(p, gate)
    _run_pllu(tile)
    out = np.frombuffer(p.l1.read_block(0, 64), dtype=np.float16)
    assert np.allclose(out.astype(np.float32), 0.0, atol=0.01), (
        f"SiLU(0)=0 期望全 0, 实际 out={out}"
    )
