"""Cocotb test suite for bastion_gpio -- VP-GPIO-001 through VP-GPIO-015."""

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from tl_ul_agent import TlUlDriver

ADDR_DATA_IN              = 0x00
ADDR_DATA_OUT             = 0x04
ADDR_DIR                  = 0x08
ADDR_INTR_STATE           = 0x0C
ADDR_INTR_ENABLE          = 0x10
ADDR_INTR_TEST            = 0x14
ADDR_INTR_CTRL_EN_RISING  = 0x18
ADDR_INTR_CTRL_EN_FALLING = 0x1C
ADDR_INTR_CTRL_EN_LVLHIGH = 0x20
ADDR_INTR_CTRL_EN_LVLLOW  = 0x24
ADDR_MASKED_OUT_LOWER     = 0x28
ADDR_MASKED_OUT_UPPER     = 0x2C

async def setup(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units="ns").start())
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

async def wait_sync(dut, cycles=5):
    for _ in range(cycles):
        await RisingEdge(dut.clk_i)

@cocotb.test()
async def test_vp_gpio_001_reset_values(dut):
    tl = await setup(dut)
    for name, addr in [("DATA_IN", ADDR_DATA_IN), ("DATA_OUT", ADDR_DATA_OUT), ("DIR", ADDR_DIR), ("INTR_STATE", ADDR_INTR_STATE), ("INTR_ENABLE", ADDR_INTR_ENABLE), ("INTR_TEST", ADDR_INTR_TEST), ("INTR_CTRL_EN_RISING", ADDR_INTR_CTRL_EN_RISING), ("INTR_CTRL_EN_FALLING", ADDR_INTR_CTRL_EN_FALLING), ("INTR_CTRL_EN_LVLHIGH", ADDR_INTR_CTRL_EN_LVLHIGH), ("INTR_CTRL_EN_LVLLOW", ADDR_INTR_CTRL_EN_LVLLOW), ("MASKED_OUT_LOWER", ADDR_MASKED_OUT_LOWER), ("MASKED_OUT_UPPER", ADDR_MASKED_OUT_UPPER)]:
        val = await tl.read_reg(addr)
        assert val == 0, f"{name} reset value mismatch: got {val:#010x}"
    assert int(dut.gpio_o.value) == 0
    assert int(dut.gpio_oe_o.value) == 0
    assert int(dut.intr_o.value) == 0
    assert int(dut.alert_o.value) == 0

@cocotb.test()
async def test_vp_gpio_002_output_direction(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0x0000FFFF)
    await tl.write_reg(ADDR_DATA_OUT, 0x0000A5A5)
    await wait_sync(dut, 3)
    assert int(dut.gpio_o.value) == 0x0000A5A5
    assert int(dut.gpio_oe_o.value) == 0x0000FFFF
    assert await tl.read_reg(ADDR_DATA_OUT) == 0x0000A5A5

@cocotb.test()
async def test_vp_gpio_003_input_sync(dut):
    tl = await setup(dut)
    dut.gpio_i.value = 0xCAFEBABE
    await wait_sync(dut, 5)
    assert await tl.read_reg(ADDR_DATA_IN) == 0xCAFEBABE

@cocotb.test()
async def test_vp_gpio_004_rising_edge_intr(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_CTRL_EN_RISING, 0x00000001)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x00000001)
    dut.gpio_i.value = 0
    await wait_sync(dut, 5)
    dut.gpio_i.value = 1
    await wait_sync(dut, 5)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 1
    assert (int(dut.intr_o.value) & 1) == 1

@cocotb.test()
async def test_vp_gpio_005_falling_edge_intr(dut):
    tl = await setup(dut)
    dut.gpio_i.value = 1
    await wait_sync(dut, 5)
    await tl.write_reg(ADDR_INTR_CTRL_EN_FALLING, 0x00000001)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x00000001)
    dut.gpio_i.value = 0
    await wait_sync(dut, 5)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 1
    assert (int(dut.intr_o.value) & 1) == 1

@cocotb.test()
async def test_vp_gpio_006_level_high_intr(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_CTRL_EN_LVLHIGH, 0x00000001)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x00000001)
    dut.gpio_i.value = 1
    await wait_sync(dut, 5)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 1
    await tl.write_reg(ADDR_INTR_STATE, 0x00000001)
    await wait_sync(dut, 3)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 1

@cocotb.test()
async def test_vp_gpio_007_level_low_intr(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_CTRL_EN_LVLLOW, 0x00000001)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x00000001)
    dut.gpio_i.value = 0
    await wait_sync(dut, 5)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 1

@cocotb.test()
async def test_vp_gpio_008_intr_w1c(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_TEST, 0x00000003)
    await wait_sync(dut, 3)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 3) == 3
    await tl.write_reg(ADDR_INTR_STATE, 0x00000001)
    await wait_sync(dut, 2)
    v = await tl.read_reg(ADDR_INTR_STATE)
    assert (v & 1) == 0
    assert (v & 2) == 2

@cocotb.test()
async def test_vp_gpio_009_intr_enable(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_TEST, 0x00000001)
    await wait_sync(dut, 3)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 1
    assert (int(dut.intr_o.value) & 1) == 0
    await tl.write_reg(ADDR_INTR_ENABLE, 0x00000001)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)
    assert (int(dut.intr_o.value) & 1) == 1

@cocotb.test()
async def test_vp_gpio_010_intr_test(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_TEST, 0x000000FF)
    await wait_sync(dut, 3)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 0xFF) == 0xFF
    assert await tl.read_reg(ADDR_INTR_TEST) == 0

@cocotb.test()
async def test_vp_gpio_011_masked_out_lower(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_DATA_OUT, 0xFFFF0000)
    await wait_sync(dut, 2)
    await tl.write_reg(ADDR_MASKED_OUT_LOWER, 0x00FF00A5)
    await wait_sync(dut, 2)
    assert await tl.read_reg(ADDR_DATA_OUT) == 0xFFFF00A5
    assert await tl.read_reg(ADDR_MASKED_OUT_LOWER) == 0x000000A5

@cocotb.test()
async def test_vp_gpio_012_masked_out_upper(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_DATA_OUT, 0x0000FFFF)
    await wait_sync(dut, 2)
    await tl.write_reg(ADDR_MASKED_OUT_UPPER, 0xFFFF1234)
    await wait_sync(dut, 2)
    assert await tl.read_reg(ADDR_DATA_OUT) == 0x1234FFFF
    assert await tl.read_reg(ADDR_MASKED_OUT_UPPER) == 0x00001234

@cocotb.test()
async def test_vp_gpio_013_csr_readback(dut):
    tl = await setup(dut)
    for name, addr, wdata in [("DATA_OUT", ADDR_DATA_OUT, 0xDEADBEEF), ("DIR", ADDR_DIR, 0x12345678), ("INTR_ENABLE", ADDR_INTR_ENABLE, 0xAAAAAAAA), ("INTR_CTRL_EN_RISING", ADDR_INTR_CTRL_EN_RISING, 0x55555555), ("INTR_CTRL_EN_FALLING", ADDR_INTR_CTRL_EN_FALLING, 0x0F0F0F0F), ("INTR_CTRL_EN_LVLHIGH", ADDR_INTR_CTRL_EN_LVLHIGH, 0xF0F0F0F0), ("INTR_CTRL_EN_LVLLOW", ADDR_INTR_CTRL_EN_LVLLOW, 0x00FF00FF)]:
        await tl.write_reg(addr, wdata)
        assert await tl.read_reg(addr) == wdata, f"{name} readback mismatch"

@cocotb.test()
async def test_vp_gpio_014_alert_output(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_DIR, 0xFFFFFFFF)
    await tl.write_reg(ADDR_DATA_OUT, 0xFFFFFFFF)
    await tl.write_reg(ADDR_INTR_ENABLE, 0xFFFFFFFF)
    await tl.write_reg(ADDR_INTR_TEST, 0xFFFFFFFF)
    await wait_sync(dut, 5)
    assert int(dut.alert_o.value) == 0

@cocotb.test()
async def test_vp_gpio_015_combined_intr_modes(dut):
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_CTRL_EN_RISING, 0x00000001)
    await tl.write_reg(ADDR_INTR_CTRL_EN_LVLHIGH, 0x00000001)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x00000001)
    dut.gpio_i.value = 0
    await wait_sync(dut, 5)
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    await wait_sync(dut, 2)
    dut.gpio_i.value = 1
    await wait_sync(dut, 5)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 1
    await tl.write_reg(ADDR_INTR_STATE, 0x00000001)
    await wait_sync(dut, 3)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 1
    dut.gpio_i.value = 0
    await wait_sync(dut, 5)
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFFFFFF)
    await wait_sync(dut, 3)
    assert (await tl.read_reg(ADDR_INTR_STATE) & 1) == 0
