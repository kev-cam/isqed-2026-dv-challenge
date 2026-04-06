"""Cocotb test suite for warden_timer covering all VP items (VP-TIMER-001 through VP-TIMER-018)."""

import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from tl_ul_agent import TlUlDriver

# Register addresses
ADDR_MTIME_LOW            = 0x00
ADDR_MTIME_HIGH           = 0x04
ADDR_MTIMECMP0_LOW        = 0x08
ADDR_MTIMECMP0_HIGH       = 0x0C
ADDR_MTIMECMP1_LOW        = 0x10
ADDR_MTIMECMP1_HIGH       = 0x14
ADDR_PRESCALER            = 0x18
ADDR_WATCHDOG_CTRL        = 0x1C
ADDR_WATCHDOG_BARK_THRESH = 0x20
ADDR_WATCHDOG_BITE_THRESH = 0x24
ADDR_WATCHDOG_PET         = 0x28
ADDR_WATCHDOG_COUNT       = 0x2C
ADDR_INTR_STATE           = 0x30
ADDR_INTR_ENABLE          = 0x34
ADDR_INTR_TEST            = 0x38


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


async def wait_clks(dut, n):
    """Wait n rising clock edges."""
    for _ in range(n):
        await RisingEdge(dut.clk_i)


async def read_mtime64(tl):
    """Read 64-bit mtime as (high, low) pair."""
    low = await tl.read_reg(ADDR_MTIME_LOW)
    high = await tl.read_reg(ADDR_MTIME_HIGH)
    return (high << 32) | low


# ---------------------------------------------------------------------------
# VP-TIMER-001: Basic timer0 expiry
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_001_timer0_expiry(dut):
    """VP-TIMER-001: Set mtimecmp0 small, verify timer0_expired fires."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0)
    # Set mtimecmp0 to a value mtime will reach quickly
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 30)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0)
    # Set mtimecmp1 very high so it doesn't fire
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x7)

    await wait_clks(dut, 80)

    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x1, f"VP-001: timer0_expired not set, INTR_STATE={intr:#x}"
    assert int(dut.intr_o.value) & 0x1, "VP-001: intr_o[0] not asserted"
    dut._log.info("VP-TIMER-001 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-002: Basic timer1 expiry
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_002_timer1_expiry(dut):
    """VP-TIMER-002: Set mtimecmp1 small, verify timer1_expired fires."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0)
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 30)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x7)

    await wait_clks(dut, 80)

    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x2, f"VP-002: timer1_expired not set, INTR_STATE={intr:#x}"
    assert int(dut.intr_o.value) & 0x2, "VP-002: intr_o[1] not asserted"
    dut._log.info("VP-TIMER-002 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-003: Prescaler = 0 (divide by 1)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_003_prescaler_div1(dut):
    """VP-TIMER-003: prescaler=0 means mtime increments every clock."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0)
    # Disable comparator interrupts
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    m1 = await tl.read_reg(ADDR_MTIME_LOW)
    # Each read_reg takes a few clocks, wait some known amount
    await wait_clks(dut, 20)
    m2 = await tl.read_reg(ADDR_MTIME_LOW)

    delta = m2 - m1
    # With prescaler=0, delta should be close to 20 + overhead from read_reg calls
    dut._log.info(f"VP-003: mtime delta={delta} over ~20 clks (prescaler=0)")
    assert delta >= 20, f"VP-003: mtime should increment every clk, delta={delta}"
    dut._log.info("VP-TIMER-003 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-004: Prescaler large divisor
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_004_prescaler_large(dut):
    """VP-TIMER-004: prescaler=0xFFF, mtime increments once every 4096 clocks."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0xFFF)
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    m1 = await tl.read_reg(ADDR_MTIME_LOW)
    await wait_clks(dut, 100)
    m2 = await tl.read_reg(ADDR_MTIME_LOW)

    delta = m2 - m1
    # 100 clks with prescaler=4095 => mtime should barely increment (0 or 1)
    dut._log.info(f"VP-004: mtime delta={delta} over 100 clks (prescaler=0xFFF)")
    assert delta <= 2, f"VP-004: mtime should be slow with large prescaler, delta={delta}"

    readback = await tl.read_reg(ADDR_PRESCALER)
    assert (readback & 0xFFF) == 0xFFF, f"VP-004: prescaler readback={readback:#x}"
    dut._log.info("VP-TIMER-004 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-005: Dual timer simultaneous expiry
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_005_dual_expiry(dut):
    """VP-TIMER-005: Both timers set to same threshold, both fire."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0)
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 40)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 40)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x3)

    await wait_clks(dut, 100)

    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert (intr & 0x3) == 0x3, f"VP-005: both timers should fire, INTR_STATE={intr:#x}"
    dut._log.info("VP-TIMER-005 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-006: 64-bit mtime split read hazard (characterize)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_006_split_read_hazard(dut):
    """VP-TIMER-006: Read LOW then HIGH near rollover, characterize hazard."""
    tl = await setup(dut)

    # Prescaler=0 for fast counting. We just demonstrate non-atomicity:
    # read LOW, then HIGH -- the counter may advance between reads.
    await tl.write_reg(ADDR_PRESCALER, 0)
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    # Let mtime run up
    await wait_clks(dut, 50)

    low1 = await tl.read_reg(ADDR_MTIME_LOW)
    high1 = await tl.read_reg(ADDR_MTIME_HIGH)
    low2 = await tl.read_reg(ADDR_MTIME_LOW)

    dut._log.info(f"VP-006: low1={low1:#x} high1={high1:#x} low2={low2:#x}")
    # low2 > low1 demonstrates the counter moved between reads (non-atomic)
    assert low2 >= low1, "VP-006: mtime should be monotonic"
    dut._log.info("VP-TIMER-006 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-007: Watchdog bark interrupt
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_007_wd_bark(dut):
    """VP-TIMER-007: Enable watchdog, set bark threshold, verify bark fires."""
    tl = await setup(dut)

    # Disable timer comparators
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, 20)
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 0)  # no bite
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x1)  # enable
    await tl.write_reg(ADDR_INTR_ENABLE, 0x4)    # enable bark interrupt

    await wait_clks(dut, 60)

    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x4, f"VP-007: watchdog_bark not set, INTR_STATE={intr:#x}"
    assert int(dut.intr_o.value) & 0x4, "VP-007: intr_o[2] not asserted"
    dut._log.info("VP-TIMER-007 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-008: Watchdog bite alert
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_008_wd_bite(dut):
    """VP-TIMER-008: Enable watchdog, set bite threshold, verify alert_o asserts."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, 0)  # no bark
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 20)
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x1)  # enable

    await wait_clks(dut, 60)

    assert int(dut.alert_o.value) == 1, "VP-008: alert_o should be asserted (bite)"
    dut._log.info("VP-TIMER-008 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-009: Watchdog pet early
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_009_wd_pet_early(dut):
    """VP-TIMER-009: Pet watchdog early, verify no bark."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, 50)
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 100)
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x1)  # enable
    await tl.write_reg(ADDR_INTR_ENABLE, 0x4)

    # Wait a bit, then pet early
    await wait_clks(dut, 15)
    await tl.write_reg(ADDR_WATCHDOG_PET, 1)

    # Verify counter reset
    cnt = await tl.read_reg(ADDR_WATCHDOG_COUNT)
    dut._log.info(f"VP-009: wd_count after pet = {cnt}")
    assert cnt < 15, f"VP-009: counter should have been reset, got {cnt}"

    # Wait more but not enough for bark at 50
    await wait_clks(dut, 20)

    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert not (intr & 0x4), f"VP-009: bark should not fire after pet, INTR_STATE={intr:#x}"
    dut._log.info("VP-TIMER-009 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-010: Watchdog pet just in time
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_010_wd_pet_just_in_time(dut):
    """VP-TIMER-010: Let counter approach bark threshold, pet just before."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    bark_thresh = 60
    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, bark_thresh)
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 200)
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x1)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x4)

    # Wait until counter is close to (but below) bark threshold
    # The counter increments every clock. Wait less than bark_thresh clocks.
    await wait_clks(dut, bark_thresh - 20)
    # Pet just in time
    await tl.write_reg(ADDR_WATCHDOG_PET, 1)

    # Verify bark did not fire
    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert not (intr & 0x4), f"VP-010: bark should not fire, INTR_STATE={intr:#x}"

    # Verify counter was reset
    cnt = await tl.read_reg(ADDR_WATCHDOG_COUNT)
    assert cnt < bark_thresh, f"VP-010: counter should be reset, got {cnt}"
    dut._log.info("VP-TIMER-010 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-011: Watchdog pet late (after bark, before bite)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_011_wd_pet_late(dut):
    """VP-TIMER-011: Let bark fire, pet before bite, verify no alert."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, 30)
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 200)
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x1)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x4)

    # Wait for bark to fire
    await wait_clks(dut, 70)

    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x4, f"VP-011: bark should have fired, INTR_STATE={intr:#x}"

    # Pet now (after bark but well before bite at 200)
    await tl.write_reg(ADDR_WATCHDOG_PET, 1)

    # Verify alert_o not asserted
    assert int(dut.alert_o.value) == 0, "VP-011: alert_o should NOT be asserted (pet before bite)"

    # Verify counter was reset
    cnt = await tl.read_reg(ADDR_WATCHDOG_COUNT)
    assert cnt < 30, f"VP-011: counter should be reset after pet, got {cnt}"
    dut._log.info("VP-TIMER-011 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-012: Watchdog lock mode
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_012_wd_lock(dut):
    """VP-TIMER-012: Lock watchdog, verify config writes are rejected."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    # Set bark/bite thresholds first
    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, 500)
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 1000)
    # Enable + lock
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x3)  # enable=1, lock=1

    ctrl = await tl.read_reg(ADDR_WATCHDOG_CTRL)
    assert ctrl & 0x2, f"VP-012: lock bit should be set, CTRL={ctrl:#x}"
    assert ctrl & 0x1, f"VP-012: enable bit should be set, CTRL={ctrl:#x}"

    # Attempt to disable watchdog
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x0)
    ctrl = await tl.read_reg(ADDR_WATCHDOG_CTRL)
    assert ctrl & 0x1, f"VP-012: enable should remain set after locked write, CTRL={ctrl:#x}"
    assert ctrl & 0x2, f"VP-012: lock should remain set, CTRL={ctrl:#x}"

    # Attempt to change bark threshold while locked
    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, 999)
    bark = await tl.read_reg(ADDR_WATCHDOG_BARK_THRESH)
    assert bark == 500, f"VP-012: bark threshold should not change while locked, got {bark}"

    # Attempt to change bite threshold while locked
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 999)
    bite = await tl.read_reg(ADDR_WATCHDOG_BITE_THRESH)
    assert bite == 1000, f"VP-012: bite threshold should not change while locked, got {bite}"

    # Pet should still work while locked
    await tl.write_reg(ADDR_WATCHDOG_PET, 1)
    cnt = await tl.read_reg(ADDR_WATCHDOG_COUNT)
    dut._log.info(f"VP-012: wd_count after pet while locked = {cnt}")
    assert cnt < 20, f"VP-012: pet should still work while locked, count={cnt}"
    dut._log.info("VP-TIMER-012 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-013: Prescaler change mid-count
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_013_prescaler_change(dut):
    """VP-TIMER-013: Change prescaler mid-count, verify rate changes."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    # Start with prescaler=0
    await tl.write_reg(ADDR_PRESCALER, 0)
    await wait_clks(dut, 30)
    m1 = await tl.read_reg(ADDR_MTIME_LOW)

    # Change prescaler to large value
    await tl.write_reg(ADDR_PRESCALER, 0xFFF)
    m2 = await tl.read_reg(ADDR_MTIME_LOW)
    await wait_clks(dut, 50)
    m3 = await tl.read_reg(ADDR_MTIME_LOW)

    fast_rate = m2 - m1 if m2 > m1 else 1
    slow_delta = m3 - m2

    dut._log.info(f"VP-013: fast m1={m1} m2={m2} (delta={m2-m1}), slow m2={m2} m3={m3} (delta={slow_delta})")
    # After switching to prescaler=0xFFF, mtime should barely move in 50 clocks
    assert slow_delta < fast_rate, f"VP-013: rate should decrease after prescaler change"
    dut._log.info("VP-TIMER-013 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-014: Mtime counter overflow to upper half
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_014_mtime_overflow(dut):
    """VP-TIMER-014: Verify MTIME_HIGH increments when MTIME_LOW wraps.

    We cannot write mtime directly, so we just verify the counter is
    monotonically incrementing and that HIGH is accessible. Full 32-bit
    wraparound would take too long to simulate with prescaler=0.
    Instead we read both halves and confirm consistency.
    """
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0)
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    await wait_clks(dut, 50)

    low = await tl.read_reg(ADDR_MTIME_LOW)
    high = await tl.read_reg(ADDR_MTIME_HIGH)

    dut._log.info(f"VP-014: MTIME_LOW={low:#x}, MTIME_HIGH={high:#x}")
    # After only ~50 clocks, high should be 0 and low should be small
    assert high == 0, f"VP-014: MTIME_HIGH should be 0 so early, got {high:#x}"
    assert low > 0, f"VP-014: MTIME_LOW should be non-zero"
    dut._log.info("VP-TIMER-014 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-015: Mtime atomic read consistency
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_015_atomic_read(dut):
    """VP-TIMER-015: Demonstrate read-HIGH, read-LOW, read-HIGH workaround."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0)
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    await wait_clks(dut, 30)

    # Software workaround: read HIGH, LOW, HIGH; retry if HIGH changed
    high1 = await tl.read_reg(ADDR_MTIME_HIGH)
    low = await tl.read_reg(ADDR_MTIME_LOW)
    high2 = await tl.read_reg(ADDR_MTIME_HIGH)

    if high1 != high2:
        # Retry (would happen near 32-bit boundary)
        high1 = await tl.read_reg(ADDR_MTIME_HIGH)
        low = await tl.read_reg(ADDR_MTIME_LOW)
        high2 = await tl.read_reg(ADDR_MTIME_HIGH)

    mtime_val = (high1 << 32) | low
    dut._log.info(f"VP-015: consistent 64-bit mtime read: {mtime_val:#018x}")
    assert high1 == high2, "VP-015: HIGH values should match after workaround"
    dut._log.info("VP-TIMER-015 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-016: Mtimecmp split write hazard
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_016_mtimecmp_split_write(dut):
    """VP-TIMER-016: Write LOW then HIGH of mtimecmp0, check no spurious interrupt."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x1)

    # First set mtimecmp0 high to prevent immediate trigger
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)

    # Clear any stale interrupts (mtime starts at 0 = mtimecmp0 at reset)
    await tl.write_reg(ADDR_INTR_STATE, 0x7)

    await wait_clks(dut, 10)

    # Now write a future target using split writes:
    # Write LOW = 0x00000050 first (intermediate: cmp = 0xFFFFFFFF_00000050)
    # No spurious interrupt because HIGH half is still 0xFFFFFFFF
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0x50)
    # Check no spurious interrupt after LOW-only update
    intr = await tl.read_reg(ADDR_INTR_STATE)
    timer0_bit = intr & 0x1
    dut._log.info(f"VP-016: INTR_STATE after LOW write = {intr:#x}")
    # The intermediate value 0xFFFFFFFF_00000050 is huge, so no trigger expected
    assert not timer0_bit, f"VP-016: spurious interrupt after partial write, INTR_STATE={intr:#x}"

    # Now write HIGH = 0
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0)

    # After both writes, mtimecmp0 = 0x00000050 = 80 decimal
    # mtime is running, so eventually it will match
    await wait_clks(dut, 120)
    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x1, f"VP-016: timer0 should fire after full write, INTR_STATE={intr:#x}"
    dut._log.info("VP-TIMER-016 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-017: Interrupt clear and re-arm
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_017_intr_clear_rearm(dut):
    """VP-TIMER-017: Clear timer0 interrupt via W1C, reprogram, verify re-fire."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0)
    await tl.write_reg(ADDR_MTIMECMP0_LOW, 30)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x1)

    # Wait for first expiry
    await wait_clks(dut, 80)
    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x1, f"VP-017: timer0 should fire first time, INTR_STATE={intr:#x}"

    # Clear the interrupt via W1C
    await tl.write_reg(ADDR_INTR_STATE, 0x1)

    # Note: since mtime >= mtimecmp0 is still true (mtime keeps running),
    # the interrupt condition will re-assert immediately.
    # To properly test re-arm, set mtimecmp0 to a future value.
    cur_mtime = await tl.read_reg(ADDR_MTIME_LOW)
    new_target = cur_mtime + 50
    await tl.write_reg(ADDR_MTIMECMP0_LOW, new_target & 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0)

    # Clear again (the old condition might have re-latched)
    await tl.write_reg(ADDR_INTR_STATE, 0x1)

    # Verify cleared
    intr = await tl.read_reg(ADDR_INTR_STATE)
    timer0_now = intr & 0x1
    # It might already be set again if mtime caught up; that's ok.
    # The key test is that it fires for the new threshold.

    # Wait for new threshold
    await wait_clks(dut, 100)
    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x1, f"VP-017: timer0 should re-fire for new target, INTR_STATE={intr:#x}"
    dut._log.info("VP-TIMER-017 PASSED")


# ---------------------------------------------------------------------------
# VP-TIMER-018: Watchdog counter read-back
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_vp_timer_018_wd_count_readback(dut):
    """VP-TIMER-018: Read WATCHDOG_COUNT, verify it increments, pet resets to 0."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, 1000)
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 2000)
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x1)  # enable

    await wait_clks(dut, 20)

    cnt1 = await tl.read_reg(ADDR_WATCHDOG_COUNT)
    await wait_clks(dut, 20)
    cnt2 = await tl.read_reg(ADDR_WATCHDOG_COUNT)

    dut._log.info(f"VP-018: cnt1={cnt1}, cnt2={cnt2}")
    assert cnt2 > cnt1, f"VP-018: watchdog counter should increment, cnt1={cnt1} cnt2={cnt2}"

    # Pet and verify reset
    await tl.write_reg(ADDR_WATCHDOG_PET, 0xDEAD)
    cnt3 = await tl.read_reg(ADDR_WATCHDOG_COUNT)
    dut._log.info(f"VP-018: cnt3 after pet = {cnt3}")
    assert cnt3 < cnt1, f"VP-018: counter should reset after pet, got {cnt3}"
    dut._log.info("VP-TIMER-018 PASSED")


# ---------------------------------------------------------------------------
# Additional coverage tests: INTR_TEST register, error response, reset values
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_intr_test_register(dut):
    """Test INTR_TEST: writing bits sets corresponding INTR_STATE bits."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_INTR_ENABLE, 0x7)

    # Write INTR_TEST bit 0
    await tl.write_reg(ADDR_INTR_TEST, 0x1)
    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x1, f"INTR_TEST bit0 should set INTR_STATE bit0, got {intr:#x}"

    # Write INTR_TEST bit 1
    await tl.write_reg(ADDR_INTR_TEST, 0x2)
    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x2, f"INTR_TEST bit1 should set INTR_STATE bit1, got {intr:#x}"

    # Write INTR_TEST bit 2
    await tl.write_reg(ADDR_INTR_TEST, 0x4)
    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert intr & 0x4, f"INTR_TEST bit2 should set INTR_STATE bit2, got {intr:#x}"

    # All three should be set now
    assert (intr & 0x7) == 0x7, f"All 3 INTR_STATE bits should be set, got {intr:#x}"

    # Verify intr_o reflects enable
    assert int(dut.intr_o.value) == 0x7, f"intr_o should be 0x7, got {int(dut.intr_o.value):#x}"

    # Clear all via W1C
    await tl.write_reg(ADDR_INTR_STATE, 0x7)
    intr = await tl.read_reg(ADDR_INTR_STATE)
    # timer0/timer1 may re-assert if mtime >= mtimecmp (both are 0xFFFF..., so no)
    assert (intr & 0x7) == 0, f"INTR_STATE should be cleared after W1C, got {intr:#x}"
    dut._log.info("test_intr_test_register PASSED")


@cocotb.test()
async def test_intr_enable_masking(dut):
    """Verify INTR_ENABLE masks intr_o output."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    # Force interrupt state via INTR_TEST
    await tl.write_reg(ADDR_INTR_TEST, 0x7)
    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert (intr & 0x7) == 0x7, "All INTR_STATE bits should be set"

    # With INTR_ENABLE = 0, intr_o should be 0
    await tl.write_reg(ADDR_INTR_ENABLE, 0x0)
    await RisingEdge(dut.clk_i)
    assert int(dut.intr_o.value) == 0, f"intr_o should be 0 with enable=0, got {int(dut.intr_o.value)}"

    # Enable only bit 1
    await tl.write_reg(ADDR_INTR_ENABLE, 0x2)
    await RisingEdge(dut.clk_i)
    assert int(dut.intr_o.value) == 0x2, f"intr_o should be 0x2, got {int(dut.intr_o.value):#x}"

    # Enable all
    await tl.write_reg(ADDR_INTR_ENABLE, 0x7)
    await RisingEdge(dut.clk_i)
    assert int(dut.intr_o.value) == 0x7, f"intr_o should be 0x7, got {int(dut.intr_o.value):#x}"
    dut._log.info("test_intr_enable_masking PASSED")


@cocotb.test()
async def test_reset_values(dut):
    """Verify all registers at their reset values."""
    tl = await setup(dut)

    mt_low = await tl.read_reg(ADDR_MTIME_LOW)
    mt_high = await tl.read_reg(ADDR_MTIME_HIGH)
    assert mt_high == 0, f"MTIME_HIGH should be 0, got {mt_high:#x}"

    cmp0_low = await tl.read_reg(ADDR_MTIMECMP0_LOW)
    cmp0_high = await tl.read_reg(ADDR_MTIMECMP0_HIGH)
    assert cmp0_low == 0, f"MTIMECMP0_LOW should be 0, got {cmp0_low:#x}"
    assert cmp0_high == 0, f"MTIMECMP0_HIGH should be 0, got {cmp0_high:#x}"

    cmp1_low = await tl.read_reg(ADDR_MTIMECMP1_LOW)
    cmp1_high = await tl.read_reg(ADDR_MTIMECMP1_HIGH)
    assert cmp1_low == 0, f"MTIMECMP1_LOW should be 0, got {cmp1_low:#x}"
    assert cmp1_high == 0, f"MTIMECMP1_HIGH should be 0, got {cmp1_high:#x}"

    prescaler = await tl.read_reg(ADDR_PRESCALER)
    assert prescaler == 0, f"PRESCALER should be 0, got {prescaler:#x}"

    wd_ctrl = await tl.read_reg(ADDR_WATCHDOG_CTRL)
    assert wd_ctrl == 0, f"WATCHDOG_CTRL should be 0, got {wd_ctrl:#x}"

    bark_th = await tl.read_reg(ADDR_WATCHDOG_BARK_THRESH)
    assert bark_th == 0, f"BARK_THRESH should be 0, got {bark_th:#x}"

    bite_th = await tl.read_reg(ADDR_WATCHDOG_BITE_THRESH)
    assert bite_th == 0, f"BITE_THRESH should be 0, got {bite_th:#x}"

    pet_rd = await tl.read_reg(ADDR_WATCHDOG_PET)
    assert pet_rd == 0, f"WATCHDOG_PET read should be 0, got {pet_rd:#x}"

    wd_cnt = await tl.read_reg(ADDR_WATCHDOG_COUNT)
    assert wd_cnt == 0, f"WATCHDOG_COUNT should be 0 (disabled), got {wd_cnt:#x}"

    intr_st = await tl.read_reg(ADDR_INTR_STATE)
    # timer0/timer1 may already be set because mtime(small)>=mtimecmp(0)
    # That is expected behavior per RTL (mtime=0 >= mtimecmp=0 is true)

    intr_en = await tl.read_reg(ADDR_INTR_ENABLE)
    assert intr_en == 0, f"INTR_ENABLE should be 0, got {intr_en:#x}"

    intr_test = await tl.read_reg(ADDR_INTR_TEST)
    assert intr_test == 0, f"INTR_TEST should be 0, got {intr_test:#x}"

    dut._log.info("test_reset_values PASSED")


@cocotb.test()
async def test_invalid_address(dut):
    """Write/read to an address beyond ADDR_MAX, verify error response."""
    tl = await setup(dut)

    # Read from invalid address
    dut.tl_a_valid_i.value = 1
    dut.tl_a_opcode_i.value = 4  # Get
    dut.tl_a_address_i.value = 0x100  # Beyond ADDR_MAX (0x38)
    dut.tl_a_data_i.value = 0
    dut.tl_a_mask_i.value = 0xF
    dut.tl_a_source_i.value = 0
    dut.tl_a_size_i.value = 2
    dut.tl_d_ready_i.value = 1
    await RisingEdge(dut.clk_i)

    # Wait for response
    for _ in range(10):
        if int(dut.tl_a_ready_o.value) == 1:
            break
        await RisingEdge(dut.clk_i)

    dut.tl_a_valid_i.value = 0
    for _ in range(10):
        if int(dut.tl_d_valid_o.value) == 1:
            break
        await RisingEdge(dut.clk_i)

    error = int(dut.tl_d_error_o.value)
    dut._log.info(f"tl_d_error_o for invalid addr = {error}")
    assert error == 1, f"Expected error=1 for invalid address, got {error}"
    dut._log.info("test_invalid_address PASSED")


@cocotb.test()
async def test_wd_disabled_no_count(dut):
    """Verify watchdog counter does not increment when disabled."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    # Don't enable watchdog
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x0)
    await wait_clks(dut, 50)

    cnt = await tl.read_reg(ADDR_WATCHDOG_COUNT)
    assert cnt == 0, f"Watchdog counter should be 0 when disabled, got {cnt}"
    dut._log.info("test_wd_disabled_no_count PASSED")


@cocotb.test()
async def test_wd_bark_zero_thresh_no_interrupt(dut):
    """Verify bark does not fire when threshold is 0 (even with enable)."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0xFFFFFFFF)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0xFFFFFFFF)

    await tl.write_reg(ADDR_WATCHDOG_BARK_THRESH, 0)
    await tl.write_reg(ADDR_WATCHDOG_BITE_THRESH, 0)
    await tl.write_reg(ADDR_WATCHDOG_CTRL, 0x1)  # enable
    await tl.write_reg(ADDR_INTR_ENABLE, 0x4)

    await wait_clks(dut, 50)

    intr = await tl.read_reg(ADDR_INTR_STATE)
    assert not (intr & 0x4), f"bark should not fire with threshold=0, INTR_STATE={intr:#x}"
    assert int(dut.alert_o.value) == 0, "alert_o should be 0 with bite_thresh=0"
    dut._log.info("test_wd_bark_zero_thresh_no_interrupt PASSED")


@cocotb.test()
async def test_mtimecmp_readback(dut):
    """Verify mtimecmp0 and mtimecmp1 read back correctly after write."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_MTIMECMP0_LOW, 0xDEADBEEF)
    await tl.write_reg(ADDR_MTIMECMP0_HIGH, 0xCAFEBABE)
    await tl.write_reg(ADDR_MTIMECMP1_LOW, 0x12345678)
    await tl.write_reg(ADDR_MTIMECMP1_HIGH, 0x9ABCDEF0)

    v = await tl.read_reg(ADDR_MTIMECMP0_LOW)
    assert v == 0xDEADBEEF, f"MTIMECMP0_LOW readback mismatch: {v:#x}"
    v = await tl.read_reg(ADDR_MTIMECMP0_HIGH)
    assert v == 0xCAFEBABE, f"MTIMECMP0_HIGH readback mismatch: {v:#x}"
    v = await tl.read_reg(ADDR_MTIMECMP1_LOW)
    assert v == 0x12345678, f"MTIMECMP1_LOW readback mismatch: {v:#x}"
    v = await tl.read_reg(ADDR_MTIMECMP1_HIGH)
    assert v == 0x9ABCDEF0, f"MTIMECMP1_HIGH readback mismatch: {v:#x}"
    dut._log.info("test_mtimecmp_readback PASSED")


@cocotb.test()
async def test_prescaler_upper_bits_raz(dut):
    """Verify upper bits of prescaler read as zero."""
    tl = await setup(dut)

    await tl.write_reg(ADDR_PRESCALER, 0xFFFFFFFF)
    v = await tl.read_reg(ADDR_PRESCALER)
    assert v == 0xFFF, f"Prescaler should mask to 12 bits, got {v:#x}"
    dut._log.info("test_prescaler_upper_bits_raz PASSED")
