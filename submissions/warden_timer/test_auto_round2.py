"""Auto-generated coverage closure tests (round 2) for warden_timer."""
# Targeting 0 uncovered signals

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "skeleton_envs"))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

async def setup(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units="ns").start())
    dut.tl_a_valid_i.value = 0
    dut.tl_d_ready_i.value = 0
    tl = TlUlDriver(dut)
    await tl.reset()
    return tl

@cocotb.test()
async def test_auto_r2_read_all(dut):
    """Read every register address."""
    tl = await setup(dut)
    await tl.read_reg(0x00)  # MTIME_LOW
    await tl.read_reg(0x04)  # MTIME_HIGH
    await tl.read_reg(0x08)  # MTIMECMP0_LOW
    await tl.read_reg(0x0c)  # MTIMECMP0_HIGH
    await tl.read_reg(0x10)  # MTIMECMP1_LOW
    await tl.read_reg(0x14)  # MTIMECMP1_HIGH
    await tl.read_reg(0x18)  # PRESCALER
    await tl.read_reg(0x1c)  # WATCHDOG_CTRL
    await tl.read_reg(0x20)  # WATCHDOG_BARK_THRESH
    await tl.read_reg(0x24)  # WATCHDOG_BITE_THRESH
    await tl.read_reg(0x28)  # WATCHDOG_PET
    await tl.read_reg(0x2c)  # WATCHDOG_COUNT
    await tl.read_reg(0x30)  # INTR_STATE
    await tl.read_reg(0x34)  # INTR_ENABLE
    await tl.read_reg(0x38)  # INTR_TEST

@cocotb.test()
async def test_auto_r2_walking_writes(dut):
    """Walking-1 writes to all registers."""
    tl = await setup(dut)
    await tl.write_reg(0x00, 0xffffffff)
    await tl.write_reg(0x00, 0x55555555)
    await tl.write_reg(0x00, 0xaaaaaaaa)
    await tl.write_reg(0x00, 0x00000001)
    await tl.write_reg(0x00, 0x80000000)
    await tl.write_reg(0x04, 0xffffffff)
    await tl.write_reg(0x04, 0x55555555)
    await tl.write_reg(0x04, 0xaaaaaaaa)
    await tl.write_reg(0x04, 0x00000001)
    await tl.write_reg(0x04, 0x80000000)
    await tl.write_reg(0x08, 0xffffffff)
    await tl.write_reg(0x08, 0x55555555)
    await tl.write_reg(0x08, 0xaaaaaaaa)
    await tl.write_reg(0x08, 0x00000001)
    await tl.write_reg(0x08, 0x80000000)
    await tl.write_reg(0x0c, 0xffffffff)
    await tl.write_reg(0x0c, 0x55555555)
    await tl.write_reg(0x0c, 0xaaaaaaaa)
    await tl.write_reg(0x0c, 0x00000001)
    await tl.write_reg(0x0c, 0x80000000)
    await tl.write_reg(0x10, 0xffffffff)
    await tl.write_reg(0x10, 0x55555555)
    await tl.write_reg(0x10, 0xaaaaaaaa)
    await tl.write_reg(0x10, 0x00000001)
    await tl.write_reg(0x10, 0x80000000)
    await tl.write_reg(0x14, 0xffffffff)
    await tl.write_reg(0x14, 0x55555555)
    await tl.write_reg(0x14, 0xaaaaaaaa)
    await tl.write_reg(0x14, 0x00000001)
    await tl.write_reg(0x14, 0x80000000)
    await tl.write_reg(0x18, 0xffffffff)
    await tl.write_reg(0x18, 0x55555555)
    await tl.write_reg(0x18, 0xaaaaaaaa)
    await tl.write_reg(0x18, 0x00000001)
    await tl.write_reg(0x18, 0x80000000)
    await tl.write_reg(0x1c, 0xffffffff)
    await tl.write_reg(0x1c, 0x55555555)
    await tl.write_reg(0x1c, 0xaaaaaaaa)
    await tl.write_reg(0x1c, 0x00000001)
    await tl.write_reg(0x1c, 0x80000000)
    await tl.write_reg(0x20, 0xffffffff)
    await tl.write_reg(0x20, 0x55555555)
    await tl.write_reg(0x20, 0xaaaaaaaa)
    await tl.write_reg(0x20, 0x00000001)
    await tl.write_reg(0x20, 0x80000000)
    await tl.write_reg(0x24, 0xffffffff)
    await tl.write_reg(0x24, 0x55555555)
    await tl.write_reg(0x24, 0xaaaaaaaa)
    await tl.write_reg(0x24, 0x00000001)
    await tl.write_reg(0x24, 0x80000000)
    await tl.write_reg(0x28, 0xffffffff)
    await tl.write_reg(0x28, 0x55555555)
    await tl.write_reg(0x28, 0xaaaaaaaa)
    await tl.write_reg(0x28, 0x00000001)
    await tl.write_reg(0x28, 0x80000000)
    await tl.write_reg(0x2c, 0xffffffff)
    await tl.write_reg(0x2c, 0x55555555)
    await tl.write_reg(0x2c, 0xaaaaaaaa)
    await tl.write_reg(0x2c, 0x00000001)
    await tl.write_reg(0x2c, 0x80000000)
    await tl.write_reg(0x30, 0xffffffff)
    await tl.write_reg(0x30, 0x55555555)
    await tl.write_reg(0x30, 0xaaaaaaaa)
    await tl.write_reg(0x30, 0x00000001)
    await tl.write_reg(0x30, 0x80000000)
    await tl.write_reg(0x34, 0xffffffff)
    await tl.write_reg(0x34, 0x55555555)
    await tl.write_reg(0x34, 0xaaaaaaaa)
    await tl.write_reg(0x34, 0x00000001)
    await tl.write_reg(0x34, 0x80000000)
    await tl.write_reg(0x38, 0xffffffff)
    await tl.write_reg(0x38, 0x55555555)
    await tl.write_reg(0x38, 0xaaaaaaaa)
    await tl.write_reg(0x38, 0x00000001)
    await tl.write_reg(0x38, 0x80000000)

@cocotb.test()
async def test_auto_r2_source_walk(dut):
    """Walk through tl_a_source values."""
    tl = await setup(dut)
    for src in [0x00, 0xFF, 0x55, 0xAA, 0x01, 0x80, 0x10, 0x08]:
        await tl.read_reg(0x00, source=src)

@cocotb.test()
async def test_auto_r2_invalid_addr(dut):
    """Trigger error response on invalid addresses."""
    tl = await setup(dut)
    for addr in [0x100, 0x200, 0x80, 0xFC]:
        await tl.read_reg(addr)
        await tl.write_reg(addr, 0xDEADBEEF)
