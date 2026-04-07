"""Tests targeting trigger_key_clear, trigger_dout_clear, intr_enable_q paths."""
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))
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
async def test_trigger_key_clear(dut):
    """Trigger bit 1 = key clear path."""
    tl = await setup(dut)
    # Load a key
    for i in range(4):
        await tl.write_reg(0x10 + i*4, 0xDEADBEEF)
    # Trigger bit 1 = key_clear
    await tl.write_reg(0x04, 0x02)
    for _ in range(10):
        await RisingEdge(dut.clk_i)

@cocotb.test()
async def test_trigger_dout_clear(dut):
    """Trigger bit 2 = data out clear path."""
    tl = await setup(dut)
    # Trigger bit 2
    await tl.write_reg(0x04, 0x04)
    for _ in range(10):
        await RisingEdge(dut.clk_i)

@cocotb.test()
async def test_trigger_combined(dut):
    """All trigger bits."""
    tl = await setup(dut)
    for v in [0x01, 0x02, 0x04, 0x07, 0x05, 0x06, 0x03]:
        await tl.write_reg(0x04, v)
        for _ in range(20):
            await RisingEdge(dut.clk_i)

@cocotb.test()
async def test_intr_enable_paths(dut):
    """Exercise intr_enable_q transitions."""
    tl = await setup(dut)
    # Enable intr
    await tl.write_reg(0x50, 0x01)
    # Trigger an interrupt
    await tl.write_reg(0x54, 0x01)
    await tl.read_reg(0x4C)  # status
    # Disable intr
    await tl.write_reg(0x50, 0x00)
    await tl.write_reg(0x54, 0x01)
    await tl.read_reg(0x4C)
    # W1C
    await tl.write_reg(0x4C, 0x01)

@cocotb.test()
async def test_invalid_writes(dut):
    """Trigger tl_err."""
    tl = await setup(dut)
    # Write to read-only address
    for addr in [0x60, 0x70, 0x80, 0x100]:
        await tl.write_reg(addr, 0xDEADBEEF)
        await tl.read_reg(addr)

@cocotb.test()
async def test_iv_reg_writeread(dut):
    """Read IV registers (covers iv_reg[0..3] read mux paths)."""
    tl = await setup(dut)
    for i in range(4):
        await tl.write_reg(0x40 + i*4, 0xCAFEBABE + i)
    for i in range(4):
        val = await tl.read_reg(0x40 + i*4)
        dut._log.info(f"IV[{i}] = {val:#010x}")

@cocotb.test()
async def test_source_walking(dut):
    """Walk tl_a_source bits."""
    tl = await setup(dut)
    for src in [0x00, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0xFF, 0x55, 0xAA]:
        await tl.read_reg(0x08, source=src)
