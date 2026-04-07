TOPLEVEL_LANG = verilog
PROJ_ROOT=/usr/local/src/isqed-challenge
VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv ./aegis_aes.sv
TOPLEVEL = aegis_aes
MODULE = test_vplan,test_coverage_close,test_coverage_push,test_clear_paths,test_read_all
SIM ?= verilator
EXTRA_ARGS = --coverage
export LD_LIBRARY_PATH=/usr/local/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
