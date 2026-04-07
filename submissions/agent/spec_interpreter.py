#!/usr/bin/env python3
"""Spec Interpreter — generates verification plans from specs alone.

Reads a markdown specification and produces:
  - vplan YAML with verification items extracted from the spec
  - test stubs ready for cocotb implementation
  - coverage model (covergroup definitions)
  - assertion scaffolding

This is a baseline implementation. For best results it would use an LLM
to extract semantic intent from the spec; this version uses pattern matching
on common spec structures (register tables, feature lists, mode descriptions).

Usage:
  python3 spec_interpreter.py <spec.md> [--output-dir DIR]
"""

import os
import sys
import re
import argparse
from pathlib import Path


def extract_features(spec_text):
    """Find feature/capability descriptions."""
    features = []
    # Look for "## Features" or "## Capabilities" sections
    sections = re.split(r'\n##\s+', spec_text)
    for section in sections:
        first_line = section.split('\n', 1)[0].lower()
        if 'feature' in first_line or 'capability' in first_line or 'overview' in first_line:
            # Extract bullet points
            for line in section.split('\n'):
                m = re.match(r'\s*[-*]\s+(.+)', line)
                if m and len(m.group(1)) > 10:
                    features.append(m.group(1).strip())
    return features


def extract_modes(spec_text):
    """Find configuration modes (e.g., 4 SPI modes, parity modes)."""
    modes = []
    # Look for "mode" descriptions
    for m in re.finditer(r'\b(\w+)\s+mode\b[:\s]([^.\n]{10,150})', spec_text, re.IGNORECASE):
        modes.append({'name': m.group(1).strip(), 'desc': m.group(2).strip()})
    return modes[:10]


def extract_registers(spec_text):
    """Find register names from register-table-like structures."""
    regs = []
    # Look for table rows with hex offsets
    for m in re.finditer(r'\|\s*(\w+)\s*\|\s*(0x[0-9a-fA-F]+)\s*\|', spec_text):
        regs.append({'name': m.group(1), 'offset': m.group(2)})
    return regs


def extract_interrupts(spec_text):
    """Find interrupt source descriptions."""
    intrs = []
    # Look for *_intr or interrupt references
    for m in re.finditer(r'`?(\w+_intr|intr_\w+|\w+_interrupt)`?\s*[—:-]?\s*([^.\n]{5,100})',
                         spec_text):
        intrs.append({'name': m.group(1), 'desc': m.group(2).strip()})
    return intrs[:10]


def gen_vplan(dut_name, features, modes, regs, intrs):
    """Generate YAML vplan from extracted entities."""
    items = []
    vp_id = 1

    # Reset value test
    items.append({
        'id': f'VP-{dut_name.upper()}-{vp_id:03d}',
        'title': 'Reset value verification',
        'description': 'Verify all registers read back their documented reset values after reset deassertion.',
        'priority': 'high',
        'coverage_target': 'cp_reset_values',
    })
    vp_id += 1

    # Per-register RW test
    if regs:
        items.append({
            'id': f'VP-{dut_name.upper()}-{vp_id:03d}',
            'title': 'CSR read/write verification',
            'description': f'For each of {len(regs)} registers, write a pattern and verify readback.',
            'priority': 'high',
            'coverage_target': 'cp_csr_rw',
        })
        vp_id += 1

    # Per-feature test
    for feat in features[:8]:
        items.append({
            'id': f'VP-{dut_name.upper()}-{vp_id:03d}',
            'title': feat[:60],
            'description': feat,
            'priority': 'medium',
            'coverage_target': f'cp_feature_{vp_id}',
        })
        vp_id += 1

    # Per-mode test
    for mode in modes[:5]:
        items.append({
            'id': f'VP-{dut_name.upper()}-{vp_id:03d}',
            'title': f'{mode["name"]} mode operation',
            'description': mode['desc'],
            'priority': 'high',
            'coverage_target': f'cp_mode_{mode["name"]}',
        })
        vp_id += 1

    # Per-interrupt test
    for intr in intrs[:8]:
        items.append({
            'id': f'VP-{dut_name.upper()}-{vp_id:03d}',
            'title': f'{intr["name"]} interrupt',
            'description': f'Trigger {intr["name"]} via INTR_TEST and verify intr_o asserts.',
            'priority': 'medium',
            'coverage_target': f'cp_intr.{intr["name"]}',
        })
        vp_id += 1

    return items


def write_vplan_yaml(items, dut_name, out_path):
    with open(out_path, 'w') as f:
        f.write(f'dut: {dut_name}\nvplan:\n')
        for item in items:
            f.write(f'  - id: {item["id"]}\n')
            f.write(f'    title: "{item["title"]}"\n')
            f.write(f'    description: "{item["description"]}"\n')
            f.write(f'    priority: {item["priority"]}\n')
            f.write(f'    coverage_target: "{item["coverage_target"]}"\n\n')


def write_test_stubs(items, dut_name, out_path):
    lines = [
        f'"""Auto-generated test stubs for {dut_name} from spec interpreter."""',
        '',
        'import sys, os',
        'sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "skeleton_envs"))',
        '',
        'import cocotb',
        'from cocotb.clock import Clock',
        'from cocotb.triggers import RisingEdge',
        'from tl_ul_agent import TlUlDriver',
        '',
        'async def setup(dut):',
        '    cocotb.start_soon(Clock(dut.clk_i, 10, units="ns").start())',
        '    dut.tl_a_valid_i.value = 0',
        '    dut.tl_d_ready_i.value = 0',
        '    tl = TlUlDriver(dut)',
        '    await tl.reset()',
        '    return tl',
        '',
    ]
    for item in items:
        test_name = item['id'].lower().replace('-', '_')
        lines.append('@cocotb.test()')
        lines.append(f'async def test_{test_name}(dut):')
        lines.append(f'    """{item["title"]}: {item["description"][:80]}"""')
        lines.append(f'    tl = await setup(dut)')
        lines.append(f'    # TODO: implement based on spec')
        lines.append(f'    dut._log.info("{test_name} stub")')
        lines.append('')
    with open(out_path, 'w') as f:
        f.write('\n'.join(lines))


def write_coverage_model(items, dut_name, out_path):
    """Generate cocotb-coverage covergroup definitions."""
    lines = [
        f'"""Auto-generated coverage model for {dut_name}."""',
        '',
        'from cocotb_coverage.coverage import CoverPoint, CoverCross',
        '',
    ]
    for item in items:
        if item.get('coverage_target'):
            cp_name = item['coverage_target'].replace('.', '_')
            lines.append(f'# {item["title"]}')
            lines.append(f'@CoverPoint("top.{cp_name}", bins=[0, 1, 2, 3])')
            lines.append(f'def cover_{cp_name}(value): return value')
            lines.append('')
    with open(out_path, 'w') as f:
        f.write('\n'.join(lines))


def write_assertions(items, dut_name, out_path):
    """Generate placeholder SVA assertion module."""
    with open(out_path, 'w') as f:
        f.write(f'// Auto-generated assertions for {dut_name}\n')
        f.write(f'module {dut_name}_spec_assertions(\n')
        f.write('  input logic clk_i,\n')
        f.write('  input logic rst_ni\n')
        f.write(');\n\n')
        f.write('  // Reset assertion: outputs valid after reset\n')
        f.write('  property p_reset_stable;\n')
        f.write('    @(posedge clk_i) $rose(rst_ni) |-> ##2 1;\n')
        f.write('  endproperty\n')
        f.write('  a_reset_stable: assert property(p_reset_stable);\n\n')
        for item in items[:5]:
            test_name = item['id'].lower().replace('-', '_')
            f.write(f'  // {item["title"]}\n')
            f.write(f'  // TODO: implement assertion for {test_name}\n\n')
        f.write('endmodule\n')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('spec', help='Path to spec markdown file')
    parser.add_argument('--output-dir', '-o', default='spec_output')
    parser.add_argument('--dut-name', help='DUT name (default: derived from spec filename)')
    args = parser.parse_args()

    spec_path = Path(args.spec)
    if not spec_path.exists():
        print(f"Spec not found: {spec_path}", file=sys.stderr)
        sys.exit(1)

    # Derive DUT name
    dut = args.dut_name or spec_path.stem.replace('_spec', '')

    out_dir = Path(args.output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    print(f"Reading spec: {spec_path}", file=sys.stderr)
    spec_text = spec_path.read_text()
    print(f"  {len(spec_text)} chars", file=sys.stderr)

    # Extract entities
    features = extract_features(spec_text)
    modes = extract_modes(spec_text)
    regs = extract_registers(spec_text)
    intrs = extract_interrupts(spec_text)

    print(f"Extracted: {len(features)} features, {len(modes)} modes, "
          f"{len(regs)} registers, {len(intrs)} interrupts", file=sys.stderr)

    # Generate vplan
    items = gen_vplan(dut, features, modes, regs, intrs)
    print(f"Generated {len(items)} VP items", file=sys.stderr)

    # Write outputs
    write_vplan_yaml(items, dut, out_dir / f'{dut}_vplan.yaml')
    write_test_stubs(items, dut, out_dir / f'{dut}_test_stubs.py')
    write_coverage_model(items, dut, out_dir / f'{dut}_coverage.py')
    write_assertions(items, dut, out_dir / f'{dut}_assertions.sv')

    print(f"\nOutput written to {out_dir}/", file=sys.stderr)
    print(f"  {dut}_vplan.yaml — {len(items)} verification items", file=sys.stderr)
    print(f"  {dut}_test_stubs.py — cocotb test scaffolding", file=sys.stderr)
    print(f"  {dut}_coverage.py — covergroup definitions", file=sys.stderr)
    print(f"  {dut}_assertions.sv — SVA assertion module", file=sys.stderr)


if __name__ == '__main__':
    main()
