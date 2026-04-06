"""Targeted coverage closure tests for nexus_uart.

These tests specifically target uncovered Verilator coverage points
identified from the baseline coverage run (70.3%). Focus areas:
- TL-UL error responses (invalid addr, write to RO, read from WO)
- TX FIFO full condition
- Toggle coverage for rarely-exercised signals
"""

import sys
import os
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
async def test_tl_error_invalid_addr(dut):
    """Write to invalid address to trigger tl_d_error_o."""
    tl = await setup(dut)
    await tl.write_reg(0x100, 0xDEADBEEF)  # invalid address
    val = await tl.read_reg(0x100)  # read invalid address
    dut._log.info(f"Invalid addr read: {val:#010x}")


@cocotb.test()
async def test_tl_error_write_ro(dut):
    """Write to read-only STATUS register to trigger error."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_STATUS, 0xFFFFFFFF)  # STATUS is RO
    await tl.write_reg(ADDR_RXDATA, 0xFFFFFFFF)  # RXDATA is RO


@cocotb.test()
async def test_tl_error_read_txdata(dut):
    """Read from write-only TXDATA to trigger error."""
    tl = await setup(dut)
    val = await tl.read_reg(ADDR_TXDATA)  # TXDATA is WO
    dut._log.info(f"TXDATA read: {val:#010x}")


@cocotb.test()
async def test_tx_fifo_full(dut):
    """Fill TX FIFO to capacity (32 entries) to toggle tx_fifo_full."""
    tl = await setup(dut)
    # Enable TX with baud_div=255 (slow, so FIFO doesn't drain)
    await tl.write_reg(ADDR_CTRL, (1 << 0) | (255 << 2))
    # Fill 32 entries
    for i in range(33):
        await tl.write_reg(ADDR_TXDATA, i & 0xFF)
    status = await tl.read_reg(ADDR_STATUS)
    tx_full = (status >> 1) & 1
    dut._log.info(f"After 33 writes: STATUS={status:#010x} tx_full={tx_full}")


@cocotb.test()
async def test_rx_fifo_full_and_overrun(dut):
    """Fill RX FIFO via loopback to toggle rx_fifo_full and rx_overrun."""
    tl = await setup(dut)
    # Enable TX+RX, loopback, baud_div=31
    ctrl = (1 << 0) | (1 << 1) | (31 << 2) | (1 << 21)
    await tl.write_reg(ADDR_CTRL, ctrl)
    # Send 35 bytes (32 fill + 3 overflow)
    for i in range(35):
        await tl.write_reg(ADDR_TXDATA, i & 0xFF)
    # Wait for all to transmit via loopback
    for _ in range(35 * 500):
        await RisingEdge(dut.clk_i)
    status = await tl.read_reg(ADDR_STATUS)
    rx_full = (status >> 3) & 1
    rx_overrun = (status >> 16) & 1
    dut._log.info(f"STATUS={status:#010x} rx_full={rx_full} rx_overrun={rx_overrun}")


@cocotb.test()
async def test_toggle_tl_source(dut):
    """Exercise tl_a_source_i with different values for toggle coverage."""
    tl = await setup(dut)
    for source in [0x00, 0xFF, 0x55, 0xAA, 0x01, 0x80]:
        await tl.write_reg(ADDR_CTRL, 0, source=source)
        await tl.read_reg(ADDR_CTRL, source=source)


@cocotb.test()
async def test_toggle_mask_bits(dut):
    """Exercise tl_a_mask_i with different values."""
    tl = await setup(dut)
    for mask in [0x1, 0x2, 0x4, 0x8, 0x3, 0xC, 0x5, 0xA, 0xF]:
        await tl.write_reg(ADDR_CTRL, 0xFFFFFFFF, mask=mask)
    await tl.write_reg(ADDR_CTRL, 0)  # restore


@cocotb.test()
async def test_all_intr_enable_bits(dut):
    """Toggle all INTR_ENABLE bits individually."""
    tl = await setup(dut)
    for bit in range(7):
        await tl.write_reg(ADDR_INTR_ENABLE, 1 << bit)
        await tl.read_reg(ADDR_INTR_ENABLE)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x7F)
    await tl.read_reg(ADDR_INTR_ENABLE)
    await tl.write_reg(ADDR_INTR_ENABLE, 0)


@cocotb.test()
async def test_fifo_ctrl_variations(dut):
    """Exercise various FIFO_CTRL watermark and reset combinations."""
    tl = await setup(dut)
    # Different watermark values
    for tx_wm in [0, 1, 15, 31]:
        for rx_wm in [0, 1, 15, 31]:
            val = tx_wm | (rx_wm << 5)
            await tl.write_reg(ADDR_FIFO_CTRL, val)
    await tl.read_reg(ADDR_FIFO_CTRL)
    # FIFO resets
    await tl.write_reg(ADDR_FIFO_CTRL, (1 << 10))  # tx_rst
    await tl.write_reg(ADDR_FIFO_CTRL, (1 << 11))  # rx_rst
    await tl.write_reg(ADDR_FIFO_CTRL, (1 << 10) | (1 << 11))  # both


@cocotb.test()
async def test_read_all_registers(dut):
    """Read every register to exercise read mux paths."""
    tl = await setup(dut)
    for addr in range(0, 0x20, 4):
        val = await tl.read_reg(addr)
        dut._log.info(f"  [{addr:#04x}] = {val:#010x}")
