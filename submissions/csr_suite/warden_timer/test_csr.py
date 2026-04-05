"""Auto-generated CSR tests for warden_timer from warden_timer_csr.hjson"""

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
    tl = TlUlDriver(dut)
    await tl.reset()
    return tl

@cocotb.test()
async def test_csr_mtime_low_reset(dut):
    """Verify MTIME_LOW reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x00)
    assert val == 0x00000000, \
        f"MTIME_LOW reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MTIME_LOW reset value OK")

@cocotb.test()
async def test_csr_mtime_high_reset(dut):
    """Verify MTIME_HIGH reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x04)
    assert val == 0x00000000, \
        f"MTIME_HIGH reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MTIME_HIGH reset value OK")

@cocotb.test()
async def test_csr_mtimecmp0_low_reset(dut):
    """Verify MTIMECMP0_LOW reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x08)
    assert val == 0x00000000, \
        f"MTIMECMP0_LOW reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MTIMECMP0_LOW reset value OK")

@cocotb.test()
async def test_csr_mtimecmp0_low_rw(dut):
    """Write/read-back MTIMECMP0_LOW RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x08, 0xFFFFFFFF)
    val = await tl.read_reg(0x08)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"MTIMECMP0_LOW RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x08, 0x00000000)
    val = await tl.read_reg(0x08)
    assert (val & 0xFFFFFFFF) == 0, \
        f"MTIMECMP0_LOW RW write 0s: got {val:#010x}"
    dut._log.info("MTIMECMP0_LOW RW test OK")

@cocotb.test()
async def test_csr_mtimecmp0_high_reset(dut):
    """Verify MTIMECMP0_HIGH reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x0C)
    assert val == 0x00000000, \
        f"MTIMECMP0_HIGH reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MTIMECMP0_HIGH reset value OK")

@cocotb.test()
async def test_csr_mtimecmp0_high_rw(dut):
    """Write/read-back MTIMECMP0_HIGH RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x0C, 0xFFFFFFFF)
    val = await tl.read_reg(0x0C)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"MTIMECMP0_HIGH RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x0C, 0x00000000)
    val = await tl.read_reg(0x0C)
    assert (val & 0xFFFFFFFF) == 0, \
        f"MTIMECMP0_HIGH RW write 0s: got {val:#010x}"
    dut._log.info("MTIMECMP0_HIGH RW test OK")

@cocotb.test()
async def test_csr_mtimecmp1_low_reset(dut):
    """Verify MTIMECMP1_LOW reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x10)
    assert val == 0x00000000, \
        f"MTIMECMP1_LOW reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MTIMECMP1_LOW reset value OK")

@cocotb.test()
async def test_csr_mtimecmp1_low_rw(dut):
    """Write/read-back MTIMECMP1_LOW RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x10, 0xFFFFFFFF)
    val = await tl.read_reg(0x10)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"MTIMECMP1_LOW RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x10, 0x00000000)
    val = await tl.read_reg(0x10)
    assert (val & 0xFFFFFFFF) == 0, \
        f"MTIMECMP1_LOW RW write 0s: got {val:#010x}"
    dut._log.info("MTIMECMP1_LOW RW test OK")

@cocotb.test()
async def test_csr_mtimecmp1_high_reset(dut):
    """Verify MTIMECMP1_HIGH reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x14)
    assert val == 0x00000000, \
        f"MTIMECMP1_HIGH reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MTIMECMP1_HIGH reset value OK")

@cocotb.test()
async def test_csr_mtimecmp1_high_rw(dut):
    """Write/read-back MTIMECMP1_HIGH RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x14, 0xFFFFFFFF)
    val = await tl.read_reg(0x14)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"MTIMECMP1_HIGH RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x14, 0x00000000)
    val = await tl.read_reg(0x14)
    assert (val & 0xFFFFFFFF) == 0, \
        f"MTIMECMP1_HIGH RW write 0s: got {val:#010x}"
    dut._log.info("MTIMECMP1_HIGH RW test OK")

@cocotb.test()
async def test_csr_prescaler_reset(dut):
    """Verify PRESCALER reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x18)
    assert val == 0x00000000, \
        f"PRESCALER reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("PRESCALER reset value OK")

@cocotb.test()
async def test_csr_prescaler_rw(dut):
    """Write/read-back PRESCALER RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x18, 0x00000FFF)
    val = await tl.read_reg(0x18)
    assert (val & 0x00000FFF) == 0x00000FFF, \
        f"PRESCALER RW write 1s: got {val:#010x} & 0x00000FFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x18, 0x00000000)
    val = await tl.read_reg(0x18)
    assert (val & 0x00000FFF) == 0, \
        f"PRESCALER RW write 0s: got {val:#010x}"
    dut._log.info("PRESCALER RW test OK")

@cocotb.test()
async def test_csr_watchdog_ctrl_reset(dut):
    """Verify WATCHDOG_CTRL reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x1C)
    assert val == 0x00000000, \
        f"WATCHDOG_CTRL reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("WATCHDOG_CTRL reset value OK")

@cocotb.test()
async def test_csr_watchdog_ctrl_rw(dut):
    """Write/read-back WATCHDOG_CTRL RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x1C, 0x00000003)
    val = await tl.read_reg(0x1C)
    assert (val & 0x00000003) == 0x00000003, \
        f"WATCHDOG_CTRL RW write 1s: got {val:#010x} & 0x00000003"
    # Write all-zeros to RW bits
    await tl.write_reg(0x1C, 0x00000000)
    val = await tl.read_reg(0x1C)
    assert (val & 0x00000003) == 0, \
        f"WATCHDOG_CTRL RW write 0s: got {val:#010x}"
    dut._log.info("WATCHDOG_CTRL RW test OK")

@cocotb.test()
async def test_csr_watchdog_bark_thresh_reset(dut):
    """Verify WATCHDOG_BARK_THRESH reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x20)
    assert val == 0x00000000, \
        f"WATCHDOG_BARK_THRESH reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("WATCHDOG_BARK_THRESH reset value OK")

@cocotb.test()
async def test_csr_watchdog_bark_thresh_rw(dut):
    """Write/read-back WATCHDOG_BARK_THRESH RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x20, 0xFFFFFFFF)
    val = await tl.read_reg(0x20)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"WATCHDOG_BARK_THRESH RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x20, 0x00000000)
    val = await tl.read_reg(0x20)
    assert (val & 0xFFFFFFFF) == 0, \
        f"WATCHDOG_BARK_THRESH RW write 0s: got {val:#010x}"
    dut._log.info("WATCHDOG_BARK_THRESH RW test OK")

@cocotb.test()
async def test_csr_watchdog_bite_thresh_reset(dut):
    """Verify WATCHDOG_BITE_THRESH reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x24)
    assert val == 0x00000000, \
        f"WATCHDOG_BITE_THRESH reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("WATCHDOG_BITE_THRESH reset value OK")

@cocotb.test()
async def test_csr_watchdog_bite_thresh_rw(dut):
    """Write/read-back WATCHDOG_BITE_THRESH RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x24, 0xFFFFFFFF)
    val = await tl.read_reg(0x24)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"WATCHDOG_BITE_THRESH RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x24, 0x00000000)
    val = await tl.read_reg(0x24)
    assert (val & 0xFFFFFFFF) == 0, \
        f"WATCHDOG_BITE_THRESH RW write 0s: got {val:#010x}"
    dut._log.info("WATCHDOG_BITE_THRESH RW test OK")

@cocotb.test()
async def test_csr_watchdog_pet_reset(dut):
    """Verify WATCHDOG_PET reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x28)
    assert val == 0x00000000, \
        f"WATCHDOG_PET reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("WATCHDOG_PET reset value OK")

@cocotb.test()
async def test_csr_watchdog_count_reset(dut):
    """Verify WATCHDOG_COUNT reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x2C)
    assert val == 0x00000000, \
        f"WATCHDOG_COUNT reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("WATCHDOG_COUNT reset value OK")

@cocotb.test()
async def test_csr_intr_state_reset(dut):
    """Verify INTR_STATE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x30)
    assert val == 0x00000000, \
        f"INTR_STATE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_STATE reset value OK")

@cocotb.test()
async def test_csr_intr_state_w1c(dut):
    """Test W1C behavior on INTR_STATE."""
    tl = await setup(dut)
    # Write 1s to W1C bits to clear any set bits
    await tl.write_reg(0x30, 0x00000007)
    val = await tl.read_reg(0x30)
    assert (val & 0x00000007) == 0, \
        f"INTR_STATE W1C: bits not cleared, got {val:#010x}"
    dut._log.info("INTR_STATE W1C test OK")

@cocotb.test()
async def test_csr_intr_enable_reset(dut):
    """Verify INTR_ENABLE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x34)
    assert val == 0x00000000, \
        f"INTR_ENABLE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_ENABLE reset value OK")

@cocotb.test()
async def test_csr_intr_enable_rw(dut):
    """Write/read-back INTR_ENABLE RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x34, 0x00000007)
    val = await tl.read_reg(0x34)
    assert (val & 0x00000007) == 0x00000007, \
        f"INTR_ENABLE RW write 1s: got {val:#010x} & 0x00000007"
    # Write all-zeros to RW bits
    await tl.write_reg(0x34, 0x00000000)
    val = await tl.read_reg(0x34)
    assert (val & 0x00000007) == 0, \
        f"INTR_ENABLE RW write 0s: got {val:#010x}"
    dut._log.info("INTR_ENABLE RW test OK")

@cocotb.test()
async def test_csr_intr_test_reset(dut):
    """Verify INTR_TEST reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x38)
    assert val == 0x00000000, \
        f"INTR_TEST reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_TEST reset value OK")

