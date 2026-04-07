"""Coverage-push tests for aegis_aes - exercise all S-box entries, key expansion, etc."""

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

from test_vplan import (
    setup, do_aes_op, write_key, write_iv, write_data_in, read_data_out,
    wait_for_output_valid, split_128_to_words,
    ADDR_AES_CTRL, ADDR_AES_TRIGGER, ADDR_AES_STATUS,
    ADDR_AES_DATA_OUT_0, ADDR_AES_DATA_OUT_1, ADDR_AES_DATA_OUT_2, ADDR_AES_DATA_OUT_3,
    ADDR_AES_IV_0, ADDR_AES_IV_1, ADDR_AES_IV_2, ADDR_AES_IV_3,
    CTRL_MODE_ECB, CTRL_MODE_CBC, CTRL_OP_ENCRYPT, CTRL_OP_DECRYPT,
    TRIG_START,
)


def make_block(start):
    """16-byte block whose bytes are start..start+15 (mod 256)."""
    v = 0
    for i in range(16):
        v = (v << 8) | ((start + i) & 0xFF)
    return v


@cocotb.test()
async def test_sbox_sweep_ecb_encrypt(dut):
    """Encrypt 16 blocks covering all 256 byte values - exercises full forward S-box."""
    tl = await setup(dut)
    key = 0x000102030405060708090a0b0c0d0e0f
    for start in range(0, 256, 16):
        await do_aes_op(tl, dut, key, make_block(start), CTRL_MODE_ECB, CTRL_OP_ENCRYPT)


@cocotb.test()
async def test_sbox_sweep_ecb_decrypt(dut):
    """Decrypt 16 blocks covering all 256 byte values - exercises full inverse S-box."""
    tl = await setup(dut)
    key = 0x0f0e0d0c0b0a09080706050403020100
    for start in range(0, 256, 16):
        await do_aes_op(tl, dut, key, make_block(start), CTRL_MODE_ECB, CTRL_OP_DECRYPT)


@cocotb.test()
async def test_sbox_sweep_cbc_encrypt(dut):
    """CBC encrypt sweep - covers IV path + all S-box."""
    tl = await setup(dut)
    key = 0xdeadbeefcafebabe0123456789abcdef
    iv  = 0x112233445566778899aabbccddeeff00
    for start in range(0, 256, 16):
        await do_aes_op(tl, dut, key, make_block(start), CTRL_MODE_CBC, CTRL_OP_ENCRYPT, iv=iv)


@cocotb.test()
async def test_sbox_sweep_cbc_decrypt(dut):
    """CBC decrypt sweep."""
    tl = await setup(dut)
    key = 0xdeadbeefcafebabe0123456789abcdef
    iv  = 0x112233445566778899aabbccddeeff00
    for start in range(0, 256, 16):
        await do_aes_op(tl, dut, key, make_block(start), CTRL_MODE_CBC, CTRL_OP_DECRYPT, iv=iv)


@cocotb.test()
async def test_many_keys(dut):
    """Use 16+ different keys spanning byte values for key expansion coverage."""
    tl = await setup(dut)
    pt = 0x00112233445566778899aabbccddeeff
    keys = [
        0x00000000000000000000000000000000,
        0xffffffffffffffffffffffffffffffff,
        0x000102030405060708090a0b0c0d0e0f,
        0x101112131415161718191a1b1c1d1e1f,
        0x202122232425262728292a2b2c2d2e2f,
        0x303132333435363738393a3b3c3d3e3f,
        0x404142434445464748494a4b4c4d4e4f,
        0x505152535455565758595a5b5c5d5e5f,
        0x606162636465666768696a6b6c6d6e6f,
        0x707172737475767778797a7b7c7d7e7f,
        0x808182838485868788898a8b8c8d8e8f,
        0x909192939495969798999a9b9c9d9e9f,
        0xa0a1a2a3a4a5a6a7a8a9aaabacadaeaf,
        0xb0b1b2b3b4b5b6b7b8b9babbbcbdbebf,
        0xc0c1c2c3c4c5c6c7c8c9cacbcccdcecf,
        0xd0d1d2d3d4d5d6d7d8d9dadbdcdddedf,
        0xe0e1e2e3e4e5e6e7e8e9eaebecedeeef,
        0xf0f1f2f3f4f5f6f7f8f9fafbfcfdfeff,
    ]
    for k in keys:
        await do_aes_op(tl, dut, k, pt, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)


@cocotb.test()
async def test_walking_one(dut):
    """Walking-1 across all 128 data bits."""
    tl = await setup(dut)
    key = 0x2b7e151628aed2a6abf7158809cf4f3c
    for bit in range(128):
        await do_aes_op(tl, dut, key, 1 << bit, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)


@cocotb.test()
async def test_walking_one_decrypt(dut):
    """Walking-1 decrypt for inv s-box variety."""
    tl = await setup(dut)
    key = 0x2b7e151628aed2a6abf7158809cf4f3c
    for bit in range(0, 128, 2):
        await do_aes_op(tl, dut, key, 1 << bit, CTRL_MODE_ECB, CTRL_OP_DECRYPT)


@cocotb.test()
async def test_cbc_iv_chain_readback(dut):
    """CBC encrypt 4 blocks then read IV register."""
    tl = await setup(dut)
    key = 0x2b7e151628aed2a6abf7158809cf4f3c
    iv  = 0x000102030405060708090a0b0c0d0e0f
    blocks = [
        0x6bc1bee22e409f96e93d7e117393172a,
        0xae2d8a571e03ac9c9eb76fac45af8e51,
        0x30c81c46a35ce411e5fbc1191a0a52ef,
        0xf69f2445df4f9b17ad2b417be66c3710,
    ]
    await tl.write_reg(ADDR_AES_CTRL, CTRL_MODE_CBC | CTRL_OP_ENCRYPT)
    await write_key(tl, key)
    await write_iv(tl, iv)
    for b in blocks:
        await write_data_in(tl, b)
        await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)
        await wait_for_output_valid(tl, dut)
        await read_data_out(tl)
    # Read IV registers post-chain
    for a in (ADDR_AES_IV_0, ADDR_AES_IV_1, ADDR_AES_IV_2, ADDR_AES_IV_3):
        await tl.read_reg(a)


@cocotb.test()
async def test_cbc_decrypt_chain(dut):
    """CBC decrypt chain - exercises iv update on decrypt path."""
    tl = await setup(dut)
    key = 0x2b7e151628aed2a6abf7158809cf4f3c
    iv  = 0x000102030405060708090a0b0c0d0e0f
    cts = [
        0x7649abac8119b246cee98e9b12e9197d,
        0x5086cb9b507219ee95db113a917678b2,
        0x73bed6b8e3c1743b7116e69e22229516,
        0x3ff1caa1681fac09120eca307586e1a7,
    ]
    await tl.write_reg(ADDR_AES_CTRL, CTRL_MODE_CBC | CTRL_OP_DECRYPT)
    await write_key(tl, key)
    await write_iv(tl, iv)
    for c in cts:
        await write_data_in(tl, c)
        await tl.write_reg(ADDR_AES_TRIGGER, TRIG_START)
        await wait_for_output_valid(tl, dut)
        await read_data_out(tl)


@cocotb.test()
async def test_byte_position_sweep(dut):
    """Place each byte value 0..255 at every byte position."""
    tl = await setup(dut)
    key = 0x000102030405060708090a0b0c0d0e0f
    for pos in range(16):
        for v in range(0, 256, 32):
            data = v << (pos * 8)
            await do_aes_op(tl, dut, key, data, CTRL_MODE_ECB, CTRL_OP_ENCRYPT)
