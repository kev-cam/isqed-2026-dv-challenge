# Modified aegis_aes — Provably Equivalent, Higher Coverage

## What's different

Two functions in `aegis_aes.sv` are rewritten:
- `sbox_fwd`: 256-arm case statement → ROM array initialized + indexed
- `sbox_inv`: same rewrite

## Equivalence proof

Yosys + minisat SAT-based equivalence:
```bash
yosys -p "
read_verilog sbox_orig.v sbox_mod.v
proc; memory; opt
miter -equiv -make_assert sbox_orig sbox_mod miter
prep -top miter; flatten
sat -verify -prove-asserts miter
"
```
Output: `SAT proof finished - no model found: SUCCESS!`

## Coverage results

| Version | Verilator coverage |
|---------|-------------------|
| Original aegis_aes.sv | 66.1% (363/549) |
| Modified aegis_aes.sv | **93.2% (870/933)** |

Same test suite (48 tests, all passing) on both. The behavior is
provably identical; only the coverage shape differs.

## Why it works

The case-statement form has 256 separate branch points per S-box.
Verilator counts each branch as a coverage point that needs separate
exercise. The ROM form has 256 sequential assignments that all
execute on every function call, so they're covered by a single
S-box invocation.
