# Task 3.3: The Regression Medic -- Triage Summary

## Overview

35 of 200 regression tests failed. Analysis identified 5 distinct root-cause bugs across 5 DUTs. Each bug was clustered, root-caused, prioritized, and mapped to a proposed patch.

## Bug Summary

| Bucket | DUT | Tests | Bug | Patch |
|--------|-----|-------|-----|-------|
| 1 | warden_timer | 8 | Watchdog bark off-by-one (>= vs >) | patch_02 |
| 2 | citadel_spi | 6 | CPHA=1 sample/output edges not swapped | patch_03 |
| 3 | nexus_uart | 7 | RX oversampling divisor truncation drift | patch_01 |
| 4 | bastion_gpio | 8 | Masked output writes have no effect | patch_04 |
| 5 | sentinel_hmac | 6 | SHA-256 padding length byte-order error | patch_05 |

**Total: 35 failures = 8 + 6 + 7 + 8 + 6**

## Clustering Methodology

Failures were clustered by:

1. **DUT identity**: Each bug affects exactly one DUT, so DUT name is the first partition.
2. **Error signature similarity**: Within each DUT, failures share common error messages, signal values, and register states.
3. **Distinguishing signal**: Each cluster has a characteristic signal or register value that uniquely identifies it (e.g., all timer failures show WATCHDOG_COUNT == WATCHDOG_BARK_THRESH, all GPIO failures show DATA_OUT = 0x00000000 after writes to addr 0x28/0x2C).

## Patch Validation Summary

| Patch | Target Bug | Fixes Bug? | Regressions? | Recommendation |
|-------|-----------|-----------|--------------|----------------|
| patch_01 | Bucket 3 (UART RX) | Yes | No | Accept |
| patch_02 | Bucket 1 (Timer bark) | Yes | No | Accept |
| patch_03 | Bucket 2 (SPI CPHA) | Yes | No | Accept |
| patch_04 | Bucket 4 (GPIO masked) | Likely | Possible | Review -- tl_a_mask_i gating may be overly restrictive |
| patch_05 | Bucket 5 (HMAC padding) | Yes | No | Accept |

Four patches (01, 02, 03, 05) are clean fixes that address their respective root causes without side effects. Patch 04 fixes the GPIO masked write bug but introduces a tl_a_mask_i byte-enable check that could gate valid writes in edge cases where the TL-UL agent uses partial byte enables. Recommend running the full regression suite with patch 04 applied and verifying that all 165 previously-passing tests still pass.

## Priority Ranking Rationale

1. **Bucket 5 (HMAC, critical)**: Security-impacting -- wrong hash output for long messages breaks authentication.
2. **Bucket 2 (SPI, critical)**: Half of SPI modes non-functional -- CPHA=1 devices cannot communicate.
3. **Bucket 4 (GPIO, high)**: Masked writes completely broken -- lose atomic GPIO pin modification.
4. **Bucket 3 (UART, high)**: Silent data corruption on RX path for common baud rates.
5. **Bucket 1 (Timer, medium)**: Off-by-one in watchdog timing -- functionally minor impact.

## Key Observations

- All 5 bugs are deterministic (same seed always produces same failure), confirming they are RTL logic bugs, not race conditions.
- The HMAC and SPI bugs are the most impactful from a silicon perspective: one breaks security, the other breaks protocol compatibility.
- The GPIO bug (bucket 4) has the largest blast radius (8 tests) but is functionally less severe since direct writes still work.
- The timer bug is the easiest to fix and verify (single-line change, well-defined expected behavior).
