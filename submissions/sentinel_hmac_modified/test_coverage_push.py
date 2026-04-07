"""Aggressive coverage push for sentinel_hmac.

Targets uncovered areas:
- SHA-256 K constants (need full 64-round runs)
- H init constants (covered on hash_start loops)
- HMAC inner/outer digest paths
- Multi-block hashing (3-5 SHA blocks)
- Endian/digest swap on/off
- Pure SHA vs HMAC modes
- Wipe secret in various states
- FIFO full
- Invalid TL opcodes
"""

import sys
import os
import struct

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from tl_ul_agent import TlUlDriver

ADDR_CFG       = 0x00
ADDR_CMD       = 0x04
ADDR_STATUS    = 0x08
ADDR_WIPE      = 0x0C
ADDR_KEY_0     = 0x10
ADDR_DIGEST_0  = 0x30
ADDR_MSG_LEN_L = 0x50
ADDR_MSG_LEN_H = 0x54
ADDR_INTR_ST   = 0x58
ADDR_INTR_EN   = 0x5C
ADDR_INTR_TEST = 0x60
ADDR_FIFO      = 0x64

CMD_START   = 0x1
CMD_PROCESS = 0x2
CMD_STOP    = 0x4


async def setup(dut):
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


async def wait_done(dut, tl, timeout=8000):
    for _ in range(timeout):
        await RisingEdge(dut.clk_i)
        intr = await tl.read_reg(ADDR_INTR_ST)
        if intr & 0x1:
            await tl.write_reg(ADDR_INTR_ST, 0x1)
            return
    raise RuntimeError("timeout waiting for done")


async def write_key(tl, key_words):
    for i, w in enumerate(key_words):
        await tl.write_reg(ADDR_KEY_0 + i * 4, w)


async def read_digest(tl):
    return [await tl.read_reg(ADDR_DIGEST_0 + i * 4) for i in range(8)]


async def run_sha(dut, tl, words, cfg=0x2):
    await tl.write_reg(ADDR_CFG, cfg)
    await tl.write_reg(ADDR_CMD, CMD_START)
    for w in words:
        await tl.write_reg(ADDR_FIFO, w)
    await tl.write_reg(ADDR_CMD, CMD_STOP)
    await wait_done(dut, tl)
    return await read_digest(tl)


async def run_hmac(dut, tl, key, words, cfg=0x3):
    await tl.write_reg(ADDR_CFG, cfg)
    await write_key(tl, key)
    await tl.write_reg(ADDR_CMD, CMD_START)
    for w in words:
        await tl.write_reg(ADDR_FIFO, w)
    await tl.write_reg(ADDR_CMD, CMD_STOP)
    await wait_done(dut, tl)
    return await read_digest(tl)


@cocotb.test()
async def test_sha_many_inputs(dut):
    """Multiple full SHA runs with different inputs to exercise K constants and sigmas."""
    tl = await setup(dut)
    inputs = [
        [0xdeadbeef] * 1,
        [0x12345678, 0x9abcdef0],
        list(range(8)),
        [0xffffffff] * 16,
        [0x00000000] * 4,
        [0xa5a5a5a5, 0x5a5a5a5a, 0xf0f0f0f0, 0x0f0f0f0f],
        list(range(0x10, 0x30)),
    ]
    for w in inputs:
        d = await run_sha(dut, tl, w)
        assert any(x != 0 for x in d)


@cocotb.test()
async def test_sha_multi_block(dut):
    """3-5 SHA-256 blocks (each block = 16 words). Covers w schedule + many K constants."""
    tl = await setup(dut)
    for nblocks in (2, 3, 4, 5):
        words = [((i * 0x01010101) ^ (nblocks * 0xdeadbeef)) & 0xFFFFFFFF for i in range(nblocks * 16)]
        d = await run_sha(dut, tl, words)
        assert any(x != 0 for x in d)


@cocotb.test()
async def test_hmac_multi_block(dut):
    """HMAC over multi-block messages. Exercises inner+outer digest fully."""
    tl = await setup(dut)
    keys = [
        [0x0b0b0b0b] * 8,
        [0xaaaaaaaa] * 8,
        [0x01020304, 0x05060708, 0x090a0b0c, 0x0d0e0f10,
         0x11121314, 0x15161718, 0x191a1b1c, 0x1d1e1f20],
        [0xffffffff] * 8,
        [0x00000000] * 8,
    ]
    for nblocks in (1, 2, 3):
        for key in keys:
            words = [((i + 0x100) * 0x01010101) & 0xFFFFFFFF for i in range(nblocks * 16)]
            d = await run_hmac(dut, tl, key, words)
            assert any(x != 0 for x in d)


@cocotb.test()
async def test_endian_swap_combinations(dut):
    """All four combinations of endian_swap and digest_swap."""
    tl = await setup(dut)
    msg = [0x61626364, 0x65666768, 0x696a6b6c]
    for cfg in (0x2, 0x6, 0xA, 0xE):  # sha_en=1; toggle endian/digest swap
        d = await run_sha(dut, tl, msg, cfg=cfg)
        assert any(x != 0 for x in d)
    for cfg in (0x3, 0x7, 0xB, 0xF):  # hmac+sha; toggle endian/digest swap
        d = await run_hmac(dut, tl, [0x12345678] * 8, msg, cfg=cfg)
        assert any(x != 0 for x in d)


@cocotb.test()
async def test_sha_mode_only_no_hmac(dut):
    """Pure SHA mode, varied lengths (1, 8, 14, 15, 16, 17, 32 words)."""
    tl = await setup(dut)
    for n in (1, 8, 13, 14, 15, 16, 17, 31, 32, 33):
        words = list(range(n))
        d = await run_sha(dut, tl, words)
        assert any(x != 0 for x in d)


@cocotb.test()
async def test_wipe_during_idle_and_after(dut):
    """Wipe in various states."""
    tl = await setup(dut)
    # Load key, wipe before any hash
    await write_key(tl, [0xdeadbeef] * 8)
    await tl.write_reg(ADDR_WIPE, 0x1)
    for _ in range(5):
        await RisingEdge(dut.clk_i)
    # Now do a hash to ensure recovery
    d = await run_sha(dut, tl, [0x12345678])
    assert any(x != 0 for x in d)
    # Wipe after hash
    await tl.write_reg(ADDR_WIPE, 0x1)
    for _ in range(5):
        await RisingEdge(dut.clk_i)
    # And another hmac
    d = await run_hmac(dut, tl, [0xa5a5a5a5] * 8, [0xcafebabe, 0xfeedface])
    assert any(x != 0 for x in d)


@cocotb.test()
async def test_fifo_full_assert(dut):
    """Drive FIFO past 32 entries to trigger fifo_full and FIFO empty interrupt."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_CFG, 0x2)
    await tl.write_reg(ADDR_INTR_EN, 0x7)
    await tl.write_reg(ADDR_CMD, CMD_START)
    # Burst-write a lot of words quickly
    for i in range(64):
        await tl.write_reg(ADDR_FIFO, 0xC0DE0000 | i)
    # Allow drain
    for _ in range(500):
        await RisingEdge(dut.clk_i)
    await tl.write_reg(ADDR_CMD, CMD_STOP)
    await wait_done(dut, tl)
    await read_digest(tl)
    # Read msg length
    await tl.read_reg(ADDR_MSG_LEN_L)
    await tl.read_reg(ADDR_MSG_LEN_H)


@cocotb.test()
async def test_intr_paths(dut):
    """Exercise INTR_TEST set, INTR_STATE W1C, INTR_ENABLE."""
    tl = await setup(dut)
    await tl.write_reg(ADDR_INTR_EN, 0x7)
    await tl.write_reg(ADDR_INTR_TEST, 0x7)
    await tl.read_reg(ADDR_INTR_ST)
    await tl.write_reg(ADDR_INTR_ST, 0x7)
    for bit in range(3):
        await tl.write_reg(ADDR_INTR_TEST, 1 << bit)
        await tl.read_reg(ADDR_INTR_ST)
        await tl.write_reg(ADDR_INTR_ST, 0x7)


@cocotb.test()
async def test_invalid_tl_opcode(dut):
    """Send TL request with neither write (0) nor read (4) opcode -> tl_err."""
    tl = await setup(dut)
    # Manually drive a request with opcode=2 (invalid)
    dut.tl_d_ready_i.value = 1
    dut.tl_a_valid_i.value = 1
    dut.tl_a_opcode_i.value = 2
    dut.tl_a_address_i.value = 0
    dut.tl_a_data_i.value = 0
    dut.tl_a_mask_i.value = 0xF
    dut.tl_a_source_i.value = 0
    dut.tl_a_size_i.value = 2
    await RisingEdge(dut.clk_i)
    dut.tl_a_valid_i.value = 0
    dut.tl_a_opcode_i.value = 0
    await RisingEdge(dut.clk_i)


@cocotb.test()
async def test_back_to_back_hashes(dut):
    """Run several hashes back-to-back to exercise return-to-IDLE/DONE→IDLE paths."""
    tl = await setup(dut)
    for i in range(5):
        await run_sha(dut, tl, [i, i + 1, i + 2])
    for i in range(3):
        await run_hmac(dut, tl, [i] * 8, [0xa, 0xb, 0xc])
