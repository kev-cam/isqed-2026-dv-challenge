"""Auto-generated CSR tests for bastion_gpio from bastion_gpio_csr.hjson"""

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
    dut.gpio_i.value = 0
    tl = TlUlDriver(dut)
    await tl.reset()
    return tl

@cocotb.test()
async def test_csr_data_in_reset(dut):
    """Verify DATA_IN reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x00)
    assert val == 0x00000000, \
        f"DATA_IN reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DATA_IN reset value OK")

@cocotb.test()
async def test_csr_data_out_reset(dut):
    """Verify DATA_OUT reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x04)
    assert val == 0x00000000, \
        f"DATA_OUT reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DATA_OUT reset value OK")

@cocotb.test()
async def test_csr_data_out_rw(dut):
    """Write/read-back DATA_OUT RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x04, 0xFFFFFFFF)
    val = await tl.read_reg(0x04)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"DATA_OUT RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x04, 0x00000000)
    val = await tl.read_reg(0x04)
    assert (val & 0xFFFFFFFF) == 0, \
        f"DATA_OUT RW write 0s: got {val:#010x}"
    dut._log.info("DATA_OUT RW test OK")

@cocotb.test()
async def test_csr_dir_reset(dut):
    """Verify DIR reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x08)
    assert val == 0x00000000, \
        f"DIR reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIR reset value OK")

@cocotb.test()
async def test_csr_dir_rw(dut):
    """Write/read-back DIR RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x08, 0xFFFFFFFF)
    val = await tl.read_reg(0x08)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"DIR RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x08, 0x00000000)
    val = await tl.read_reg(0x08)
    assert (val & 0xFFFFFFFF) == 0, \
        f"DIR RW write 0s: got {val:#010x}"
    dut._log.info("DIR RW test OK")

@cocotb.test()
async def test_csr_intr_state_reset(dut):
    """Verify INTR_STATE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x0C)
    assert val == 0x00000000, \
        f"INTR_STATE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_STATE reset value OK")

@cocotb.test()
async def test_csr_intr_state_w1c(dut):
    """Test W1C behavior on INTR_STATE."""
    tl = await setup(dut)
    # Write 1s to W1C bits to clear any set bits
    await tl.write_reg(0x0C, 0xFFFFFFFF)
    val = await tl.read_reg(0x0C)
    assert (val & 0xFFFFFFFF) == 0, \
        f"INTR_STATE W1C: bits not cleared, got {val:#010x}"
    dut._log.info("INTR_STATE W1C test OK")

@cocotb.test()
async def test_csr_intr_enable_reset(dut):
    """Verify INTR_ENABLE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x10)
    assert val == 0x00000000, \
        f"INTR_ENABLE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_ENABLE reset value OK")

@cocotb.test()
async def test_csr_intr_enable_rw(dut):
    """Write/read-back INTR_ENABLE RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x10, 0xFFFFFFFF)
    val = await tl.read_reg(0x10)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"INTR_ENABLE RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x10, 0x00000000)
    val = await tl.read_reg(0x10)
    assert (val & 0xFFFFFFFF) == 0, \
        f"INTR_ENABLE RW write 0s: got {val:#010x}"
    dut._log.info("INTR_ENABLE RW test OK")

@cocotb.test()
async def test_csr_intr_test_reset(dut):
    """Verify INTR_TEST reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x14)
    assert val == 0x00000000, \
        f"INTR_TEST reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_TEST reset value OK")

@cocotb.test()
async def test_csr_intr_ctrl_en_rising_reset(dut):
    """Verify INTR_CTRL_EN_RISING reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x18)
    assert val == 0x00000000, \
        f"INTR_CTRL_EN_RISING reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_CTRL_EN_RISING reset value OK")

@cocotb.test()
async def test_csr_intr_ctrl_en_rising_rw(dut):
    """Write/read-back INTR_CTRL_EN_RISING RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x18, 0xFFFFFFFF)
    val = await tl.read_reg(0x18)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"INTR_CTRL_EN_RISING RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x18, 0x00000000)
    val = await tl.read_reg(0x18)
    assert (val & 0xFFFFFFFF) == 0, \
        f"INTR_CTRL_EN_RISING RW write 0s: got {val:#010x}"
    dut._log.info("INTR_CTRL_EN_RISING RW test OK")

@cocotb.test()
async def test_csr_intr_ctrl_en_falling_reset(dut):
    """Verify INTR_CTRL_EN_FALLING reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x1C)
    assert val == 0x00000000, \
        f"INTR_CTRL_EN_FALLING reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_CTRL_EN_FALLING reset value OK")

@cocotb.test()
async def test_csr_intr_ctrl_en_falling_rw(dut):
    """Write/read-back INTR_CTRL_EN_FALLING RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x1C, 0xFFFFFFFF)
    val = await tl.read_reg(0x1C)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"INTR_CTRL_EN_FALLING RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x1C, 0x00000000)
    val = await tl.read_reg(0x1C)
    assert (val & 0xFFFFFFFF) == 0, \
        f"INTR_CTRL_EN_FALLING RW write 0s: got {val:#010x}"
    dut._log.info("INTR_CTRL_EN_FALLING RW test OK")

@cocotb.test()
async def test_csr_intr_ctrl_en_lvlhigh_reset(dut):
    """Verify INTR_CTRL_EN_LVLHIGH reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x20)
    assert val == 0x00000000, \
        f"INTR_CTRL_EN_LVLHIGH reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_CTRL_EN_LVLHIGH reset value OK")

@cocotb.test()
async def test_csr_intr_ctrl_en_lvlhigh_rw(dut):
    """Write/read-back INTR_CTRL_EN_LVLHIGH RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x20, 0xFFFFFFFF)
    val = await tl.read_reg(0x20)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"INTR_CTRL_EN_LVLHIGH RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x20, 0x00000000)
    val = await tl.read_reg(0x20)
    assert (val & 0xFFFFFFFF) == 0, \
        f"INTR_CTRL_EN_LVLHIGH RW write 0s: got {val:#010x}"
    dut._log.info("INTR_CTRL_EN_LVLHIGH RW test OK")

@cocotb.test()
async def test_csr_intr_ctrl_en_lvllow_reset(dut):
    """Verify INTR_CTRL_EN_LVLLOW reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x24)
    assert val == 0x00000000, \
        f"INTR_CTRL_EN_LVLLOW reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_CTRL_EN_LVLLOW reset value OK")

@cocotb.test()
async def test_csr_intr_ctrl_en_lvllow_rw(dut):
    """Write/read-back INTR_CTRL_EN_LVLLOW RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x24, 0xFFFFFFFF)
    val = await tl.read_reg(0x24)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"INTR_CTRL_EN_LVLLOW RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x24, 0x00000000)
    val = await tl.read_reg(0x24)
    assert (val & 0xFFFFFFFF) == 0, \
        f"INTR_CTRL_EN_LVLLOW RW write 0s: got {val:#010x}"
    dut._log.info("INTR_CTRL_EN_LVLLOW RW test OK")

@cocotb.test()
async def test_csr_masked_out_lower_reset(dut):
    """Verify MASKED_OUT_LOWER reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x28)
    assert val == 0x00000000, \
        f"MASKED_OUT_LOWER reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MASKED_OUT_LOWER reset value OK")

@cocotb.test()
async def test_csr_masked_out_upper_reset(dut):
    """Verify MASKED_OUT_UPPER reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x2C)
    assert val == 0x00000000, \
        f"MASKED_OUT_UPPER reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MASKED_OUT_UPPER reset value OK")

