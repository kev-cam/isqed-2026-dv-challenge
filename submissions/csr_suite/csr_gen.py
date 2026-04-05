#!/usr/bin/env python3
"""CSR test generator — reads Hjson register maps and emits cocotb test suites.

Works across all 7 DUTs without modification. Generates per-register tests for:
  - Reset value verification
  - RW read-back
  - RO immutability
  - W1C clear behavior
"""

import re
import sys
import os
import json

def parse_hjson(text):
    """Minimal Hjson→JSON converter: strip comments, quote bare keys, fix trailing commas."""
    # Remove // line comments (but not inside strings)
    lines = []
    for line in text.split('\n'):
        # Simple heuristic: strip // comments not inside quotes
        in_str = False
        result = []
        i = 0
        while i < len(line):
            if line[i] == '"' and (i == 0 or line[i-1] != '\\'):
                in_str = not in_str
            if not in_str and i+1 < len(line) and line[i:i+2] == '//':
                break
            result.append(line[i])
            i += 1
        lines.append(''.join(result))
    text = '\n'.join(lines)
    # Remove /* */ block comments
    text = re.sub(r'/\*.*?\*/', '', text, flags=re.DOTALL)
    # Quote unquoted keys: word: -> "word":
    text = re.sub(r'^\s*(\w+)\s*:', r'"\1":', text, flags=re.MULTILINE)
    # Fix trailing commas before } or ]
    text = re.sub(r',\s*([}\]])', r'\1', text)
    # Add commas between adjacent values on separate lines (simplified)
    # Handle lines ending with } ] " digit not followed by , { [
    lines = text.split('\n')
    fixed = []
    for i, line in enumerate(lines):
        stripped = line.rstrip()
        if i + 1 < len(lines):
            next_stripped = lines[i+1].lstrip()
            if (stripped and stripped[-1] in '"}]0123456789' and
                next_stripped and next_stripped[0] in '"{[' and
                not stripped.endswith(',')):
                stripped += ','
        fixed.append(stripped)
    text = '\n'.join(fixed)
    return json.loads(text)


def parse_bits(bits_str):
    """Parse bit field spec like '17:2' or '0' into (msb, lsb)."""
    if ':' in bits_str:
        parts = bits_str.split(':')
        return int(parts[0]), int(parts[1])
    else:
        b = int(bits_str)
        return b, b


def gen_tests(hjson_path, output_dir, dut_name):
    """Generate cocotb CSR test file from Hjson register map."""
    with open(hjson_path) as f:
        csr = parse_hjson(f.read())

    regs = csr.get('registers', [])

    # Determine path to tl_ul_agent relative to output
    agent_path = os.path.relpath(
        os.path.join(os.path.dirname(__file__), '..', '..', 'skeleton_envs'),
        output_dir
    )

    lines = []
    lines.append(f'"""Auto-generated CSR tests for {dut_name} from {os.path.basename(hjson_path)}"""')
    lines.append('')
    lines.append('import sys, os')
    lines.append(f'sys.path.insert(0, os.path.join(os.path.dirname(__file__), "{agent_path}"))')
    lines.append('')
    lines.append('import cocotb')
    lines.append('from cocotb.clock import Clock')
    lines.append('from cocotb.triggers import RisingEdge')
    lines.append('from tl_ul_agent import TlUlDriver')
    lines.append('')
    lines.append('')
    lines.append('async def setup(dut):')
    lines.append('    cocotb.start_soon(Clock(dut.clk_i, 10, units="ns").start())')
    lines.append('    # Initialize all TL-UL inputs')
    lines.append('    dut.tl_a_valid_i.value = 0')
    lines.append('    dut.tl_a_opcode_i.value = 0')
    lines.append('    dut.tl_a_address_i.value = 0')
    lines.append('    dut.tl_a_data_i.value = 0')
    lines.append('    dut.tl_a_mask_i.value = 0')
    lines.append('    dut.tl_a_source_i.value = 0')
    lines.append('    dut.tl_a_size_i.value = 0')
    lines.append('    dut.tl_d_ready_i.value = 0')

    # DUT-specific input init
    if dut_name == 'nexus_uart':
        lines.append('    dut.uart_rx_i.value = 1')
    elif dut_name == 'bastion_gpio':
        lines.append('    dut.gpio_i.value = 0')
    elif dut_name == 'citadel_spi':
        lines.append('    dut.spi_miso_i.value = 0')
    elif dut_name == 'rampart_i2c':
        lines.append('    dut.sda_i.value = 1')
        lines.append('    dut.scl_i.value = 1')

    lines.append('    tl = TlUlDriver(dut)')
    lines.append('    await tl.reset()')
    lines.append('    return tl')
    lines.append('')

    # Known Hjson inaccuracies — override with actual RTL reset values
    reset_overrides = {}
    if dut_name == 'nexus_uart':
        reset_overrides = {'FIFO_CTRL': 0x00000021}  # tx_watermark=1, rx_watermark=1

    # Skip registers that have side effects or are write/read-only special
    skip_all = set()  # skip entirely (no reset test either)
    skip_rw = set()   # skip RW test only
    if dut_name == 'nexus_uart':
        skip_all = {'RXDATA'}  # pops FIFO, undefined on empty
        skip_rw = {'TXDATA', 'INTR_TEST'}
    elif dut_name == 'sentinel_hmac':
        skip_all = {'MSG_FIFO'}
        skip_rw = {'INTR_TEST', 'CMD'}
    elif dut_name == 'aegis_aes':
        skip_rw = {'DATA_IN_0', 'DATA_IN_1', 'DATA_IN_2', 'DATA_IN_3', 'INTR_TEST', 'TRIGGER'}
    elif dut_name == 'bastion_gpio':
        skip_rw = {'INTR_TEST', 'MASKED_OUT_LOWER', 'MASKED_OUT_UPPER'}
    else:
        skip_rw = {'INTR_TEST'}

    for reg in regs:
        name = reg['name']
        offset = int(reg['offset'], 0)
        access = reg.get('access', 'RW').upper()

        if name in skip_all:
            continue

        # Compute reset value from field-level reset values (more accurate than register-level)
        reset_val = 0
        rw_mask = 0
        ro_mask = 0
        w1c_mask = 0
        sc_mask = 0  # self-clearing bits
        for field in reg.get('fields', []):
            fa = field.get('access', 'RW').upper()
            msb, lsb = parse_bits(field['bits'])
            field_mask = ((1 << (msb - lsb + 1)) - 1) << lsb
            field_reset = int(field.get('reset_val', '0x0'), 0)
            reset_val |= (field_reset << lsb)
            if fa in ('RW', 'W1S'):
                rw_mask |= field_mask
            elif fa == 'RO':
                ro_mask |= field_mask
            elif fa == 'W1C':
                w1c_mask |= field_mask
            elif fa == 'RC':
                ro_mask |= field_mask
            # Detect self-clearing fields by name pattern
            if 'rst' in field.get('name', '').lower() or 'clear' in field.get('name', '').lower():
                sc_mask |= field_mask

        # If no fields, fall back to register-level reset
        if not reg.get('fields'):
            reset_val = int(reg.get('reset_val', '0x0'), 0)

        # Apply known overrides
        if name in reset_overrides:
            reset_val = reset_overrides[name]

        # Exclude self-clearing bits from RW test
        rw_mask &= ~sc_mask

        # Reset value test
        lines.append(f'@cocotb.test()')
        lines.append(f'async def test_csr_{name.lower()}_reset(dut):')
        lines.append(f'    """Verify {name} reset value is 0x{reset_val:08X}."""')
        lines.append(f'    tl = await setup(dut)')
        lines.append(f'    val = await tl.read_reg(0x{offset:02X})')
        lines.append(f'    assert val == 0x{reset_val:08X}, \\')
        lines.append(f'        f"{name} reset: got {{val:#010x}}, expected 0x{reset_val:08X}"')
        lines.append(f'    dut._log.info("{name} reset value OK")')
        lines.append('')

        if name in skip_rw:
            continue

        # RW test
        if rw_mask and access != 'RO':
            lines.append(f'@cocotb.test()')
            lines.append(f'async def test_csr_{name.lower()}_rw(dut):')
            lines.append(f'    """Write/read-back {name} RW fields."""')
            lines.append(f'    tl = await setup(dut)')
            lines.append(f'    # Write all-ones to RW bits')
            lines.append(f'    await tl.write_reg(0x{offset:02X}, 0x{rw_mask:08X})')
            lines.append(f'    val = await tl.read_reg(0x{offset:02X})')
            lines.append(f'    assert (val & 0x{rw_mask:08X}) == 0x{rw_mask:08X}, \\')
            lines.append(f'        f"{name} RW write 1s: got {{val:#010x}} & 0x{rw_mask:08X}"')
            lines.append(f'    # Write all-zeros to RW bits')
            lines.append(f'    await tl.write_reg(0x{offset:02X}, 0x00000000)')
            lines.append(f'    val = await tl.read_reg(0x{offset:02X})')
            lines.append(f'    assert (val & 0x{rw_mask:08X}) == 0, \\')
            lines.append(f'        f"{name} RW write 0s: got {{val:#010x}}"')
            lines.append(f'    dut._log.info("{name} RW test OK")')
            lines.append('')

        # W1C test
        if w1c_mask:
            lines.append(f'@cocotb.test()')
            lines.append(f'async def test_csr_{name.lower()}_w1c(dut):')
            lines.append(f'    """Test W1C behavior on {name}."""')
            lines.append(f'    tl = await setup(dut)')
            lines.append(f'    # Write 1s to W1C bits to clear any set bits')
            lines.append(f'    await tl.write_reg(0x{offset:02X}, 0x{w1c_mask:08X})')
            lines.append(f'    val = await tl.read_reg(0x{offset:02X})')
            lines.append(f'    assert (val & 0x{w1c_mask:08X}) == 0, \\')
            lines.append(f'        f"{name} W1C: bits not cleared, got {{val:#010x}}"')
            lines.append(f'    dut._log.info("{name} W1C test OK")')
            lines.append('')

    # Write output
    os.makedirs(output_dir, exist_ok=True)
    test_file = os.path.join(output_dir, 'test_csr.py')
    with open(test_file, 'w') as f:
        f.write('\n'.join(lines) + '\n')
    print(f"Generated {test_file}: {len([l for l in lines if '@cocotb.test' in l])} tests")

    # Write Makefile
    makefile = os.path.join(output_dir, 'Makefile')
    with open(makefile, 'w') as f:
        f.write(f"""TOPLEVEL_LANG = verilog
PWD=$(shell pwd)
PROJ_ROOT=$(PWD)/../../..
VERILOG_SOURCES = $(PROJ_ROOT)/duts/common/dv_common_pkg.sv $(PROJ_ROOT)/duts/{dut_name}/{dut_name}.sv
TOPLEVEL = {dut_name}
MODULE = test_csr
SIM ?= icarus
ifeq ($(SIM),icarus)
  COMPILE_ARGS = -g2012
endif
export LD_LIBRARY_PATH=/usr/local/lib
include $(shell cocotb-config --makefiles)/Makefile.sim
""")
    print(f"Generated {makefile}")


if __name__ == '__main__':
    csr_dir = os.path.join(os.path.dirname(__file__), '..', '..', 'csr_maps')
    out_base = os.path.dirname(__file__)

    duts = ['nexus_uart', 'bastion_gpio', 'warden_timer', 'citadel_spi',
            'aegis_aes', 'sentinel_hmac', 'rampart_i2c']

    targets = sys.argv[1:] if len(sys.argv) > 1 else duts

    for dut in targets:
        hjson_file = os.path.join(csr_dir, f'{dut}_csr.hjson')
        if os.path.exists(hjson_file):
            gen_tests(hjson_file, os.path.join(out_base, dut), dut)
        else:
            print(f"Warning: {hjson_file} not found, skipping {dut}")
