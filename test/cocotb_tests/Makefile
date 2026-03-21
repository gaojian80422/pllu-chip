SIM            ?= icarus
TOPLEVEL_LANG  ?= verilog
VERILOG_SOURCES = $(PWD)/../../rtl/gen/$(TOPLEVEL).v

# PlluSimTop 需要 LiteDRAM 行为模型
ifeq ($(TOPLEVEL),PlluSimTop)
VERILOG_SOURCES += $(PWD)/../../external/litedram/build/litedram_core.v
endif

include $(shell cocotb-config --makefiles)/Makefile.sim
