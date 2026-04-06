"""Targeted coverage closure tests for bastion_gpio."""

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

ADDR_DATA_IN   = 0x00
ADDR_DATA_OUT  = 0x04
ADDR_DIR       = 0x08
ADDR_INTR_STATE = 0x0C
ADDR_INTR_ENABLE = 0x10
ADDR_INTR_TEST = 0x14
ADDR_EN_RISING = 0x18
ADDR_EN_FALLING = 0x1C
ADDR_EN_LVLHIGH = 0x20
ADDR_EN_LVLLOW = 0x24
ADDR_MASKED_LOWER = 0x28
ADDR_MASKED_UPPER = 0x2C


async def setup(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units='ns').start())
    dut.gpio_i.value = 0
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
async def test_tl_error_invalid_addr(dut):
    """Trigger TL-UL error with invalid address."""
    tl = await setup(dut)
    await tl.write_reg(0x100, 0xDEAD)
    await tl.read_reg(0x100)


@cocotb.test()
async def test_walking_ones_output(dut):
    """Walking-1 on all 32 DATA_OUT pins for toggle coverage."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0xFFFFFFFF)
    for i in range(32):
        await tl.write_reg(ADDR_DATA_OUT, 1 << i)
    await tl.write_reg(ADDR_DATA_OUT, 0)


@cocotb.test()
async def test_walking_ones_input(dut):
    """Walking-1 on gpio_i for toggle coverage."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0)
    for i in range(32):
        dut.gpio_i.value = 1 << i
        for _ in range(3):
            await RisingEdge(dut.clk_i)
        await tl.read_reg(ADDR_DATA_IN)
    dut.gpio_i.value = 0


@cocotb.test()
async def test_all_intr_modes_per_pin(dut):
    """Exercise all 4 interrupt modes on pin 0 for branch coverage."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0)
    # Rising
    await tl.write_reg(ADDR_EN_RISING, 1)
    dut.gpio_i.value = 0; await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i)
    dut.gpio_i.value = 1; await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    await tl.write_reg(ADDR_EN_RISING, 0)
    # Falling
    await tl.write_reg(ADDR_EN_FALLING, 1)
    dut.gpio_i.value = 0; await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    await tl.write_reg(ADDR_EN_FALLING, 0)
    # Level high
    await tl.write_reg(ADDR_EN_LVLHIGH, 1)
    dut.gpio_i.value = 1; await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    await tl.write_reg(ADDR_EN_LVLHIGH, 0)
    # Level low
    await tl.write_reg(ADDR_EN_LVLLOW, 1)
    dut.gpio_i.value = 0; await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i); await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    await tl.write_reg(ADDR_EN_LVLLOW, 0)


@cocotb.test()
async def test_masked_write_patterns(dut):
    """Exercise masked writes with various mask/data combinations."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0xFFFFFFFF)
    await tl.write_reg(ADDR_DATA_OUT, 0)
    # Lower: mask=0xFF, data=0xAA
    await tl.write_reg(ADDR_MASKED_LOWER, 0x00FF00AA)
    await tl.read_reg(ADDR_DATA_OUT)
    # Lower: mask=0x0F, data=0x55
    await tl.write_reg(ADDR_MASKED_LOWER, 0x000F0055)
    # Upper: mask=0xFF, data=0xBB
    await tl.write_reg(ADDR_MASKED_UPPER, 0x00FF00BB)
    await tl.read_reg(ADDR_DATA_OUT)
    # Upper: mask=0xF0, data=0xCC
    await tl.write_reg(ADDR_MASKED_UPPER, 0x00F000CC)


@cocotb.test()
async def test_intr_enable_toggle(dut):
    """Toggle INTR_ENABLE with INTR_TEST for intr_o coverage."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_ENABLE, 0xFFFFFFFF)
    await tl.write_reg(ADDR_INTR_TEST, 0xFFFFFFFF)
    for _ in range(3):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_INTR_STATE)
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    await tl.write_reg(ADDR_INTR_ENABLE, 0)
    for _ in range(3):
        await RisingEdge(dut.clk_i)


@cocotb.test()
async def test_tl_source_variations(dut):
    """Exercise tl_a_source for toggle coverage."""
    tl = await setup(dut)
    for src in [0x00, 0xFF, 0x55, 0xAA, 0x01, 0x80]:
        await tl.read_reg(ADDR_DATA_IN, source=src)


@cocotb.test()
async def test_dir_toggle_all(dut):
    """Toggle DIR between all-input and all-output."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0xFFFFFFFF)
    await tl.write_reg(ADDR_DATA_OUT, 0xAAAAAAAA)
    for _ in range(3):
        await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_DIR, 0x00000000)
    dut.gpio_i.value = 0x55555555
    for _ in range(3):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_DATA_IN)


@cocotb.test()
async def test_toggle_all_outputs(dut):
    """Write all-1s then all-0s to every output register for toggle coverage."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0xFFFFFFFF)
    # Toggle DATA_OUT fully
    await tl.write_reg(ADDR_DATA_OUT, 0xFFFFFFFF)
    for _ in range(3):
        await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_DATA_OUT, 0x00000000)
    for _ in range(3):
        await RisingEdge(dut.clk_i)
    # Toggle DIR fully
    await tl.write_reg(ADDR_DIR, 0x00000000)
    for _ in range(3):
        await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_DIR, 0xFFFFFFFF)
    # Toggle interrupt config registers
    for addr in [ADDR_EN_RISING, ADDR_EN_FALLING, ADDR_EN_LVLHIGH, ADDR_EN_LVLLOW,
                 ADDR_INTR_ENABLE]:
        await tl.write_reg(addr, 0xFFFFFFFF)
        await tl.write_reg(addr, 0x00000000)


@cocotb.test()
async def test_toggle_all_inputs(dut):
    """Drive all-1s then all-0s on gpio_i for toggle coverage."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0x00000000)
    dut.gpio_i.value = 0xFFFFFFFF
    for _ in range(4):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_DATA_IN)
    dut.gpio_i.value = 0x00000000
    for _ in range(4):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_DATA_IN)
    # Alternating patterns
    dut.gpio_i.value = 0xAAAAAAAA
    for _ in range(4):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_DATA_IN)
    dut.gpio_i.value = 0x55555555
    for _ in range(4):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_DATA_IN)


@cocotb.test()
async def test_tl_source_toggle(dut):
    """Toggle all tl_a_source bits for toggle coverage."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DATA_IN, 0, source=0xFF)
    await tl.read_reg(ADDR_DATA_IN, source=0x00)
    await tl.read_reg(ADDR_DATA_IN, source=0xAA)
    await tl.read_reg(ADDR_DATA_IN, source=0x55)


@cocotb.test()
async def test_intr_state_all_bits(dut):
    """Set and clear every INTR_STATE bit for toggle coverage."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0x00000000)
    # Rising edge on all 32 pins
    await tl.write_reg(ADDR_EN_RISING, 0xFFFFFFFF)
    dut.gpio_i.value = 0x00000000
    for _ in range(4):
        await RisingEdge(dut.clk_i)
    dut.gpio_i.value = 0xFFFFFFFF
    for _ in range(4):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_INTR_STATE)
    # Clear all
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    await tl.read_reg(ADDR_INTR_STATE)
    await tl.write_reg(ADDR_EN_RISING, 0x00000000)
