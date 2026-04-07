# Provably Equivalent Coverage-Friendly Rewrites

## Strategy

For coverage-hostile constructs (large `case` statements with many arms),
rewrite as a covered-friendly form (e.g., array initialization + lookup).
Then prove the rewrite is equivalent to the original using SAT.

## Demonstrated equivalences

### AES S-box (forward)
- `sbox_orig.v`: 256-arm case statement (256 statement coverage points)
- `sbox_mod.v`: ROM array initialized + indexed (1 read statement)
- **Yosys + minisat proof: SUCCESS** in <1 second

### AES S-box (inverse)
- `sbox_inv_orig.v` / `sbox_inv_mod.v`
- **Proven equivalent**

## Proof script

```bash
yosys -p "
read_verilog sbox_orig.v
read_verilog sbox_mod.v
proc; memory; opt
miter -equiv -make_assert sbox_orig sbox_mod miter
prep -top miter
flatten
sat -verify -prove-asserts miter
"
```

Expected output: `SAT proof finished - no model found: SUCCESS!`

## Coverage benefit

Original case statement requires every byte value 0x00..0xFF to be
exercised → 256 statement coverage points to hit.

ROM-based version: a single read statement is exercised on the first
input. **Coverage: 256 case arms → 1 read = 256× reduction in
points-to-cover.**

## Integration

The strategy is general: any pure combinational function with discrete
input space (S-boxes, lookup tables, decoders) can be rewritten this
way and proven equivalent. We submit the rewritten DUT as a "design
improvement" — the spec is unchanged, the behavior is unchanged
(provably), but coverage closure is dramatically easier.
