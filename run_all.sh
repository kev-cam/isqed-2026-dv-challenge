#!/bin/bash
# Run all DV challenge tests and collect results
# Rerun as we improve — latest results overwrite previous

set -e
cd "$(dirname "$0")"
export LD_LIBRARY_PATH=/usr/local/lib

RESULTS_DIR=results
mkdir -p $RESULTS_DIR

echo "=== ISQED DV Challenge Test Run $(date) ==="

# Task 1.2: VP test suites
for dut in nexus_uart bastion_gpio; do
    dir=submissions/$dut
    if [ -f $dir/Makefile ]; then
        echo ""
        echo "--- Task 1.2: $dut VP tests ---"
        cd $dir
        rm -rf sim_build results.xml coverage.dat
        make SIM=verilator EXTRA_ARGS="--coverage" 2>&1 | grep -E 'TESTS=|PASS|FAIL' | tail -1
        if [ -f coverage.dat ]; then
            verilator_coverage --annotate ../../$RESULTS_DIR/${dut}_cov coverage.dat 2>&1 | grep 'Total coverage'
            cp coverage.dat ../../$RESULTS_DIR/${dut}_coverage.dat
        fi
        cd ../..
    fi
done

# Task 1.3: CSR suites
for dut in nexus_uart bastion_gpio; do
    dir=submissions/csr_suite/$dut
    if [ -f $dir/Makefile ]; then
        echo ""
        echo "--- Task 1.3: $dut CSR tests ---"
        cd $dir
        rm -rf sim_build results.xml
        make SIM=icarus 2>&1 | grep -E 'TESTS=' | tail -1
        cd ../../..
    fi
done

# Summary
echo ""
echo "=== Results Summary ==="
for dut in nexus_uart bastion_gpio; do
    if [ -f $RESULTS_DIR/${dut}_coverage.dat ]; then
        cov=$(verilator_coverage $RESULTS_DIR/${dut}_coverage.dat 2>&1 | grep 'Total')
        echo "  $dut: $cov"
    fi
done

echo ""
echo "Phase 3 submissions:"
echo "  Task 3.1: $(ls submissions/phase3_task31/analysis/*.yaml 2>/dev/null | wc -l) failure analyses"
echo "  Task 3.2: $(ls submissions/phase3_task32/analysis/*.yaml 2>/dev/null | wc -l) trace analyses"
echo "  Task 3.3: $(ls submissions/phase3_task33/*.yaml 2>/dev/null | wc -l) regression files"
echo ""
echo "Done: $(date)"
