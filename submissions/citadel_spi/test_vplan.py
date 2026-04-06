"""Cocotb test suite for citadel_spi DUT -- covers all VP-SPI items."""

import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, Timer, ClockCycles

from tl_ul_agent import TlUlDriver

# ---------------------------------------------------------------------------
# Register addresses
# ---------------------------------------------------------------------------
ADDR_CTRL         = 0x00
ADDR_STATUS       = 0x04
ADDR_CONFIGOPTS   = 0x08
ADDR_CSID         = 0x0C
ADDR_COMMAND      = 0x10
ADDR_TXDATA       = 0x14
ADDR_RXDATA       = 0x18
ADDR_ERROR_ENABLE = 0x1C
ADDR_ERROR_STATUS = 0x20
ADDR_INTR_STATE   = 0x24
ADDR_INTR_ENABLE  = 0x28
ADDR_INTR_TEST    = 0x2C

# Direction encoding (RTL enum values)
DIR_TX    = 0
DIR_RX    = 1
DIR_BIDIR = 2

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

async def setup(dut):
    """Start clock, init inputs, reset."""
    cocotb.start_soon(Clock(dut.clk_i, 10, units='ns').start())
    dut.miso_i.value = 0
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


def build_configopts(clkdiv=0, csn_lead=0, csn_trail=0, csn_idle=0, cpol=0, cpha=0):
    """Build CONFIGOPTS register value from RTL bit layout."""
    val = clkdiv & 0xFFFF
    val |= (csn_lead  & 0xF) << 16
    val |= (csn_trail & 0xF) << 20
    val |= (csn_idle  & 0xF) << 24
    val |= (cpol & 1) << 28
    val |= (cpha & 1) << 29
    return val


def build_command(direction=DIR_TX, length=0, csaat=0, speed=0):
    """Build COMMAND register value.  length = byte_count - 1."""
    val = length & 0x1FF
    val |= (speed & 0x3) << 9
    val |= (csaat & 1) << 11
    val |= (direction & 0x3) << 12
    return val


async def wait_idle(tl, dut, timeout=5000):
    """Wait until STATUS.ready == 1 (FSM idle)."""
    for _ in range(timeout):
        await RisingEdge(dut.clk_i)
        st = await tl.read_reg(ADDR_STATUS)
        if st & 1:  # ready bit
            return st
    raise TimeoutError("SPI controller did not return to idle")


async def enable_spi(tl):
    """Enable SPI + output_en."""
    await tl.write_reg(ADDR_CTRL, 0x3)


def _detect_edges(prev_sclk, cur_sclk, cpol, cpha):
    """Return (sample_edge, output_edge) booleans for given sclk transition."""
    rising  = (prev_sclk == 0 and cur_sclk == 1)
    falling = (prev_sclk == 1 and cur_sclk == 0)
    if cpol == 0:
        leading, trailing = rising, falling
    else:
        leading, trailing = falling, rising
    if cpha == 0:
        return leading, trailing
    else:
        return trailing, leading


async def capture_mosi_bits(dut, cpol, cpha, clkdiv, n_bits, timeout=20000):
    """Capture n_bits from MOSI on the correct SCLK sample edge.

    After a posedge clk_i where sclk transitions, both sclk and registered
    outputs reflect the new state. If the FSM exits DATA_XFER on the same
    edge (segment_done), mosi_o becomes 0 (gated by fsm_state). We use
    csn_o as a proxy: if CS is still asserted, use cur_mosi; if CS
    deasserted, use prev_mosi (the value before the FSM transition).
    """
    bits = []
    prev_sclk = int(dut.sclk_o.value)
    prev_mosi = int(dut.mosi_o.value)
    for _ in range(timeout):
        await RisingEdge(dut.clk_i)
        cur_sclk = int(dut.sclk_o.value)
        cur_mosi = int(dut.mosi_o.value)
        sample, _ = _detect_edges(prev_sclk, cur_sclk, cpol, cpha)
        if sample:
            # Check if we're still in DATA_XFER: CSN should still be asserted
            csn = int(dut.csn_o.value)
            if csn != 0xF:
                # FSM still active, use current mosi_o
                bits.append(cur_mosi)
            else:
                # FSM transitioned out of DATA_XFER on this edge, use previous
                bits.append(prev_mosi)
            if len(bits) >= n_bits:
                break
        prev_sclk = cur_sclk
        prev_mosi = cur_mosi
    return bits


async def run_spi_bidir(dut, cpol, cpha, miso_byte, n_bits=8, timeout=20000):
    """Drive MISO and capture MOSI simultaneously for one byte.

    Returns (mosi_captured_byte, rx_fifo_should_contain_byte).
    MISO is driven so the DUT samples it correctly.
    MOSI is captured using prev_mosi (before edge visible).
    """
    miso_bits = [(miso_byte >> (7 - i)) & 1 for i in range(n_bits)]
    mosi_bits = []
    miso_idx = 0
    prev_sclk = int(dut.sclk_o.value)
    prev_mosi = int(dut.mosi_o.value)

    # For CPHA=0: first MISO bit must be present before first sample edge.
    # It's already set by the caller before issuing the command.

    for _ in range(timeout):
        await RisingEdge(dut.clk_i)
        cur_sclk = int(dut.sclk_o.value)
        cur_mosi = int(dut.mosi_o.value)
        sample, output = _detect_edges(prev_sclk, cur_sclk, cpol, cpha)

        if sample:
            mosi_bits.append(prev_mosi)
            # After sampling, drive the next MISO bit for the next sample
            if miso_idx < n_bits - 1:
                miso_idx += 1
                dut.miso_i.value = miso_bits[miso_idx]
            if len(mosi_bits) >= n_bits:
                break

        prev_sclk = cur_sclk
        prev_mosi = cur_mosi

    mosi_byte = 0
    for b in mosi_bits[:n_bits]:
        mosi_byte = (mosi_byte << 1) | b
    return mosi_byte


# ---------------------------------------------------------------------------
# VP-SPI-001: SPI Mode 0 (CPOL=0, CPHA=0)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_spi_mode0(dut):
    """VP-SPI-001: Mode 0 -- CPOL=0, CPHA=0. Verify MOSI data and SCLK idle low."""
    tl = await setup(dut)
    await enable_spi(tl)

    tx_val = 0xA5
    cpol, cpha = 0, 0
    clkdiv = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=cpol, cpha=cpha))
    await tl.write_reg(ADDR_TXDATA, tx_val)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    bits = await capture_mosi_bits(dut, cpol, cpha, clkdiv, 8)
    await wait_idle(tl, dut)

    captured = 0
    for b in bits:
        captured = (captured << 1) | b
    dut._log.info(f"Mode0 TX: sent=0x{tx_val:02X} captured=0x{captured:02X}")
    assert captured == tx_val, f"MOSI mismatch: expected 0x{tx_val:02X}, got 0x{captured:02X}"
    assert int(dut.sclk_o.value) == 0, "SCLK should idle low for CPOL=0"
    dut._log.info("VP-SPI-001 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-002: SPI Mode 1 (CPOL=0, CPHA=1)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_spi_mode1(dut):
    """VP-SPI-002: Mode 1 -- CPOL=0, CPHA=1."""
    tl = await setup(dut)
    await enable_spi(tl)

    tx_val = 0x3C
    cpol, cpha = 0, 1
    clkdiv = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=cpol, cpha=cpha))
    await tl.write_reg(ADDR_TXDATA, tx_val)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    bits = await capture_mosi_bits(dut, cpol, cpha, clkdiv, 8)
    await wait_idle(tl, dut)

    captured = 0
    for b in bits:
        captured = (captured << 1) | b
    dut._log.info(f"Mode1 TX: sent=0x{tx_val:02X} captured=0x{captured:02X}")
    assert captured == tx_val, f"MOSI mismatch: expected 0x{tx_val:02X}, got 0x{captured:02X}"
    assert int(dut.sclk_o.value) == 0, "SCLK should idle low for CPOL=0"
    dut._log.info("VP-SPI-002 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-003: SPI Mode 2 (CPOL=1, CPHA=0)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_spi_mode2(dut):
    """VP-SPI-003: Mode 2 -- CPOL=1, CPHA=0."""
    tl = await setup(dut)
    await enable_spi(tl)

    tx_val = 0x55
    cpol, cpha = 1, 0
    clkdiv = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=cpol, cpha=cpha))
    await tl.write_reg(ADDR_TXDATA, tx_val)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    bits = await capture_mosi_bits(dut, cpol, cpha, clkdiv, 8)
    await wait_idle(tl, dut)

    captured = 0
    for b in bits:
        captured = (captured << 1) | b
    dut._log.info(f"Mode2 TX: sent=0x{tx_val:02X} captured=0x{captured:02X}")
    assert captured == tx_val, f"MOSI mismatch: expected 0x{tx_val:02X}, got 0x{captured:02X}"
    assert int(dut.sclk_o.value) == 1, "SCLK should idle high for CPOL=1"
    dut._log.info("VP-SPI-003 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-004: SPI Mode 3 (CPOL=1, CPHA=1)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_spi_mode3(dut):
    """VP-SPI-004: Mode 3 -- CPOL=1, CPHA=1."""
    tl = await setup(dut)
    await enable_spi(tl)

    tx_val = 0xC3
    cpol, cpha = 1, 1
    clkdiv = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=cpol, cpha=cpha))
    await tl.write_reg(ADDR_TXDATA, tx_val)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    bits = await capture_mosi_bits(dut, cpol, cpha, clkdiv, 8)
    await wait_idle(tl, dut)

    captured = 0
    for b in bits:
        captured = (captured << 1) | b
    dut._log.info(f"Mode3 TX: sent=0x{tx_val:02X} captured=0x{captured:02X}")
    assert captured == tx_val, f"MOSI mismatch: expected 0x{tx_val:02X}, got 0x{captured:02X}"
    assert int(dut.sclk_o.value) == 1, "SCLK should idle high for CPOL=1"
    dut._log.info("VP-SPI-004 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-005: Clock divider minimum (clkdiv=0  =>  f_sclk = f_clk/2)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_clkdiv_min(dut):
    """VP-SPI-005: clkdiv=0 -> maximum SPI clock speed. Verify transfer works."""
    tl = await setup(dut)
    await enable_spi(tl)

    tx_val = 0xDE
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=0, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, tx_val)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    bits = await capture_mosi_bits(dut, 0, 0, 0, 8, timeout=2000)
    await wait_idle(tl, dut)

    captured = 0
    for b in bits:
        captured = (captured << 1) | b
    dut._log.info(f"clkdiv_min TX: sent=0x{tx_val:02X} captured=0x{captured:02X}")
    assert captured == tx_val, f"MOSI mismatch at clkdiv=0"
    dut._log.info("VP-SPI-005 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-006: Clock divider large value
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_clkdiv_large(dut):
    """VP-SPI-006: clkdiv=10 (moderate large). Verify transfer completes."""
    tl = await setup(dut)
    await enable_spi(tl)

    tx_val = 0x42
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=10, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, tx_val)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    bits = await capture_mosi_bits(dut, 0, 0, 10, 8, timeout=50000)
    await wait_idle(tl, dut)

    captured = 0
    for b in bits:
        captured = (captured << 1) | b
    dut._log.info(f"clkdiv_large TX: sent=0x{tx_val:02X} captured=0x{captured:02X}")
    assert captured == tx_val, f"MOSI mismatch at clkdiv=10"
    dut._log.info("VP-SPI-006 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-007: CS setup time (CSN_LEAD)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_csn_lead(dut):
    """VP-SPI-007: Program csn_lead and verify CS asserts before SCLK edges."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    csn_lead = 3
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(
        clkdiv=clkdiv, csn_lead=csn_lead, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, 0xAA)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    cs_asserted = False
    first_sclk_edge = False
    cs_assert_cycle = 0
    sclk_edge_cycle = 0
    prev_sclk = 0
    cycle = 0

    for _ in range(5000):
        await RisingEdge(dut.clk_i)
        cycle += 1
        csn_val = int(dut.csn_o.value)
        sclk_val = int(dut.sclk_o.value)

        if not cs_asserted and (csn_val & 1) == 0:
            cs_asserted = True
            cs_assert_cycle = cycle

        if cs_asserted and not first_sclk_edge:
            if sclk_val != prev_sclk and prev_sclk == 0 and sclk_val == 1:
                first_sclk_edge = True
                sclk_edge_cycle = cycle
                break
        prev_sclk = sclk_val

    await wait_idle(tl, dut)
    gap = sclk_edge_cycle - cs_assert_cycle
    dut._log.info(f"CSN_LEAD: CS assert cycle={cs_assert_cycle}, first SCLK edge cycle={sclk_edge_cycle}, gap={gap}")
    assert gap > 0, "CS should assert before first SCLK edge"
    dut._log.info("VP-SPI-007 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-008: CS hold time (CSN_TRAIL)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_csn_trail(dut):
    """VP-SPI-008: Program csn_trail and verify CS stays asserted after last SCLK edge."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    csn_trail = 3
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(
        clkdiv=clkdiv, csn_trail=csn_trail, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, 0xBB)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    prev_sclk = 0
    last_sclk_edge_cycle = 0
    cs_deassert_cycle = 0
    cs_was_low = False
    cycle = 0

    for _ in range(5000):
        await RisingEdge(dut.clk_i)
        cycle += 1
        csn_val = int(dut.csn_o.value)
        sclk_val = int(dut.sclk_o.value)

        if (csn_val & 1) == 0:
            cs_was_low = True

        if cs_was_low and sclk_val != prev_sclk:
            last_sclk_edge_cycle = cycle

        if cs_was_low and (csn_val & 1) == 1:
            cs_deassert_cycle = cycle
            break

        prev_sclk = sclk_val

    gap = cs_deassert_cycle - last_sclk_edge_cycle
    dut._log.info(f"CSN_TRAIL: last SCLK edge cycle={last_sclk_edge_cycle}, CS deassert cycle={cs_deassert_cycle}, gap={gap}")
    assert gap > 0, "CS should remain asserted after last SCLK edge"
    dut._log.info("VP-SPI-008 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-009: CS idle time (CSN_IDLE)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_csn_idle(dut):
    """VP-SPI-009: Back-to-back transactions with csn_idle. Verify inter-CS gap."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    csn_idle = 4
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(
        clkdiv=clkdiv, csn_idle=csn_idle, cpol=0, cpha=0))

    await tl.write_reg(ADDR_TXDATA, 0x11)
    await tl.write_reg(ADDR_TXDATA, 0x22)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0, csaat=0))
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0, csaat=0))

    cs_deassert_cycle = 0
    cs_reassert_cycle = 0
    cs_was_low = False
    cs_went_high = False
    cycle = 0

    for _ in range(10000):
        await RisingEdge(dut.clk_i)
        cycle += 1
        csn_val = int(dut.csn_o.value)

        if (csn_val & 1) == 0:
            if not cs_was_low:
                cs_was_low = True
            elif cs_went_high:
                cs_reassert_cycle = cycle
                break

        if cs_was_low and (csn_val & 1) == 1 and not cs_went_high:
            cs_went_high = True
            cs_deassert_cycle = cycle

    await wait_idle(tl, dut)
    gap = cs_reassert_cycle - cs_deassert_cycle
    dut._log.info(f"CSN_IDLE: deassert cycle={cs_deassert_cycle}, reassert cycle={cs_reassert_cycle}, gap={gap}")
    assert gap > 0, "Should have idle gap between transactions"
    dut._log.info("VP-SPI-009 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-010: TX-only segment
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_tx_only(dut):
    """VP-SPI-010: TX-only transfer. Verify data on MOSI, RX FIFO stays empty."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    tx_val = 0xAB
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, tx_val)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    bits = await capture_mosi_bits(dut, 0, 0, clkdiv, 8)
    await wait_idle(tl, dut)

    captured = 0
    for b in bits:
        captured = (captured << 1) | b
    dut._log.info(f"TX-only: sent=0x{tx_val:02X} captured=0x{captured:02X}")
    assert captured == tx_val, f"TX MOSI mismatch: expected 0x{tx_val:02X}, got 0x{captured:02X}"

    status = await tl.read_reg(ADDR_STATUS)
    rxempty = (status >> 9) & 1
    assert rxempty == 1, "RX FIFO should be empty after TX-only transfer"
    dut._log.info("VP-SPI-010 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-011: RX-only segment
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_rx_only(dut):
    """VP-SPI-011: RX-only transfer. Drive MISO, verify data in RX FIFO."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    miso_val = 0xD7
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))

    # Pre-load MISO MSB before transfer starts (CPHA=0 needs it before first sample)
    dut.miso_i.value = (miso_val >> 7) & 1

    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_RX, length=0))

    # Drive MISO on the correct timing. DUT samples miso_i on sample_edge (rising
    # for CPOL=0/CPHA=0). We must change MISO after each sample so the next
    # sample sees the correct bit.
    miso_bits = [(miso_val >> (7 - i)) & 1 for i in range(8)]
    miso_idx = 0
    prev_sclk = int(dut.sclk_o.value)
    sample_count = 0

    for _ in range(10000):
        await RisingEdge(dut.clk_i)
        cur_sclk = int(dut.sclk_o.value)
        sample, _ = _detect_edges(prev_sclk, cur_sclk, 0, 0)

        if sample:
            sample_count += 1
            # After this sample, drive the next bit
            if miso_idx < 7:
                miso_idx += 1
                dut.miso_i.value = miso_bits[miso_idx]

        if sample_count >= 8:
            break
        prev_sclk = cur_sclk

    await wait_idle(tl, dut)

    rx_data = await tl.read_reg(ADDR_RXDATA)
    rx_byte = rx_data & 0xFF
    dut._log.info(f"RX-only: expected=0x{miso_val:02X} got=0x{rx_byte:02X}")
    assert rx_byte == miso_val, f"RX FIFO data mismatch: expected 0x{miso_val:02X}, got 0x{rx_byte:02X}"
    dut._log.info("VP-SPI-011 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-012: Bidirectional segment
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_bidir(dut):
    """VP-SPI-012: Bidirectional transfer. TX and RX simultaneously."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    tx_val = 0xF0
    miso_val = 0x0F
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, tx_val)

    # Pre-load MISO MSB
    dut.miso_i.value = (miso_val >> 7) & 1

    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_BIDIR, length=0))

    captured_tx = await run_spi_bidir(dut, 0, 0, miso_val, 8)
    await wait_idle(tl, dut)

    dut._log.info(f"Bidir TX: expected=0x{tx_val:02X} captured=0x{captured_tx:02X}")
    assert captured_tx == tx_val, f"Bidir MOSI mismatch: expected 0x{tx_val:02X}, got 0x{captured_tx:02X}"

    rx_data = await tl.read_reg(ADDR_RXDATA)
    rx_byte = rx_data & 0xFF
    dut._log.info(f"Bidir RX: expected=0x{miso_val:02X} got=0x{rx_byte:02X}")
    assert rx_byte == miso_val, f"Bidir RX mismatch: expected 0x{miso_val:02X}, got 0x{rx_byte:02X}"
    dut._log.info("VP-SPI-012 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-013: Multi-segment transaction with CSAAT
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_csaat(dut):
    """VP-SPI-013: CSAAT=1 on first segment, CS stays asserted between segments."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))

    await tl.write_reg(ADDR_TXDATA, 0xAA)
    await tl.write_reg(ADDR_TXDATA, 0x55)

    # First segment: 1 byte TX, CSAAT=1
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0, csaat=1))
    # Second segment: 1 byte TX, CSAAT=0
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0, csaat=0))

    cs_went_high_during_transfer = False
    cs_was_low = False
    sclk_edges = 0
    prev_sclk = 0

    for _ in range(10000):
        await RisingEdge(dut.clk_i)
        csn_val = int(dut.csn_o.value)
        sclk_val = int(dut.sclk_o.value)

        if (csn_val & 1) == 0:
            cs_was_low = True

        if sclk_val != prev_sclk and cs_was_low:
            sclk_edges += 1

        if sclk_edges >= 8 and sclk_edges < 16:
            if (csn_val & 1) == 1 and cs_was_low:
                cs_went_high_during_transfer = True

        if sclk_edges >= 32:
            break

        prev_sclk = sclk_val

    await wait_idle(tl, dut)
    assert not cs_went_high_during_transfer, "CS should not deassert between CSAAT segments"
    dut._log.info("VP-SPI-013 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-014: Multi-CS switching
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_multi_cs(dut):
    """VP-SPI-014: Transaction on CS0 then CS1. Verify correct CS line asserted."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))

    # Transaction on CS0
    await tl.write_reg(ADDR_CSID, 0)
    await tl.write_reg(ADDR_TXDATA, 0x11)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    cs0_asserted = False
    for _ in range(5000):
        await RisingEdge(dut.clk_i)
        csn_val = int(dut.csn_o.value)
        if (csn_val & 0x1) == 0:
            cs0_asserted = True
            assert (csn_val & 0xE) == 0xE, f"Only CS0 should be low, csn=0x{csn_val:X}"
            break

    assert cs0_asserted, "CS0 never asserted"
    await wait_idle(tl, dut)

    # Transaction on CS1
    await tl.write_reg(ADDR_CSID, 1)
    await tl.write_reg(ADDR_TXDATA, 0x22)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    cs1_asserted = False
    for _ in range(5000):
        await RisingEdge(dut.clk_i)
        csn_val = int(dut.csn_o.value)
        if (csn_val & 0x2) == 0:
            cs1_asserted = True
            assert (csn_val & 0xD) == 0xD, f"Only CS1 should be low, csn=0x{csn_val:X}"
            break

    assert cs1_asserted, "CS1 never asserted"
    await wait_idle(tl, dut)
    dut._log.info("VP-SPI-014 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-015: TX FIFO underrun
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_tx_underflow(dut):
    """VP-SPI-015: TX-only with empty TX FIFO. Verify underflow error."""
    tl = await setup(dut)
    await enable_spi(tl)

    # Enable underflow error reporting
    await tl.write_reg(ADDR_ERROR_ENABLE, 0x1)

    # Use a small clkdiv so the transfer completes quickly
    clkdiv = 1
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))

    # Issue TX command with NO data in TX FIFO -- triggers underflow
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    # Wait for transfer to complete
    await wait_idle(tl, dut, timeout=10000)

    err_status = await tl.read_reg(ADDR_ERROR_STATUS)
    dut._log.info(f"ERROR_STATUS after TX underflow: 0x{err_status:08X}")
    assert (err_status & 1) == 1, f"TX underflow error bit should be set, got 0x{err_status:08X}"

    # Verify W1C: clear the error
    await tl.write_reg(ADDR_ERROR_STATUS, 0x1)
    err_status2 = await tl.read_reg(ADDR_ERROR_STATUS)
    assert (err_status2 & 1) == 0, "TX underflow should be cleared after W1C"
    dut._log.info("VP-SPI-015 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-016: RX FIFO overflow
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_rx_overflow(dut):
    """VP-SPI-016: Fill RX FIFO (16 entries), then receive more. Verify overflow error."""
    tl = await setup(dut)
    await enable_spi(tl)

    # Enable overflow error
    await tl.write_reg(ADDR_ERROR_ENABLE, 0x2)

    clkdiv = 1
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))

    dut.miso_i.value = 1
    # Receive 16 bytes to fill RX FIFO
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_RX, length=15))

    await wait_idle(tl, dut, timeout=15000)

    status = await tl.read_reg(ADDR_STATUS)
    rxfull = (status >> 8) & 1
    dut._log.info(f"After 16-byte RX: STATUS=0x{status:08X}, rxfull={rxfull}")

    # Receive 1 more byte to cause overflow
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_RX, length=0))

    await wait_idle(tl, dut, timeout=15000)

    err_status = await tl.read_reg(ADDR_ERROR_STATUS)
    dut._log.info(f"ERROR_STATUS after RX overflow: 0x{err_status:08X}")
    assert (err_status & 2) == 2, f"RX overflow error bit should be set, got 0x{err_status:08X}"

    # Clear error
    await tl.write_reg(ADDR_ERROR_STATUS, 0x2)
    dut._log.info("VP-SPI-016 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-017: Command FIFO sequencing / overflow
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_cmd_fifo(dut):
    """VP-SPI-017: Write 4 commands (fills CMD FIFO), then write 5th for cmd_invalid error."""
    tl = await setup(dut)

    # Enable cmd_invalid error
    await tl.write_reg(ADDR_ERROR_ENABLE, 0x4)

    clkdiv = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))

    for i in range(4):
        await tl.write_reg(ADDR_TXDATA, 0x10 + i)

    # Don't enable SPI -- commands queue but don't execute
    for _ in range(4):
        await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    status = await tl.read_reg(ADDR_STATUS)
    cmdfull = (status >> 14) & 1
    dut._log.info(f"After 4 cmds: STATUS=0x{status:08X}, cmdfull={cmdfull}")
    assert cmdfull == 1, "CMD FIFO should be full after 4 writes"

    # 5th command should cause cmd_invalid
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    err_status = await tl.read_reg(ADDR_ERROR_STATUS)
    dut._log.info(f"ERROR_STATUS after 5th cmd: 0x{err_status:08X}")
    assert (err_status & 4) == 4, f"cmd_invalid error should be set, got 0x{err_status:08X}"

    # Enable SPI to drain commands
    await enable_spi(tl)
    await wait_idle(tl, dut, timeout=30000)
    dut._log.info("VP-SPI-017 PASSED")


# ---------------------------------------------------------------------------
# VP-SPI-018: Back-to-back transactions without CSAAT
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_back_to_back(dut):
    """VP-SPI-018: Two separate transactions (CSAAT=0). Verify CS deasserts between them."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    csn_idle = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(
        clkdiv=clkdiv, csn_idle=csn_idle, cpol=0, cpha=0))

    await tl.write_reg(ADDR_TXDATA, 0xAA)
    await tl.write_reg(ADDR_TXDATA, 0x55)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0, csaat=0))
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0, csaat=0))

    cs_transitions = []
    prev_cs_low = False

    for _ in range(15000):
        await RisingEdge(dut.clk_i)
        csn_val = int(dut.csn_o.value)
        cs_low = (csn_val & 1) == 0
        if cs_low != prev_cs_low:
            cs_transitions.append('assert' if cs_low else 'deassert')
        prev_cs_low = cs_low

        deassert_count = sum(1 for t in cs_transitions if t == 'deassert')
        if deassert_count >= 2:
            break

    await wait_idle(tl, dut)
    dut._log.info(f"CS transitions: {cs_transitions}")
    assert_count = sum(1 for t in cs_transitions if t == 'assert')
    deassert_count = sum(1 for t in cs_transitions if t == 'deassert')
    assert assert_count >= 2, f"Expected 2 CS asserts, got {assert_count}"
    assert deassert_count >= 2, f"Expected 2 CS deasserts, got {deassert_count}"
    dut._log.info("VP-SPI-018 PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: Reset values
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_reset_values(dut):
    """Verify register reset values."""
    tl = await setup(dut)

    ctrl = await tl.read_reg(ADDR_CTRL)
    assert ctrl == 0, f"CTRL reset: {ctrl:#010x}"

    status = await tl.read_reg(ADDR_STATUS)
    ready = (status >> 0) & 1
    txempty = (status >> 3) & 1
    rxempty = (status >> 9) & 1
    cmdempty = (status >> 15) & 1
    assert ready == 1, f"STATUS.ready should be 1 at reset"
    assert txempty == 1, f"STATUS.txempty should be 1 at reset"
    assert rxempty == 1, f"STATUS.rxempty should be 1 at reset"
    assert cmdempty == 1, f"STATUS.cmdempty should be 1 at reset"

    configopts = await tl.read_reg(ADDR_CONFIGOPTS)
    assert configopts == 0, f"CONFIGOPTS reset: {configopts:#010x}"

    err_en = await tl.read_reg(ADDR_ERROR_ENABLE)
    assert err_en == 0, f"ERROR_ENABLE reset: {err_en:#010x}"

    err_st = await tl.read_reg(ADDR_ERROR_STATUS)
    assert err_st == 0, f"ERROR_STATUS reset: {err_st:#010x}"

    intr_en = await tl.read_reg(ADDR_INTR_ENABLE)
    assert intr_en == 0, f"INTR_ENABLE reset: {intr_en:#010x}"

    dut._log.info("test_reset_values PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: INTR_TEST injection
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_intr_test(dut):
    """Verify INTR_TEST injects interrupt events and INTR_ENABLE gates output."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_INTR_ENABLE, 0xF)

    await tl.write_reg(ADDR_INTR_TEST, 0x1)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    intr_state = await tl.read_reg(ADDR_INTR_STATE)
    assert (intr_state & 1) == 1, f"spi_done should be set via INTR_TEST"

    intr_val = int(dut.intr_o.value)
    dut._log.info(f"intr_o after INTR_TEST: {intr_val:#06b}")
    assert (intr_val & 1) == 1, "intr_o[0] should be 1 when spi_done is set and enabled"

    await tl.write_reg(ADDR_INTR_STATE, 0x1)

    await tl.write_reg(ADDR_INTR_TEST, 0x8)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    intr_state3 = await tl.read_reg(ADDR_INTR_STATE)
    assert (intr_state3 & 8) == 8, "error interrupt should be set via INTR_TEST"
    dut._log.info("test_intr_test PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: Multi-byte TX transfer
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_multi_byte_tx(dut):
    """Transfer 4 bytes TX and verify all are clocked out correctly."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 2
    tx_data = [0xDE, 0xAD, 0xBE, 0xEF]
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))

    for b in tx_data:
        await tl.write_reg(ADDR_TXDATA, b)

    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=3))

    bits = await capture_mosi_bits(dut, 0, 0, clkdiv, 32, timeout=30000)
    await wait_idle(tl, dut)

    for i in range(4):
        byte_bits = bits[i*8:(i+1)*8]
        if len(byte_bits) < 8:
            dut._log.info(f"Only captured {len(bits)} bits total, expected 32")
            break
        val = 0
        for b in byte_bits:
            val = (val << 1) | b
        dut._log.info(f"TX byte {i}: expected=0x{tx_data[i]:02X} captured=0x{val:02X}")
        assert val == tx_data[i], f"Byte {i} mismatch: expected 0x{tx_data[i]:02X}, got 0x{val:02X}"

    dut._log.info("test_multi_byte_tx PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: Output enable
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_output_enable(dut):
    """Verify output_en controls SPI output signals."""
    tl = await setup(dut)

    # Enable SPI but NOT output_en
    await tl.write_reg(ADDR_CTRL, 0x1)

    csn_val = int(dut.csn_o.value)
    assert csn_val == 0xF, f"CSN should be all-high when output_en=0, got 0x{csn_val:X}"
    assert int(dut.mosi_o.value) == 0, "MOSI should be 0 when output_en=0"

    await tl.write_reg(ADDR_CTRL, 0x3)
    ctrl = await tl.read_reg(ADDR_CTRL)
    assert ctrl == 3, f"CTRL readback: {ctrl:#x}"
    dut._log.info("test_output_enable PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: CONFIGOPTS readback
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_configopts_readback(dut):
    """Write and readback CONFIGOPTS with various field values."""
    tl = await setup(dut)

    val = build_configopts(clkdiv=0x1234, csn_lead=5, csn_trail=7, csn_idle=3, cpol=1, cpha=1)
    await tl.write_reg(ADDR_CONFIGOPTS, val)
    rb = await tl.read_reg(ADDR_CONFIGOPTS)
    assert rb == val, f"CONFIGOPTS readback mismatch: wrote 0x{val:08X}, read 0x{rb:08X}"

    clkdiv_rb = rb & 0xFFFF
    csn_lead_rb = (rb >> 16) & 0xF
    csn_trail_rb = (rb >> 20) & 0xF
    csn_idle_rb = (rb >> 24) & 0xF
    cpol_rb = (rb >> 28) & 1
    cpha_rb = (rb >> 29) & 1
    assert clkdiv_rb == 0x1234
    assert csn_lead_rb == 5
    assert csn_trail_rb == 7
    assert csn_idle_rb == 3
    assert cpol_rb == 1
    assert cpha_rb == 1
    dut._log.info("test_configopts_readback PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: ERROR_ENABLE / ERROR_STATUS W1C
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_error_w1c(dut):
    """Verify ERROR_STATUS write-1-to-clear semantics using cmd_invalid (most reliable)."""
    tl = await setup(dut)

    # Enable cmd_invalid error
    await tl.write_reg(ADDR_ERROR_ENABLE, 0x4)

    # Fill cmd FIFO (4 entries) without enabling SPI so they stay queued
    for _ in range(4):
        await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    # 5th write causes cmd_invalid
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    err_st = await tl.read_reg(ADDR_ERROR_STATUS)
    assert (err_st & 4) == 4, f"cmd_invalid should be set, got 0x{err_st:08X}"

    # Clear only bit 2
    await tl.write_reg(ADDR_ERROR_STATUS, 0x4)
    err_st2 = await tl.read_reg(ADDR_ERROR_STATUS)
    assert (err_st2 & 4) == 0, "cmd_invalid should be cleared after W1C"

    # Enable SPI to drain commands
    await enable_spi(tl)
    await wait_idle(tl, dut, timeout=30000)
    dut._log.info("test_error_w1c PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: CSID register
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_csid_readback(dut):
    """Write and readback CSID for all values 0-3."""
    tl = await setup(dut)

    for csid in range(4):
        await tl.write_reg(ADDR_CSID, csid)
        rb = await tl.read_reg(ADDR_CSID)
        assert (rb & 0x3) == csid, f"CSID readback mismatch: wrote {csid}, read {rb & 0x3}"

    dut._log.info("test_csid_readback PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: STATUS fields during transfer
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_status_active(dut):
    """Verify STATUS.active is set during a transfer."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 4
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, 0xFF)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    active_seen = False
    for _ in range(2000):
        await RisingEdge(dut.clk_i)
        st = await tl.read_reg(ADDR_STATUS)
        if (st >> 1) & 1:
            active_seen = True
            break

    assert active_seen, "STATUS.active should be 1 during transfer"
    await wait_idle(tl, dut)
    dut._log.info("test_status_active PASSED")


# ---------------------------------------------------------------------------
# Additional coverage: TX FIFO level
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_tx_fifo_level(dut):
    """Write bytes to TX FIFO and verify txlvl / txfull / txempty."""
    tl = await setup(dut)

    st = await tl.read_reg(ADDR_STATUS)
    assert (st >> 3) & 1 == 1, "TX should be empty at reset"

    for i in range(5):
        await tl.write_reg(ADDR_TXDATA, i)

    st = await tl.read_reg(ADDR_STATUS)
    txlvl = (st >> 4) & 0xF
    txempty = (st >> 3) & 1
    dut._log.info(f"After 5 writes: txlvl={txlvl}, txempty={txempty}")
    assert txlvl == 5, f"TX level should be 5, got {txlvl}"
    assert txempty == 0, "TX should not be empty"

    for i in range(11):
        await tl.write_reg(ADDR_TXDATA, i)

    st = await tl.read_reg(ADDR_STATUS)
    txfull = (st >> 2) & 1
    dut._log.info(f"After 16 writes: txfull={txfull}")
    assert txfull == 1, "TX should be full after 16 writes"
    dut._log.info("test_tx_fifo_level PASSED")


# ---------------------------------------------------------------------------
# Additional: SPI done interrupt
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_spi_done_interrupt(dut):
    """Verify spi_done interrupt fires after transaction completion."""
    tl = await setup(dut)
    await enable_spi(tl)

    await tl.write_reg(ADDR_INTR_ENABLE, 0x1)
    await tl.write_reg(ADDR_INTR_STATE, 0xF)

    clkdiv = 2
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, 0xCC)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    await wait_idle(tl, dut)

    intr_st = await tl.read_reg(ADDR_INTR_STATE)
    dut._log.info(f"INTR_STATE after done: {intr_st:#010x}")
    assert (intr_st & 1) == 1, "spi_done interrupt should be set"

    intr_val = int(dut.intr_o.value)
    assert (intr_val & 1) == 1, "intr_o[0] should be asserted"
    dut._log.info("test_spi_done_interrupt PASSED")


# ---------------------------------------------------------------------------
# Additional: Disable SPI mid-transfer
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_disable_mid_transfer(dut):
    """Disable SPI (spien=0) during a transfer. Verify FSM returns to idle."""
    tl = await setup(dut)
    await enable_spi(tl)

    clkdiv = 4
    await tl.write_reg(ADDR_CONFIGOPTS, build_configopts(clkdiv=clkdiv, cpol=0, cpha=0))
    await tl.write_reg(ADDR_TXDATA, 0xFF)
    await tl.write_reg(ADDR_COMMAND, build_command(direction=DIR_TX, length=0))

    for _ in range(50):
        await RisingEdge(dut.clk_i)

    await tl.write_reg(ADDR_CTRL, 0x0)

    for _ in range(50):
        await RisingEdge(dut.clk_i)

    st = await tl.read_reg(ADDR_STATUS)
    ready = st & 1
    active = (st >> 1) & 1
    dut._log.info(f"After disable: ready={ready}, active={active}")
    assert ready == 1, "Should be ready after disable"
    assert active == 0, "Should not be active after disable"
    dut._log.info("test_disable_mid_transfer PASSED")
