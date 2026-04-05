"""Auto-generated CSR tests for citadel_spi from citadel_spi_csr.hjson"""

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
    dut.spi_miso_i.value = 0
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
    await tl.write_reg(0x00, 0x00000003)
    val = await tl.read_reg(0x00)
    assert (val & 0x00000003) == 0x00000003, \
        f"CTRL RW write 1s: got {val:#010x} & 0x00000003"
    # Write all-zeros to RW bits
    await tl.write_reg(0x00, 0x00000000)
    val = await tl.read_reg(0x00)
    assert (val & 0x00000003) == 0, \
        f"CTRL RW write 0s: got {val:#010x}"
    dut._log.info("CTRL RW test OK")

@cocotb.test()
async def test_csr_status_reset(dut):
    """Verify STATUS reset value is 0x00008209."""
    tl = await setup(dut)
    val = await tl.read_reg(0x04)
    assert val == 0x00008209, \
        f"STATUS reset: got {val:#010x}, expected 0x00008209"
    dut._log.info("STATUS reset value OK")

@cocotb.test()
async def test_csr_configopts_reset(dut):
    """Verify CONFIGOPTS reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x08)
    assert val == 0x00000000, \
        f"CONFIGOPTS reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("CONFIGOPTS reset value OK")

@cocotb.test()
async def test_csr_configopts_rw(dut):
    """Write/read-back CONFIGOPTS RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x08, 0x3FFFFFFF)
    val = await tl.read_reg(0x08)
    assert (val & 0x3FFFFFFF) == 0x3FFFFFFF, \
        f"CONFIGOPTS RW write 1s: got {val:#010x} & 0x3FFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x08, 0x00000000)
    val = await tl.read_reg(0x08)
    assert (val & 0x3FFFFFFF) == 0, \
        f"CONFIGOPTS RW write 0s: got {val:#010x}"
    dut._log.info("CONFIGOPTS RW test OK")

@cocotb.test()
async def test_csr_csid_reset(dut):
    """Verify CSID reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x0C)
    assert val == 0x00000000, \
        f"CSID reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("CSID reset value OK")

@cocotb.test()
async def test_csr_csid_rw(dut):
    """Write/read-back CSID RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x0C, 0x00000003)
    val = await tl.read_reg(0x0C)
    assert (val & 0x00000003) == 0x00000003, \
        f"CSID RW write 1s: got {val:#010x} & 0x00000003"
    # Write all-zeros to RW bits
    await tl.write_reg(0x0C, 0x00000000)
    val = await tl.read_reg(0x0C)
    assert (val & 0x00000003) == 0, \
        f"CSID RW write 0s: got {val:#010x}"
    dut._log.info("CSID RW test OK")

@cocotb.test()
async def test_csr_command_reset(dut):
    """Verify COMMAND reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x10)
    assert val == 0x00000000, \
        f"COMMAND reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("COMMAND reset value OK")

@cocotb.test()
async def test_csr_txdata_reset(dut):
    """Verify TXDATA reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x14)
    assert val == 0x00000000, \
        f"TXDATA reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("TXDATA reset value OK")

@cocotb.test()
async def test_csr_rxdata_reset(dut):
    """Verify RXDATA reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x18)
    assert val == 0x00000000, \
        f"RXDATA reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("RXDATA reset value OK")

@cocotb.test()
async def test_csr_error_enable_reset(dut):
    """Verify ERROR_ENABLE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x1C)
    assert val == 0x00000000, \
        f"ERROR_ENABLE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("ERROR_ENABLE reset value OK")

@cocotb.test()
async def test_csr_error_enable_rw(dut):
    """Write/read-back ERROR_ENABLE RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x1C, 0x00000007)
    val = await tl.read_reg(0x1C)
    assert (val & 0x00000007) == 0x00000007, \
        f"ERROR_ENABLE RW write 1s: got {val:#010x} & 0x00000007"
    # Write all-zeros to RW bits
    await tl.write_reg(0x1C, 0x00000000)
    val = await tl.read_reg(0x1C)
    assert (val & 0x00000007) == 0, \
        f"ERROR_ENABLE RW write 0s: got {val:#010x}"
    dut._log.info("ERROR_ENABLE RW test OK")

@cocotb.test()
async def test_csr_error_status_reset(dut):
    """Verify ERROR_STATUS reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x20)
    assert val == 0x00000000, \
        f"ERROR_STATUS reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("ERROR_STATUS reset value OK")

@cocotb.test()
async def test_csr_error_status_w1c(dut):
    """Test W1C behavior on ERROR_STATUS."""
    tl = await setup(dut)
    # Write 1s to W1C bits to clear any set bits
    await tl.write_reg(0x20, 0x00000007)
    val = await tl.read_reg(0x20)
    assert (val & 0x00000007) == 0, \
        f"ERROR_STATUS W1C: bits not cleared, got {val:#010x}"
    dut._log.info("ERROR_STATUS W1C test OK")

@cocotb.test()
async def test_csr_intr_state_reset(dut):
    """Verify INTR_STATE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x24)
    assert val == 0x00000000, \
        f"INTR_STATE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_STATE reset value OK")

@cocotb.test()
async def test_csr_intr_state_w1c(dut):
    """Test W1C behavior on INTR_STATE."""
    tl = await setup(dut)
    # Write 1s to W1C bits to clear any set bits
    await tl.write_reg(0x24, 0x0000000F)
    val = await tl.read_reg(0x24)
    assert (val & 0x0000000F) == 0, \
        f"INTR_STATE W1C: bits not cleared, got {val:#010x}"
    dut._log.info("INTR_STATE W1C test OK")

@cocotb.test()
async def test_csr_intr_enable_reset(dut):
    """Verify INTR_ENABLE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x28)
    assert val == 0x00000000, \
        f"INTR_ENABLE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_ENABLE reset value OK")

@cocotb.test()
async def test_csr_intr_enable_rw(dut):
    """Write/read-back INTR_ENABLE RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x28, 0x0000000F)
    val = await tl.read_reg(0x28)
    assert (val & 0x0000000F) == 0x0000000F, \
        f"INTR_ENABLE RW write 1s: got {val:#010x} & 0x0000000F"
    # Write all-zeros to RW bits
    await tl.write_reg(0x28, 0x00000000)
    val = await tl.read_reg(0x28)
    assert (val & 0x0000000F) == 0, \
        f"INTR_ENABLE RW write 0s: got {val:#010x}"
    dut._log.info("INTR_ENABLE RW test OK")

@cocotb.test()
async def test_csr_intr_test_reset(dut):
    """Verify INTR_TEST reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x2C)
    assert val == 0x00000000, \
        f"INTR_TEST reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_TEST reset value OK")

