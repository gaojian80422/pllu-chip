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
from cocotb.triggers import RisingEdge

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

NUM_PLLUS = 64
VENV_PYTHON = ROOT / "compiler" / ".venv311" / "bin" / "python"

# ── 信号路径 (Step 56 验证通过) ──
# SimDram: dut.simDram_1.mem[word_idx]
# L1:      dut.socCore.plluCluster_1.pllus_{i}.l1Sram_64.mem[word_idx]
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


def _read_mem(mem, offset_words, size_bytes: int) -> bytes:
    """直接读取 Verilator 内部 Mem"""
    raw = bytearray()
    nwords = (size_bytes + 15) // 16
    for w in range(offset_words, offset_words + nwords):
        raw.extend(int(mem[w].value).to_bytes(16, "little"))
    return bytes(raw[:size_bytes])


# ── DUT 控制 ──

async def reset_dut(dut):
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    dut.inReset.value = 1
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0
    for _ in range(10):
        await RisingEdge(dut.clk)
    dut.inReset.value = 0
    for _ in range(5):
        await RisingEdge(dut.clk)


async def start_pllus(dut):
    """通过 GlobalCtrl 的 start 信号启动所有 PLLU"""
    # GlobalCtrl 在 PlluSocCore 内部, start 信号连接到 plluCluster
    # 直接设置 cluster 的 start 信号
    dut.socCore.plluCluster_1.io_plluStart.value = 1
    await RisingEdge(dut.clk)
    dut.socCore.plluCluster_1.io_plluStart.value = 0
    await RisingEdge(dut.clk)


async def wait_all_halted(dut, num_pllus: int, max_cycles: int = 2_000_000):
    """等待所有 PLLU HALT"""
    for cycle in range(max_cycles):
        await RisingEdge(dut.clk)
        all_halted = True
        for i in range(num_pllus):
            if not int(_pllu(dut, i).io_halted.value):
                all_halted = False
                break
        if all_halted:
            return cycle + 1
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
    return {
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


# ── 预加载 ──

async def preload_all(dut, fixture: dict):
    """零时钟预加载所有内存 + 1 个 clock edge 刷新"""
    n = fixture["meta"]["num_pllus"]

    # DRAM
    _write_mem(dut.simDram_1.mem, 0, fixture["dram"])

    # L2
    _write_mem(dut.socCore.l2Sram_1.mem, 0, fixture["l2"])

    # Per-PLLU: IRAM + L1
    for i in range(n):
        pllu = _pllu(dut, i)
        # IRAM
        for idx, word in enumerate(fixture["iram"]):
            pllu.seq.iram[idx].value = int(word)
        # L1
        _write_mem(pllu.l1Sram_64.mem, 0, fixture["l1_images"][i])

    # 刷新
    await RisingEdge(dut.clk)


async def preload_regs(dut, fixture: dict):
    """通过直接信号访问设置寄存器"""
    n = fixture["meta"]["num_pllus"]
    for i in range(n):
        pllu = _pllu(dut, i)
        regs = fixture["regs"][i]
        # SeqRegFile: 寄存器存储在 Sequencer 内部
        # 通过 debug bridge 写寄存器或直接访问 regFile
        # 尝试直接写 regFile 内部
        try:
            for r_idx, val in enumerate(regs):
                if r_idx == 0:
                    continue  # R0 = 0 (硬件)
                pllu.seq.regFile_1.regs[r_idx].value = int(val) & 0xFFFF
        except AttributeError:
            # fallback: 用 debug bridge
            cocotb.log.warning(f"PLLU {i} regFile direct access failed, skipping regs")
            break
    await RisingEdge(dut.clk)


# ── Hidden state 读回 ──

def read_hidden_state(dut, num_pllus: int, hidden_dim: int) -> np.ndarray:
    """从各 PLLU L1[0x0000] 读回 hidden state 并拼接"""
    local_dim = hidden_dim // num_pllus
    hidden = np.zeros(hidden_dim, dtype=np.float16)
    for i in range(num_pllus):
        data = _read_mem(_pllu(dut, i).l1Sram_64.mem, 0, local_dim * 2)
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
async def test_smoke_signal_paths(dut):
    """Smoke: 验证 Verilator 内部信号路径可达"""
    await reset_dut(dut)

    # SimDram
    test_val = 0xDEADBEEF_CAFEBABE_12345678_9ABCDEF0
    dut.simDram_1.mem[0].value = test_val
    await RisingEdge(dut.clk)
    assert int(dut.simDram_1.mem[0].value) == test_val
    cocotb.log.info("SimDram OK")

    # L1
    pllu0 = _pllu(dut, 0)
    pllu0.l1Sram_64.mem[0].value = test_val
    await RisingEdge(dut.clk)
    assert int(pllu0.l1Sram_64.mem[0].value) == test_val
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

@cocotb.test(timeout_time=7200, timeout_unit="sec")
async def test_pythia_70m_single_token(dut):
    """Pythia-70m: 单 token RTL vs Python sim 对齐"""
    if not VENV_PYTHON.exists():
        cocotb.log.warning("compiler venv not found, skipping")
        return

    await reset_dut(dut)

    with tempfile.TemporaryDirectory() as tmp:
        fixture_dir = Path(tmp) / "fixture"
        cocotb.log.info("generating fixture for Pythia-70m...")
        generate_fixture(
            "EleutherAI/pythia-70m",
            prompt="The capital of France is",
            max_tokens=1,
            output_dir=fixture_dir)
        fixture = load_fixture(fixture_dir)
        meta = fixture["meta"]

        cocotb.log.info(f"preloading {meta['num_pllus']} PLLUs, "
                        f"dram={len(fixture['dram'])/1024/1024:.1f}MB")
        await preload_all(dut, fixture)
        await preload_regs(dut, fixture)

        cocotb.log.info("starting PLLUs...")
        await start_pllus(dut)

        cocotb.log.info("waiting for HALT...")
        cycles = await wait_all_halted(dut, meta["num_pllus"])
        cocotb.log.info(f"all halted after {cycles} cycles")

        hidden = read_hidden_state(dut, meta["num_pllus"], meta["hidden_dim"])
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
