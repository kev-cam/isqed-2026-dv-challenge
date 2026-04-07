TOPLEVEL_LANG = verilog
PWD=$(shell pwd)
PROJ_ROOT=$(PWD)/../..
VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv $(PROJ_ROOT)/duts/rampart_i2c/rampart_i2c.sv
TOPLEVEL = rampart_i2c
MODULE = test_vplan,test_coverage_close,test_protocol,test_coverage_push,test_fill_rx,test_auto_round1,test_auto_round2
SIM ?= icarus
ifeq ($(SIM),icarus)
  COMPILE_ARGS = -g2012
endif
ifeq ($(SIM),verilator)
  COMPILE_ARGS = -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Wno-UNSIGNED -Wno-WIDTHCONCAT -Wno-CASEINCOMPLETE -Wno-UNOPTFLAT
endif
export LD_LIBRARY_PATH=/usr/local/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
