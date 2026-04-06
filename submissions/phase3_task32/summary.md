# Task 3.2: The Trace Detective -- Debug Summary

## Failure Overview Table

| Trace | DUT | Manifestation Cycle | Root Cause Cycle | Latency | Description |
|-------|-----|-------------------|-----------------|---------|-------------|
| 01 | warden_timer | 150 | 100 | ~50 | TOCTOU split-write: mtimecmp0 compared in intermediate state during 64-bit split write |
| 02 | nexus_uart | 500 | 490 | 10 | TX FIFO overflow writes to memory despite full flag; corrupts entry at wptr[4:0] index |
| 03 | citadel_spi | 300 | 295 | 5 | CS hold timing counter off-by-one: counts 0..csn_trail-1 instead of 0..csn_trail |
| 04 | aegis_aes | 200 | 164 | 36 | CBC mode IV register not auto-updated with C[N] after encrypting block N |
| 05 | rampart_i2c | 397 | 391 | 6 | Repeated START releases SCL before SDA setup is complete, creating false STOP on bus |

## Debug Methodology

### General Approach

For each trace, the debug process followed these steps:

1. **Read the assertion and spec requirement** to understand the expected behavior and the property being violated.
2. **Identify the manifestation cycle** from the assertion failure message.
3. **Examine signals at the manifestation cycle** in the CSV to confirm the failure symptom.
4. **Trace backward through signal dependencies**: find what drives the failing signal, then what drives that signal's inputs, working backward in time.
5. **Identify the divergence point**: the earliest cycle where actual behavior differs from expected behavior.
6. **Verify the root cause** by confirming that the identified mechanism fully explains the observed symptom.

### Per-Trace Notes

- **Trace 01**: Started from intr_state_0=1 at cycle 150, traced to timer0_expired, then to the mtimecmp0_q values. The key insight was that mtimecmp0_high remained 0x00000000 until the second write at cycle 150, making the comparator value much smaller than intended during the gap between the two writes.

- **Trace 02**: The CSV clearly shows tx_fifo_push=1 at cycles 490-492 while tx_fifo_full=1. The tx_fifo_rdata changes from 0x00 to 0x80 at cycle 491, confirming the memory corruption. The wptr stays at 0x20, proving the pointer is correctly gated but the memory write is not.

- **Trace 03**: Counted the SCLK periods in CS_HOLD state. The timing_cnt increments on clk_div_tick (every 5 cycles). With csn_trail=4, the counter reaches 3 at cycle 300 and timing_done asserts. The counter only counted 4 values (0,1,2,3) but the comparison fires at the count matching csn_trail-1 = 3 rather than csn_trail = 4.

- **Trace 04**: The iv_reg columns in the CSV are the smoking gun -- they never change from the original IV value across the entire trace, even after block 0 produces correct output at cycle 164. The missing iv_reg <= data_out assignment is evident.

- **Trace 05**: Traced the bus signals (scl_i, sda_i) cycle by cycle through the RSTART sequence. The critical window is cycles 391-396 where SCL releases, rises, and then SDA transitions -- creating the STOP-then-START pattern instead of a clean repeated START.

## Difficulty Assessment

**Hardest: Trace 04 (AES CBC IV)** -- The latency between root cause (cycle 164) and manifestation (cycle 200) spans an entire AES encryption (12 rounds). Understanding why the output is wrong requires knowledge of CBC mode chaining and the role of the IV register.

**Second hardest: Trace 01 (Timer TOCTOU)** -- The root cause is conceptually at cycle 100 (when the comparator is still at reset value), but the triggering event is the split write sequence spanning cycles 142-150. The interaction between the timer counter, comparator register, and interrupt logic across multiple clock domains makes this non-trivial.

**Moderate: Trace 05 (I2C RSTART)** -- Requires understanding the I2C bus protocol timing requirements and the open-drain signaling model. The STOP condition is only 1-2 cycles wide, easy to miss.

**Easier: Traces 02, 03** -- These have short cause-to-effect latency (5-10 cycles) and the CSV data directly shows the corruption or timing error without requiring deep protocol knowledge.
