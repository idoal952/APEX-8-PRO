# APEX-8 PRO — Project Status

## Week 1 — Architecture and initial simulation

- Verilator 5.054 compiled and ran a SystemVerilog smoke test on Apple Silicon macOS.
- The datapath test verified that 8 + 3 * (-2) produces 2.
- The accumulator test passed reset, update, hold, and a second update.
- The top-level integration test passed the five-edge sequence in the specification.
- Local Git history includes the RTL, testbenches, and README.

## Next verification work

Add directed tests for the signed input limits and 24-bit accumulator wraparound.

## Week 2 — Arithmetic Datapath RTL

**Date:** 2026-11-17

**Status:** COMPLETE — Directed RTL Verification Passed

**Simulator:** Verilator 5.054

### Completed
- Implemented and verified signed 8-bit multiplication.
- Verified 16-bit to 24-bit sign extension.
- Verified synchronous 24-bit accumulator operation.
- Tested reset priority and enable behavior.
- Verified signed boundary cases and 24-bit wraparound.
- Created a self-checking SystemVerilog testbench.
- Generated and inspected VCD waveforms using Surfer.

### Verification Results
- **Result:** PASS — 520/520 checks.
- **Arithmetic example:** 12 + 30 - 14 = 28.
- **Wraparound example:** 512 × 16384 = 8388608, represented as -8388608 in signed 24-bit arithmetic.
- **Scope:** Directed simulation testing; not exhaustive verification.

### Artifacts
- `rtl/mac_datapath.sv`
- `rtl/mac_accumulator.sv`
- `verification/tb_week2_mac.sv`
- `results/waveforms/week2_mac.vcd` (local generated artifact)

### Known Issues
- No known functional failures in the tested arithmetic cases.
- Full handshake verification remains for Week 3.
- Randomized verification is planned for Week 4.

### Next Milestone
Week 3 — Valid/Ready Handshake and Control Logic.

## Week 3 — Streaming Handshake Verification

Status: COMPLETE — 17 November 2026

### Implementation
- Integrated valid/ready streaming interface.
- Implemented backpressure and simultaneous consume/replace.
- Preserved accumulator state during stalls.
- Supported synchronous reset during pending transactions.

### Verification
- Verilator 5.054
- 328 clock cycles checked
- 247 accepted transactions
- 246 delivered transactions
- 1 transaction discarded by reset
- 0 pending transactions at completion
- Transaction conservation checks passed

### Evidence
- verification/tb_apex8_top.sv
- verification/tb_week3_handshake.sv
- results/waveforms/week3_handshake.vcd

### Next Milestone
Week 4 — Python reference model, cocotb and randomized verification.

## Week 4 — Automated Randomized Verification

Status: COMPLETE — 17 November 2026

### Implementation
- Independent Python golden reference model.
- cocotb 2.1.0 verification environment.
- Verilator 5.054 integration.
- Deterministic randomized regression.
- Cycle-by-cycle RTL versus reference comparison.

### Verification Results
- Regression status: PASS
- Total cycles checked: 3539
- Randomized cycles: 3000
- Randomized accepted operations: 2111
- Total accepted operations: 2626
- Delivered outputs: 2614
- Reset-discarded outputs: 12
- Pending outputs: 0
- Random seed: 20261117
- cocotb tests: 1 PASS, 0 FAIL

### Verified Scenarios
- Signed MAC arithmetic
- 24-bit accumulator wraparound
- Extended output backpressure
- Simultaneous consume and replace
- Randomized input/output handshakes
- Reset during operation
- Transaction conservation

### Evidence
- verification/golden_model.py
- verification/test_week4_cocotb.py
- verification/run_week4.py
- build/week4_cocotb/results.xml (generated locally)

### Next Milestone
Week 5 — RTL synthesis with Yosys and SKY130.

## Week 5 — SKY130 Technology-Mapped Synthesis

Status: COMPLETE — 27 November 2026

### Implementation
- Synthesized apex8_top using Yosys 0.71+post.
- Mapped to sky130_fd_sc_hd, TT, 1.8 V, 25 C.
- Excluded lpflow and probe cells from ABC mapping.
- Structural, unmapped-cell and latch checks passed.

### Results
- Mapped cells: 631.
- Flip-flops: 25.
- Standard-cell area: 4715.7728 um^2.
- Area is the library cell-area sum, not core or die area.

### Mapped-Netlist Functional Verification
- Verilator 5.054 and cocotb 2.1.0.
- Existing Week 4 Python reference model and tests.
- 3539 cycles; 2111 randomized accepted operations.
- 2626 accepted = 2614 delivered + 12 reset-discarded.
- 0 pending outputs; 1 test passed, 0 failed.
- Seed: 20261117.

### Limitations
- Zero-delay functional simulation; no timing verification.
- Formal equivalence trial timed out after 40 seconds, inconclusive.
- No physical implementation or measured clock frequency yet.

### Next Milestone
Week 6 — Physical implementation environment and floorplanning.

## Week 6 — Physical Implementation

Status: COMPLETE — 27 November 2026

- Produced a routed 200 × 200 µm SKY130A block in LibreLane 3.0.16.
- At a 50 ns clock period, worst setup slack was +27.353 ns and worst
  hold slack was +0.059 ns across the nine analyzed corners.
- Worst-corner slew violations went from 219 to 11, then to zero after
  a post-global-routing driver repair. Max capacitance and fanout checks passed.
- Router DRC, Magic DRC, KLayout DRC, GDS XOR, Netgen LVS, antenna, and
  disconnected-pin checks reported zero errors.
- The routed netlist passed the 3,539-cycle Python-model regression
  using zero-delay functional cell models.
- See physical_design/README.md for reproduction and check limitations.

## Week 7 — Timing and PPA Analysis

Status: COMPLETE — 27 November 2026

- Identified the limiting setup and hold paths from the routed design.
- Verified 23 ns (43.48 MHz) as the fastest passing period in the sweep
  across nine corners, with fixed 10 ns input and output delays.
- Compared the physical design variants and recorded the area,
  wire length, timing and slew trade-offs.
- Estimated power sensitivity for two explicitly defined input activity
  scenarios at 20 MHz in the nominal cell and interconnect corner.
- Evidence and methods are in analysis/.

### Next Milestone

Week 8 — Portfolio, project documentation, and interview preparation.

## Week 8 — Portfolio Release

Status: COMPLETE — 27 November 2026

- Prepared the portfolio README, technical report, interview walkthrough,
  CV bullets, and third-party notices.
- Rechecked the integration test, RTL scoreboard, and mapped netlist
  regression. Verified the archived layout checksums and report links.
- Release contents include the RTL, verification, reproducible flow
  configuration, PPA evidence, and routed GDSII.

Publication and workstation cleanup are tracked separately from the
engineering milestone.
