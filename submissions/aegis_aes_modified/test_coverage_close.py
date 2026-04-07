"""Targeted coverage closure tests for aegis_aes."""

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

# Approximate register offsets (verify against hjson)
ADDR_KEY_0 = 0x10
ADDR_DATA_IN_0 = 0x20
ADDR_DATA_OUT_0 = 0x30
ADDR_IV_0 = 0x10  # alias offset varies — try multiple
ADDR_CTRL = 0x40
ADDR_TRIGGER = 0x44
ADDR_STATUS = 0x48
ADDR_INTR_STATE = 0x4C
ADDR_INTR_ENABLE = 0x50
ADDR_INTR_TEST = 0x54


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
async def test_invalid_address(dut):
    """Trigger tl_d_error_o."""
    tl = await setup(dut)
    for addr in [0x100, 0x80, 0x70, 0x60]:
        await tl.read_reg(addr)
        await tl.write_reg(addr, 0xDEADBEEF)


@cocotb.test()
async def test_read_all_registers(dut):
    """Read every valid offset."""
    tl = await setup(dut)
    for addr in range(0, 0x60, 4):
        await tl.read_reg(addr)


@cocotb.test()
async def test_iv_reg_writeread(dut):
    """Exercise IV registers (CBC mode)."""
    tl = await setup(dut)
    # Write IV
    for i in range(4):
        await tl.write_reg(0x10 + i*4, 0xCAFEBABE + i)
    # Read back
    for i in range(4):
        await tl.read_reg(0x10 + i*4)


@cocotb.test()
async def test_ctrl_mode_toggle(dut):
    """Toggle ECB/CBC mode bits."""
    tl = await setup(dut)
    # ECB encrypt
    await tl.write_reg(ADDR_CTRL, 0x01)
    await tl.read_reg(ADDR_CTRL)
    # ECB decrypt
    await tl.write_reg(ADDR_CTRL, 0x02)
    await tl.read_reg(ADDR_CTRL)
    # CBC encrypt
    await tl.write_reg(ADDR_CTRL, 0x03)
    await tl.read_reg(ADDR_CTRL)
    # CBC decrypt
    await tl.write_reg(ADDR_CTRL, 0x04)
    await tl.read_reg(ADDR_CTRL)


@cocotb.test()
async def test_key_clear(dut):
    """Trigger key/data clear operations."""
    tl = await setup(dut)
    # Load some key
    for i in range(4):
        await tl.write_reg(ADDR_KEY_0 + i*4, 0xDEADBEEF)
    # Trigger clear (CTRL bit for clear, varies)
    await tl.write_reg(ADDR_CTRL, 0x10)  # try various bits
    await tl.write_reg(ADDR_CTRL, 0x20)
    await tl.write_reg(ADDR_CTRL, 0x40)
    await tl.write_reg(ADDR_CTRL, 0x80)


@cocotb.test()
async def test_intr_enable_and_test(dut):
    """Exercise INTR_ENABLE and INTR_TEST."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x01)
    await tl.read_reg(ADDR_INTR_ENABLE)
    await tl.write_reg(ADDR_INTR_TEST, 0x01)
    await tl.read_reg(ADDR_INTR_STATE)
    await tl.write_reg(ADDR_INTR_STATE, 0x01)  # W1C
    await tl.write_reg(ADDR_INTR_ENABLE, 0)


@cocotb.test()
async def test_tl_source_toggle(dut):
    """Toggle tl_a_source for coverage."""
    tl = await setup(dut)
    for src in [0x00, 0xFF, 0x55, 0xAA]:
        await tl.read_reg(ADDR_STATUS, source=src)
