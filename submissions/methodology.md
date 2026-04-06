# Methodology — AI-Assisted Verification

## AI Tools Used

- **Claude Code (Anthropic Claude Opus 4.6)** — Primary AI agent for test generation, log analysis, and code development
- **Yosys** — RTL synthesis and RTLIL cell extraction
- **Z3 (via C++ API)** — SAT/SMT solver for coverage-directed test generation

## Verification Approach

### Phase 1: Test Suite Generation

**Vplan-to-Tests (Task 1.2):**
AI reads the YAML verification plan and DUT RTL, then generates cocotb tests with:
- Per-VP-item test functions with assertion-based checking
- Helper functions for protocol-specific operations (UART serial frame driver/capture, TL-UL register access)
- Coverage-relevant stimulus (baud rate corners, parity modes, FIFO boundary conditions)

Iterative: tests are run, failures diagnosed and fixed by the AI in a tight loop.

**CSR Generator (Task 1.3):**
Fully automated pipeline: Hjson parser → test template generator → cocotb output. Single `csr_gen.py` script handles all 7 DUTs without modification. Handles access type semantics: RW (write/readback), RO (verify immutability), W1C (write-1-to-clear), and known reset value discrepancies.

### Phase 2: Coverage Closure

**SAT-Based Coverage Solving (`cover_solve`):**
Novel approach combining Yosys RTLIL extraction with Z3's C++ API:

1. Yosys reads SV, flattens to RTLIL cells (registers + combinational logic)
2. C++ tool topologically sorts combinational logic, classifies registers
3. Z3 bitvector variables created for each signal at each cycle
4. Transition relation encoded: combinational logic as constraints, register updates as next-state equations
5. Coverage target added (e.g., "FSM state = TX_PARITY at some cycle")
6. Z3 solves → produces concrete input sequence

This is done **entirely in-memory** via the Z3 C++ API — no subprocess overhead, no file I/O for intermediate results. The solver runs in seconds for targets reachable within 15 cycles.

**solve2cocotb** converts SAT solutions directly to executable cocotb test functions.

**Verilator Coverage Feedback:**
Coverage measured with `verilator --coverage`, gaps identified from annotated source, targeted tests written to close specific uncovered lines/branches/toggles.

### Phase 3: Debug & Root-Cause Analysis

**Log Analysis (Task 3.1):**
AI reads full simulation logs, identifies the first error (root cause) vs cascading secondary errors, cross-references signal values against RTL to pinpoint the bug location. Classification into 5 categories with confidence scores.

**Trace Analysis (Task 3.2):**
Cycle-by-cycle CSV signal analysis with backward causality tracing. AI identifies the manifestation cycle, then traces signal dependencies backward through the RTL to find the root cause cycle and the divergence point.

**Regression Medic (Task 3.3):**
AI clusters 35 failures into 5 bug groups by DUT, error pattern, and signal values. Patches assessed by reading the diff, understanding the RTL change, and evaluating whether it correctly addresses the root cause without introducing regressions.

### NVC Integration

Translation pipeline: `iverilog -tvhdl` → NVC analysis → NVC simulation with `--cover=statement,branch,toggle`. Achieved 89.7% statement coverage on bastion_gpio with VHDL testbench.

6 of 7 DUTs successfully translate through the pipeline (sentinel_hmac has a remaining type issue). Fixes to the iverilog VHDL backend were contributed upstream.

## Innovation Highlights

1. **Direct Z3/Yosys integration** for SAT-based coverage closure — no intermediate file formats
2. **Automated FSM detection** from RTLIL (mux-select heuristic) with coverage tracking in generated C code
3. **Dual-simulator verification**: iverilog/cocotb for functional testing, NVC for VHDL coverage, Verilator for official metrics
4. **Closed-loop coverage**: Verilator gaps → SAT solver → cocotb stimulus → improved coverage
