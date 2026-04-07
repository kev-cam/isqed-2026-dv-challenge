TOPLEVEL_LANG = verilog
PROJ_ROOT=/usr/local/src/isqed-challenge
VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv ./sentinel_hmac.sv
TOPLEVEL = sentinel_hmac
MODULE = test_vplan,test_coverage_close,test_coverage_push
SIM ?= verilator
EXTRA_ARGS = --coverage
export LD_LIBRARY_PATH=/usr/local/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
