SIM            ?= icarus
TOPLEVEL_LANG  ?= verilog
VERILOG_SOURCES = $(PWD)/../../rtl/gen/$(TOPLEVEL).v

# Verilator lint 抑制: SpinalHDL 生成的代码可能有 width truncation warnings
ifeq ($(SIM),verilator)
EXTRA_ARGS += --Wno-WIDTHTRUNC --Wno-WIDTHEXPAND --Wno-CASEINCOMPLETE
endif

# 覆盖率收集（通过 COVERAGE=1 启用）
ifdef COVERAGE
EXTRA_ARGS += --coverage
endif

# PlluSimTop / PlluSimTopModelSim 需要 LiteDRAM 行为模型
ifeq ($(TOPLEVEL),PlluSimTop)
VERILOG_SOURCES += $(PWD)/../../external/litedram/build/litedram_core.v
endif
ifeq ($(TOPLEVEL),PlluSimTopModelSim)
VERILOG_SOURCES += $(PWD)/../../external/litedram/build/litedram_core.v
endif

# PlluFullSimTop: 64-PLLU fullSim 配置 (内部 SimDram, 不需要 LiteDRAM)
# Step 63 优化实验记录:
#   --threads 8 + -O3: 反而变慢 (25 cycles/sec), 64-PLLU 高耦合设计同步开销 > 并行收益
#   单线程 + -O2 + g++ -O2: 预期最快路径 (source-level -O2 足够且更稳定)
# --x-assign fast / --x-initial fast: 不 randomize X 初值, 节省运行时
# OPT_FAST=-O2: 关键 — Verilator 默认 g++ -Os (优化大小, 运行慢), 覆盖为 -O2
ifeq ($(TOPLEVEL),PlluFullSimTop)
ifeq ($(SIM),verilator)
EXTRA_ARGS += -O2 --x-assign fast --x-initial fast --unroll-count 256 --Wno-SYMRSVDWORD
BUILD_ARGS += -j$(shell nproc)
BUILD_ARGS += OPT_FAST=-O2 OPT_SLOW=-O0
endif
endif

include $(shell cocotb-config --makefiles)/Makefile.sim
