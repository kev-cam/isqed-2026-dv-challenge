TOPLEVEL_LANG = verilog
PWD=$(shell pwd)
PROJ_ROOT=$(PWD)/../../..
VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv $(PROJ_ROOT)/duts/nexus_uart/nexus_uart.sv
TOPLEVEL = nexus_uart
MODULE = test_csr
SIM ?= icarus
ifeq ($(SIM),icarus)
  COMPILE_ARGS = -g2012
endif
export LD_LIBRARY_PATH=/usr/local/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
