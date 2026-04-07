"""Protocol-level tests for rampart_i2c.

Drives sda_i/scl_i directly to simulate an external I2C master/slave
so that the target FSM (tgt_state) and host FSM (host_state) traverse
through their states. Boosts coverage on the i2c bit-engine logic.
"""

import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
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

# Number of clock-cycles per "I2C bit half-period". Big enough to clear
# the 2-stage synchronizer + edge detect.
BIT_T = 8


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


async def setup_fast_timing(tl):
    await tl.write_reg(ADDR_TIMING0, (5 << 16) | 4)
    await tl.write_reg(ADDR_TIMING1, (1 << 16) | 1)
    await tl.write_reg(ADDR_TIMING2, (2 << 16) | 2)
    await tl.write_reg(ADDR_TIMING3, (1 << 16) | 1)
    await tl.write_reg(ADDR_TIMING4, (2 << 16) | 2)


# ----- low-level I2C bit-banging helpers -----

async def i2c_idle(dut, n=BIT_T):
    dut.scl_i.value = 1
    dut.sda_i.value = 1
    await wait_clk(dut, n)


async def i2c_start(dut):
    """SDA high->low while SCL high."""
    dut.scl_i.value = 1
    dut.sda_i.value = 1
    await wait_clk(dut, BIT_T)
    dut.sda_i.value = 0
    await wait_clk(dut, BIT_T)
    dut.scl_i.value = 0
    await wait_clk(dut, BIT_T)


async def i2c_stop(dut):
    """SDA low->high while SCL high."""
    dut.scl_i.value = 0
    dut.sda_i.value = 0
    await wait_clk(dut, BIT_T)
    dut.scl_i.value = 1
    await wait_clk(dut, BIT_T)
    dut.sda_i.value = 1
    await wait_clk(dut, BIT_T * 2)


async def i2c_drive_bit(dut, bit):
    # SCL low: change SDA
    dut.scl_i.value = 0
    dut.sda_i.value = 1 if bit else 0
    await wait_clk(dut, BIT_T)
    # SCL high
    dut.scl_i.value = 1
    await wait_clk(dut, BIT_T)
    # back low
    dut.scl_i.value = 0
    await wait_clk(dut, BIT_T)


async def i2c_sample_bit(dut):
    """Release SDA, pulse SCL, sample sda_o_oe."""
    dut.scl_i.value = 0
    dut.sda_i.value = 1   # release
    await wait_clk(dut, BIT_T)
    dut.scl_i.value = 1
    await wait_clk(dut, BIT_T // 2)
    bit = 0 if int(dut.sda_oe_o.value) else 1
    await wait_clk(dut, BIT_T // 2)
    dut.scl_i.value = 0
    await wait_clk(dut, BIT_T)
    return bit


async def i2c_drive_byte(dut, byte):
    for i in range(8):
        await i2c_drive_bit(dut, (byte >> (7 - i)) & 1)
    # ack bit -- release SDA, master clocks, target may pull low
    return await i2c_sample_bit(dut)


async def i2c_drive_addr(dut, addr, rw):
    byte = ((addr & 0x7f) << 1) | (rw & 1)
    return await i2c_drive_byte(dut, byte)


async def i2c_read_byte(dut, ack):
    """Master reads 8 bits from target, then drives ack bit."""
    val = 0
    for _ in range(8):
        dut.scl_i.value = 0
        dut.sda_i.value = 1
        await wait_clk(dut, BIT_T)
        dut.scl_i.value = 1
        await wait_clk(dut, BIT_T // 2)
        bit = 0 if int(dut.sda_oe_o.value) else 1
        val = (val << 1) | bit
        await wait_clk(dut, BIT_T // 2)
        dut.scl_i.value = 0
        await wait_clk(dut, BIT_T)
    # ack bit driven by master
    await i2c_drive_bit(dut, 0 if ack else 1)
    return val


# ----- target tests -----

@cocotb.test()
async def test_target_addressed_write(dut):
    tl = await setup(dut)
    await setup_fast_timing(tl)
    # target_address = 0x42, mask = 0x7f
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    # enable target
    await tl.write_reg(ADDR_CTRL, 0x2)

    await i2c_start(dut)
    await i2c_drive_addr(dut, 0x42, 0)   # write
    await i2c_drive_byte(dut, 0xA5)
    await i2c_drive_byte(dut, 0x5A)
    await i2c_stop(dut)
    await wait_clk(dut, 50)

    # read ACQDATA - should have address + 2 data + stop entries
    for _ in range(4):
        await tl.read_reg(ADDR_ACQDATA)


@cocotb.test()
async def test_target_addressed_read(dut):
    tl = await setup(dut)
    await setup_fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x33)
    # preload TX data
    await tl.write_reg(ADDR_TXDATA, 0xC3)
    await tl.write_reg(ADDR_TXDATA, 0x3C)
    await tl.write_reg(ADDR_CTRL, 0x2)

    await i2c_start(dut)
    await i2c_drive_addr(dut, 0x33, 1)   # read
    await i2c_read_byte(dut, ack=True)
    await i2c_read_byte(dut, ack=False)
    await i2c_stop(dut)
    await wait_clk(dut, 50)


@cocotb.test()
async def test_target_no_match(dut):
    tl = await setup(dut)
    await setup_fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    await tl.write_reg(ADDR_CTRL, 0x2)

    await i2c_start(dut)
    await i2c_drive_addr(dut, 0x11, 0)   # mismatch
    await i2c_stop(dut)
    await wait_clk(dut, 50)


@cocotb.test()
async def test_target_stretch_no_tx(dut):
    """Target read with empty TX FIFO -> TGT_STRETCH state."""
    tl = await setup(dut)
    await setup_fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x44)
    await tl.write_reg(ADDR_CTRL, 0x2)

    await i2c_start(dut)
    await i2c_drive_addr(dut, 0x44, 1)   # read, no TX data
    # let target stretch a bit
    await wait_clk(dut, 80)
    # now write some TX data
    await tl.write_reg(ADDR_TXDATA, 0xAB)
    await wait_clk(dut, 80)
    await i2c_stop(dut)
    await wait_clk(dut, 50)


@cocotb.test()
async def test_target_repeated_start(dut):
    tl = await setup(dut)
    await setup_fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x55)
    await tl.write_reg(ADDR_CTRL, 0x2)

    await i2c_start(dut)
    await i2c_drive_addr(dut, 0x55, 0)
    await i2c_drive_byte(dut, 0x12)
    # repeated start without stop
    await i2c_start(dut)
    await i2c_drive_addr(dut, 0x55, 0)
    await i2c_drive_byte(dut, 0x34)
    await i2c_stop(dut)
    await wait_clk(dut, 50)


# ----- host tests -----

@cocotb.test()
async def test_host_full_transaction(dut):
    tl = await setup(dut)
    await setup_fast_timing(tl)
    await tl.write_reg(ADDR_CTRL, 0x1)   # host enable

    # Start + addr write
    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x42 << 1))
    # data byte
    await tl.write_reg(ADDR_FDATA, 0xAB)
    # stop
    await tl.write_reg(ADDR_FDATA, FDATA_STOP | 0xCD)

    # External target ACKs by pulling SDA low whenever host releases
    # Easiest: leave sda_i = 1 (NAK) and use NAKOK; instead just let the host run
    # We can't easily ACK without a target model. Just let host run with NAK -> goes to STOP.
    for _ in range(2000):
        await RisingEdge(dut.clk_i)

    await tl.read_reg(ADDR_FIFO_STATUS)
    await tl.read_reg(ADDR_STATUS)


@cocotb.test()
async def test_host_with_loopback(dut):
    """Use loopback so host's own outputs feed back -> target acks itself."""
    tl = await setup(dut)
    await setup_fast_timing(tl)
    # both host + target + loopback enabled
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    await tl.write_reg(ADDR_CTRL, 0x7)   # host=1, target=1, loopback=1

    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x42 << 1))
    await tl.write_reg(ADDR_FDATA, 0x11)
    await tl.write_reg(ADDR_FDATA, FDATA_STOP | 0x22)

    for _ in range(4000):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_STATUS)


@cocotb.test()
async def test_host_read(dut):
    tl = await setup(dut)
    await setup_fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    await tl.write_reg(ADDR_CTRL, 0x7)   # loopback

    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x42 << 1) | 1)  # read addr
    # request 2 byte read with stop
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_STOP | FDATA_NAKOK | 0x02)

    # preload TX so target has data
    await tl.write_reg(ADDR_TXDATA, 0xDE)
    await tl.write_reg(ADDR_TXDATA, 0xAD)

    for _ in range(6000):
        await RisingEdge(dut.clk_i)


@cocotb.test()
async def test_host_arbitration_loss(dut):
    tl = await setup(dut)
    await setup_fast_timing(tl)
    await tl.write_reg(ADDR_CTRL, 0x1)
    await tl.write_reg(ADDR_FDATA, FDATA_START | 0xFF)   # all-ones byte
    await tl.write_reg(ADDR_FDATA, FDATA_STOP | FDATA_NAKOK | 0xAA)

    # while host is sending '1's externally pull SDA low -> arbitration loss
    for i in range(2000):
        if 100 < i < 1500:
            dut.sda_i.value = 0
        await RisingEdge(dut.clk_i)
    dut.sda_i.value = 1
    await wait_clk(dut, 50)


@cocotb.test()
async def test_clock_stretching(dut):
    tl = await setup(dut)
    await setup_fast_timing(tl)
    # host timeout enabled with small value
    await tl.write_reg(ADDR_HOST_TIMEOUT_CTRL, (1 << 20) | 50)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    await tl.write_reg(ADDR_CTRL, 0x7)   # loopback so target stretches host

    await tl.write_reg(ADDR_FDATA, FDATA_START | (0x42 << 1) | 1)
    await tl.write_reg(ADDR_FDATA, FDATA_READB | FDATA_STOP | FDATA_NAKOK | 0x01)

    # No TX data -> target stretches forever -> host timeout fires
    for _ in range(3000):
        await RisingEdge(dut.clk_i)
    await tl.read_reg(ADDR_INTR_STATE)


@cocotb.test()
async def test_sda_unstable(dut):
    """Toggle SDA mid-bit while bus active -> unstable detect."""
    tl = await setup(dut)
    await setup_fast_timing(tl)
    await tl.write_reg(ADDR_TARGET_ID, (0x7f << 7) | 0x42)
    await tl.write_reg(ADDR_CTRL, 0x2)

    await i2c_start(dut)
    # toggle sda while scl high
    dut.scl_i.value = 1
    dut.sda_i.value = 0
    await wait_clk(dut, BIT_T)
    dut.sda_i.value = 1
    await wait_clk(dut, BIT_T)
    dut.sda_i.value = 0
    await wait_clk(dut, BIT_T)
    await i2c_stop(dut)
    await wait_clk(dut, 50)
