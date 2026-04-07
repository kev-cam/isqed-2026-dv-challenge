"""Aggressive coverage push for rampart_i2c.

Uses loopback mode to exercise host+target FSMs from a single CSR-driven
sequence. Also walks OVRD bit fields, INTR_TEST bits, FMT FIFO full,
host_timeout, and CTRL combinations.
"""

import sys
import os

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

FDATA_START = (1 << 8)
FDATA_STOP  = (1 << 9)
FDATA_READB = (1 << 10)
FDATA_RCONT = (1 << 11)
FDATA_NAKOK = (1 << 12)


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


async def wait_clk(dut, n=1):
    for _ in range(n):
        await RisingEdge(dut.clk_i)


async def fast_timing(tl):
    await tl.write_reg(ADDR_TIMING0, (4 << 16) | 4)
    await tl.write_reg(ADDR_TIMING1, (1 << 16) | 1)
    await tl.write_reg(ADDR_TIMING2, (2 << 16) | 2)
    await tl.write_reg(ADDR_TIMING3, (1 << 16) | 1)
    await tl.write_reg(ADDR_TIMING4, (2 << 16) | 2)


@cocotb.test()
async def test_loopback_host_write_long(dut):
    """Host writes a long burst in loopback so target ACKs and ACQ FIFO fills."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x55)
    await tl.write_reg(ADDR_CTRL, 0x7)  # host=1, tgt=1, loopback=1

    # START + addr write
    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x55 << 1))
    for b in range(8):
        await tl.write_reg(ADDR_FDATA, 0xA0 | b)
    await tl.write_reg(ADDR_FDATA, FDATA_STOP | 0xFF)

    for _ in range(20000):
        await RisingEdge(dut.clk_i)

    # drain ACQ
    for _ in range(16):
        await tl.read_reg(ADDR_ACQDATA)
    await tl.read_reg(ADDR_FIFO_STATUS)
    await tl.read_reg(ADDR_STATUS)


@cocotb.test()
async def test_loopback_host_read_long(dut):
    """Host issues a multi-byte read in loopback - exercises rx_fifo push/pop."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x33)
    await tl.write_reg(ADDR_CTRL, 0x7)

    # preload TX (target side)
    for v in [0x11, 0x22, 0x33, 0x44, 0x55, 0x66]:
        await tl.write_reg(ADDR_TXDATA, v)

    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x33 << 1) | 1)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_STOP | FDATA_NAKOK | 0x06)

    for _ in range(30000):
        await RisingEdge(dut.clk_i)

    # drain RX FIFO
    for _ in range(8):
        await tl.read_reg(ADDR_RDATA)
    await tl.read_reg(ADDR_FIFO_STATUS)


@cocotb.test()
async def test_loopback_host_read_rcont(dut):
    """Read with RCONT (continuous read, ACK every byte)."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x44)
    await tl.write_reg(ADDR_CTRL, 0x7)

    for v in [0xDE, 0xAD, 0xBE, 0xEF]:
        await tl.write_reg(ADDR_TXDATA, v)

    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x44 << 1) | 1)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_RCONT | FDATA_NAKOK | 0x03)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_STOP | FDATA_NAKOK | 0x01)

    for _ in range(30000):
        await RisingEdge(dut.clk_i)
    for _ in range(8):
        await tl.read_reg(ADDR_RDATA)


@cocotb.test()
async def test_fmt_fifo_full(dut):
    """Push >32 entries into FMT FIFO -- host disabled so it never drains."""
    tl = await setup(dut)
    await fast_timing(tl)
    # host disabled - FIFO will not drain
    await tl.write_reg(ADDR_CTRL, 0x0)
    for i in range(70):
        await tl.write_reg(ADDR_FDATA, i & 0xff)
    await tl.read_reg(ADDR_FIFO_STATUS)
    await tl.read_reg(ADDR_STATUS)
    # Reset FMT FIFO
    await tl.write_reg(ADDR_FIFO_CTRL, 0x1)
    await wait_clk(dut, 10)
    await tl.read_reg(ADDR_FIFO_STATUS)


@cocotb.test()
async def test_ovrd_combinations(dut):
    tl = await setup(dut)
    await fast_timing(tl)
    for v in range(8):
        await tl.write_reg(ADDR_OVRD, v)
        await wait_clk(dut, 5)
        await tl.read_reg(ADDR_OVRD)
    await tl.write_reg(ADDR_OVRD, 0)


@cocotb.test()
async def test_host_rstart_setup(dut):
    """Write byte then START -> HOST_WRITE_ACK -> HOST_RSTART_SETUP."""
    tl = await setup(dut)
    await fast_timing(tl)
    # Pre-load FMT FIFO with sequence covering rstart/readb/write transitions
    await tl.write_reg(ADDR_FDATA, FDATA_NAKOK | 0xAB)
    await tl.write_reg(ADDR_FDATA, FDATA_START | FDATA_NAKOK | 0x55)
    await tl.write_reg(ADDR_FDATA, FDATA_NAKOK | 0xCD)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_NAKOK | 0x02)
    await tl.write_reg(ADDR_FDATA, FDATA_STOP | FDATA_NAKOK | 0xEF)
    await tl.write_reg(ADDR_CTRL, 0x1)
    for _ in range(8000):
        await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_CTRL, 0x0)
    # again with sda_i=0 (ACK assumed) and read continuation
    dut.sda_i.value = 0
    await tl.write_reg(ADDR_FDATA, 0x11)
    await tl.write_reg(ADDR_FDATA, FDATA_START | 0x33)
    await tl.write_reg(ADDR_FDATA, 0x44)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | 0x02)
    await tl.write_reg(ADDR_FDATA, FDATA_STOP | 0x55)
    await tl.write_reg(ADDR_CTRL, 0x1)
    for _ in range(6000):
        await RisingEdge(dut.clk_i)
    dut.sda_i.value = 1
    await tl.write_reg(ADDR_CTRL, 0x0)


@cocotb.test()
async def test_intr_enable_walking_bits(dut):
    tl = await setup(dut)
    for b in range(16):
        await tl.write_reg(ADDR_INTR_ENABLE, 1 << b)
    await tl.write_reg(ADDR_INTR_ENABLE, 0xFFFF)
    await tl.write_reg(ADDR_INTR_ENABLE, 0xAAAA)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x5555)
    await tl.write_reg(ADDR_INTR_ENABLE, 0)


@cocotb.test()
async def test_host_no_start_sequences(dut):
    """Various FDATA sequences without START so HOST FSM enters from IDLE."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_CTRL, 0x1)
    # Direct write byte (no start) - exercises HOST_WRITE_BYTE bit loop
    await tl.write_reg(ADDR_FDATA, 0xAB)
    for _ in range(800):
        await RisingEdge(dut.clk_i)
    # READB multi-byte
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_NAKOK | 0x05)
    for _ in range(2000):
        await RisingEdge(dut.clk_i)
    # READB with STOP -> HOST_READ_ACK -> HOST_STOP
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_STOP | FDATA_NAKOK | 0x02)
    for _ in range(3000):
        await RisingEdge(dut.clk_i)
    # READB with RCONT and STOP
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_RCONT | FDATA_NAKOK | 0x03)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_STOP | FDATA_NAKOK | 0x01)
    for _ in range(3000):
        await RisingEdge(dut.clk_i)
    # Multiple write bytes followed by STOP
    await tl.write_reg(ADDR_FDATA, 0x11)
    await tl.write_reg(ADDR_FDATA, 0x22)
    await tl.write_reg(ADDR_FDATA, FDATA_STOP | 0x33)
    for _ in range(2000):
        await RisingEdge(dut.clk_i)
    # write with sda forced low -> arb_lost in HOST_WRITE_BYTE
    await tl.write_reg(ADDR_FDATA, 0xFF)
    dut.sda_i.value = 0
    for _ in range(1000):
        await RisingEdge(dut.clk_i)
    dut.sda_i.value = 1
    for _ in range(3000):
        await RisingEdge(dut.clk_i)
    # Drive sda low while host idle to potentially make read work
    dut.sda_i.value = 0
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_NAKOK | 0x02)
    for _ in range(2000):
        await RisingEdge(dut.clk_i)
    dut.sda_i.value = 1
    for _ in range(8):
        await tl.read_reg(ADDR_RDATA)


@cocotb.test()
async def test_host_idle_readb_path(dut):
    """FDATA with READB but no START -> HOST_IDLE -> HOST_READ_BYTE."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_CTRL, 0x1)  # host enable
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_NAKOK | 0x02)
    for _ in range(500):
        await RisingEdge(dut.clk_i)


@cocotb.test()
async def test_host_timeout_long(dut):
    """Let host_timeout_cnt count to a large value to toggle all 20 bits."""
    tl = await setup(dut)
    await fast_timing(tl)
    # Big timeout value - all bits set
    await tl.write_reg(ADDR_HOST_TIMEOUT_CTRL, (1 << 20) | 0xFFFFF)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    await tl.write_reg(ADDR_CTRL, 0x2)
    # Drive scl low and let counter ramp - cocotb takes too long for 1M cycles
    # Pull scl_i low (no host activity needed since timeout counts when scl_in_q low)
    dut.scl_i.value = 0
    for _ in range(2200):
        await RisingEdge(dut.clk_i)
    dut.scl_i.value = 1
    await wait_clk(dut, 10)
    await tl.write_reg(ADDR_HOST_TIMEOUT_CTRL, 0)


@cocotb.test()
async def test_host_timeout(dut):
    """Enable host_timeout with small value, start a stretching read so it expires."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_HOST_TIMEOUT_CTRL, (1 << 20) | 30)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    await tl.write_reg(ADDR_CTRL, 0x7)
    # No TX preload -> target stretches -> timeout
    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x42 << 1) | 1)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_STOP | FDATA_NAKOK | 0x01)
    for _ in range(20000):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_INTR_STATE)
    await tl.read_reg(ADDR_HOST_TIMEOUT_CTRL)


@cocotb.test()
async def test_intr_test_each_bit(dut):
    """Trigger each interrupt source via INTR_TEST individually."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_ENABLE, 0xFFFF)
    for bit in range(16):
        await tl.write_reg(ADDR_INTR_TEST, 1 << bit)
        await wait_clk(dut, 3)
        await tl.read_reg(ADDR_INTR_STATE)
        # clear
        await tl.write_reg(ADDR_INTR_STATE, 1 << bit)
        await wait_clk(dut, 3)
    # Set then clear all together
    await tl.write_reg(ADDR_INTR_TEST, 0xFFFF)
    await tl.read_reg(ADDR_INTR_STATE)
    await tl.write_reg(ADDR_INTR_STATE, 0xFFFF)
    await tl.read_reg(ADDR_INTR_TEST)


@cocotb.test()
async def test_ctrl_combinations(dut):
    tl = await setup(dut)
    for v in range(8):
        await tl.write_reg(ADDR_CTRL, v)
        await wait_clk(dut, 5)
        await tl.read_reg(ADDR_CTRL)
    await tl.write_reg(ADDR_CTRL, 0)


@cocotb.test()
async def test_fifo_ctrl_resets(dut):
    """Hit each FIFO_CTRL reset bit individually and combined."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_CTRL, 0x0)
    # populate FMT, TX
    for i in range(4):
        await tl.write_reg(ADDR_FDATA, i)
        await tl.write_reg(ADDR_TXDATA, i)
    for bit in range(4):
        await tl.write_reg(ADDR_FIFO_CTRL, 1 << bit)
        await wait_clk(dut, 5)
    await tl.write_reg(ADDR_FIFO_CTRL, 0xF)
    await wait_clk(dut, 5)
    await tl.read_reg(ADDR_FIFO_CTRL)


async def i2c_idle(dut, n=8):
    dut.scl_i.value = 1
    dut.sda_i.value = 1
    await wait_clk(dut, n)


async def i2c_start(dut):
    dut.scl_i.value = 1
    dut.sda_i.value = 1
    await wait_clk(dut, 8)
    dut.sda_i.value = 0
    await wait_clk(dut, 8)
    dut.scl_i.value = 0
    await wait_clk(dut, 8)


async def i2c_stop(dut):
    dut.scl_i.value = 0
    dut.sda_i.value = 0
    await wait_clk(dut, 8)
    dut.scl_i.value = 1
    await wait_clk(dut, 8)
    dut.sda_i.value = 1
    await wait_clk(dut, 16)


async def i2c_drive_bit(dut, bit):
    dut.scl_i.value = 0
    dut.sda_i.value = 1 if bit else 0
    await wait_clk(dut, 8)
    dut.scl_i.value = 1
    await wait_clk(dut, 8)
    dut.scl_i.value = 0
    await wait_clk(dut, 8)


async def i2c_sample_bit(dut):
    dut.scl_i.value = 0
    dut.sda_i.value = 1
    await wait_clk(dut, 8)
    dut.scl_i.value = 1
    await wait_clk(dut, 8)
    dut.scl_i.value = 0
    await wait_clk(dut, 8)


async def i2c_drive_byte(dut, byte):
    for i in range(8):
        await i2c_drive_bit(dut, (byte >> (7 - i)) & 1)
    await i2c_sample_bit(dut)


@cocotb.test()
async def test_toggle_all_input_bits(dut):
    """Walk every bit of every input to maximize toggle coverage."""
    tl = await setup(dut)
    # Walk source_i (8 bits)
    for s in [0x00, 0xFF, 0x55, 0xAA, 0x01, 0x80, 0x02, 0x40,
              0x04, 0x20, 0x08, 0x10]:
        await tl.write_reg(ADDR_CTRL, 0x1, source=s)
        await tl.read_reg(ADDR_CTRL, source=s)
    # Toggle every bit of ctrl_reg
    for v in [0xFFFFFFFF, 0x00000000, 0xAAAAAAAA, 0x55555555,
              0xFFFF0000, 0x0000FFFF, 0xFF00FF00, 0x00FF00FF,
              0xF0F0F0F0, 0x0F0F0F0F]:
        await tl.write_reg(ADDR_CTRL, v)
        await tl.read_reg(ADDR_CTRL)
    await tl.write_reg(ADDR_CTRL, 0)
    # Walk data and address bits with various masks
    for v in [0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555,
              0x12345678, 0x87654321, 0xDEADBEEF, 0xCAFEBABE]:
        await tl.write_reg(ADDR_TIMING0, v)
        await tl.write_reg(ADDR_TIMING1, v)
        await tl.write_reg(ADDR_TIMING2, v)
        await tl.write_reg(ADDR_TIMING3, v)
        await tl.write_reg(ADDR_TIMING4, v)
        await tl.write_reg(ADDR_INTR_ENABLE, v & 0xFFFF)
        await tl.write_reg(ADDR_HOST_TIMEOUT_CTRL, v & 0x1FFFFF)
    # Walk addresses across all bits to toggle tl_a_address bits
    addrs = [0x00, 0x04, 0x08, 0x0C, 0x10, 0x14, 0x18, 0x1C,
             0x20, 0x24, 0x28, 0x2C, 0x30, 0x34, 0x38, 0x3C,
             0x40, 0x44, 0x48]
    for bit in range(32):
        addrs.append(1 << bit)
        addrs.append(((1 << bit) | 0x40) & 0xFFFFFFFF)
    addrs += [0xFFFFFFFC, 0xAAAAAAA8, 0x55555554]
    for a in addrs:
        try:
            await tl.read_reg(a & 0xFFFFFFFF)
        except Exception:
            pass
    # Same for writes (toggles wdata bits too)
    for v in [0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0x00000000]:
        for a in addrs[:24]:
            try:
                await tl.write_reg(a & 0xFFFFFFFF, v)
            except Exception:
                pass
    # Walk write masks
    for m in [0x0, 0x1, 0x2, 0x4, 0x8, 0x3, 0xC, 0x5, 0xA, 0xF]:
        await tl.write_reg(ADDR_CTRL, 0x7, mask=m)
    # Walk opcodes - read & write & non-zero size
    await tl.write_reg(ADDR_CTRL, 0x0)


@cocotb.test()
async def test_raw_toggle_inputs(dut):
    """Directly drive every bit of every input port high then low."""
    tl = await setup(dut)
    sigs = [
        (dut.tl_a_valid_i, 1),
        (dut.tl_a_opcode_i, 7),
        (dut.tl_a_address_i, 0xFFFFFFFF),
        (dut.tl_a_data_i, 0xFFFFFFFF),
        (dut.tl_a_mask_i, 0xF),
        (dut.tl_a_source_i, 0xFF),
        (dut.tl_a_size_i, 0x3),
        (dut.tl_d_ready_i, 1),
    ]
    # walk each bit individually
    for sig, mx in sigs:
        sig.value = mx
        await wait_clk(dut, 2)
        sig.value = 0
        await wait_clk(dut, 2)
        for b in range(mx.bit_length()):
            sig.value = 1 << b
            await wait_clk(dut, 1)
        sig.value = 0
    # Walking ones across address bits while valid=0
    for b in range(32):
        dut.tl_a_address_i.value = 1 << b
        dut.tl_a_data_i.value = 1 << b
        await wait_clk(dut, 1)
    # Now mass drive all to all-1s then all-0s
    for sig, mx in sigs:
        sig.value = mx
    await wait_clk(dut, 2)
    for sig, _ in sigs:
        sig.value = 0
    await wait_clk(dut, 2)


@cocotb.test()
async def test_drive_scl_sda_inputs(dut):
    """Toggle scl_i / sda_i across all states."""
    tl = await setup(dut)
    for scl in [0, 1]:
        for sda in [0, 1]:
            dut.scl_i.value = scl
            dut.sda_i.value = sda
            await wait_clk(dut, 4)
    dut.scl_i.value = 1
    dut.sda_i.value = 1


@cocotb.test()
async def test_sda_unstable_busactive(dut):
    """SDA toggles with SCL high after START -> sda_unstable_det / intr[8]."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_INTR_ENABLE, 0xFFFF)
    # Drive a START to set bus_active
    dut.scl_i.value = 1
    dut.sda_i.value = 1
    await wait_clk(dut, 8)
    dut.sda_i.value = 0
    await wait_clk(dut, 8)
    # Now bus_active = 1; SCL still high. Toggle SDA back high (no stop! must avoid).
    # Stop = sda 0->1 with scl high. Need not-start, not-stop edges. Toggle scl low first.
    dut.scl_i.value = 0
    await wait_clk(dut, 4)
    dut.scl_i.value = 1
    # Now scl high & stable, sda still 0. Toggle sda 0->1. That's a STOP, sets bus_active=0. Bad.
    # Need to do mid-clk-high glitch: pulse sda quickly then back, with scl_in_qq high
    dut.sda_i.value = 1
    await wait_clk(dut, 1)
    dut.sda_i.value = 0
    await wait_clk(dut, 4)
    dut.sda_i.value = 1
    await wait_clk(dut, 1)
    dut.sda_i.value = 0
    await wait_clk(dut, 8)
    await tl.read_reg(ADDR_INTR_STATE)
    # cleanup
    dut.scl_i.value = 0
    dut.sda_i.value = 0
    await wait_clk(dut, 8)
    dut.scl_i.value = 1
    await wait_clk(dut, 4)
    dut.sda_i.value = 1
    await wait_clk(dut, 16)


@cocotb.test()
async def test_tx_fifo_full(dut):
    """Push >64 TX entries to hit tx_fifo_full path."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_CTRL, 0x0)  # nothing draining
    for i in range(70):
        await tl.write_reg(ADDR_TXDATA, i & 0xff)
    await tl.read_reg(ADDR_FIFO_STATUS)
    await tl.read_reg(ADDR_STATUS)
    await tl.write_reg(ADDR_FIFO_CTRL, 0x4)  # tx rst
    await wait_clk(dut, 5)


@cocotb.test()
async def test_acq_fifo_full(dut):
    """Drive >32 byte target write without draining ACQ -> acq_fifo_full path."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    await tl.write_reg(ADDR_CTRL, 0x2)  # target only, no loopback

    await i2c_start(dut)
    # addr write
    await i2c_drive_byte(dut, (0x42 << 1) | 0)
    # 40 data bytes (FIFO is 32 deep + 1 addr entry)
    for i in range(70):
        await i2c_drive_byte(dut, i & 0xff)
    await i2c_stop(dut)
    await wait_clk(dut, 50)
    # drain
    for _ in range(40):
        await tl.read_reg(ADDR_ACQDATA)


@cocotb.test()
async def test_target_rstart_during_data(dut):
    """Repeated start in the middle of a target receive (TGT_DATA_RX/RX_ACK start_det)."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x55)
    await tl.write_reg(ADDR_CTRL, 0x2)

    await i2c_start(dut)
    await i2c_drive_byte(dut, (0x55 << 1) | 0)
    await i2c_drive_byte(dut, 0xAB)
    # Repeated start
    await i2c_start(dut)
    await i2c_drive_byte(dut, (0x55 << 1) | 0)
    await i2c_drive_byte(dut, 0xCD)
    await i2c_stop(dut)
    await wait_clk(dut, 50)
    for _ in range(8):
        await tl.read_reg(ADDR_ACQDATA)


@cocotb.test()
async def test_target_rstart_during_tx(dut):
    """Repeated start during target read (TGT_DATA_TX / TX_ACK start_det)."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x55)
    await tl.write_reg(ADDR_CTRL, 0x2)
    for v in [0x11, 0x22, 0x33, 0x44]:
        await tl.write_reg(ADDR_TXDATA, v)

    await i2c_start(dut)
    await i2c_drive_byte(dut, (0x55 << 1) | 1)  # read
    # read 1 byte then issue rstart mid-stream
    for _ in range(4):
        await i2c_drive_bit(dut, 1)  # release SDA, sample
    await i2c_start(dut)
    await i2c_drive_byte(dut, (0x55 << 1) | 1)
    for _ in range(8):
        await i2c_drive_bit(dut, 1)
    await i2c_stop(dut)
    await wait_clk(dut, 50)


@cocotb.test()
async def test_target_long_read_acq_stretch(dut):
    """Target write filling ACQ then write-stretch path (TGT_STRETCH !rw_bit)."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x33)
    await tl.write_reg(ADDR_CTRL, 0x2)

    await i2c_start(dut)
    await i2c_drive_byte(dut, (0x33 << 1) | 0)
    for i in range(35):
        await i2c_drive_byte(dut, 0x80 | (i & 0x7f))
    # don't stop yet - try to push more after stretching
    await wait_clk(dut, 200)
    # now drain
    for _ in range(8):
        await tl.read_reg(ADDR_ACQDATA)
    await wait_clk(dut, 200)
    await i2c_stop(dut)
    await wait_clk(dut, 50)
    for _ in range(40):
        await tl.read_reg(ADDR_ACQDATA)


@cocotb.test()
async def test_loopback_repeated_start(dut):
    """Host write -> repeated start -> read in loopback."""
    tl = await setup(dut)
    await fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x21)
    await tl.write_reg(ADDR_CTRL, 0x7)
    for v in [0xAA, 0xBB]:
        await tl.write_reg(ADDR_TXDATA, v)
    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x21 << 1))
    await tl.write_reg(ADDR_FDATA, 0x99)
    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x21 << 1) | 1)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_STOP | FDATA_NAKOK | 0x02)
    for _ in range(30000):
        await RisingEdge(dut.clk_i)
    for _ in range(8):
        await tl.read_reg(ADDR_RDATA)
        await tl.read_reg(ADDR_ACQDATA)
