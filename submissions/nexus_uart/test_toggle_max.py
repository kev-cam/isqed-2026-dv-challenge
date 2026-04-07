"""Maximum toggle coverage tests for nexus_uart.

Pushes coverage by:
- Walking-1 patterns through every register field
- All parity modes with diverse data
- Fill/drain TX and RX FIFOs to full capacity
- Watermark variations
- Source and mask bit patterns
"""

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

ADDR_CTRL       = 0x00
ADDR_STATUS     = 0x04
ADDR_TXDATA     = 0x08
ADDR_RXDATA     = 0x0C
ADDR_FIFO_CTRL  = 0x10
ADDR_INTR_STATE = 0x14
ADDR_INTR_ENABLE = 0x18
ADDR_INTR_TEST  = 0x1C


async def setup(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units='ns').start())
    dut.uart_rx_i.value = 1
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
async def test_walking_data_loopback(dut):
    """Send walking-1 + walking-0 patterns through loopback."""
    tl = await setup(dut)
    # Loopback mode with baud_div=31 (sync)
    ctrl = (1 << 0) | (1 << 1) | (31 << 2) | (1 << 21)
    await tl.write_reg(ADDR_CTRL, ctrl)
    # Walking-1
    for i in range(8):
        await tl.write_reg(ADDR_TXDATA, 1 << i)
    # Walking-0
    for i in range(8):
        await tl.write_reg(ADDR_TXDATA, 0xFF & ~(1 << i))
    # All values 0x00..0xFF would be 256 writes — exercise more bits
    for v in [0x00, 0xFF, 0x55, 0xAA, 0x0F, 0xF0, 0x33, 0xCC, 0x69, 0x96]:
        await tl.write_reg(ADDR_TXDATA, v)
    # Wait for transmission
    for _ in range(8000):
        await RisingEdge(dut.clk_i)
    # Drain RX
    for _ in range(20):
        await tl.read_reg(ADDR_RXDATA)


@cocotb.test()
async def test_all_parity_modes(dut):
    """Cycle through all parity modes with non-trivial data."""
    tl = await setup(dut)
    for parity in [0, 1, 2]:  # none, even, odd
        for stop_bits in [0, 1]:
            ctrl = (1 << 0) | (1 << 1) | (31 << 2) | (parity << 18) | (stop_bits << 20) | (1 << 21)
            await tl.write_reg(ADDR_CTRL, ctrl)
            for v in [0x55, 0xAA, 0x00, 0xFF, 0x69]:
                await tl.write_reg(ADDR_TXDATA, v)
            for _ in range(2000):
                await RisingEdge(dut.clk_i)


@cocotb.test()
async def test_fifo_full_drain_cycles(dut):
    """Fill TX FIFO to capacity, drain via slow loopback."""
    tl = await setup(dut)
    # Slow baud so FIFO doesn't drain
    ctrl = (1 << 0) | (1 << 1) | (255 << 2) | (1 << 21)
    await tl.write_reg(ADDR_CTRL, ctrl)
    # Fill all 32 entries
    for i in range(32):
        await tl.write_reg(ADDR_TXDATA, i)
    # Read STATUS to check tx_full
    status = await tl.read_reg(ADDR_STATUS)
    # Wait for drain
    for _ in range(50000):
        await RisingEdge(dut.clk_i)
    # Drain RX
    for _ in range(35):
        await tl.read_reg(ADDR_RXDATA)


@cocotb.test()
async def test_watermark_all_levels(dut):
    """Set tx_watermark and rx_watermark to all values 0..31."""
    tl = await setup(dut)
    for tx_wm in range(0, 32, 4):
        for rx_wm in range(0, 32, 4):
            await tl.write_reg(ADDR_FIFO_CTRL, tx_wm | (rx_wm << 5))
    # Reset bits
    await tl.write_reg(ADDR_FIFO_CTRL, (1 << 10))
    await tl.write_reg(ADDR_FIFO_CTRL, (1 << 11))
    await tl.write_reg(ADDR_FIFO_CTRL, (1 << 10) | (1 << 11))


@cocotb.test()
async def test_source_walking(dut):
    """Walk all bits in tl_a_source_i."""
    tl = await setup(dut)
    for bit in range(8):
        await tl.read_reg(ADDR_CTRL, source=(1 << bit))
    await tl.read_reg(ADDR_CTRL, source=0xFF)
    await tl.read_reg(ADDR_CTRL, source=0x00)


@cocotb.test()
async def test_mask_walking(dut):
    """Walk all bits in tl_a_mask_i."""
    tl = await setup(dut)
    for bit in range(4):
        await tl.write_reg(ADDR_CTRL, 0, mask=(1 << bit))
    await tl.write_reg(ADDR_CTRL, 0, mask=0xF)
    await tl.write_reg(ADDR_CTRL, 0, mask=0x0)


@cocotb.test()
async def test_intr_test_walking(dut):
    """Walk through INTR_TEST bits, clear via W1C."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x7F)
    for bit in range(7):
        await tl.write_reg(ADDR_INTR_TEST, 1 << bit)
        await tl.read_reg(ADDR_INTR_STATE)
        await tl.write_reg(ADDR_INTR_STATE, 1 << bit)
    await tl.write_reg(ADDR_INTR_TEST, 0x7F)
    await tl.read_reg(ADDR_INTR_STATE)
    await tl.write_reg(ADDR_INTR_STATE, 0x7F)
