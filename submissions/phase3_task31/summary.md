# Task 3.1: The Log Whisperer -- Failure Triage Summary

## Failure Triage Table

| Failure | DUT | Classification | Root Module | One-Line Summary |
|---------|-----|---------------|-------------|-----------------|
| 01 | nexus_uart | testbench_bug | nexus_uart | TB driver sends wrong parity for bytes with even popcount in EVEN mode |
| 02 | nexus_uart | functional_bug | nexus_uart | RX FIFO memory write not gated by full flag; overflow corrupts last entry |
| 03 | bastion_gpio | testbench_bug | bastion_gpio | TB expects 3 interrupts from rapid toggles without W1C clears between |
| 04 | warden_timer | functional_bug | warden_timer | Split 64-bit comparator write causes spurious interrupt (TOCTOU race) |
| 05 | citadel_spi | functional_bug | citadel_spi | CPHA=1 sample/output edge mux assigns same edges as CPHA=0 |
| 06 | aegis_aes | functional_bug | aegis_aes | Single-bit error in InvMixColumns produces wrong decrypt output |
| 07 | sentinel_hmac | functional_bug | sentinel_hmac | Multi-block SHA-256 padding length field has byte-order error |
| 08 | rampart_i2c | functional_bug | rampart_i2c | Host FSM continues after address NACK instead of issuing STOP |
| 09 | warden_timer | functional_bug | warden_timer | Watchdog bark uses >= comparison (off-by-one, fires at count=threshold) |
| 10 | rampart_i2c | functional_bug | rampart_i2c | Host timeout interrupt gated by tgt_stretch_needed, never fires on SCL stretch |

## Bug Clustering

The 10 failures represent 10 distinct issues. No two failures share the same root cause. However, several thematic clusters exist:

- **Timer issues (failures 04, 09)**: Both involve the warden_timer. Failure 04 is a TOCTOU race on 64-bit register writes; failure 09 is an off-by-one in the watchdog comparator. These are independent bugs.
- **UART issues (failures 01, 02)**: Failure 01 is a testbench bug (parity calculation), failure 02 is a DUT bug (FIFO overflow handling). Independent issues.
- **I2C issues (failures 08, 10)**: Both involve the rampart_i2c host FSM. Failure 08 is NACK handling; failure 10 is timeout interrupt gating. Different state machine paths.

## Cross-Cutting Observations

1. **8 of 10 failures are functional_bug, 2 are testbench_bug.** The testbench bugs (01, 03) share a pattern: the TB applies incorrect expectations for edge-case behavior that the DUT handles correctly (parity for even popcount, sticky interrupt semantics).

2. **Register access patterns are a common theme.** Failures 04 (split 64-bit write), 09 (comparison boundary), and 10 (timeout gating) all involve register-level behavior where the DUT's implementation disagrees with the specification or expected software usage model.

3. **Data integrity bugs are the most impactful.** Failures 02 (FIFO corruption), 06 (AES decrypt error), and 07 (HMAC hash corruption) affect data correctness and would cause silent data loss or security vulnerabilities in production.

4. **Benign warnings are prevalent.** Every log contains multiple UVM_WARNING messages that are not related to the actual failure (TL-UL response latency, clock jitter, source ID reuse, etc.). These serve as noise that must be filtered during triage.

## Confidence Assessment

**Highest confidence (0.95):**
- Failures 01, 03 (testbench bugs) -- the log evidence clearly shows the TB expectation is wrong and the DUT behavior is correct
- Failures 04, 08, 09 -- the log messages directly describe the failure mechanism with specific register/signal values

**Moderate confidence (0.85-0.90):**
- Failures 02, 05 -- the root cause mechanism is inferred from observed data corruption patterns; the exact RTL line would require source inspection
- Failures 06, 07, 10 -- the failure signatures are consistent with the identified root causes, but alternative mechanisms cannot be fully ruled out without RTL source analysis
