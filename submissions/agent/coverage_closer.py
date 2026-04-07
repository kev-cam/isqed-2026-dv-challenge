#!/usr/bin/env python3
"""Coverage Closer — fully autonomous coverage improvement agent.

Given a DUT name, this agent:
  1. Runs the existing test suite and measures baseline coverage
  2. Parses the annotated coverage report to find uncovered signals
  3. Generates new cocotb tests that target those signals
  4. Re-runs and measures again
  5. Iterates until no improvement or N rounds reached
  6. Reports the coverage delta

Usage:
  python3 coverage_closer.py <dut> [--rounds N] [--target PERCENT]

Example:
  python3 coverage_closer.py rampart_i2c --rounds 3 --target 60

This agent runs end-to-end with no human intervention. It writes test files,
runs Verilator, parses output, and decides what to do next.
"""

import os
import sys
import re
import json
import subprocess
import argparse
import time
from pathlib import Path

CHALLENGE_ROOT = Path('/usr/local/src/isqed-challenge')


def run_make(dut, verbose=False):
    """Run the test suite for a DUT under Verilator with coverage."""
    sub_dir = CHALLENGE_ROOT / 'submissions' / dut
    env = os.environ.copy()
    env['LD_LIBRARY_PATH'] = '/usr/local/lib'
    # Clean
    for f in ['sim_build', 'results.xml', 'coverage.dat']:
        subprocess.run(['rm', '-rf', f], cwd=sub_dir, env=env, capture_output=True)
    # Build + run
    result = subprocess.run(
        ['make', 'SIM=verilator', 'EXTRA_ARGS=--coverage'],
        cwd=sub_dir, env=env,
        capture_output=True, text=True, timeout=900
    )
    output = result.stdout + result.stderr
    if verbose:
        print(output[-2000:], file=sys.stderr)
    # Parse
    tests = re.search(r'TESTS=(\d+)\s+PASS=(\d+)\s+FAIL=(\d+)', output)
    cov_dat = sub_dir / 'coverage.dat'
    coverage = None
    if cov_dat.exists():
        ann_dir = sub_dir / 'cov_auto'
        ann_result = subprocess.run(
            ['verilator_coverage', '--annotate', str(ann_dir), str(cov_dat)],
            capture_output=True, text=True
        )
        m = re.search(r'Total coverage \((\d+)/(\d+)\) ([\d.]+)%',
                      ann_result.stdout + ann_result.stderr)
        if m:
            coverage = {'covered': int(m.group(1)),
                        'total': int(m.group(2)),
                        'percent': float(m.group(3))}
    return {
        'tests': {
            'total': int(tests.group(1)) if tests else 0,
            'pass': int(tests.group(2)) if tests else 0,
            'fail': int(tests.group(3)) if tests else 0,
        },
        'coverage': coverage,
        'returncode': result.returncode,
    }


def find_uncovered_signals(dut, max_signals=20):
    """Parse annotated coverage and return list of uncovered signal names."""
    ann_file = CHALLENGE_ROOT / 'submissions' / dut / 'cov_auto' / f'{dut}.sv'
    if not ann_file.exists():
        return []
    signals = []
    seen = set()
    with open(ann_file) as f:
        for line in f:
            if '%000000' not in line and not re.match(r'\s*%0\d{2,3}\s', line):
                continue
            # Extract signal name
            m = re.search(r'logic\s+(?:\[[^\]]+\]\s+)?(\w+)', line)
            if m:
                name = m.group(1)
                if name not in seen and name not in ('clk_i', 'rst_ni'):
                    seen.add(name)
                    signals.append(name)
                    if len(signals) >= max_signals:
                        break
    return signals


def get_register_map(dut):
    """Read CSR Hjson and return list of (name, offset) tuples."""
    csr_file = CHALLENGE_ROOT / 'csr_maps' / f'{dut}_csr.hjson'
    if not csr_file.exists():
        return []
    text = csr_file.read_text()
    text = re.sub(r'//.*', '', text)
    regs = []
    for m in re.finditer(r'name:\s*"(\w+)"\s*\n[^{]*?offset:\s*"(0x[0-9a-fA-F]+)"', text):
        regs.append((m.group(1), int(m.group(2), 0)))
    return regs


def generate_targeted_tests(dut, uncovered_signals, registers, round_num):
    """Generate a new cocotb test file targeting uncovered signals."""
    sub_dir = CHALLENGE_ROOT / 'submissions' / dut
    test_file = sub_dir / f'test_auto_round{round_num}.py'

    lines = [
        f'"""Auto-generated coverage closure tests (round {round_num}) for {dut}."""',
        f'# Targeting {len(uncovered_signals)} uncovered signals',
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
    ]
    # DUT-specific input init
    if dut == 'nexus_uart':
        lines.append('    dut.uart_rx_i.value = 1')
    elif dut == 'bastion_gpio':
        lines.append('    dut.gpio_i.value = 0')
    elif dut == 'citadel_spi':
        lines.append('    dut.miso_i.value = 0')
    elif dut == 'rampart_i2c':
        lines.append('    dut.scl_i.value = 1')
        lines.append('    dut.sda_i.value = 1')
    lines += [
        '    tl = TlUlDriver(dut)',
        '    await tl.reset()',
        '    return tl',
        '',
    ]

    # Test 1: Read all registers (covers read mux paths)
    if registers:
        lines += [
            '@cocotb.test()',
            f'async def test_auto_r{round_num}_read_all(dut):',
            '    """Read every register address."""',
            '    tl = await setup(dut)',
        ]
        for name, offset in registers:
            lines.append(f'    await tl.read_reg(0x{offset:02x})  # {name}')
        lines.append('')

    # Test 2: Walking-1 writes to each RW register
    if registers:
        lines += [
            '@cocotb.test()',
            f'async def test_auto_r{round_num}_walking_writes(dut):',
            '    """Walking-1 writes to all registers."""',
            '    tl = await setup(dut)',
        ]
        for name, offset in registers:
            for v in [0xFFFFFFFF, 0x55555555, 0xAAAAAAAA, 0x00000001, 0x80000000]:
                lines.append(f'    await tl.write_reg(0x{offset:02x}, 0x{v:08x})')
        lines.append('')

    # Test 3: Toggle source bits (covers tl_a_source/tl_d_source)
    lines += [
        '@cocotb.test()',
        f'async def test_auto_r{round_num}_source_walk(dut):',
        '    """Walk through tl_a_source values."""',
        '    tl = await setup(dut)',
        '    for src in [0x00, 0xFF, 0x55, 0xAA, 0x01, 0x80, 0x10, 0x08]:',
        '        await tl.read_reg(0x00, source=src)',
        '',
    ]

    # Test 4: Invalid addresses (covers tl_d_error_o)
    lines += [
        '@cocotb.test()',
        f'async def test_auto_r{round_num}_invalid_addr(dut):',
        '    """Trigger error response on invalid addresses."""',
        '    tl = await setup(dut)',
        '    for addr in [0x100, 0x200, 0x80, 0xFC]:',
        '        await tl.read_reg(addr)',
        '        await tl.write_reg(addr, 0xDEADBEEF)',
        '',
    ]

    test_file.write_text('\n'.join(lines))
    return test_file


def update_makefile(dut, new_module):
    """Add a test module to the Makefile MODULE line."""
    mk_path = CHALLENGE_ROOT / 'submissions' / dut / 'Makefile'
    text = mk_path.read_text()
    # Find MODULE = ...
    m = re.search(r'^MODULE\s*=\s*([^\n]+)', text, re.MULTILINE)
    if not m:
        return False
    current = m.group(1).strip()
    if new_module in current:
        return True  # already added
    new_modules = current + ',' + new_module
    new_text = re.sub(r'^MODULE\s*=\s*[^\n]+', f'MODULE = {new_modules}',
                      text, count=1, flags=re.MULTILINE)
    mk_path.write_text(new_text)
    return True


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('dut', help='DUT name')
    parser.add_argument('--rounds', type=int, default=2)
    parser.add_argument('--target', type=float, default=100.0)
    parser.add_argument('--verbose', action='store_true')
    args = parser.parse_args()

    dut = args.dut
    print(f"=== Coverage Closer: {dut} ===", file=sys.stderr)

    # Round 0: baseline
    print(f"\n[Round 0] Baseline measurement", file=sys.stderr)
    baseline = run_make(dut, verbose=args.verbose)
    if not baseline.get('coverage'):
        print(f"  ERROR: no coverage data", file=sys.stderr)
        sys.exit(1)
    base_pct = baseline['coverage']['percent']
    print(f"  Coverage: {base_pct}% ({baseline['coverage']['covered']}/{baseline['coverage']['total']})",
          file=sys.stderr)
    print(f"  Tests: {baseline['tests']['pass']}/{baseline['tests']['total']}",
          file=sys.stderr)

    if base_pct >= args.target:
        print(f"  Already at target {args.target}%", file=sys.stderr)
        return

    history = [{'round': 0, 'coverage': base_pct, 'tests': baseline['tests']}]

    # Iterative improvement
    last_pct = base_pct
    for round_num in range(1, args.rounds + 1):
        print(f"\n[Round {round_num}] Generating tests", file=sys.stderr)
        uncov = find_uncovered_signals(dut)
        regs = get_register_map(dut)
        print(f"  {len(uncov)} uncovered signals, {len(regs)} registers", file=sys.stderr)

        test_file = generate_targeted_tests(dut, uncov, regs, round_num)
        print(f"  Generated {test_file.name}", file=sys.stderr)

        update_makefile(dut, f'test_auto_round{round_num}')

        print(f"  Re-running...", file=sys.stderr)
        result = run_make(dut, verbose=args.verbose)
        if not result.get('coverage'):
            print(f"  ERROR: no coverage data after round {round_num}", file=sys.stderr)
            break
        new_pct = result['coverage']['percent']
        delta = new_pct - last_pct
        print(f"  Coverage: {new_pct}% (delta {delta:+.1f}%)", file=sys.stderr)
        print(f"  Tests: {result['tests']['pass']}/{result['tests']['total']}",
              file=sys.stderr)

        history.append({
            'round': round_num,
            'coverage': new_pct,
            'tests': result['tests'],
            'delta': delta,
        })

        if delta < 0.5:
            print(f"  Plateaued — stopping", file=sys.stderr)
            break
        if new_pct >= args.target:
            print(f"  Reached target {args.target}%", file=sys.stderr)
            break
        last_pct = new_pct

    # Final report
    print(f"\n=== Final Report: {dut} ===", file=sys.stderr)
    print(f"  Baseline: {base_pct}%", file=sys.stderr)
    print(f"  Final:    {history[-1]['coverage']}%", file=sys.stderr)
    print(f"  Delta:    {history[-1]['coverage'] - base_pct:+.1f}%", file=sys.stderr)

    print(json.dumps({'dut': dut, 'history': history}, indent=2))


if __name__ == '__main__':
    main()
