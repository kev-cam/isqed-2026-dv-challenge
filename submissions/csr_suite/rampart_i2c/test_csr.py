"""Auto-generated CSR tests for rampart_i2c from rampart_i2c_csr.hjson"""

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
    dut.sda_i.value = 1
    dut.scl_i.value = 1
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
    await tl.write_reg(0x00, 0x00000007)
    val = await tl.read_reg(0x00)
    assert (val & 0x00000007) == 0x00000007, \
        f"CTRL RW write 1s: got {val:#010x} & 0x00000007"
    # Write all-zeros to RW bits
    await tl.write_reg(0x00, 0x00000000)
    val = await tl.read_reg(0x00)
    assert (val & 0x00000007) == 0, \
        f"CTRL RW write 0s: got {val:#010x}"
    dut._log.info("CTRL RW test OK")

@cocotb.test()
async def test_csr_status_reset(dut):
    """Verify STATUS reset value is 0x000000EA."""
    tl = await setup(dut)
    val = await tl.read_reg(0x04)
    assert val == 0x000000EA, \
        f"STATUS reset: got {val:#010x}, expected 0x000000EA"
    dut._log.info("STATUS reset value OK")

@cocotb.test()
async def test_csr_rdata_reset(dut):
    """Verify RDATA reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x08)
    assert val == 0x00000000, \
        f"RDATA reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("RDATA reset value OK")

@cocotb.test()
async def test_csr_fdata_reset(dut):
    """Verify FDATA reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x0C)
    assert val == 0x00000000, \
        f"FDATA reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("FDATA reset value OK")

@cocotb.test()
async def test_csr_fifo_ctrl_reset(dut):
    """Verify FIFO_CTRL reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x10)
    assert val == 0x00000000, \
        f"FIFO_CTRL reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("FIFO_CTRL reset value OK")

@cocotb.test()
async def test_csr_fifo_status_reset(dut):
    """Verify FIFO_STATUS reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x14)
    assert val == 0x00000000, \
        f"FIFO_STATUS reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("FIFO_STATUS reset value OK")

@cocotb.test()
async def test_csr_ovrd_reset(dut):
    """Verify OVRD reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x18)
    assert val == 0x00000000, \
        f"OVRD reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("OVRD reset value OK")

@cocotb.test()
async def test_csr_ovrd_rw(dut):
    """Write/read-back OVRD RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x18, 0x00000007)
    val = await tl.read_reg(0x18)
    assert (val & 0x00000007) == 0x00000007, \
        f"OVRD RW write 1s: got {val:#010x} & 0x00000007"
    # Write all-zeros to RW bits
    await tl.write_reg(0x18, 0x00000000)
    val = await tl.read_reg(0x18)
    assert (val & 0x00000007) == 0, \
        f"OVRD RW write 0s: got {val:#010x}"
    dut._log.info("OVRD RW test OK")

@cocotb.test()
async def test_csr_timing0_reset(dut):
    """Verify TIMING0 reset value is 0x00F000F0."""
    tl = await setup(dut)
    val = await tl.read_reg(0x1C)
    assert val == 0x00F000F0, \
        f"TIMING0 reset: got {val:#010x}, expected 0x00F000F0"
    dut._log.info("TIMING0 reset value OK")

@cocotb.test()
async def test_csr_timing0_rw(dut):
    """Write/read-back TIMING0 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x1C, 0xFFFFFFFF)
    val = await tl.read_reg(0x1C)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"TIMING0 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x1C, 0x00000000)
    val = await tl.read_reg(0x1C)
    assert (val & 0xFFFFFFFF) == 0, \
        f"TIMING0 RW write 0s: got {val:#010x}"
    dut._log.info("TIMING0 RW test OK")

@cocotb.test()
async def test_csr_timing1_reset(dut):
    """Verify TIMING1 reset value is 0x00080008."""
    tl = await setup(dut)
    val = await tl.read_reg(0x20)
    assert val == 0x00080008, \
        f"TIMING1 reset: got {val:#010x}, expected 0x00080008"
    dut._log.info("TIMING1 reset value OK")

@cocotb.test()
async def test_csr_timing1_rw(dut):
    """Write/read-back TIMING1 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x20, 0xFFFFFFFF)
    val = await tl.read_reg(0x20)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"TIMING1 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x20, 0x00000000)
    val = await tl.read_reg(0x20)
    assert (val & 0xFFFFFFFF) == 0, \
        f"TIMING1 RW write 0s: got {val:#010x}"
    dut._log.info("TIMING1 RW test OK")

@cocotb.test()
async def test_csr_timing2_reset(dut):
    """Verify TIMING2 reset value is 0x00180018."""
    tl = await setup(dut)
    val = await tl.read_reg(0x24)
    assert val == 0x00180018, \
        f"TIMING2 reset: got {val:#010x}, expected 0x00180018"
    dut._log.info("TIMING2 reset value OK")

@cocotb.test()
async def test_csr_timing2_rw(dut):
    """Write/read-back TIMING2 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x24, 0xFFFFFFFF)
    val = await tl.read_reg(0x24)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"TIMING2 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x24, 0x00000000)
    val = await tl.read_reg(0x24)
    assert (val & 0xFFFFFFFF) == 0, \
        f"TIMING2 RW write 0s: got {val:#010x}"
    dut._log.info("TIMING2 RW test OK")

@cocotb.test()
async def test_csr_timing3_reset(dut):
    """Verify TIMING3 reset value is 0x00060006."""
    tl = await setup(dut)
    val = await tl.read_reg(0x28)
    assert val == 0x00060006, \
        f"TIMING3 reset: got {val:#010x}, expected 0x00060006"
    dut._log.info("TIMING3 reset value OK")

@cocotb.test()
async def test_csr_timing3_rw(dut):
    """Write/read-back TIMING3 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x28, 0xFFFFFFFF)
    val = await tl.read_reg(0x28)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"TIMING3 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x28, 0x00000000)
    val = await tl.read_reg(0x28)
    assert (val & 0xFFFFFFFF) == 0, \
        f"TIMING3 RW write 0s: got {val:#010x}"
    dut._log.info("TIMING3 RW test OK")

@cocotb.test()
async def test_csr_timing4_reset(dut):
    """Verify TIMING4 reset value is 0x00180018."""
    tl = await setup(dut)
    val = await tl.read_reg(0x2C)
    assert val == 0x00180018, \
        f"TIMING4 reset: got {val:#010x}, expected 0x00180018"
    dut._log.info("TIMING4 reset value OK")

@cocotb.test()
async def test_csr_timing4_rw(dut):
    """Write/read-back TIMING4 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x2C, 0xFFFFFFFF)
    val = await tl.read_reg(0x2C)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"TIMING4 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x2C, 0x00000000)
    val = await tl.read_reg(0x2C)
    assert (val & 0xFFFFFFFF) == 0, \
        f"TIMING4 RW write 0s: got {val:#010x}"
    dut._log.info("TIMING4 RW test OK")

@cocotb.test()
async def test_csr_target_id_reset(dut):
    """Verify TARGET_ID reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x30)
    assert val == 0x00000000, \
        f"TARGET_ID reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("TARGET_ID reset value OK")

@cocotb.test()
async def test_csr_target_id_rw(dut):
    """Write/read-back TARGET_ID RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x30, 0x00003FFF)
    val = await tl.read_reg(0x30)
    assert (val & 0x00003FFF) == 0x00003FFF, \
        f"TARGET_ID RW write 1s: got {val:#010x} & 0x00003FFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x30, 0x00000000)
    val = await tl.read_reg(0x30)
    assert (val & 0x00003FFF) == 0, \
        f"TARGET_ID RW write 0s: got {val:#010x}"
    dut._log.info("TARGET_ID RW test OK")

@cocotb.test()
async def test_csr_acqdata_reset(dut):
    """Verify ACQDATA reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x34)
    assert val == 0x00000000, \
        f"ACQDATA reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("ACQDATA reset value OK")

@cocotb.test()
async def test_csr_txdata_reset(dut):
    """Verify TXDATA reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x38)
    assert val == 0x00000000, \
        f"TXDATA reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("TXDATA reset value OK")

@cocotb.test()
async def test_csr_host_timeout_ctrl_reset(dut):
    """Verify HOST_TIMEOUT_CTRL reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x3C)
    assert val == 0x00000000, \
        f"HOST_TIMEOUT_CTRL reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("HOST_TIMEOUT_CTRL reset value OK")

@cocotb.test()
async def test_csr_host_timeout_ctrl_rw(dut):
    """Write/read-back HOST_TIMEOUT_CTRL RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x3C, 0xFFFFFFFF)
    val = await tl.read_reg(0x3C)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"HOST_TIMEOUT_CTRL RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x3C, 0x00000000)
    val = await tl.read_reg(0x3C)
    assert (val & 0xFFFFFFFF) == 0, \
        f"HOST_TIMEOUT_CTRL RW write 0s: got {val:#010x}"
    dut._log.info("HOST_TIMEOUT_CTRL RW test OK")

@cocotb.test()
async def test_csr_intr_state_reset(dut):
    """Verify INTR_STATE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x40)
    assert val == 0x00000000, \
        f"INTR_STATE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_STATE reset value OK")

@cocotb.test()
async def test_csr_intr_state_w1c(dut):
    """Test W1C behavior on INTR_STATE."""
    tl = await setup(dut)
    # Write 1s to W1C bits to clear any set bits
    await tl.write_reg(0x40, 0x0000FFFF)
    val = await tl.read_reg(0x40)
    assert (val & 0x0000FFFF) == 0, \
        f"INTR_STATE W1C: bits not cleared, got {val:#010x}"
    dut._log.info("INTR_STATE W1C test OK")

@cocotb.test()
async def test_csr_intr_enable_reset(dut):
    """Verify INTR_ENABLE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x44)
    assert val == 0x00000000, \
        f"INTR_ENABLE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_ENABLE reset value OK")

@cocotb.test()
async def test_csr_intr_enable_rw(dut):
    """Write/read-back INTR_ENABLE RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x44, 0x0000FFFF)
    val = await tl.read_reg(0x44)
    assert (val & 0x0000FFFF) == 0x0000FFFF, \
        f"INTR_ENABLE RW write 1s: got {val:#010x} & 0x0000FFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x44, 0x00000000)
    val = await tl.read_reg(0x44)
    assert (val & 0x0000FFFF) == 0, \
        f"INTR_ENABLE RW write 0s: got {val:#010x}"
    dut._log.info("INTR_ENABLE RW test OK")

@cocotb.test()
async def test_csr_intr_test_reset(dut):
    """Verify INTR_TEST reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x48)
    assert val == 0x00000000, \
        f"INTR_TEST reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_TEST reset value OK")

