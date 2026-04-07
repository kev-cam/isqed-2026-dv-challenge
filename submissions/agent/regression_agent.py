#!/usr/bin/env python3
"""Regression Agent — CI/CD verification agent for RTL commits.

Receives a stream of RTL commits (or a single commit hash), runs the
verification suite for affected DUTs, and produces per-commit verdicts.

Verdicts:
  PASS                — all tests pass, coverage stable or up
  FAIL                — one or more tests fail
  COVERAGE_REGRESSION — tests pass but coverage dropped
  BUG_FIX             — a previously-failing test now passes

Usage:
  python3 regression_agent.py --rtl <path/to/dut.sv> [--baseline <prev_results.json>]
  python3 regression_agent.py --commit HEAD~1..HEAD
"""

import os
import sys
import json
import subprocess
import argparse
from pathlib import Path
import re

CHALLENGE_ROOT = Path('/usr/local/src/isqed-challenge')


def parse_test_results(output):
    """Extract TESTS=N PASS=N FAIL=N from cocotb output."""
    m = re.search(r'TESTS=(\d+)\s+PASS=(\d+)\s+FAIL=(\d+)', output)
    if not m:
        return None
    return {
        'total': int(m.group(1)),
        'pass': int(m.group(2)),
        'fail': int(m.group(3)),
    }


def parse_coverage(coverage_dat_path):
    """Run verilator_coverage and extract percentage."""
    if not Path(coverage_dat_path).exists():
        return None
    try:
        result = subprocess.run(
            ['verilator_coverage', '--annotate', '/tmp/regression_ann', coverage_dat_path],
            capture_output=True, text=True, timeout=30
        )
        m = re.search(r'Total coverage \((\d+)/(\d+)\) ([\d.]+)%',
                      result.stdout + result.stderr)
        if m:
            return {
                'covered': int(m.group(1)),
                'total': int(m.group(2)),
                'percent': float(m.group(3)),
            }
    except Exception:
        pass
    return None


def run_dut_tests(dut, simulator='verilator'):
    """Run cocotb tests for a DUT, return results."""
    sub_dir = CHALLENGE_ROOT / 'submissions' / dut
    if not (sub_dir / 'Makefile').exists():
        return {'error': f'no submission for {dut}'}

    env = os.environ.copy()
    env['LD_LIBRARY_PATH'] = '/usr/local/lib'

    try:
        # Clean
        subprocess.run(['rm', '-rf', 'sim_build', 'results.xml', 'coverage.dat'],
                       cwd=sub_dir, env=env, timeout=5)
        # Run
        result = subprocess.run(
            ['make', f'SIM={simulator}', 'EXTRA_ARGS=--coverage'],
            cwd=sub_dir, env=env,
            capture_output=True, text=True, timeout=600
        )
        output = result.stdout + result.stderr
        tests = parse_test_results(output)
        coverage = parse_coverage(str(sub_dir / 'coverage.dat'))
        return {
            'dut': dut,
            'returncode': result.returncode,
            'tests': tests,
            'coverage': coverage,
        }
    except subprocess.TimeoutExpired:
        return {'dut': dut, 'error': 'timeout'}


def diff_results(prev, curr):
    """Compare baseline vs current and produce a verdict."""
    if not prev:
        # First run — baseline
        if curr.get('tests', {}).get('fail', 1) > 0:
            return 'FAIL'
        return 'PASS'

    p_tests = prev.get('tests', {})
    c_tests = curr.get('tests', {})

    p_fail = p_tests.get('fail', 0) if p_tests else 0
    c_fail = c_tests.get('fail', 0) if c_tests else 0

    if c_fail > 0 and p_fail == 0:
        return 'FAIL'  # new failures
    if c_fail == 0 and p_fail > 0:
        return 'BUG_FIX'  # fixed failures
    if c_fail > 0:
        return 'FAIL'  # still failing

    # All pass — check coverage
    p_cov = (prev.get('coverage') or {}).get('percent', 0)
    c_cov = (curr.get('coverage') or {}).get('percent', 0)
    if c_cov < p_cov - 1.0:  # >1% drop
        return 'COVERAGE_REGRESSION'

    return 'PASS'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--dut', help='DUT to test (default: all 7)', action='append')
    parser.add_argument('--baseline', help='Path to baseline results JSON')
    parser.add_argument('--output', default='regression_results.json',
                        help='Output JSON file')
    parser.add_argument('--simulator', default='verilator')
    args = parser.parse_args()

    duts = args.dut or ['nexus_uart', 'bastion_gpio', 'warden_timer',
                        'citadel_spi', 'aegis_aes', 'sentinel_hmac', 'rampart_i2c']

    baseline = {}
    if args.baseline and Path(args.baseline).exists():
        with open(args.baseline) as f:
            baseline = json.load(f)
        print(f"Loaded baseline from {args.baseline}", file=sys.stderr)

    results = {'duts': {}, 'summary': {'PASS': 0, 'FAIL': 0,
                                       'COVERAGE_REGRESSION': 0, 'BUG_FIX': 0}}

    for dut in duts:
        print(f"\n=== Testing {dut} ===", file=sys.stderr)
        curr = run_dut_tests(dut, args.simulator)
        prev = baseline.get('duts', {}).get(dut)
        verdict = diff_results(prev, curr)
        curr['verdict'] = verdict
        results['duts'][dut] = curr
        results['summary'][verdict] = results['summary'].get(verdict, 0) + 1
        print(f"  verdict: {verdict}", file=sys.stderr)
        if curr.get('tests'):
            t = curr['tests']
            print(f"  tests: {t['pass']}/{t['total']}", file=sys.stderr)
        if curr.get('coverage'):
            print(f"  coverage: {curr['coverage']['percent']}%", file=sys.stderr)

    # Write output
    with open(args.output, 'w') as f:
        json.dump(results, f, indent=2)

    # Print summary
    print(f"\n=== Summary ===", file=sys.stderr)
    for verdict, count in results['summary'].items():
        if count > 0:
            print(f"  {verdict}: {count}", file=sys.stderr)

    # Exit non-zero if any failures
    if results['summary'].get('FAIL', 0) > 0:
        sys.exit(1)


if __name__ == '__main__':
    main()
