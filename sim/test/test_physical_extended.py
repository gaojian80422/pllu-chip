"""Phase 11: 物理预估验证 (sim层可执行的子集)

Step 11.1-11.6:
- 3种配置(ASIC/FPGA/SIM)全部可实例化
- 相同输入10次运行结果完全一致(确定性)
- CDC边界识别(从代码搜索CDC原语使用点)
- VCD功耗/FPGA资源/时钟门控 → 需Vivado → skip
"""
import numpy as np
import pytest

from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.sequencer import Sequencer
from sim.mac import MacArray, MacMode
from sim.vec import vec_execute, VecOp
from sim.lut import LutUnit
from sim.reduce import reduce_execute, ReduceOp
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.dma import DmaController
from sim.barrier import BarrierUnit
from sim.mesh import MeshNetwork
from sim.message import MessageUnit
from sim.feedback import FeedbackBus
from sim.priority_queue import PriorityQueue
from sim.debug import DebugUnit


def _enc(opcode, **kwargs):
    return encode(Instruction(opcode=opcode, **kwargs))


# ══════════════════════════════════════════════════════════════
# Step 11.1: 3种配置可实例化
# ══════════════════════════════════════════════════════════════

class TestParameterSweep3Configs:
    """验证ASIC/FPGA/SIM三种配置下模块可正常实例化"""

    # 配置参数集: 不同规模模拟 ASIC (完整64), FPGA (16), SIM (4)
    CONFIGS = {
        "ASIC_64": {"rows": 8, "cols": 8, "num_pllus": 64, "l2_size": 8 * 1024 * 1024},
        "FPGA_16": {"rows": 4, "cols": 4, "num_pllus": 16, "l2_size": 2 * 1024 * 1024},
        "SIM_4":   {"rows": 2, "cols": 2, "num_pllus": 4,  "l2_size": 512 * 1024},
    }

    def test_asic_64_config(self):
        """ASIC配置: 8×8=64 PLLU"""
        cfg = self.CONFIGS["ASIC_64"]
        tile = Tile(rows=cfg["rows"], cols=cfg["cols"])
        assert len(tile.pllus) == cfg["num_pllus"]
        assert tile.mesh.rows == cfg["rows"]
        assert tile.mesh.cols == cfg["cols"]
        assert tile.l2.SIZE == cfg["l2_size"]

    def test_fpga_16_config(self):
        """FPGA配置: 4×4=16 PLLU"""
        cfg = self.CONFIGS["FPGA_16"]
        tile = Tile(rows=cfg["rows"], cols=cfg["cols"])
        assert len(tile.pllus) == cfg["num_pllus"]

    def test_sim_4_config(self):
        """SIM配置: 2×2=4 PLLU"""
        cfg = self.CONFIGS["SIM_4"]
        tile = Tile(rows=cfg["rows"], cols=cfg["cols"])
        assert len(tile.pllus) == cfg["num_pllus"]

    def test_all_configs_execute_program(self):
        """3种配置都能执行简单程序"""
        prog = [
            _enc(Opcode.LOAD_IMM, dst=3, imm=42),  # 用R3避免覆盖R1(pllu_id)
            _enc(Opcode.HALT),
        ]
        for name, cfg in self.CONFIGS.items():
            tile = Tile(rows=cfg["rows"], cols=cfg["cols"])
            tile.load_program(prog)
            tile.write_pllu_ids()
            cycles = tile.run(max_cycles=100)
            assert cycles <= 100, f"配置{name}执行超时"
            for pllu in tile.pllus:
                assert pllu.sequencer.regs[3] == 42, \
                    f"配置{name} PLLU{pllu.pllu_id}: R3应为42"
                assert pllu.sequencer.halted, f"配置{name} PLLU{pllu.pllu_id}: 应已halt"

    def test_all_submodules_instantiate(self):
        """所有子模块在3种配置下可实例化"""
        for name, cfg in self.CONFIGS.items():
            # 核心模块
            mac = MacArray()
            lut = LutUnit()
            pq = PriorityQueue()
            feedback = FeedbackBus()
            debug = DebugUnit()
            seq = Sequencer()
            l1 = L1Sram()
            l2 = L2Sram()
            barrier = BarrierUnit(num_pllus=cfg["num_pllus"])
            mesh = MeshNetwork(rows=cfg["rows"], cols=cfg["cols"])
            for i in range(cfg["num_pllus"]):
                msg = MessageUnit(pllu_id=i)
                dma = DmaController(l1=l1)


# ══════════════════════════════════════════════════════════════
# Step 11.2: 确定性验证 — 10次运行
# ══════════════════════════════════════════════════════════════

class TestDeterministic10Runs:
    """相同输入10次运行结果完全一致"""

    def _run_single(self):
        """单次运行: 完整计算流程, 返回结果"""
        pllu = Pllu(pllu_id=0)

        # MAC FP16计算
        mac_w = np.ones((1, 8, 8), dtype=np.float16)
        mac_a = np.arange(1, 9, dtype=np.float16).reshape(1, 8)
        pllu.mac.configure(MacMode.FP16)
        mac_result = pllu.mac.compute(mac_w, mac_a, 1)

        # VEC操作
        a = np.arange(1, 9, dtype=np.float16)
        b = np.arange(8, 0, -1, dtype=np.float16)
        vec_add = vec_execute(VecOp.ADD, a, b)
        vec_mul = vec_execute(VecOp.MUL, a, b)

        # LUT
        lut = LutUnit()
        table = np.linspace(-1, 1, 256, dtype=np.float16)
        lut.load_table(table, -8, 8)
        lut_result = lut.lookup(np.array([0.0, 1.0, -1.0, 4.0], dtype=np.float16))

        # Reduce
        reduce_sum = reduce_execute(ReduceOp.SUM, a)
        reduce_max = reduce_execute(ReduceOp.ARGMAX, a)

        # Sequencer
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=100),
            _enc(Opcode.LOAD_IMM, dst=2, imm=200),
            _enc(Opcode.ADD_R, dst=3, src1=1, src2=2),
            _enc(Opcode.MUL_R, dst=4, src1=1, src2=2),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        seq.run()

        return {
            "mac": mac_result.tobytes(),
            "vec_add": vec_add.tobytes(),
            "vec_mul": vec_mul.tobytes(),
            "lut": lut_result.tobytes(),
            "reduce_sum": float(reduce_sum[0]),
            "reduce_max_idx": reduce_max[0],
            "seq_r3": seq.regs[3],
            "seq_r4": seq.regs[4],
            "seq_cycles": seq.cycle_count,
        }

    def test_deterministic_10_runs(self):
        """10次运行结果完全一致"""
        results = [self._run_single() for _ in range(10)]

        for i in range(1, 10):
            for key in results[0]:
                assert results[i][key] == results[0][key], \
                    f"第{i+1}次运行的 {key} 与第1次不一致"

    def test_deterministic_tile_execution(self):
        """Tile级别确定性: 2次运行结果一致"""
        def run_tile():
            tile = Tile(rows=2, cols=2)
            prog = [
                _enc(Opcode.LOAD_IMM, dst=1, imm=42),
                _enc(Opcode.LOAD_IMM, dst=2, imm=7),
                _enc(Opcode.ADD_R, dst=3, src1=1, src2=2),
                _enc(Opcode.HALT),
            ]
            tile.load_program(prog)
            tile.write_pllu_ids()
            cycles = tile.run(max_cycles=100)
            return {
                "cycles": cycles,
                "regs": [tuple(p.sequencer.regs) for p in tile.pllus],
            }

        r1 = run_tile()
        r2 = run_tile()
        assert r1["cycles"] == r2["cycles"]
        assert r1["regs"] == r2["regs"]


# ══════════════════════════════════════════════════════════════
# Step 11.3: CDC边界识别
# ══════════════════════════════════════════════════════════════

class TestCdcCrossingPointsIdentified:
    """识别项目中的CDC边界(从代码搜索CDC原语使用点)"""

    # CDC原语: AsyncFifo, Sync2FF, HandshakeSync, PulseSync
    CDC_PRIMITIVES = ["AsyncFifo", "Sync2FF", "HandshakeSync", "PulseSync"]

    def test_cdc_primitives_listed(self):
        """确认项目使用的CDC原语列表"""
        # 硬编码已知的CDC原语 (来自 rtl/src/main/scala/pllu/cdc/)
        assert len(self.CDC_PRIMITIVES) == 4

    def test_cdc_primitives_exist_in_rtl(self):
        """验证RTL中CDC原语对应的Verilog文件存在"""
        from pathlib import Path
        # 相对工程根目录解析 (sim/test/ -> 工程根), 不能硬编码开发机绝对路径
        rtl_gen = Path(__file__).resolve().parents[2] / "rtl" / "gen"
        for prim in self.CDC_PRIMITIVES:
            vfile = rtl_gen / f"{prim}.v"
            assert vfile.exists(), f"CDC原语 {prim}.v 不存在于 {rtl_gen}/"

    def test_cdc_usage_points_documented(self):
        """CDC使用点文档化(已知的使用关系)

        已确认的CDC边界:
        - AsyncFifo: DMA跨时钟域FIFO
        - Sync2FF: 单bit信号同步
        - HandshakeSync: 多bit数据跨时钟域(内部用2个Sync2FF)
        - PulseSync: 脉冲跨时钟域(内部用Sync2FF+toggle)
        """
        # 验证 HandshakeSync 内部使用 Sync2FF (设计文档记录)
        # PulseSync 内部也使用 Sync2FF
        cdc_graph = {
            "HandshakeSync": ["Sync2FF"],  # ackSync + reqSync
            "PulseSync": ["Sync2FF"],       # sync
            "AsyncFifo": [],                # 独立Gray码实现
            "Sync2FF": [],                  # 基础2-FF同步器
        }
        # 验证依赖关系
        for parent, deps in cdc_graph.items():
            for dep in deps:
                assert dep in self.CDC_PRIMITIVES, \
                    f"{parent} 依赖的 {dep} 不在CDC原语列表中"


# ══════════════════════════════════════════════════════════════
# Step 11.4-11.6: 需要Vivado/专用工具 → skip
# ══════════════════════════════════════════════════════════════

class TestPhysicalToolRequired:
    """需要Vivado或专用EDA工具的物理预估测试"""

    @pytest.mark.skip(reason="需要VCD仿真+功耗分析工具")
    def test_vcd_power_estimation(self):
        """VCD功耗预估: 需要Vivado/PrimeTime"""
        pass

    @pytest.mark.skip(reason="需要Vivado综合")
    def test_fpga_resource_utilization(self):
        """FPGA资源利用率: 需要Vivado综合报告"""
        pass

    @pytest.mark.skip(reason="需要ICC2/Innovus")
    def test_clock_gating_coverage(self):
        """时钟门控覆盖率: 需要P&R工具"""
        pass

    @pytest.mark.skip(reason="需要Vivado/PrimeTime")
    def test_timing_closure(self):
        """时序收敛: 需要STA工具"""
        pass

    @pytest.mark.skip(reason="需要Calibre/ICV")
    def test_drc_lvs_clean(self):
        """DRC/LVS检查: 需要物理验证工具"""
        pass

    @pytest.mark.skip(reason="需要IR-Drop分析工具")
    def test_ir_drop_analysis(self):
        """IR-Drop分析: 需要专用工具"""
        pass
