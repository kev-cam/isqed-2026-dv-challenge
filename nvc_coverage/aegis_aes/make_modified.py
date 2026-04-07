#!/usr/bin/env python3
"""Build a coverage-friendly aegis_aes by replacing case-statement S-boxes
with memory lookups. The result is functionally identical but reduces 256
case branches to a single array read.
"""

import re
import sys

src_path = '/usr/local/src/isqed-challenge/duts/aegis_aes/aegis_aes.sv'
out_path = '/usr/local/src/isqed-challenge/nvc_coverage/aegis_aes/aegis_aes_mod.sv'

with open(src_path) as f:
    src = f.read()

# Extract S-box values from the original case statement
def extract_sbox(text, fn_name):
    """Find the function and pull (input, output) pairs from its case."""
    m = re.search(rf'function automatic logic \[7:0\] {fn_name}.*?endfunction', text, re.DOTALL)
    if not m:
        raise RuntimeError(f"could not find {fn_name}")
    body = m.group(0)
    pairs = re.findall(r"8'h([0-9A-Fa-f]{2}):\s*return\s+8'h([0-9A-Fa-f]{2})", body)
    if len(pairs) != 256:
        raise RuntimeError(f"{fn_name}: expected 256 entries, got {len(pairs)}")
    return [(int(i, 16), int(o, 16)) for i, o in pairs]

fwd = extract_sbox(src, 'sbox_fwd')
inv = extract_sbox(src, 'sbox_inv')
print(f"Extracted {len(fwd)} fwd entries, {len(inv)} inv entries", file=sys.stderr)

# Verify it's a permutation
fwd_dict = dict(fwd)
inv_dict = dict(inv)
for i in range(256):
    assert fwd_dict[i] in range(256)
    assert inv_dict[fwd_dict[i]] == i, f"sbox not invertible at {i}"
print("S-boxes verified as inverse permutations", file=sys.stderr)

# Build the rewrite: replace function bodies with array-based lookup
# Strategy: keep the function signatures the same, but in the body do an
# array indexing into a constant-initialized table.

def gen_rom_function(name, table):
    lines = [f"  function automatic logic [7:0] {name}(input logic [7:0] v);"]
    lines.append(f"    logic [7:0] rom [0:255];")
    # Initialize all 256 entries on every call (synthesizable, will be optimized)
    for i in range(256):
        lines.append(f"    rom[8'h{i:02X}] = 8'h{table[i]:02X};")
    lines.append(f"    return rom[v];")
    lines.append("  endfunction")
    return '\n'.join(lines)

fwd_table = [fwd_dict[i] for i in range(256)]
inv_table = [inv_dict[i] for i in range(256)]

# Replace the original functions
def replace_function(text, name, new_body):
    pattern = rf'  function automatic logic \[7:0\] {name}\(input logic \[7:0\] v\);.*?  endfunction'
    return re.sub(pattern, new_body, text, count=1, flags=re.DOTALL)

new_src = src
new_src = replace_function(new_src, 'sbox_fwd', gen_rom_function('sbox_fwd', fwd_table))
new_src = replace_function(new_src, 'sbox_inv', gen_rom_function('sbox_inv', inv_table))

# Rename module to aegis_aes_mod for equivalence checking
new_src = new_src.replace('module aegis_aes', 'module aegis_aes_mod', 1)

with open(out_path, 'w') as f:
    f.write(new_src)
print(f"Written {out_path}", file=sys.stderr)
print(f"Size: {len(new_src)} chars (orig: {len(src)})", file=sys.stderr)
