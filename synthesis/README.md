# SKY130 Synthesis and Functional Verification

Run from the repository root with Yosys and Verilator on PATH.

## Library

Source:
https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/master/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

Local path:
synthesis/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

SHA-256:
ec0e1067a35c8bf20b11e58d1e8ac53326067e4dac84a125cc1b917a3518d0d9

The upstream branch may change. A matching checksum is required to
reproduce this baseline. Keep the downloaded library locally.

## Commands

Verify the library:
    shasum -a 256 -c synthesis/reports/sky130_library.sha256

Run mapped synthesis:
    mkdir -p build
    yosys -l build/sky130_synthesis.log synthesis/scripts/sky130_synthesis.ys

Run mapped-netlist functional verification:
    python verification/run_week5_gate.py

Regression logs and results go to `build/week5_gate/`.

## Baseline

631 mapped cells, including 25 flip-flops.
Standard-cell area: 4715.7728 um^2.
Library: sky130_fd_sc_hd, TT, 1.8 V, 25 C.
Functional regression: 3539 cycles, PASS.

No timing constraints were supplied to ABC.
Functional cell models are generated from Liberty by Yosys.
Simulation uses no cell or interconnect delays.
Formal equivalence remains unproven.
