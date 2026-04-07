"""Read all AES registers including IV and status."""
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

async def setup(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units='ns').start())
    dut.tl_a_valid_i.value = 0
    dut.tl_a_opcode_i.value = 0
    dut.tl_a_address_i.value = 0
    dut.tl_a_data_i.value = 0
    dut.tl_a_mask_i.value = 0
    dut.tl_a_source_i.value = 0
    dut.tl_a_size_i.value = 0
    dut.tl_d_ready_i.value = 0
    tl = TlUlDriver(dut)
    await tl.reset()
    return tl

@cocotb.test()
async def test_read_iv_regs(dut):
    """Write and read IV registers (4 of them)."""
    tl = await setup(dut)
    for i in range(4):
        await tl.write_reg(0x10 + i*4, 0xCAFEBABE + i*0x11111111)
    for i in range(4):
        v = await tl.read_reg(0x10 + i*4)
        dut._log.info(f"IV[{i}] = {v:#010x}")

@cocotb.test()
async def test_read_data_in(dut):
    """Read DATA_IN registers (write-only — should return 0)."""
    tl = await setup(dut)
    for i in range(4):
        await tl.write_reg(0x20 + i*4, 0xDEADBEEF)
    for i in range(4):
        await tl.read_reg(0x20 + i*4)

@cocotb.test()
async def test_read_intr_regs(dut):
    """Read interrupt control registers."""
    tl = await setup(dut)
    await tl.write_reg(0x50, 0x01)
    await tl.read_reg(0x50)
    await tl.write_reg(0x54, 0x01)
    await tl.read_reg(0x54)
    await tl.read_reg(0x4C)
    await tl.write_reg(0x4C, 0x01)

@cocotb.test()
async def test_read_ctrl_status(dut):
    """Read CTRL/STATUS at offset 0x40, 0x44."""
    tl = await setup(dut)
    await tl.write_reg(0x40, 0x03)
    await tl.read_reg(0x40)
    await tl.read_reg(0x44)
    await tl.write_reg(0x40, 0x00)
    await tl.read_reg(0x40)

@cocotb.test()
async def test_invalid_address_paths(dut):
    """Read various invalid addresses."""
    tl = await setup(dut)
    for addr in [0x60, 0x64, 0x68, 0x6C, 0x70, 0x80, 0xFC, 0x100]:
        await tl.read_reg(addr)
        await tl.write_reg(addr, 0xDEADBEEF)
