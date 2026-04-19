#!/usr/bin/env python3
"""RTL cocotb 全量测试 — 双仿真器（Verilator + Icarus）

用法：
    source compiler/.venv312/bin/activate && unset PYTHONPATH
    python scripts/run_cocotb_all.py                  # 双仿真器
    python scripts/run_cocotb_all.py --sim verilator  # 仅 Verilator
    python scripts/run_cocotb_all.py --sim icarus     # 仅 Icarus
    python scripts/run_cocotb_all.py --module test_sequencer  # 单模块
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

# TOPLEVEL → MODULE 映射表（来源: docs/test_guide.md）
MODULES = [
    ("test_async_fifo", "AsyncFifo"),
    ("test_async_fifo_extended", "AsyncFifo"),
    ("test_axi4_arbiter", "AxiLite4SimpleArbiter"),
    ("test_axi4_arbiter_extended", "AxiLite4SimpleArbiter"),
    ("test_axi4_to_axilite4", "Axi4ToAxiLite4"),
    ("test_axi4_to_axilite4_extended", "Axi4ToAxiLite4"),
    ("test_axi_cdc_bridge", "AxiCdcBridge"),
    ("test_axi_cdc_bridge_extended", "AxiCdcBridge"),
    ("test_axi_interconnect", "AxiInterconnectSim"),
    ("test_axi_interconnect_extended", "AxiInterconnectSim"),
    ("test_barrier_tree", "BarrierTreeSim"),
    ("test_barrier_tree_extended", "BarrierTreeSim"),
    ("test_dma_arbiter", "DmaRequestArbiter"),
    ("test_dma_arbiter_extended", "DmaRequestArbiter"),
    ("test_dma_controller", "DmaControllerSim"),
    ("test_dma_controller_extended", "DmaControllerSim"),
    ("test_feedback_mux", "FeedbackMux"),
    ("test_feedback_mux_extended", "FeedbackMux"),
    ("test_global_ctrl", "GlobalCtrlSim"),
    ("test_global_ctrl_extended", "GlobalCtrlSim"),
    ("test_gpio_ctrl", "GpioCtrl"),
    ("test_gpio_ctrl_extended", "GpioCtrl"),
    ("test_interrupt_ctrl", "InterruptCtrl"),
    ("test_interrupt_ctrl_extended", "InterruptCtrl"),
    ("test_l1_sram", "L1Sram"),
    ("test_l1_sram_extended", "L1Sram"),
    ("test_l2_sram", "L2SramSim"),
    ("test_l2_sram_extended", "L2SramSim"),
    ("test_lut_unit", "LutUnit"),
    ("test_lut_unit_extended", "LutUnit"),
    ("test_lut_unit_fp32", "LutUnit"),
    ("test_lut_unit_fp32_extended", "LutUnit"),
    ("test_mac_array", "MacArrayV2"),
    ("test_mac_array_extended", "MacArrayV2"),
    ("test_mesh_interconnect", "MeshInterconnect"),
    ("test_mesh_interconnect_extended", "MeshInterconnect"),
    ("test_mmio_decoder", "MmioDecoder"),
    ("test_mmio_decoder_extended", "MmioDecoder"),
    ("test_msg_fifo", "MsgFifo"),
    ("test_msg_fifo_extended", "MsgFifo"),
    ("test_msg_interface", "MsgInterface"),
    ("test_msg_interface_extended", "MsgInterface"),
    ("test_pllu_cluster", "PlluCluster"),
    ("test_pllu_cluster_extended", "PlluCluster"),
    ("test_pllu_debug_bridge", "PlluDebugBridgeSim"),
    ("test_pllu_debug_bridge_extended", "PlluDebugBridgeSim"),
    ("test_pllu_l2_bridge", "PlluL2Bridge"),
    ("test_pllu_l2_bridge_extended", "PlluL2Bridge"),
    ("test_pllu_unit", "PlluUnit"),
    ("test_pllu_unit_extended", "PlluUnit"),
    ("test_priority_queue", "PriorityQueue"),
    ("test_priority_queue_extended", "PriorityQueue"),
    ("test_reduce_unit", "ReduceUnit"),
    ("test_reduce_unit_extended", "ReduceUnit"),
    ("test_riscv_sram", "RiscvSramSim"),
    ("test_riscv_sram_extended", "RiscvSramSim"),
    ("test_riscv_subsystem", "RiscvSubsystem"),
    ("test_riscv_subsystem_extended", "RiscvSubsystem"),
    ("test_seq_integration", "Sequencer"),
    ("test_seq_integration_extended", "Sequencer"),
    ("test_seq_loopstack", "SeqLoopStack"),
    ("test_seq_loopstack_extended", "SeqLoopStack"),
    ("test_seq_regfile", "SeqRegFile"),
    ("test_seq_regfile_extended", "SeqRegFile"),
    ("test_sequencer", "Sequencer"),
    ("test_sequencer_extended", "Sequencer"),
    ("test_spi_flash_ctrl", "SpiFlashCtrl"),
    ("test_spi_flash_ctrl_extended", "SpiFlashCtrl"),
    ("test_temp_alert", "TempAlert"),
    ("test_temp_alert_extended", "TempAlert"),
    ("test_timer_ctrl", "TimerCtrl"),
    ("test_timer_ctrl_extended", "TimerCtrl"),
    ("test_uart_ctrl", "UartCtrl"),
    ("test_uart_ctrl_extended", "UartCtrl"),
    ("test_vec_alu", "VecAlu"),
    ("test_vec_alu_extended", "VecAlu"),
    ("test_vec_alu_fp32", "VecAlu"),
    ("test_vec_alu_fp32_extended", "VecAlu"),
    ("test_sim_top_extended", "PlluSimTop"),
    ("test_watchdog", "WatchdogSim"),
    ("test_watchdog_extended", "WatchdogSim"),
]

COCOTB_DIR = Path(__file__).resolve().parent.parent / "test" / "cocotb_tests"
DEFAULT_TIMEOUT = 300  # 秒 — 小/中等模块
# Step 85 RT-REG-TIMEOUT: 大 RTL 模块 (整 PLLU / 整 cluster / 整 sim top) 在外部 CPU
# 压力 (如并行 pythia fullsim) 下 300s 不够。单独放宽到 900s。Step 101 Direction C。
LARGE_MODULE_TIMEOUTS = {
    "test_pllu_cluster": 900,
    "test_pllu_cluster_extended": 900,
    "test_pllu_unit": 900,
    "test_pllu_unit_extended": 900,
    "test_sim_top_extended": 900,
}


def _timeout_for(mod: str, default: int, overrides: dict[str, int]) -> int:
    return overrides.get(mod, default)


def run_one(mod: str, top: str, sim: str, timeout: int) -> tuple[int, int, bool, int]:
    """运行单个模块测试，返回 (pass_count, fail_count, timed_out, timeout_used)"""
    for f in ["sim_build", "results.xml"]:
        p = COCOTB_DIR / f
        if p.exists():
            if p.is_dir():
                shutil.rmtree(p)
            else:
                p.unlink()

    try:
        r = subprocess.run(
            ["make", f"SIM={sim}", f"TOPLEVEL={top}", f"MODULE={mod}"],
            capture_output=True, text=True, timeout=timeout, cwd=COCOTB_DIR,
        )
        out = r.stdout + r.stderr
        m = re.search(r"TESTS=(\d+)\s+PASS=(\d+)\s+FAIL=(\d+)", out)
        if m:
            return int(m.group(2)), int(m.group(3)), False, timeout
        return 0, 1, False, timeout
    except subprocess.TimeoutExpired:
        return 0, 0, True, timeout


def main():
    parser = argparse.ArgumentParser(
        description="RTL cocotb 全量测试",
        epilog=(
            "Timeout 策略: 默认 300s/模块; 大模块 (pllu_cluster, pllu_unit, "
            "sim_top_extended 及其 _extended) 自动放宽到 900s (Step 101)。用 "
            "--timeout N 覆盖小模块默认, --large-timeout N 覆盖大模块默认。"
        ),
    )
    parser.add_argument("--sim", choices=["verilator", "icarus", "both"],
                        default="both", help="仿真器（默认 both）")
    parser.add_argument("--module", help="只跑指定模块（如 test_sequencer）")
    parser.add_argument("--timeout", type=int, default=DEFAULT_TIMEOUT,
                        help=f"小/中模块 timeout 秒 (默认 {DEFAULT_TIMEOUT})")
    parser.add_argument("--large-timeout", type=int, default=None,
                        help="大模块 timeout 秒覆盖 (默认见 LARGE_MODULE_TIMEOUTS)")
    args = parser.parse_args()

    large_overrides = dict(LARGE_MODULE_TIMEOUTS)
    if args.large_timeout is not None:
        for k in large_overrides:
            large_overrides[k] = args.large_timeout

    sims = ["verilator", "icarus"] if args.sim == "both" else [args.sim]

    if args.module:
        modules = [(m, t) for m, t in MODULES if m == args.module]
        if not modules:
            print(f"未知模块: {args.module}")
            sys.exit(1)
    else:
        modules = MODULES

    all_ok = True
    for sim in sims:
        print(f"\n{'='*60}")
        print(f"  {sim.upper()} — {len(modules)} 模块")
        print(f"{'='*60}")

        mod_pass = mod_fail = total_p = total_f = 0
        failures = []

        for mod, top in modules:
            t_used = _timeout_for(mod, args.timeout, large_overrides)
            p, f, timed_out, t_actual = run_one(mod, top, sim, t_used)
            total_p += p
            total_f += f

            if timed_out:
                mod_fail += 1
                failures.append(f"{mod}(timeout>{t_actual}s)")
                print(f"  TMOUT {mod:30s} ({top}) >{t_actual}s")
            elif f == 0:
                mod_pass += 1
                print(f"  PASS  {mod:30s} ({top}) {p} tests")
            else:
                mod_fail += 1
                failures.append(f"{mod}({f}fail)")
                print(f"  FAIL  {mod:30s} ({top}) {p}/{p+f} pass, {f} fail")
                all_ok = False

        print(f"\n--- {sim} 汇总 ---")
        print(f"模块: PASS={mod_pass}  FAIL={mod_fail}  / {mod_pass+mod_fail}")
        print(f"测试: PASS={total_p}  FAIL={total_f}")
        if failures:
            print(f"失败: {', '.join(failures)}")

    sys.exit(0 if all_ok else 1)


if __name__ == "__main__":
    main()
