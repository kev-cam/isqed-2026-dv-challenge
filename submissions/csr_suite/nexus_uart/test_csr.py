"""Auto-generated CSR tests for nexus_uart from nexus_uart_csr.hjson"""

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "../../../skeleton_envs"))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver


async def setup(dut):
    cocotb.start_soon(Clock(dut.clk_i, 10, units="ns").start())
    # Initialize all TL-UL inputs
    dut.tl_a_valid_i.value = 0
    dut.tl_a_opcode_i.value = 0
    dut.tl_a_address_i.value = 0
    dut.tl_a_data_i.value = 0
    dut.tl_a_mask_i.value = 0
    dut.tl_a_source_i.value = 0
    dut.tl_a_size_i.value = 0
    dut.tl_d_ready_i.value = 0
    dut.uart_rx_i.value = 1
    tl = TlUlDriver(dut)
    await tl.reset()
    return tl

@cocotb.test()
async def test_csr_ctrl_reset(dut):
    """Verify CTRL reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x00)
    assert val == 0x00000000, \
        f"CTRL reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("CTRL reset value OK")

@cocotb.test()
async def test_csr_ctrl_rw(dut):
    """Write/read-back CTRL RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x00, 0x003FFFFF)
    val = await tl.read_reg(0x00)
    assert (val & 0x003FFFFF) == 0x003FFFFF, \
        f"CTRL RW write 1s: got {val:#010x} & 0x003FFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x00, 0x00000000)
    val = await tl.read_reg(0x00)
    assert (val & 0x003FFFFF) == 0, \
        f"CTRL RW write 0s: got {val:#010x}"
    dut._log.info("CTRL RW test OK")

@cocotb.test()
async def test_csr_status_reset(dut):
    """Verify STATUS reset value is 0x00000005."""
    tl = await setup(dut)
    val = await tl.read_reg(0x04)
    assert val == 0x00000005, \
        f"STATUS reset: got {val:#010x}, expected 0x00000005"
    dut._log.info("STATUS reset value OK")

@cocotb.test()
async def test_csr_txdata_reset(dut):
    """Verify TXDATA reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x08)
    assert val == 0x00000000, \
        f"TXDATA reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("TXDATA reset value OK")

@cocotb.test()
async def test_csr_fifo_ctrl_reset(dut):
    """Verify FIFO_CTRL reset value is 0x00000021."""
    tl = await setup(dut)
    val = await tl.read_reg(0x10)
    assert val == 0x00000021, \
        f"FIFO_CTRL reset: got {val:#010x}, expected 0x00000021"
    dut._log.info("FIFO_CTRL reset value OK")

@cocotb.test()
async def test_csr_fifo_ctrl_rw(dut):
    """Write/read-back FIFO_CTRL RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x10, 0x000003FF)
    val = await tl.read_reg(0x10)
    assert (val & 0x000003FF) == 0x000003FF, \
        f"FIFO_CTRL RW write 1s: got {val:#010x} & 0x000003FF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x10, 0x00000000)
    val = await tl.read_reg(0x10)
    assert (val & 0x000003FF) == 0, \
        f"FIFO_CTRL RW write 0s: got {val:#010x}"
    dut._log.info("FIFO_CTRL RW test OK")

@cocotb.test()
async def test_csr_intr_state_reset(dut):
    """Verify INTR_STATE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x14)
    assert val == 0x00000000, \
        f"INTR_STATE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_STATE reset value OK")

@cocotb.test()
async def test_csr_intr_state_w1c(dut):
    """Test W1C behavior on INTR_STATE."""
    tl = await setup(dut)
    # Write 1s to W1C bits to clear any set bits
    await tl.write_reg(0x14, 0x0000007F)
    val = await tl.read_reg(0x14)
    assert (val & 0x0000007F) == 0, \
        f"INTR_STATE W1C: bits not cleared, got {val:#010x}"
    dut._log.info("INTR_STATE W1C test OK")

@cocotb.test()
async def test_csr_intr_enable_reset(dut):
    """Verify INTR_ENABLE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x18)
    assert val == 0x00000000, \
        f"INTR_ENABLE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_ENABLE reset value OK")

@cocotb.test()
async def test_csr_intr_enable_rw(dut):
    """Write/read-back INTR_ENABLE RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x18, 0x0000007F)
    val = await tl.read_reg(0x18)
    assert (val & 0x0000007F) == 0x0000007F, \
        f"INTR_ENABLE RW write 1s: got {val:#010x} & 0x0000007F"
    # Write all-zeros to RW bits
    await tl.write_reg(0x18, 0x00000000)
    val = await tl.read_reg(0x18)
    assert (val & 0x0000007F) == 0, \
        f"INTR_ENABLE RW write 0s: got {val:#010x}"
    dut._log.info("INTR_ENABLE RW test OK")

@cocotb.test()
async def test_csr_intr_test_reset(dut):
    """Verify INTR_TEST reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x1C)
    assert val == 0x00000000, \
        f"INTR_TEST reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_TEST reset value OK")

