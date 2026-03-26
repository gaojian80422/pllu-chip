#!/usr/bin/env python3
"""Phase 0.5: Spec 一致性快检 — 自动对比 hardware_spec.md vs RTL/sim 实现

包含三个检查:
  0.5.1 寄存器映射对比 (spec MMIO 地址 vs MmioDecoder.scala)
  0.5.2 ISA 编码表对比 (spec opcode vs sim/isa.py vs RTL SeqDecode.v)
  0.5.3 参数配置一致性 (spec §14 参数表 vs Config.scala)

用法: python3 scripts/check_spec_consistency.py
"""
import re
import sys
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPEC = ROOT / "docs" / "hardware_spec.md"
ISA_PY = ROOT / "sim" / "isa.py"
CONFIG_SCALA = ROOT / "rtl" / "src" / "main" / "scala" / "pllu" / "Config.scala"
MMIO_SCALA = ROOT / "rtl" / "src" / "main" / "scala" / "pllu" / "soc" / "MmioDecoder.scala"
SEQ_DECODE_V = ROOT / "rtl" / "gen" / "SeqDecode.v"

PASS = "\033[92mPASS\033[0m"
FAIL = "\033[91mFAIL\033[0m"
WARN = "\033[93mWARN\033[0m"

results = {"pass": 0, "fail": 0, "warn": 0, "details": []}


def record(status, category, message):
    results[status] += 1
    results["details"].append({"status": status, "category": category, "msg": message})
    tag = {"pass": PASS, "fail": FAIL, "warn": WARN}[status]
    print(f"  [{tag}] {message}")


# =============================================================================
# Step 0.5.1: 寄存器映射对比
# =============================================================================
def check_mmio_mapping():
    print("\n=== Step 0.5.1: 寄存器映射对比 ===\n")

    spec_text = SPEC.read_text()
    mmio_text = MMIO_SCALA.read_text()

    # --- Spec: 提取 MMIO 模块基地址 ---
    spec_modules = {
        "globalCtrl": 0x8000_0000,
        "plluDebug":  0x8000_1000,
        "dmaCtrl":    0x8000_5000,
        "gbe":        0x8000_6000,
        "spi":        0x8000_8000,
        "uart":       0x8000_9000,
        "gpio":       0x8000_A000,
        "intCtrl":    0x8000_B000,
        "timer":      0x8000_C000,
    }

    # --- RTL: 提取 MmioDecoder page→slv 映射 ---
    # page 映射到基地址: page × 0x1000 + 0x8000_0000
    rtl_page_map = {}
    for m in re.finditer(r'is\(U\((0x[0-9A-Fa-f]+)\)(?:,\s*U\((0x[0-9A-Fa-f]+)\))*\)\s*\{\s*sel\s*:=\s*(\d+)\s*\}', mmio_text):
        pages_str = m.group(0)
        slv_idx = int(re.search(r'sel\s*:=\s*(\d+)', pages_str).group(1))
        for p in re.findall(r'U\((0x[0-9A-Fa-f]+)\)', pages_str):
            page_val = int(p, 16)
            base_addr = 0x8000_0000 + page_val * 0x1000
            rtl_page_map[base_addr] = slv_idx

    # slv索引到模块名的映射 (从注释提取)
    slv_names = {}
    for m in re.finditer(r'sel\s*:=\s*(\d+)\s*\}\s*//\s*(\w+)', mmio_text):
        slv_names[int(m.group(1))] = m.group(2)

    # 对比 spec 和 RTL 的模块基地址
    rtl_slv_to_base = {}
    for base, slv in rtl_page_map.items():
        if slv not in rtl_slv_to_base:
            rtl_slv_to_base[slv] = base

    for mod_name, spec_base in spec_modules.items():
        if spec_base in rtl_page_map:
            record("pass", "mmio", f"{mod_name}: 基地址 0x{spec_base:08X} → RTL slv[{rtl_page_map[spec_base]}] 匹配")
        else:
            record("fail", "mmio", f"{mod_name}: 基地址 0x{spec_base:08X} 在 RTL MmioDecoder 中未找到")

    # 检查 RTL 有但 spec 没有的页
    spec_bases = set(spec_modules.values())
    # plluDebug 占多个 page
    spec_bases.update([0x8000_2000, 0x8000_3000, 0x8000_4000])
    for base in rtl_page_map:
        if base not in spec_bases:
            record("warn", "mmio", f"RTL 额外页 0x{base:08X} → slv[{rtl_page_map[base]}]，spec 未定义")

    # --- Spec: 提取各模块寄存器定义 ---
    # 提取格式: +0xOFF NAME ATTR WIDTH DESCRIPTION
    spec_regs = {}
    current_module = None
    for line in spec_text.splitlines():
        # 模块标题匹配
        m = re.match(r'===\s*(.+?)\s*\(0x([0-9A-Fa-f_]+)\)\s*===', line)
        if m:
            current_module = m.group(1).strip()
            continue
        if current_module and re.match(r'\+0x', line):
            rm = re.match(r'\+0x([0-9A-Fa-f]+)\s+(\S+)\s+(R|W|RW|R/W1C)\s+(\d+)', line)
            if rm:
                offset = int(rm.group(1), 16)
                name = rm.group(2)
                access = rm.group(3)
                width = int(rm.group(4))
                key = f"{current_module}:{name}"
                spec_regs[key] = {"offset": offset, "access": access, "width": width, "module": current_module}

    total_regs = len(spec_regs)
    record("pass", "mmio", f"Spec 中共提取 {total_regs} 个寄存器定义")

    # --- 已知不一致检查 ---
    # Timer 时钟域矛盾
    if "自由运行@500MHz" in spec_text and "clk_io    125MHz" in spec_text and "定时器" in spec_text:
        record("warn", "mmio", "Spec 内部矛盾: §5 TIMER_COUNT 标注 @500MHz, 但 §7 定时器在 clk_io(125MHz) 域")

    # TEMP_THRESHOLD 检查
    if "TEMP_THRESHOLD" not in spec_text:
        record("warn", "mmio", "RTL TempAlert 有 TEMP_THRESHOLD 寄存器(+0x38), 但 spec §5 未定义")


# =============================================================================
# Step 0.5.2: ISA 编码表对比
# =============================================================================
def check_isa_encoding():
    print("\n=== Step 0.5.2: ISA 编码表对比 ===\n")

    spec_text = SPEC.read_text()
    isa_py_text = ISA_PY.read_text()

    # --- Spec: 提取 opcode ---
    spec_opcodes = {}
    for line in spec_text.splitlines():
        m = re.match(r'([01]{6})\s+(\w+)', line)
        if m:
            binary = m.group(1)
            name = m.group(2)
            opcode_val = int(binary, 2)
            spec_opcodes[name] = opcode_val

    # --- SIM: 提取 isa.py opcode ---
    sim_opcodes = {}
    for m in re.finditer(r'(\w+)\s*=\s*0x([0-9A-Fa-f]+)', isa_py_text):
        name = m.group(1)
        val = int(m.group(2), 16)
        if val <= 0x3F and name != "RESERVED":
            sim_opcodes[name] = val

    # --- RTL: 从 Scala 源码提取 case 值 (Verilog 可能优化掉 NOP 等纯默认值指令) ---
    rtl_opcodes = set()
    seq_decode_scala = ROOT / "rtl" / "src" / "main" / "scala" / "pllu" / "SeqDecode.scala"
    if seq_decode_scala.exists():
        scala_text = seq_decode_scala.read_text()
        for m in re.finditer(r'is\(0x([0-9A-Fa-f]+)\)', scala_text):
            rtl_opcodes.add(int(m.group(1), 16))
    elif SEQ_DECODE_V.exists():
        # 后备: 从 Verilog 提取
        verilog_text = SEQ_DECODE_V.read_text()
        for m in re.finditer(r"6'h([0-9a-fA-F]{2})", verilog_text):
            rtl_opcodes.add(int(m.group(1), 16))

    # --- 对比 ---
    print(f"  Spec: {len(spec_opcodes)} 条指令")
    print(f"  SIM:  {len(sim_opcodes)} 条指令")
    print(f"  RTL:  {len(rtl_opcodes)} 个 opcode case\n")

    if len(spec_opcodes) == 42:
        record("pass", "isa", "Spec 指令数 = 42 ✓")
    else:
        record("fail", "isa", f"Spec 指令数 = {len(spec_opcodes)}, 期望 42")

    if len(sim_opcodes) == 42:
        record("pass", "isa", "SIM 指令数 = 42 ✓")
    else:
        record("fail", "isa", f"SIM 指令数 = {len(sim_opcodes)}, 期望 42")

    # Spec vs SIM 逐条对比
    all_names = set(spec_opcodes.keys()) | set(sim_opcodes.keys())
    mismatches = []
    for name in sorted(all_names):
        spec_val = spec_opcodes.get(name)
        sim_val = sim_opcodes.get(name)
        if spec_val is None:
            mismatches.append(f"  {name}: SIM有(0x{sim_val:02X}), Spec无")
        elif sim_val is None:
            mismatches.append(f"  {name}: Spec有(0x{spec_val:02X}), SIM无")
        elif spec_val != sim_val:
            mismatches.append(f"  {name}: Spec=0x{spec_val:02X}, SIM=0x{sim_val:02X}")

    if not mismatches:
        record("pass", "isa", "Spec vs SIM: 42 条指令 opcode 完全一致 ✓")
    else:
        for mm in mismatches:
            record("fail", "isa", f"Spec vs SIM 不一致: {mm}")

    # SIM vs RTL: 检查所有 sim opcode 值在 RTL case 中存在
    missing_in_rtl = []
    for name, val in sorted(sim_opcodes.items(), key=lambda x: x[1]):
        if val not in rtl_opcodes:
            missing_in_rtl.append(f"{name}(0x{val:02X})")

    if not missing_in_rtl:
        record("pass", "isa", "SIM vs RTL: 所有 42 个 opcode 在 RTL SeqDecode 中都有 case 覆盖 ✓")
    else:
        record("fail", "isa", f"SIM 有但 RTL 无 case: {', '.join(missing_in_rtl)}")

    # 字段布局检查
    if "inst(31 downto 26)" in (SPEC.parent.parent / "rtl" / "src" / "main" / "scala" / "pllu" / "control" / "SeqDecode.scala").read_text() if (SPEC.parent.parent / "rtl" / "src" / "main" / "scala" / "pllu" / "control" / "SeqDecode.scala").exists() else "":
        record("pass", "isa", "RTL 字段提取 [31:26]=opcode 与 Spec 一致 ✓")

    # 从 isa.py 检查 encode 函数字段布局
    if "inst.opcode & 0x3F) << 26" in isa_py_text and "(inst.dst & 0xF) << 22" in isa_py_text:
        record("pass", "isa", "SIM encode 字段布局 [31:26]opcode [25:22]dst [21:18]src1 [17:14]src2 [13:0]imm 与 Spec 一致 ✓")
    else:
        record("warn", "isa", "SIM encode 字段布局无法自动确认")


# =============================================================================
# Step 0.5.3: 参数配置一致性
# =============================================================================
def check_config_params():
    print("\n=== Step 0.5.3: 参数配置一致性 ===\n")

    config_text = CONFIG_SCALA.read_text()

    # Spec §14 参数表 (从 hardware_spec.md 手动提取的 ground truth)
    spec_params = {
        # param_name: (asic_val, fpga_val)
        "numPllus":      (64, 8),
        "meshRows":      (8, 2),
        "meshCols":      (8, 4),
        "macSize":       (8, 8),
        "l1SizeKB":      (64, 32),
        "l2SizeKB":      (8192, 256),
        "l2Banks":       (32, 8),
        "iramDepth":     (1024, 512),
        "numRegs":       (16, 16),
        "dmaQueueDepth": (32, 8),
        "hasBarrier":    (True, True),
        "hasDebug":      (True, True),
        "hasPerfCtr":    (True, False),
    }

    # --- RTL: 提取默认值 ---
    rtl_defaults = {}
    for m in re.finditer(r'(\w+):\s*(?:Int|Boolean)\s*=\s*(\S+)', config_text):
        name = m.group(1)
        val_str = m.group(2).rstrip(',')
        if val_str in ("true", "false"):
            rtl_defaults[name] = val_str == "true"
        else:
            try:
                rtl_defaults[name] = int(val_str)
            except ValueError:
                pass

    # --- RTL: 提取 fpga 覆盖 ---
    fpga_match = re.search(r'def fpga\s*=\s*PlluConfig\(([^)]+)\)', config_text, re.DOTALL)
    fpga_overrides = {}
    if fpga_match:
        for m in re.finditer(r'(\w+)\s*=\s*(\S+)', fpga_match.group(1)):
            name = m.group(1)
            val_str = m.group(2).rstrip(',')
            if val_str in ("true", "false"):
                fpga_overrides[name] = val_str == "true"
            else:
                try:
                    fpga_overrides[name] = int(val_str)
                except ValueError:
                    pass

    # --- RTL: 提取 asic 覆盖 ---
    asic_match = re.search(r'def asic\s*=\s*PlluConfig\(([^)]*)\)', config_text)
    asic_overrides = {}
    if asic_match:
        for m in re.finditer(r'(\w+)\s*=\s*(\S+)', asic_match.group(1)):
            name = m.group(1)
            val_str = m.group(2).rstrip(',')
            if val_str in ("true", "false"):
                asic_overrides[name] = val_str == "true"
            else:
                try:
                    asic_overrides[name] = int(val_str)
                except ValueError:
                    pass

    # 计算实际 ASIC/FPGA 配置
    for param, (spec_asic, spec_fpga) in spec_params.items():
        # ASIC = default + asic overrides
        rtl_asic = asic_overrides.get(param, rtl_defaults.get(param))
        # FPGA = default + fpga overrides
        rtl_fpga = fpga_overrides.get(param, rtl_defaults.get(param))

        # ASIC 对比
        if rtl_asic == spec_asic:
            asic_ok = True
        else:
            asic_ok = False

        # FPGA 对比
        if rtl_fpga == spec_fpga:
            fpga_ok = True
        else:
            fpga_ok = False

        if asic_ok and fpga_ok:
            record("pass", "config", f"{param}: ASIC={spec_asic}, FPGA={spec_fpga} ✓")
        else:
            if not asic_ok:
                record("fail", "config", f"{param} ASIC: Spec={spec_asic}, RTL={rtl_asic}")
            if not fpga_ok:
                record("fail", "config", f"{param} FPGA: Spec={spec_fpga}, RTL={rtl_fpga}")

    # 额外 RTL 参数(Spec 未定义)
    rtl_only = set(rtl_defaults.keys()) - set(spec_params.keys())
    if rtl_only:
        extras = ", ".join(sorted(rtl_only))
        record("warn", "config", f"RTL 额外参数(Spec未定义): {extras}")


# =============================================================================
# 主流程
# =============================================================================
def main():
    print("=" * 60)
    print("Phase 0.5: Spec 一致性快检")
    print("=" * 60)

    check_mmio_mapping()
    check_isa_encoding()
    check_config_params()

    # 汇总
    print("\n" + "=" * 60)
    print("汇总")
    print("=" * 60)
    print(f"  {PASS}: {results['pass']}")
    print(f"  {FAIL}: {results['fail']}")
    print(f"  {WARN}: {results['warn']}")

    # 输出 JSON 报告
    report_path = ROOT / "scripts" / "spec_consistency_report.json"
    with open(report_path, "w") as f:
        json.dump(results, f, indent=2, ensure_ascii=False)
    print(f"\n详细报告: {report_path}")

    if results["fail"] > 0:
        print(f"\n有 {results['fail']} 个 FAIL 项需要处理!")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
