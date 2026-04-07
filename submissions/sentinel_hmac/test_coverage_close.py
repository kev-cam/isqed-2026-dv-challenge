"""Coverage closure tests for sentinel_hmac."""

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
async def test_invalid_address(dut):
    """Trigger tl_d_error_o with invalid addresses."""
    tl = await setup(dut)
    for addr in [0x100, 0x200, 0x80, 0xFC]:
        await tl.read_reg(addr)
        await tl.write_reg(addr, 0xDEADBEEF)


@cocotb.test()
async def test_read_all_registers(dut):
    """Read every valid register address."""
    tl = await setup(dut)
    for addr in range(0, 0x80, 4):
        await tl.read_reg(addr)


@cocotb.test()
async def test_tl_source_toggle(dut):
    """Toggle tl_a_source bits."""
    tl = await setup(dut)
    for src in [0x00, 0xFF, 0x55, 0xAA, 0x01, 0x80]:
        await tl.read_reg(0x00, source=src)


@cocotb.test()
async def test_fifo_fill_full(dut):
    """Fill message FIFO past full to exercise fifo_full and overflow."""
    tl = await setup(dut)
    # Configure for HMAC, start hashing
    await tl.write_reg(0x10, 0x01)  # CFG: hmac_en
    # Start hash
    await tl.write_reg(0x14, 0x01)  # CMD: hash_start
    # Push many words to fill FIFO (32 deep typically)
    # MSG_FIFO is at offset 0x40 typically — check spec, try 0x40
    for i in range(40):
        await tl.write_reg(0x40, i)
    await RisingEdge(dut.clk_i)


@cocotb.test()
async def test_wipe_secret(dut):
    """Exercise WIPE_SECRET path."""
    tl = await setup(dut)
    # Load some key
    for i in range(8):
        await tl.write_reg(0x18 + i*4, 0xDEADBEEF)
    # Wipe
    await tl.write_reg(0x4C, 1)  # WIPE_SECRET (typical offset)
    for _ in range(5):
        await RisingEdge(dut.clk_i)


@cocotb.test()
async def test_intr_test_all_bits(dut):
    """Set and clear all INTR_TEST bits."""
    tl = await setup(dut)
    # INTR_ENABLE
    await tl.write_reg(0x08, 0x07)
    # INTR_TEST: set all
    await tl.write_reg(0x0C, 0x07)
    await tl.read_reg(0x04)  # INTR_STATE
    # Clear via W1C
    await tl.write_reg(0x04, 0x07)
    # Individual bits
    for bit in range(3):
        await tl.write_reg(0x0C, 1 << bit)
        await tl.read_reg(0x04)
        await tl.write_reg(0x04, 0x07)


@cocotb.test()
async def test_cfg_combinations(dut):
    """Exercise all CFG bit combinations."""
    tl = await setup(dut)
    for cfg in [0x0, 0x1, 0x2, 0x3, 0x4, 0x5, 0x6, 0x7]:
        await tl.write_reg(0x10, cfg)
        await tl.read_reg(0x10)
