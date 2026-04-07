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
# 地址映射: byte_addr → bank_idx = (byte_addr >> 4) % N_BANKS
#           word_in_bank = (byte_addr >> 4) // N_BANKS
#           symbol = byte_addr & 0xF
L2_N_BANKS = 32
L2_WORDS_PER_BANK = 16384  # 8MB / 32 banks / 16 bytes


def _write_l2(dut, byte_offset: int, data: bytes):
    """写入 L2Sram 内部存储 (bank-aware, symbol-level)。只写非零 128-bit words。"""
    l2 = dut.socCore.l2Sram_1
    # 缓存 bank mem 引用，避免重复 getattr
    bank_mems = {}
    for b in range(L2_N_BANKS):
        for s in range(16):
            bank_mems[(b, s)] = getattr(l2, f"banks_{b}_mem_symbol{s}")

    written = 0
    for word_start in range(0, len(data), 16):
        chunk = data[word_start:word_start + 16]
        if chunk == bytes(len(chunk)):
            continue  # 跳过全零 word
        addr_base = byte_offset + word_start
        word_idx = addr_base >> 4
        bank_idx = word_idx % L2_N_BANKS
        word_in_bank = word_idx // L2_N_BANKS
        for s, byte_val in enumerate(chunk):
            bank_mems[(bank_idx, s)][word_in_bank].value = byte_val
        written += 1

    cocotb.log.info(f"  L2: wrote {written} non-zero 128-bit words")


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


async def wait_all_halted(dut, num_pllus: int, max_cycles: int = 2_000_000):
    """等待所有 PLLU HALT。

    优化: 不逐 cycle 检查所有 64 PLLU 的 halted 信号（Python 开销太大）。
    改为批量推进 clock，周期性采样。
    """
    check_interval = 5000  # 每 5000 cycles 检查一次 (减少 Python 开销)
    report_interval = 5000  # 首次 report 也在 5000
    cycle = 0

    while cycle < max_cycles:
        # 批量推进 clock，减少 Python 开销
        for _ in range(check_interval):
            await RisingEdge(dut.clk)
        cycle += check_interval

        # 检查是否全部 halted
        all_halted = True
        for i in range(num_pllus):
            if not int(_pllu(dut, i).io_halted.value):
                all_halted = False
                break
        if all_halted:
            cocotb.log.info(f"  all {num_pllus} PLLUs halted at cycle ~{cycle}")
            return cycle

        # 周期性进度报告
        if cycle % report_interval == 0:
            n_halted = sum(1 for i in range(num_pllus)
                          if int(_pllu(dut, i).io_halted.value))
            pc0 = int(_pllu(dut, 0).seq.pc.value)
            pcs = [int(_pllu(dut, i).seq.pc.value) for i in [0, 1, 16, 32, 48, 63]]
            # 采样各通道 DMA 状态
            dma_info = ""
            try:
                for dc_name in ["dmaController_4", "dmaControllers_extra_0",
                                "dmaControllers_extra_1", "dmaControllers_extra_2"]:
                    dc = getattr(dut.socCore, dc_name, None)
                    if dc:
                        busy = int(dc.io_busy.value) if hasattr(dc, "io_busy") else -1
                        dreq = int(dc.io_dramReq.value) if hasattr(dc, "io_dramReq") else -1
                        dgrant = int(dc.io_dramGrant.value) if hasattr(dc, "io_dramGrant") else -1
                        dma_info += f" ch{dc_name[-1]}:b={busy},r={dreq},g={dgrant}"
            except Exception:
                pass
            cocotb.log.info(
                f"  cycle {cycle}: {n_halted}/{num_pllus} halted, "
                f"PCs=[{pcs[0]},{pcs[1]},{pcs[2]},{pcs[3]},{pcs[4]},{pcs[5]}]{dma_info}")

    # 超时诊断
    not_halted = []
    for i in range(num_pllus):
        if not int(_pllu(dut, i).io_halted.value):
            pc = int(_pllu(dut, i).seq.pc.value)
            not_halted.append(f"PLLU{i}:pc={pc}")
    cocotb.log.error(f"TIMEOUT after {max_cycles} cycles, "
                     f"not_halted={len(not_halted)}: {not_halted[:8]}")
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
    """通过直接信号访问设置寄存器 (SeqRegFile 展开 regs_0..15)"""
    n = fixture["meta"]["num_pllus"]
    for i in range(n):
        pllu = _pllu(dut, i)
        regs = fixture["regs"][i]
        rf = pllu.seq.regFile
        for r_idx, val in enumerate(regs):
            if r_idx == 0:
                continue  # R0 = 0 (硬件)
            getattr(rf, f"regs_{r_idx}").value = int(val) & 0xFFFF
    await RisingEdge(dut.clk)
    cocotb.log.info(f"  regs loaded for {n} PLLUs")


# ── Hidden state 读回 ──

def read_hidden_state(dut, num_pllus: int, hidden_dim: int) -> np.ndarray:
    """从各 PLLU L1[0x0000] 读回 hidden state 并拼接"""
    local_dim = hidden_dim // num_pllus
    hidden = np.zeros(hidden_dim, dtype=np.float16)
    for i in range(num_pllus):
        data = _read_mem(_pllu(dut, i).l1Sram.mem, 0, local_dim * 2)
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
        cycles = await wait_all_halted(dut, meta["num_pllus"], max_cycles=500_000)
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
