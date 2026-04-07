TOPLEVEL_LANG = verilog
PWD=$(shell pwd)
PROJ_ROOT=$(PWD)/../..
VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv $(PROJ_ROOT)/duts/warden_timer/warden_timer.sv
TOPLEVEL = warden_timer
MODULE = test_vplan,test_auto_round1,test_auto_round2,test_toggle_max
SIM ?= icarus
ifeq ($(SIM),icarus)
  COMPILE_ARGS = -g2012
endif
export LD_LIBRARY_PATH=/usr/local/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
