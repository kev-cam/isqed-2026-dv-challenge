TOPLEVEL_LANG = verilog
PWD=$(shell pwd)
PROJ_ROOT=$(PWD)/../..
VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv $(PROJ_ROOT)/duts/aegis_aes/aegis_aes.sv
TOPLEVEL = aegis_aes
MODULE = test_vplan,test_coverage_close,test_coverage_push,test_clear_paths,test_auto_round1
SIM ?= icarus
ifeq ($(SIM),icarus)
  COMPILE_ARGS = -g2012
endif
export LD_LIBRARY_PATH=/usr/local/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
