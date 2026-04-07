TOPLEVEL_LANG = verilog

PWD=$(shell pwd)
PROJ_ROOT=$(PWD)/../..

VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv $(PROJ_ROOT)/duts/nexus_uart/nexus_uart.sv
TOPLEVEL = nexus_uart
MODULE = test_vplan,test_coverage_close,test_toggle_max

SIM ?= icarus

export LD_LIBRARY_PATH=/usr/local/lib

ifeq ($(SIM),icarus)
  COMPILE_ARGS = -g2012
else ifeq ($(SIM),vcs)
  COMPILE_ARGS = -sverilog +v2k -full64
endif

include $(shell cocotb-config --makefiles)/Makefile.sim
