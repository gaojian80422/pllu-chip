SIM            ?= icarus
TOPLEVEL_LANG  ?= verilog
VERILOG_SOURCES = $(PWD)/../../rtl/gen/$(TOPLEVEL).v

# Verilator lint 抑制: SpinalHDL 生成的代码可能有 width truncation warnings
ifeq ($(SIM),verilator)
EXTRA_ARGS += --Wno-WIDTHTRUNC --Wno-WIDTHEXPAND --Wno-CASEINCOMPLETE
endif

# PlluSimTop 需要 LiteDRAM 行为模型
ifeq ($(TOPLEVEL),PlluSimTop)
VERILOG_SOURCES += $(PWD)/../../external/litedram/build/litedram_core.v
endif

include $(shell cocotb-config --makefiles)/Makefile.sim
