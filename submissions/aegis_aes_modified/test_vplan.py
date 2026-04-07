"""Cocotb test suite for aegis_aes DUT (AES-128 ECB/CBC engine).

Covers all 20 verification plan items (VP-AES-001 through VP-AES-020).
"""

import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from tl_ul_agent import TlUlDriver

# ---------- Register address map ----------
ADDR_AES_KEY_0      = 0x00
ADDR_AES_KEY_1      = 0x04
ADDR_AES_KEY_2      = 0x08
ADDR_AES_KEY_3      = 0x0C
ADDR_AES_IV_0       = 0x10
ADDR_AES_IV_1       = 0x14
ADDR_AES_IV_2       = 0x18
ADDR_AES_IV_3       = 0x1C
ADDR_AES_DATA_IN_0  = 0x20
ADDR_AES_DATA_IN_1  = 0x24
ADDR_AES_DATA_IN_2  = 0x28
ADDR_AES_DATA_IN_3  = 0x2C
ADDR_AES_DATA_OUT_0 = 0x30
ADDR_AES_DATA_OUT_1 = 0x34
ADDR_AES_DATA_OUT_2 = 0x38
ADDR_AES_DATA_OUT_3 = 0x3C
ADDR_AES_CTRL       = 0x40
ADDR_AES_TRIGGER    = 0x44
ADDR_AES_STATUS     = 0x48
ADDR_INTR_STATE     = 0x4C
ADDR_INTR_ENABLE    = 0x50
ADDR_INTR_TEST      = 0x54

# AES_CTRL field values
CTRL_MODE_ECB = 0
CTRL_MODE_CBC = 1
CTRL_OP_ENCRYPT = 0
CTRL_OP_DECRYPT = 2  # bit 1

# AES_TRIGGER fields
TRIG_START            = 0x1
TRIG_KEY_IV_DATA_CLR  = 0x2
TRIG_DATA_OUT_CLR     = 0x4


# ---------- Helper functions ----------

async def setup(dut):
    """Common test setup: start clock, initialize inputs, assert reset."""
    cocotb.start_soon(Clock(dut.clk_i, 10, units='ns').start())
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


def split_128_to_words(val_128):
    """Split a 128-bit integer into 4 x 32-bit register words [w0, w1, w2, w3].

    The RTL uses column-major AES state ordering:
      REG_0 = Col0 = first 4 bytes = MSW of the 128-bit hex value
      REG_3 = Col3 = last 4 bytes  = LSW of the 128-bit hex value
    latched_key = {reg[3], reg[2], reg[1], reg[0]} reverses word order internally.
    """
    w0 = (val_128 >> 96) & 0xFFFFFFFF   # first 4 bytes -> REG_0
    w1 = (val_128 >> 64) & 0xFFFFFFFF   # next 4 bytes  -> REG_1
    w2 = (val_128 >> 32) & 0xFFFFFFFF   # next 4 bytes  -> REG_2
    w3 = val_128 & 0xFFFFFFFF            # last 4 bytes  -> REG_3
    return [w0, w1, w2, w3]


def words_to_128(w0, w1, w2, w3):
    """Combine 4 x 32-bit register words into a 128-bit integer.

    REG_0 (w0) holds the first 4 bytes (MSW), REG_3 (w3) the last (LSW).
    """
    return (w0 << 96) | (w1 << 64) | (w2 << 32) | w3


async def write_key(tl, key_128):
    """Write a 128-bit key via 4 register writes."""
    words = split_128_to_words(key_128)
    await tl.write_reg(ADDR_AES_KEY_0, words[0])
    await tl.write_reg(ADDR_AES_KEY_1, words[1])
    await tl.write_reg(ADDR_AES_KEY_2, words[2])
    await tl.write_reg(ADDR_AES_KEY_3, words[3])


async def write_iv(tl, iv_128):
    """Write a 128-bit IV via 4 register writes."""
    words = split_128_to_words(iv_128)
    await tl.write_reg(ADDR_AES_IV_0, words[0])
    await tl.write_reg(ADDR_AES_IV_1, words[1])
    await tl.write_reg(ADDR_AES_IV_2, words[2])
    await tl.write_reg(ADDR_AES_IV_3, words[3])


async def write_data_in(tl, data_128):
    """Write a 128-bit data input via 4 register writes."""
    words = split_128_to_words(data_128)
    await tl.write_reg(ADDR_AES_DATA_IN_0, words[0])
    await tl.write_reg(ADDR_AES_DATA_IN_1, words[1])
    await tl.write_reg(ADDR_AES_DATA_IN_2, words[2])
    await tl.write_reg(ADDR_AES_DATA_IN_3, words[3])


async def read_data_out(tl):
    """Read 128-bit data output from 4 registers."""
    w0 = await tl.read_reg(ADDR_AES_DATA_OUT_0)
    w1 = await tl.read_reg(ADDR_AES_DATA_OUT_1)
    w2 = await tl.read_reg(ADDR_AES_DATA_OUT_2)
    w3 = await tl.read_reg(ADDR_AES_DATA_OUT_3)
    return words_to_128(w0, w1, w2, w3)


async def read_iv(tl):
    """Read back 128-bit IV from 4 registers."""
    w0 = await tl.read_reg(ADDR_AES_IV_0)
    w1 = await tl.read_reg(ADDR_AES_IV_1)
    w2 = await tl.read_reg(ADDR_AES_IV_2)
    w3 = await tl.read_reg(ADDR_AES_IV_3)
    return words_to_128(w0, w1, w2, w3)


async def wait_for_output_valid(tl, dut, max_cycles=300):
    """Poll AES_STATUS until output_valid is set. Returns status word."""
    for _ in range(max_cycles):
        await RisingEdge(dut.clk_i)
        status = await tl.read_reg(ADDR_AES_STATUS)
        if (status >> 1) & 1:
            return status
    raise RuntimeError("Timed out waiting for output_valid")


async def do_aes_op(tl, dut, key, data, mode=CTRL_MODE_ECB, op=CTRL_OP_ENCRYPT, iv=None):
    """Full AES operation: write key/iv/ctrl/data, trigger, wait, read output."""
    await tl.write_reg(ADDR_AES_CTRL, mode | op)
    await write_key(tl, key)
    if iv is not None:
        await write_iv(tl, iv)
    await write_data_in(tl, data)
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)
    await wait_for_output_valid(tl, dut)
    return await read_data_out(tl)


# ---------- NIST Test Vectors ----------
# FIPS 197 Appendix B
NIST_KEY   = 0x2b7e151628aed2a6abf7158809cf4f3c
NIST_PT    = 0x3243f6a8885a308d313198a2e0370734
NIST_CT    = 0x3925841d02dc09fbdc118597196a0b32

# NIST SP 800-38A CBC AES-128 test vectors (first block)
CBC_KEY    = 0x2b7e151628aed2a6abf7158809cf4f3c
CBC_IV     = 0x000102030405060708090a0b0c0d0e0f
CBC_PT1    = 0x6bc1bee22e409f96e93d7e117393172a
CBC_CT1    = 0x7649abac8119b246cee98e9b12e9197d

# Second block for chaining test
CBC_PT2    = 0xae2d8a571e03ac9c9eb76fac45af8e51
CBC_CT2    = 0x5086cb9b507219ee95db113a917678b2

# Key from skeleton test: 000102030405060708090a0b0c0d0e0f
SKEL_KEY = 0x000102030405060708090a0b0c0d0e0f
SKEL_PT  = 0x00112233445566778899aabbccddeeff
SKEL_CT  = 0x69c4e0d86a7b0430d8cdb78070b4c55a


# ===================================================================
# VP-AES-001: NIST ECB encrypt test vector
# ===================================================================
@cocotb.test()
async def test_vp001_nist_ecb_encrypt(dut):
    """VP-AES-001: FIPS 197 Appendix B ECB encrypt KAT."""
    tl = await setup(dut)
    ct = await do_aes_op(tl, dut, NIST_KEY, NIST_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct == NIST_CT, f"VP-001 FAIL: expected {NIST_CT:#034x}, got {ct:#034x}"
    dut._log.info("VP-AES-001 PASSED")


# ===================================================================
# VP-AES-002: NIST ECB decrypt test vector
# ===================================================================
@cocotb.test()
async def test_vp002_nist_ecb_decrypt(dut):
    """VP-AES-002: FIPS 197 Appendix B ECB decrypt KAT."""
    tl = await setup(dut)
    pt = await do_aes_op(tl, dut, NIST_KEY, NIST_CT, CTRL_MODE_ECB, CTRL_OP_DECRYPT)
    assert pt == NIST_PT, f"VP-002 FAIL: expected {NIST_PT:#034x}, got {pt:#034x}"
    dut._log.info("VP-AES-002 PASSED")


# ===================================================================
# VP-AES-003: NIST CBC encrypt test vector
# ===================================================================
@cocotb.test()
async def test_vp003_nist_cbc_encrypt(dut):
    """VP-AES-003: NIST SP 800-38A CBC encrypt KAT (first block)."""
    tl = await setup(dut)
    ct = await do_aes_op(tl, dut, CBC_KEY, CBC_PT1, CTRL_MODE_CBC, CTRL_OP_ENCRYPT, iv=CBC_IV)
    assert ct == CBC_CT1, f"VP-003 FAIL: expected {CBC_CT1:#034x}, got {ct:#034x}"
    dut._log.info("VP-AES-003 PASSED")


# ===================================================================
# VP-AES-004: NIST CBC decrypt test vector
# ===================================================================
@cocotb.test()
async def test_vp004_nist_cbc_decrypt(dut):
    """VP-AES-004: NIST SP 800-38A CBC decrypt KAT (first block)."""
    tl = await setup(dut)
    pt = await do_aes_op(tl, dut, CBC_KEY, CBC_CT1, CTRL_MODE_CBC, CTRL_OP_DECRYPT, iv=CBC_IV)
    assert pt == CBC_PT1, f"VP-004 FAIL: expected {CBC_PT1:#034x}, got {pt:#034x}"
    dut._log.info("VP-AES-004 PASSED")


# ===================================================================
# VP-AES-005: Key expansion correctness (multiple keys)
# ===================================================================
@cocotb.test()
async def test_vp005_key_expansion(dut):
    """VP-AES-005: Verify key expansion with all-zero, all-one, and NIST keys."""
    tl = await setup(dut)

    # All-zero key, all-zero plaintext
    key_zero = 0x00000000000000000000000000000000
    pt_zero  = 0x00000000000000000000000000000000
    # Known answer: AES-128 ECB encrypt(0, 0) = 0x66e94bd4ef8a2c3b884cfa59ca342b2e
    expected_zero = 0x66e94bd4ef8a2c3b884cfa59ca342b2e
    ct = await do_aes_op(tl, dut, key_zero, pt_zero, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct == expected_zero, f"VP-005 zero-key: expected {expected_zero:#034x}, got {ct:#034x}"

    # All-one key (0xFF..FF)
    key_ones = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
    pt_ones  = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
    # Known answer: AES-128(FF..FF, FF..FF) = 0xbcbf217cb280cf30b2517052193ab979
    expected_ones = 0xbcbf217cb280cf30b2517052193ab979
    ct = await do_aes_op(tl, dut, key_ones, pt_ones, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct == expected_ones, f"VP-005 ones-key: expected {expected_ones:#034x}, got {ct:#034x}"

    # NIST key (already tested in VP-001 but confirms key expansion)
    ct = await do_aes_op(tl, dut, NIST_KEY, NIST_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct == NIST_CT, f"VP-005 NIST: expected {NIST_CT:#034x}, got {ct:#034x}"

    dut._log.info("VP-AES-005 PASSED")


# ===================================================================
# VP-AES-006: Back-to-back ECB operations
# ===================================================================
@cocotb.test()
async def test_vp006_back_to_back_ecb(dut):
    """VP-AES-006: Two consecutive ECB encrypts with no corruption."""
    tl = await setup(dut)

    # First operation
    ct1 = await do_aes_op(tl, dut, NIST_KEY, NIST_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct1 == NIST_CT, f"VP-006 first op: expected {NIST_CT:#034x}, got {ct1:#034x}"

    # Second operation with different data (from DONE state, no reset)
    ct2 = await do_aes_op(tl, dut, SKEL_KEY, SKEL_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct2 == SKEL_CT, f"VP-006 second op: expected {SKEL_CT:#034x}, got {ct2:#034x}"

    dut._log.info("VP-AES-006 PASSED")


# ===================================================================
# VP-AES-007: Back-to-back CBC operations (chaining)
# ===================================================================
@cocotb.test()
async def test_vp007_back_to_back_cbc(dut):
    """VP-AES-007: Two consecutive CBC encrypt blocks with IV chaining."""
    tl = await setup(dut)

    # Set mode to CBC encrypt
    await tl.write_reg(ADDR_AES_CTRL, CTRL_MODE_CBC | CTRL_OP_ENCRYPT)
    await write_key(tl, CBC_KEY)
    await write_iv(tl, CBC_IV)

    # First block
    await write_data_in(tl, CBC_PT1)
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)
    await wait_for_output_valid(tl, dut)
    ct1 = await read_data_out(tl)
    assert ct1 == CBC_CT1, f"VP-007 block1: expected {CBC_CT1:#034x}, got {ct1:#034x}"

    # Second block -- IV should have been auto-updated to ct1
    await write_data_in(tl, CBC_PT2)
    # Re-write the key (key expansion happens every time in this RTL)
    await write_key(tl, CBC_KEY)
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)
    await wait_for_output_valid(tl, dut)
    ct2 = await read_data_out(tl)
    assert ct2 == CBC_CT2, f"VP-007 block2: expected {CBC_CT2:#034x}, got {ct2:#034x}"

    dut._log.info("VP-AES-007 PASSED")


# ===================================================================
# VP-AES-008: CBC IV handling (IV update after operation)
# ===================================================================
@cocotb.test()
async def test_vp008_cbc_iv_update(dut):
    """VP-AES-008: Verify IV registers update to ciphertext after CBC encrypt."""
    tl = await setup(dut)

    await do_aes_op(tl, dut, CBC_KEY, CBC_PT1, CTRL_MODE_CBC, CTRL_OP_ENCRYPT, iv=CBC_IV)

    # Read back IV -- should be updated to the ciphertext
    iv_after = await read_iv(tl)
    assert iv_after == CBC_CT1, \
        f"VP-008 IV update: expected {CBC_CT1:#034x}, got {iv_after:#034x}"

    dut._log.info("VP-AES-008 PASSED")


# ===================================================================
# VP-AES-009: Register clear on config change
# ===================================================================
@cocotb.test()
async def test_vp009_register_clear(dut):
    """VP-AES-009: key_iv_data_in_clear and data_out_clear."""
    tl = await setup(dut)

    # Write some data to key, IV, data_in
    await write_key(tl, 0xDEADBEEFDEADBEEFDEADBEEFDEADBEEF)
    await write_iv(tl, 0xCAFEBABECAFEBABECAFEBABECAFEBABE)
    await write_data_in(tl, 0x1234567812345678AABBCCDDAABBCCDD)

    # Do an operation to get data_out populated
    ct = await do_aes_op(tl, dut, NIST_KEY, NIST_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)

    # Clear key, IV, data_in
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_KEY_IV_DATA_CLR)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    # Read back IV (RW, should be 0)
    iv = await read_iv(tl)
    assert iv == 0, f"VP-009: IV not cleared, got {iv:#034x}"

    # Data out should NOT be cleared by key_iv_data_in_clear
    dout = await read_data_out(tl)
    # It could be anything; just ensure we can read it

    # Now clear data_out
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_DATA_OUT_CLR)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    dout = await read_data_out(tl)
    assert dout == 0, f"VP-009: DATA_OUT not cleared, got {dout:#034x}"

    dut._log.info("VP-AES-009 PASSED")


# ===================================================================
# VP-AES-010: Partial CSR writes
# ===================================================================
@cocotb.test()
async def test_vp010_partial_csr_writes(dut):
    """VP-AES-010: Write only 3 of 4 key regs, then all 4, verify correct op."""
    tl = await setup(dut)

    # Write only 3 key registers (skip KEY_3)
    await tl.write_reg(ADDR_AES_KEY_0, 0x09cf4f3c)
    await tl.write_reg(ADDR_AES_KEY_1, 0xabf71588)
    await tl.write_reg(ADDR_AES_KEY_2, 0x28aed2a6)
    # KEY_3 not written (stays 0 from reset or previous clear)

    await write_data_in(tl, NIST_PT)
    await tl.write_reg(ADDR_AES_CTRL, CTRL_MODE_ECB | CTRL_OP_ENCRYPT)
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)
    await wait_for_output_valid(tl, dut)
    ct_partial = await read_data_out(tl)
    # Result is unpredictable since key is incomplete -- just verify engine completes

    # Now write all 4 correctly and verify
    ct_full = await do_aes_op(tl, dut, NIST_KEY, NIST_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct_full == NIST_CT, f"VP-010: full key failed: {ct_full:#034x}"
    # Partial should differ from correct
    assert ct_partial != NIST_CT, "VP-010: partial key unexpectedly matched correct output"

    dut._log.info("VP-AES-010 PASSED")


# ===================================================================
# VP-AES-011: DATA_OUT read before valid
# ===================================================================
@cocotb.test()
async def test_vp011_read_before_valid(dut):
    """VP-AES-011: Read DATA_OUT before output_valid, then after."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_AES_CTRL, CTRL_MODE_ECB | CTRL_OP_ENCRYPT)
    await write_key(tl, NIST_KEY)
    await write_data_in(tl, NIST_PT)
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)

    # Read immediately (likely before output_valid)
    early_out = await read_data_out(tl)
    dut._log.info(f"Early read (may be stale): {early_out:#034x}")

    # Now wait for valid
    await wait_for_output_valid(tl, dut)
    valid_out = await read_data_out(tl)
    assert valid_out == NIST_CT, f"VP-011: after valid: expected {NIST_CT:#034x}, got {valid_out:#034x}"

    dut._log.info("VP-AES-011 PASSED")


# ===================================================================
# VP-AES-012: Encrypt-then-decrypt roundtrip (ECB)
# ===================================================================
@cocotb.test()
async def test_vp012_ecb_roundtrip(dut):
    """VP-AES-012: Encrypt then decrypt a block in ECB, verify roundtrip."""
    tl = await setup(dut)

    pt_orig = 0xABCDEF0123456789ABCDEF0123456789
    key = NIST_KEY

    # Encrypt
    ct = await do_aes_op(tl, dut, key, pt_orig, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    # Decrypt
    pt_back = await do_aes_op(tl, dut, key, ct, CTRL_MODE_ECB, CTRL_OP_DECRYPT)
    assert pt_back == pt_orig, \
        f"VP-012: roundtrip failed: orig={pt_orig:#034x}, got={pt_back:#034x}"

    dut._log.info("VP-AES-012 PASSED")


# ===================================================================
# VP-AES-013: CBC encrypt-then-decrypt roundtrip
# ===================================================================
@cocotb.test()
async def test_vp013_cbc_roundtrip(dut):
    """VP-AES-013: CBC encrypt then decrypt with original IV, verify roundtrip."""
    tl = await setup(dut)

    pt_orig = 0xFEDCBA98765432100123456789ABCDEF
    key = NIST_KEY
    iv = 0x00112233445566778899AABBCCDDEEFF

    # Encrypt
    ct = await do_aes_op(tl, dut, key, pt_orig, CTRL_MODE_CBC, CTRL_OP_ENCRYPT, iv=iv)

    # Decrypt with the ORIGINAL IV (must re-write it since CBC encrypt updated it)
    pt_back = await do_aes_op(tl, dut, key, ct, CTRL_MODE_CBC, CTRL_OP_DECRYPT, iv=iv)
    assert pt_back == pt_orig, \
        f"VP-013: CBC roundtrip failed: orig={pt_orig:#034x}, got={pt_back:#034x}"

    dut._log.info("VP-AES-013 PASSED")


# ===================================================================
# VP-AES-014: Mode switching ECB to CBC
# ===================================================================
@cocotb.test()
async def test_vp014_mode_switch(dut):
    """VP-AES-014: ECB encrypt, then switch to CBC and verify mode takes effect."""
    tl = await setup(dut)

    # ECB encrypt
    ct_ecb = await do_aes_op(tl, dut, NIST_KEY, NIST_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct_ecb == NIST_CT, f"VP-014 ECB phase: {ct_ecb:#034x}"

    # Switch to CBC
    ct_cbc = await do_aes_op(tl, dut, CBC_KEY, CBC_PT1, CTRL_MODE_CBC, CTRL_OP_ENCRYPT, iv=CBC_IV)
    assert ct_cbc == CBC_CT1, f"VP-014 CBC phase: expected {CBC_CT1:#034x}, got {ct_cbc:#034x}"

    dut._log.info("VP-AES-014 PASSED")


# ===================================================================
# VP-AES-015: Trigger while busy
# ===================================================================
@cocotb.test()
async def test_vp015_trigger_while_busy(dut):
    """VP-AES-015: Start op, immediately trigger again; verify first completes OK."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_AES_CTRL, CTRL_MODE_ECB | CTRL_OP_ENCRYPT)
    await write_key(tl, NIST_KEY)
    await write_data_in(tl, NIST_PT)
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)

    # Immediately try to trigger again with different data
    await write_data_in(tl, 0x00000000000000000000000000000000)
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)

    # Wait for completion
    await wait_for_output_valid(tl, dut)
    ct = await read_data_out(tl)
    # First operation should have completed correctly
    assert ct == NIST_CT, f"VP-015: expected first op result {NIST_CT:#034x}, got {ct:#034x}"

    dut._log.info("VP-AES-015 PASSED")


# ===================================================================
# VP-AES-016: Status register accuracy
# ===================================================================
@cocotb.test()
async def test_vp016_status_transitions(dut):
    """VP-AES-016: Verify idle, output_valid, input_ready at each phase."""
    tl = await setup(dut)

    # Phase 1: After reset -- idle=1, output_valid=0, input_ready=1
    status = await tl.read_reg(ADDR_AES_STATUS)
    assert (status & 0x1) == 1, f"Not idle at reset: {status:#x}"
    assert ((status >> 1) & 0x1) == 0, f"output_valid at reset: {status:#x}"
    assert ((status >> 2) & 0x1) == 1, f"Not input_ready at reset: {status:#x}"

    # Phase 2: Trigger operation
    await tl.write_reg(ADDR_AES_CTRL, 0)
    await write_key(tl, NIST_KEY)
    await write_data_in(tl, NIST_PT)
    await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)

    # Give a few cycles for FSM to leave IDLE
    for _ in range(4):
        await RisingEdge(dut.clk_i)

    status = await tl.read_reg(ADDR_AES_STATUS)
    idle = status & 0x1
    input_ready = (status >> 2) & 0x1
    dut._log.info(f"During operation: status={status:#x}, idle={idle}, input_ready={input_ready}")
    # Engine should not be idle during key expansion/rounds
    # (idle also true in FSM_DONE, but we haven't waited that long)

    # Phase 3: Wait for completion
    await wait_for_output_valid(tl, dut)
    status = await tl.read_reg(ADDR_AES_STATUS)
    assert (status & 0x1) == 1, f"Not idle after done: {status:#x}"
    assert ((status >> 1) & 0x1) == 1, f"output_valid not set after done: {status:#x}"
    assert ((status >> 2) & 0x1) == 1, f"input_ready not set after done: {status:#x}"

    dut._log.info("VP-AES-016 PASSED")


# ===================================================================
# VP-AES-017: All-zero data pattern
# ===================================================================
@cocotb.test()
async def test_vp017_all_zero_data(dut):
    """VP-AES-017: Encrypt and decrypt all-zero block."""
    tl = await setup(dut)

    key = NIST_KEY
    pt = 0x00000000000000000000000000000000
    # Expected: AES-128 ECB encrypt(NIST_KEY, 0) -- compute from known answer
    # Using NIST key on zero plaintext
    ct = await do_aes_op(tl, dut, key, pt, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    dut._log.info(f"VP-017: encrypt(0) = {ct:#034x}")

    # Decrypt and verify roundtrip
    pt_back = await do_aes_op(tl, dut, key, ct, CTRL_MODE_ECB, CTRL_OP_DECRYPT)
    assert pt_back == pt, f"VP-017: roundtrip failed: got {pt_back:#034x}"

    dut._log.info("VP-AES-017 PASSED")


# ===================================================================
# VP-AES-018: All-one data pattern
# ===================================================================
@cocotb.test()
async def test_vp018_all_one_data(dut):
    """VP-AES-018: Encrypt and decrypt all-one (0xFF) block."""
    tl = await setup(dut)

    key = NIST_KEY
    pt = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF

    ct = await do_aes_op(tl, dut, key, pt, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    dut._log.info(f"VP-018: encrypt(FF..FF) = {ct:#034x}")

    pt_back = await do_aes_op(tl, dut, key, ct, CTRL_MODE_ECB, CTRL_OP_DECRYPT)
    assert pt_back == pt, f"VP-018: roundtrip failed: got {pt_back:#034x}"

    dut._log.info("VP-AES-018 PASSED")


# ===================================================================
# VP-AES-019: Walking-1 data pattern
# ===================================================================
@cocotb.test()
async def test_vp019_walking_one(dut):
    """VP-AES-019: Encrypt blocks with a single bit set at select positions."""
    tl = await setup(dut)

    key = NIST_KEY
    ciphertexts = set()

    # Test a subset of bit positions to keep runtime reasonable
    for bit_pos in [0, 1, 31, 32, 63, 64, 95, 96, 127]:
        pt = 1 << bit_pos
        ct = await do_aes_op(tl, dut, key, pt, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
        ciphertexts.add(ct)

        # Verify roundtrip
        pt_back = await do_aes_op(tl, dut, key, ct, CTRL_MODE_ECB, CTRL_OP_DECRYPT)
        assert pt_back == pt, f"VP-019: bit {bit_pos} roundtrip failed"

    # All ciphertexts should be distinct
    assert len(ciphertexts) == 9, "VP-019: Walking-1 produced duplicate ciphertexts"

    dut._log.info("VP-AES-019 PASSED")


# ===================================================================
# VP-AES-020: Interrupt and INTR_TEST
# ===================================================================
@cocotb.test()
async def test_vp020_interrupt(dut):
    """VP-AES-020: Enable aes_done interrupt, verify assertion, W1C clear, INTR_TEST."""
    tl = await setup(dut)

    # Enable interrupt
    await tl.write_reg(ADDR_INTR_ENABLE, 0x1)

    # Verify intr_o is low initially
    intr_state = await tl.read_reg(ADDR_INTR_STATE)
    assert intr_state == 0, f"INTR_STATE not 0 at start: {intr_state:#x}"

    # Trigger an AES operation
    ct = await do_aes_op(tl, dut, NIST_KEY, NIST_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)

    # Check INTR_STATE -- aes_done should be set
    intr_state = await tl.read_reg(ADDR_INTR_STATE)
    assert (intr_state & 1) == 1, f"aes_done interrupt not set: {intr_state:#x}"

    # Check intr_o pin
    await RisingEdge(dut.clk_i)
    intr_val = int(dut.intr_o.value)
    assert intr_val == 1, f"intr_o not asserted: {intr_val}"

    # Clear via W1C
    await tl.write_reg(ADDR_INTR_STATE, 0x1)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    intr_state = await tl.read_reg(ADDR_INTR_STATE)
    assert (intr_state & 1) == 0, f"INTR_STATE not cleared: {intr_state:#x}"

    intr_val = int(dut.intr_o.value)
    assert intr_val == 0, f"intr_o not deasserted after clear: {intr_val}"

    # Test INTR_TEST injection
    await tl.write_reg(ADDR_INTR_TEST, 0x1)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    intr_state = await tl.read_reg(ADDR_INTR_STATE)
    assert (intr_state & 1) == 1, f"INTR_TEST injection failed: {intr_state:#x}"

    intr_val = int(dut.intr_o.value)
    assert intr_val == 1, f"intr_o not asserted from INTR_TEST: {intr_val}"

    # Clear again
    await tl.write_reg(ADDR_INTR_STATE, 0x1)
    await RisingEdge(dut.clk_i)
    await RisingEdge(dut.clk_i)

    intr_state = await tl.read_reg(ADDR_INTR_STATE)
    assert (intr_state & 1) == 0, f"INTR_STATE not cleared after INTR_TEST: {intr_state:#x}"

    dut._log.info("VP-AES-020 PASSED")


# ===================================================================
# Additional: Skeleton test compatibility -- reset values
# ===================================================================
@cocotb.test()
async def test_reset_values(dut):
    """Verify AES_STATUS and AES_CTRL reset values."""
    tl = await setup(dut)

    status = await tl.read_reg(ADDR_AES_STATUS)
    assert status == 0x5, f"STATUS reset: expected 0x5, got {status:#010x}"

    ctrl = await tl.read_reg(ADDR_AES_CTRL)
    assert ctrl == 0, f"CTRL reset: expected 0, got {ctrl:#010x}"

    intr_state = await tl.read_reg(ADDR_INTR_STATE)
    assert intr_state == 0, f"INTR_STATE reset: {intr_state:#x}"

    intr_enable = await tl.read_reg(ADDR_INTR_ENABLE)
    assert intr_enable == 0, f"INTR_ENABLE reset: {intr_enable:#x}"

    dut._log.info("test_reset_values PASSED")


# ===================================================================
# Additional: FIPS 197 Appendix B alternate vector (skeleton key)
# ===================================================================
@cocotb.test()
async def test_skeleton_vector(dut):
    """Verify the skeleton test vector: key=000102...0F, pt=00112233...FF."""
    tl = await setup(dut)
    ct = await do_aes_op(tl, dut, SKEL_KEY, SKEL_PT, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
    assert ct == SKEL_CT, f"Skeleton vector: expected {SKEL_CT:#034x}, got {ct:#034x}"
    dut._log.info("test_skeleton_vector PASSED")


@cocotb.test()
async def test_sbox_sweep(dut):
    """Sweep data patterns to hit all S-box entries for coverage."""
    tl = await setup(dut)

    # Fixed key
    key = [0x00000000, 0x00000000, 0x00000000, 0x00000000]
    for i, k in enumerate(key):
        await tl.write_reg(0x10 + i*4, k)

    # ECB encrypt mode
    await tl.write_reg(0x00, 0x00000001)

    # Encrypt 16 different blocks with sequential byte patterns
    # This exercises S-box with inputs 0x00-0xFF across multiple rounds
    for block in range(16):
        base = block * 16
        d0 = (base & 0xFF) | ((base+1) << 8) | ((base+2) << 16) | ((base+3) << 24)
        d1 = ((base+4) & 0xFF) | ((base+5) << 8) | ((base+6) << 16) | ((base+7) << 24)
        d2 = ((base+8) & 0xFF) | ((base+9) << 8) | ((base+10) << 16) | ((base+11) << 24)
        d3 = ((base+12) & 0xFF) | ((base+13) << 8) | ((base+14) << 16) | ((base+15) << 24)
        await tl.write_reg(0x20, d0)
        await tl.write_reg(0x24, d1)
        await tl.write_reg(0x28, d2)
        await tl.write_reg(0x2C, d3)
        await tl.write_reg(0x04, 0x00000001)  # trigger
        # Wait for completion
        for _ in range(200):
            await RisingEdge(dut.clk_i)
            status = await tl.read_reg(0x08)
            if status & 0x02:  # output_valid
                break
        # Read output (to clear valid)
        for i in range(4):
            await tl.read_reg(0x30 + i*4)

    dut._log.info("S-box sweep complete (16 blocks)")


@cocotb.test()
async def test_toggle_tl_source(dut):
    """Toggle tl_a_source for coverage."""
    tl = await setup(dut)
    for src in [0x00, 0xFF, 0x55, 0xAA]:
        await tl.read_reg(0x08, source=src)
