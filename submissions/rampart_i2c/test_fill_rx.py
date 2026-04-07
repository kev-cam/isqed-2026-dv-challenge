"""Try to fill the RX FIFO past full."""
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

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
async def test_rx_fifo_overflow(dut):
    """Issue many host reads to fill 64-deep RX FIFO."""
    tl = await setup(dut)
    # Setup timing
    for addr in [0x1C, 0x20, 0x24, 0x28, 0x2C]:
        await tl.write_reg(addr, 0x00050005)
    # Target address match for loopback
    await tl.write_reg(0x30, 0x00FF0050)
    # Enable host + target + loopback
    await tl.write_reg(0x00, 0x07)
    # Issue 70 read commands — should overflow 64-deep RX FIFO
    for i in range(70):
        await tl.write_reg(0x0C, 0x000001A1)  # START + addr 0x50 read
        await tl.write_reg(0x0C, 0x00000401)  # READ 1 byte + STOP
    # Wait
    for _ in range(50000):
        await RisingEdge(dut.clk_i)
    # Read STATUS
    await tl.read_reg(0x04)
    await tl.read_reg(0x14)  # FIFO_STATUS
