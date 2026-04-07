"""Maximum toggle coverage tests for warden_timer."""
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
async def test_walking_prescaler(dut):
    """Walking-1 on prescaler value."""
    tl = await setup(dut)
    for i in range(12):
        await tl.write_reg(0x00, (1 << (i+4)))  # CTRL with prescaler bits
    await tl.write_reg(0x00, 0xFFFFFFFF)
    await tl.write_reg(0x00, 0x00000000)

@cocotb.test()
async def test_walking_thresh_low(dut):
    """Walking-1 on bark/bite thresholds (low half)."""
    tl = await setup(dut)
    for i in range(32):
        v = 1 << i
        await tl.write_reg(0x18, v)  # WDOG_BARK_THRESH (try various offsets)
        await tl.write_reg(0x1C, v)  # WDOG_BITE_THRESH
        await tl.write_reg(0x10, v)  # COMPARE
    await tl.write_reg(0x18, 0xFFFFFFFF)
    await tl.write_reg(0x1C, 0xFFFFFFFF)
    await tl.write_reg(0x10, 0xFFFFFFFF)

@cocotb.test()
async def test_intr_test_walking(dut):
    """Per-bit INTR_TEST."""
    tl = await setup(dut)
    await tl.write_reg(0x28, 0x07)  # INTR_ENABLE
    for b in range(3):
        await tl.write_reg(0x2C, 1 << b)  # INTR_TEST
        await tl.read_reg(0x24)
        await tl.write_reg(0x24, 1 << b)
    await tl.write_reg(0x2C, 0x07)
    await tl.read_reg(0x24)
    await tl.write_reg(0x24, 0x07)

@cocotb.test()
async def test_source_walking(dut):
    """Walk tl_a_source bits."""
    tl = await setup(dut)
    for src in range(8):
        await tl.read_reg(0x00, source=(1 << src))
    await tl.read_reg(0x00, source=0xFF)

@cocotb.test()
async def test_wd_lock(dut):
    """Exercise watchdog lock register."""
    tl = await setup(dut)
    await tl.write_reg(0x20, 0x01)  # WDOG_LOCK
    await tl.read_reg(0x20)
    # Try to change config after lock — should be blocked
    await tl.write_reg(0x18, 0x12345678)
    await tl.read_reg(0x18)

@cocotb.test()
async def test_invalid_addresses(dut):
    """Trigger tl_d_error_o."""
    tl = await setup(dut)
    for addr in [0x100, 0x200, 0xFC, 0x80]:
        await tl.read_reg(addr)
        await tl.write_reg(addr, 0xDEADBEEF)
