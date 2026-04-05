"""Auto-generated CSR tests for sentinel_hmac from sentinel_hmac_csr.hjson"""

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
async def test_csr_cfg_reset(dut):
    """Verify CFG reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x00)
    assert val == 0x00000000, \
        f"CFG reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("CFG reset value OK")

@cocotb.test()
async def test_csr_cfg_rw(dut):
    """Write/read-back CFG RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x00, 0x0000000F)
    val = await tl.read_reg(0x00)
    assert (val & 0x0000000F) == 0x0000000F, \
        f"CFG RW write 1s: got {val:#010x} & 0x0000000F"
    # Write all-zeros to RW bits
    await tl.write_reg(0x00, 0x00000000)
    val = await tl.read_reg(0x00)
    assert (val & 0x0000000F) == 0, \
        f"CFG RW write 0s: got {val:#010x}"
    dut._log.info("CFG RW test OK")

@cocotb.test()
async def test_csr_cmd_reset(dut):
    """Verify CMD reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x04)
    assert val == 0x00000000, \
        f"CMD reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("CMD reset value OK")

@cocotb.test()
async def test_csr_status_reset(dut):
    """Verify STATUS reset value is 0x00000102."""
    tl = await setup(dut)
    val = await tl.read_reg(0x08)
    assert val == 0x00000102, \
        f"STATUS reset: got {val:#010x}, expected 0x00000102"
    dut._log.info("STATUS reset value OK")

@cocotb.test()
async def test_csr_wipe_secret_reset(dut):
    """Verify WIPE_SECRET reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x0C)
    assert val == 0x00000000, \
        f"WIPE_SECRET reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("WIPE_SECRET reset value OK")

@cocotb.test()
async def test_csr_wipe_secret_rw(dut):
    """Write/read-back WIPE_SECRET RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x0C, 0x00000001)
    val = await tl.read_reg(0x0C)
    assert (val & 0x00000001) == 0x00000001, \
        f"WIPE_SECRET RW write 1s: got {val:#010x} & 0x00000001"
    # Write all-zeros to RW bits
    await tl.write_reg(0x0C, 0x00000000)
    val = await tl.read_reg(0x0C)
    assert (val & 0x00000001) == 0, \
        f"WIPE_SECRET RW write 0s: got {val:#010x}"
    dut._log.info("WIPE_SECRET RW test OK")

@cocotb.test()
async def test_csr_key_0_reset(dut):
    """Verify KEY_0 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x10)
    assert val == 0x00000000, \
        f"KEY_0 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("KEY_0 reset value OK")

@cocotb.test()
async def test_csr_key_1_reset(dut):
    """Verify KEY_1 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x14)
    assert val == 0x00000000, \
        f"KEY_1 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("KEY_1 reset value OK")

@cocotb.test()
async def test_csr_key_2_reset(dut):
    """Verify KEY_2 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x18)
    assert val == 0x00000000, \
        f"KEY_2 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("KEY_2 reset value OK")

@cocotb.test()
async def test_csr_key_3_reset(dut):
    """Verify KEY_3 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x1C)
    assert val == 0x00000000, \
        f"KEY_3 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("KEY_3 reset value OK")

@cocotb.test()
async def test_csr_key_4_reset(dut):
    """Verify KEY_4 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x20)
    assert val == 0x00000000, \
        f"KEY_4 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("KEY_4 reset value OK")

@cocotb.test()
async def test_csr_key_5_reset(dut):
    """Verify KEY_5 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x24)
    assert val == 0x00000000, \
        f"KEY_5 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("KEY_5 reset value OK")

@cocotb.test()
async def test_csr_key_6_reset(dut):
    """Verify KEY_6 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x28)
    assert val == 0x00000000, \
        f"KEY_6 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("KEY_6 reset value OK")

@cocotb.test()
async def test_csr_key_7_reset(dut):
    """Verify KEY_7 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x2C)
    assert val == 0x00000000, \
        f"KEY_7 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("KEY_7 reset value OK")

@cocotb.test()
async def test_csr_digest_0_reset(dut):
    """Verify DIGEST_0 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x30)
    assert val == 0x00000000, \
        f"DIGEST_0 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIGEST_0 reset value OK")

@cocotb.test()
async def test_csr_digest_1_reset(dut):
    """Verify DIGEST_1 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x34)
    assert val == 0x00000000, \
        f"DIGEST_1 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIGEST_1 reset value OK")

@cocotb.test()
async def test_csr_digest_2_reset(dut):
    """Verify DIGEST_2 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x38)
    assert val == 0x00000000, \
        f"DIGEST_2 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIGEST_2 reset value OK")

@cocotb.test()
async def test_csr_digest_3_reset(dut):
    """Verify DIGEST_3 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x3C)
    assert val == 0x00000000, \
        f"DIGEST_3 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIGEST_3 reset value OK")

@cocotb.test()
async def test_csr_digest_4_reset(dut):
    """Verify DIGEST_4 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x40)
    assert val == 0x00000000, \
        f"DIGEST_4 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIGEST_4 reset value OK")

@cocotb.test()
async def test_csr_digest_5_reset(dut):
    """Verify DIGEST_5 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x44)
    assert val == 0x00000000, \
        f"DIGEST_5 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIGEST_5 reset value OK")

@cocotb.test()
async def test_csr_digest_6_reset(dut):
    """Verify DIGEST_6 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x48)
    assert val == 0x00000000, \
        f"DIGEST_6 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIGEST_6 reset value OK")

@cocotb.test()
async def test_csr_digest_7_reset(dut):
    """Verify DIGEST_7 reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x4C)
    assert val == 0x00000000, \
        f"DIGEST_7 reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("DIGEST_7 reset value OK")

@cocotb.test()
async def test_csr_msg_length_lower_reset(dut):
    """Verify MSG_LENGTH_LOWER reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x50)
    assert val == 0x00000000, \
        f"MSG_LENGTH_LOWER reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MSG_LENGTH_LOWER reset value OK")

@cocotb.test()
async def test_csr_msg_length_upper_reset(dut):
    """Verify MSG_LENGTH_UPPER reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x54)
    assert val == 0x00000000, \
        f"MSG_LENGTH_UPPER reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("MSG_LENGTH_UPPER reset value OK")

@cocotb.test()
async def test_csr_intr_state_reset(dut):
    """Verify INTR_STATE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x58)
    assert val == 0x00000000, \
        f"INTR_STATE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_STATE reset value OK")

@cocotb.test()
async def test_csr_intr_state_w1c(dut):
    """Test W1C behavior on INTR_STATE."""
    tl = await setup(dut)
    # Write 1s to W1C bits to clear any set bits
    await tl.write_reg(0x58, 0x00000007)
    val = await tl.read_reg(0x58)
    assert (val & 0x00000007) == 0, \
        f"INTR_STATE W1C: bits not cleared, got {val:#010x}"
    dut._log.info("INTR_STATE W1C test OK")

@cocotb.test()
async def test_csr_intr_enable_reset(dut):
    """Verify INTR_ENABLE reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x5C)
    assert val == 0x00000000, \
        f"INTR_ENABLE reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_ENABLE reset value OK")

@cocotb.test()
async def test_csr_intr_enable_rw(dut):
    """Write/read-back INTR_ENABLE RW fields."""
    tl = await setup(dut)
    # Write all-ones to RW bits
    await tl.write_reg(0x5C, 0x00000007)
    val = await tl.read_reg(0x5C)
    assert (val & 0x00000007) == 0x00000007, \
        f"INTR_ENABLE RW write 1s: got {val:#010x} & 0x00000007"
    # Write all-zeros to RW bits
    await tl.write_reg(0x5C, 0x00000000)
    val = await tl.read_reg(0x5C)
    assert (val & 0x00000007) == 0, \
        f"INTR_ENABLE RW write 0s: got {val:#010x}"
    dut._log.info("INTR_ENABLE RW test OK")

@cocotb.test()
async def test_csr_intr_test_reset(dut):
    """Verify INTR_TEST reset value is 0x00000000."""
    tl = await setup(dut)
    val = await tl.read_reg(0x60)
    assert val == 0x00000000, \
        f"INTR_TEST reset: got {val:#010x}, expected 0x00000000"
    dut._log.info("INTR_TEST reset value OK")

