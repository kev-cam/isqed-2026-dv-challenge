"""Auto-generated CSR tests for aegis_aes from aegis_aes_csr.hjson"""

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
async def test_csr_aes_key_0_reset(dut):
    """Verify AES_KEY_0 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x00)
    assert val == 0x00000000, \
        f"AES_KEY_0 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_KEY_0 reset value OK")

@cocotb.test()
async def test_csr_aes_key_1_reset(dut):
    """Verify AES_KEY_1 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x04)
    assert val == 0x00000000, \
        f"AES_KEY_1 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_KEY_1 reset value OK")

@cocotb.test()
async def test_csr_aes_key_2_reset(dut):
    """Verify AES_KEY_2 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x08)
    assert val == 0x00000000, \
        f"AES_KEY_2 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_KEY_2 reset value OK")

@cocotb.test()
async def test_csr_aes_key_3_reset(dut):
    """Verify AES_KEY_3 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x0C)
    assert val == 0x00000000, \
        f"AES_KEY_3 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_KEY_3 reset value OK")

@cocotb.test()
async def test_csr_aes_iv_0_reset(dut):
    """Verify AES_IV_0 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x10)
    assert val == 0x00000000, \
        f"AES_IV_0 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_IV_0 reset value OK")

@cocotb.test()
async def test_csr_aes_iv_0_rw(dut):
    """Write/read-back AES_IV_0 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x10, 0xFFFFFFFF)
    val = await tl.read_reg(0x10)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"AES_IV_0 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x10, 0x00000000)
    val = await tl.read_reg(0x10)
    assert (val & 0xFFFFFFFF) == 0, \
        f"AES_IV_0 RW write 0s: got {val:#010x}"
    dut._log.info("AES_IV_0 RW test OK")

@cocotb.test()
async def test_csr_aes_iv_1_reset(dut):
    """Verify AES_IV_1 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x14)
    assert val == 0x00000000, \
        f"AES_IV_1 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_IV_1 reset value OK")

@cocotb.test()
async def test_csr_aes_iv_1_rw(dut):
    """Write/read-back AES_IV_1 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x14, 0xFFFFFFFF)
    val = await tl.read_reg(0x14)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"AES_IV_1 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x14, 0x00000000)
    val = await tl.read_reg(0x14)
    assert (val & 0xFFFFFFFF) == 0, \
        f"AES_IV_1 RW write 0s: got {val:#010x}"
    dut._log.info("AES_IV_1 RW test OK")

@cocotb.test()
async def test_csr_aes_iv_2_reset(dut):
    """Verify AES_IV_2 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x18)
    assert val == 0x00000000, \
        f"AES_IV_2 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_IV_2 reset value OK")

@cocotb.test()
async def test_csr_aes_iv_2_rw(dut):
    """Write/read-back AES_IV_2 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x18, 0xFFFFFFFF)
    val = await tl.read_reg(0x18)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"AES_IV_2 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x18, 0x00000000)
    val = await tl.read_reg(0x18)
    assert (val & 0xFFFFFFFF) == 0, \
        f"AES_IV_2 RW write 0s: got {val:#010x}"
    dut._log.info("AES_IV_2 RW test OK")

@cocotb.test()
async def test_csr_aes_iv_3_reset(dut):
    """Verify AES_IV_3 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x1C)
    assert val == 0x00000000, \
        f"AES_IV_3 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_IV_3 reset value OK")

@cocotb.test()
async def test_csr_aes_iv_3_rw(dut):
    """Write/read-back AES_IV_3 RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x1C, 0xFFFFFFFF)
    val = await tl.read_reg(0x1C)
    assert (val & 0xFFFFFFFF) == 0xFFFFFFFF, \
        f"AES_IV_3 RW write 1s: got {val:#010x} & 0xFFFFFFFF"
    # Write all-zeros to RW bits
    await tl.write_reg(0x1C, 0x00000000)
    val = await tl.read_reg(0x1C)
    assert (val & 0xFFFFFFFF) == 0, \
        f"AES_IV_3 RW write 0s: got {val:#010x}"
    dut._log.info("AES_IV_3 RW test OK")

@cocotb.test()
async def test_csr_aes_data_in_0_reset(dut):
    """Verify AES_DATA_IN_0 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x20)
    assert val == 0x00000000, \
        f"AES_DATA_IN_0 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_DATA_IN_0 reset value OK")

@cocotb.test()
async def test_csr_aes_data_in_1_reset(dut):
    """Verify AES_DATA_IN_1 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x24)
    assert val == 0x00000000, \
        f"AES_DATA_IN_1 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_DATA_IN_1 reset value OK")

@cocotb.test()
async def test_csr_aes_data_in_2_reset(dut):
    """Verify AES_DATA_IN_2 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x28)
    assert val == 0x00000000, \
        f"AES_DATA_IN_2 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_DATA_IN_2 reset value OK")

@cocotb.test()
async def test_csr_aes_data_in_3_reset(dut):
    """Verify AES_DATA_IN_3 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x2C)
    assert val == 0x00000000, \
        f"AES_DATA_IN_3 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_DATA_IN_3 reset value OK")

@cocotb.test()
async def test_csr_aes_data_out_0_reset(dut):
    """Verify AES_DATA_OUT_0 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x30)
    assert val == 0x00000000, \
        f"AES_DATA_OUT_0 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_DATA_OUT_0 reset value OK")

@cocotb.test()
async def test_csr_aes_data_out_1_reset(dut):
    """Verify AES_DATA_OUT_1 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x34)
    assert val == 0x00000000, \
        f"AES_DATA_OUT_1 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_DATA_OUT_1 reset value OK")

@cocotb.test()
async def test_csr_aes_data_out_2_reset(dut):
    """Verify AES_DATA_OUT_2 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x38)
    assert val == 0x00000000, \
        f"AES_DATA_OUT_2 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_DATA_OUT_2 reset value OK")

@cocotb.test()
async def test_csr_aes_data_out_3_reset(dut):
    """Verify AES_DATA_OUT_3 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x3C)
    assert val == 0x00000000, \
        f"AES_DATA_OUT_3 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_DATA_OUT_3 reset value OK")

@cocotb.test()
async def test_csr_aes_ctrl_reset(dut):
    """Verify AES_CTRL reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x40)
    assert val == 0x00000000, \
        f"AES_CTRL reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_CTRL reset value OK")

@cocotb.test()
async def test_csr_aes_ctrl_rw(dut):
    """Write/read-back AES_CTRL RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x40, 0x00000003)
    val = await tl.read_reg(0x40)
    assert (val & 0x00000003) == 0x00000003, \
        f"AES_CTRL RW write 1s: got {val:#010x} & 0x00000003"
    # Write all-zeros to RW bits
    await tl.write_reg(0x40, 0x00000000)
    val = await tl.read_reg(0x40)
    assert (val & 0x00000003) == 0, \
        f"AES_CTRL RW write 0s: got {val:#010x}"
    dut._log.info("AES_CTRL RW test OK")

@cocotb.test()
async def test_csr_aes_trigger_reset(dut):
    """Verify AES_TRIGGER reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x44)
    assert val == 0x00000000, \
        f"AES_TRIGGER reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("AES_TRIGGER reset value OK")

@cocotb.test()
async def test_csr_aes_trigger_rw(dut):
    """Write/read-back AES_TRIGGER RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x44, 0x00000001)
    val = await tl.read_reg(0x44)
    assert (val & 0x00000001) == 0x00000001, \
        f"AES_TRIGGER RW write 1s: got {val:#010x} & 0x00000001"
    # Write all-zeros to RW bits
    await tl.write_reg(0x44, 0x00000000)
    val = await tl.read_reg(0x44)
    assert (val & 0x00000001) == 0, \
        f"AES_TRIGGER RW write 0s: got {val:#010x}"
    dut._log.info("AES_TRIGGER RW test OK")

@cocotb.test()
async def test_csr_aes_status_reset(dut):
    """Verify AES_STATUS reset value is 0x00000005."""
    tl = await setup(dut)
    val = await tl.read_reg(0x48)
    assert val == 0x00000005, \
        f"AES_STATUS reset: got {val:#010x}, expected 0x00000005"
    dut._log.info("AES_STATUS reset value OK")

@cocotb.test()
async def test_csr_intr_state_reset(dut):
    """Verify INTR_STATE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x4C)
    assert val == 0x00000000, \
        f"INTR_STATE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_STATE reset value OK")

@cocotb.test()
async def test_csr_intr_state_w1c(dut):
    """Test W1C behavior on INTR_STATE."""
    tl = await setup(dut)
    # Write 1s to W1C bits to clear any set bits
    await tl.write_reg(0x4C, 0x00000001)
    val = await tl.read_reg(0x4C)
    assert (val & 0x00000001) == 0, \
        f"INTR_STATE W1C: bits not cleared, got {val:#010x}"
    dut._log.info("INTR_STATE W1C test OK")

@cocotb.test()
async def test_csr_intr_enable_reset(dut):
    """Verify INTR_ENABLE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x50)
    assert val == 0x00000000, \
        f"INTR_ENABLE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_ENABLE reset value OK")

@cocotb.test()
async def test_csr_intr_enable_rw(dut):
    """Write/read-back INTR_ENABLE RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x50, 0x00000001)
    val = await tl.read_reg(0x50)
    assert (val & 0x00000001) == 0x00000001, \
        f"INTR_ENABLE RW write 1s: got {val:#010x} & 0x00000001"
    # Write all-zeros to RW bits
    await tl.write_reg(0x50, 0x00000000)
    val = await tl.read_reg(0x50)
    assert (val & 0x00000001) == 0, \
        f"INTR_ENABLE RW write 0s: got {val:#010x}"
    dut._log.info("INTR_ENABLE RW test OK")

@cocotb.test()
async def test_csr_intr_test_reset(dut):
    """Verify INTR_TEST reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x54)
    assert val == 0x00000000, \
        f"INTR_TEST reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_TEST reset value OK")

