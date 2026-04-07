TOPLEVEL_LANG = verilog
PWD=$(shell pwd)
PROJ_ROOT=$(PWD)/../..
VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv $(PROJ_ROOT)/duts/sentinel_hmac/sentinel_hmac.sv
TOPLEVEL = sentinel_hmac
MODULE = test_vplan,test_coverage_close,test_coverage_push,test_auto_round1,test_auto_round2,test_auto_round3
SIM ?= icarus
ifeq ($(SIM),icarus)
  COMPILE_ARGS = -g2012
endif
ifeq ($(SIM),verilator)
  COMPILE_ARGS = -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Wno-UNSIGNED -Wno-WIDTHCONCAT -Wno-CASEINCOMPLETE
endif
export LD_LIBRARY_PATH=/usr/local/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
