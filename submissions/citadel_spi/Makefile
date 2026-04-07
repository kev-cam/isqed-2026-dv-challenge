TOPLEVEL_LANG = verilog

PWD=$(shell pwd)
PROJ_ROOT=$(PWD)/../..

VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv $(PROJ_ROOT)/duts/citadel_spi/citadel_spi.sv
TOPLEVEL = citadel_spi
MODULE = test_vplan,test_auto_round1,test_auto_round2

SIM ?= icarus

export LD_LIBRARY_PATH=/usr/local/lib

ifeq ($(SIM),icarus)
  COMPILE_ARGS = -g2012
else ifeq ($(SIM),verilator)
  EXTRA_ARGS += --coverage --trace
  COMPILE_ARGS += -CFLAGS -DVM_COVERAGE
else ifeq ($(SIM),vcs)
  COMPILE_ARGS = -sverilog +v2k -full64
endif

include $(shell cocotb-config --makefiles)/Makefile.sim
