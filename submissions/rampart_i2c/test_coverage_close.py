"""Coverage closure tests for rampart_i2c — read all registers, exercise toggles."""

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

ADDR_CTRL              = 0x00
ADDR_STATUS            = 0x04
ADDR_RDATA             = 0x08
ADDR_FDATA             = 0x0C
ADDR_FIFO_CTRL         = 0x10
ADDR_FIFO_STATUS       = 0x14
ADDR_OVRD              = 0x18
ADDR_TIMING0           = 0x1C
ADDR_TIMING1           = 0x20
ADDR_TIMING2           = 0x24
ADDR_TIMING3           = 0x28
ADDR_TIMING4           = 0x2C
ADDR_TARGET_ID         = 0x30
ADDR_ACQDATA           = 0x34
ADDR_TXDATA            = 0x38
ADDR_HOST_TIMEOUT_CTRL = 0x3C
ADDR_INTR_STATE        = 0x40
ADDR_INTR_ENABLE       = 0x44
ADDR_INTR_TEST         = 0x48


async def setup(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units='ns').start())
    dut.scl_i.value = 1
    dut.sda_i.value = 1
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
async def test_read_all_registers(dut):
    """Read every register address (covers read-mux paths)."""
    tl = await setup(dut)
    for addr in range(0, 0x4C, 4):
        val = await tl.read_reg(addr)
        dut._log.info(f"  [{addr:#04x}] = {val:#010x}")


@cocotb.test()
async def test_read_invalid_addresses(dut):
    """Read invalid addresses to trigger tl_d_error_o."""
    tl = await setup(dut)
    for addr in [0x50, 0x60, 0x80, 0xFC, 0x100]:
        await tl.read_reg(addr)


@cocotb.test()
async def test_write_invalid_addresses(dut):
    """Write invalid addresses to trigger error."""
    tl = await setup(dut)
    for addr in [0x50, 0x80, 0xFC]:
        await tl.write_reg(addr, 0xDEADBEEF)


@cocotb.test()
async def test_read_acqdata_when_empty(dut):
    """Read ACQDATA / RDATA when FIFOs are empty."""
    tl = await setup(dut)
    val = await tl.read_reg(ADDR_ACQDATA)
    dut._log.info(f"ACQDATA empty: {val:#010x}")
    val = await tl.read_reg(ADDR_RDATA)
    dut._log.info(f"RDATA empty: {val:#010x}")


@cocotb.test()
async def test_target_mode_enable(dut):
    """Enable target mode and exercise tgt_state FSM."""
    tl = await setup(dut)
    # Enable target mode with target_address=0x50
    await tl.write_reg(ADDR_TARGET_ID, 0x00FF0050)  # mask=0x7F, addr=0x50
    await tl.write_reg(ADDR_CTRL, 0x00000002)  # target_enable
    # Drive an I2C-like sequence on scl/sda
    for _ in range(10):
        await RisingEdge(dut.clk_i)
    # Toggle SCL/SDA
    for _ in range(5):
        dut.sda_i.value = 0
        await RisingEdge(dut.clk_i)
        dut.scl_i.value = 0
        await RisingEdge(dut.clk_i)
        dut.scl_i.value = 1
        await RisingEdge(dut.clk_i)
        dut.sda_i.value = 1
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_STATUS)


@cocotb.test()
async def test_all_intr_test_bits(dut):
    """Set every interrupt test bit and read back state."""
    tl = await setup(dut)
    # Set all bits at once
    await tl.write_reg(ADDR_INTR_TEST, 0xFFFFFFFF)
    await tl.read_reg(ADDR_INTR_STATE)
    # Clear all
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    # Then individually
    for bit in range(16):
        await tl.write_reg(ADDR_INTR_TEST, 1 << bit)
        await tl.read_reg(ADDR_INTR_STATE)
        await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)


@cocotb.test()
async def test_timing_walking_patterns(dut):
    """Walking-1 patterns on all timing registers for toggle coverage."""
    tl = await setup(dut)
    for addr in [ADDR_TIMING0, ADDR_TIMING1, ADDR_TIMING2, ADDR_TIMING3, ADDR_TIMING4]:
        await tl.write_reg(addr, 0xFFFFFFFF)
        await tl.read_reg(addr)
        await tl.write_reg(addr, 0x00000000)
        await tl.read_reg(addr)
        await tl.write_reg(addr, 0xAAAA5555)
        await tl.read_reg(addr)
        await tl.write_reg(addr, 0x5555AAAA)


@cocotb.test()
async def test_ovrd_combinations(dut):
    """Test OVRD register combinations for SCL/SDA control."""
    tl = await setup(dut)
    for val in [0x0, 0x1, 0x2, 0x3, 0x4, 0x5, 0x6, 0x7]:
        await tl.write_reg(ADDR_OVRD, val)
        await tl.read_reg(ADDR_OVRD)


@cocotb.test()
async def test_fdata_full_pattern(dut):
    """Write many FDATA entries with various flag combinations."""
    tl = await setup(dut)
    # Need host enable
    await tl.write_reg(ADDR_TIMING0, 0x00050005)
    await tl.write_reg(ADDR_TIMING1, 0x00050005)
    await tl.write_reg(ADDR_TIMING2, 0x00050005)
    await tl.write_reg(ADDR_TIMING3, 0x00050005)
    await tl.write_reg(ADDR_TIMING4, 0x00050005)
    await tl.write_reg(ADDR_CTRL, 0x00000001)
    # Write FDATA with all flag combinations
    for flags in [0x000, 0x100, 0x200, 0x300, 0x400, 0x500, 0x800, 0xF00]:
        await tl.write_reg(ADDR_FDATA, flags | 0xA5)
    await tl.read_reg(ADDR_FIFO_STATUS)
    await tl.read_reg(ADDR_FIFO_CTRL)


@cocotb.test()
async def test_fifo_reset_combinations(dut):
    """Exercise FIFO_CTRL reset combinations."""
    tl = await setup(dut)
    for val in [0x1, 0x2, 0x4, 0x8, 0x3, 0xC, 0xF]:
        await tl.write_reg(ADDR_FIFO_CTRL, val)
    await tl.read_reg(ADDR_FIFO_CTRL)


@cocotb.test()
async def test_intr_enable_walking(dut):
    """Walking-1 on INTR_ENABLE for toggle coverage."""
    tl = await setup(dut)
    for bit in range(16):
        await tl.write_reg(ADDR_INTR_ENABLE, 1 << bit)
    await tl.write_reg(ADDR_INTR_ENABLE, 0xFFFF)
    await tl.read_reg(ADDR_INTR_ENABLE)
    await tl.write_reg(ADDR_INTR_ENABLE, 0)


@cocotb.test()
async def test_host_timeout_register(dut):
    """Set host timeout enable and value."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_HOST_TIMEOUT_CTRL, 0x00100064)  # enable + value
    await tl.read_reg(ADDR_HOST_TIMEOUT_CTRL)
    await tl.write_reg(ADDR_HOST_TIMEOUT_CTRL, 0x000FFFFF)
    await tl.read_reg(ADDR_HOST_TIMEOUT_CTRL)
    await tl.write_reg(ADDR_HOST_TIMEOUT_CTRL, 0)
