# Week 7 timing and PPA analysis

This report analyzes the routed SKY130A HD layout recorded in Week 6.
Timing uses the OpenSTA build in LibreLane 3.0.16, propagated clocks, and
extracted interconnect parasitics. The baseline clock period is 50 ns.

At 50 ns, worst setup slack is +27.353 ns. The path starts at input a[7]
and ends at flip-flop _1325_, which stores accumulator bit 22. In the slow
cell corner at 1.60 V and 100 °C with max interconnect RC, data arrives
at 22.830 ns and is required at 50.183 ns. The arrival includes the 10 ns
external input delay.

Worst hold slack is +0.059 ns. The path goes from Q to D of the accumulator
sign-bit flip-flop _1326_ through its feedback logic. It arrives at 0.559 ns
and is required at 0.500 ns in the fast cell corner at 1.95 V and −40 °C
with min interconnect RC. See setup_path.rpt and hold_path.rpt for both paths.

## Clock sensitivity

A post-route STA sweep used the same netlist and SPEF files for all five
settings. Only the clock period changed. Input and output delays stayed
at 10 ns, clock uncertainty at 0.25 ns, and the max transition limit at
0.75 ns. The values below are the worst slacks across nine analyzed corners.

| Period (ns) | Frequency (MHz) | Setup slack (ns) | Hold slack (ns) | Failing setup endpoints in worst corner |
| ---: | ---: | ---: | ---: | ---: |
| 50.0 | 20.00 | +27.353 | +0.059 | 0 |
| 25.0 | 40.00 | +2.353 | +0.059 | 0 |
| 23.0 | 43.48 | +0.353 | +0.059 | 0 |
| 22.5 | 44.44 | −0.147 | +0.059 | 3 |
| 20.0 | 50.00 | −2.647 | +0.059 | 42 |

For this fixed layout and interface budget, the zero-slack crossing is
approximately 22.65 ns (44.16 MHz). This is an interpolation of the timing
model. The 23 ns period is the fastest passing setting in this sweep.
The archived layout retains its 50 ns design target.

To repeat the sweep, regenerate the Week 6 run as described in
../physical_design/README.md. Use an isolated copy of the physical design
configuration and SDC for each period. Set CLOCK_PERIOD in the JSON and
the period of create_clock in the SDC, retaining all other SDC values.
Point VERILOG_FILES to the project RTL if moving the config outside the
repository. Run LibreLane with `--only OpenROAD.STAPostPNR` and
`--with-initial-state` pointing to the `state_out.json` from
`OpenROAD.RCX` in the reproduced final run.

## Power sensitivity

OpenSTA 2.7.0 used the routed signal netlist, nominal SPEF and the TT
(1.80 V, 25 °C) Liberty model at 20 MHz. The scenarios assumed reset
inactive, both handshake inputs asserted, 50% data duty cycle and
different transitions per cycle on each operand input. Internal activity
was propagated statistically.

| Operand transitions per cycle | Estimated block power (mW) |
| ---: | ---: |
| 0.1 | 0.976 |
| 0.5 | 2.469 |

The estimates describe sensitivity to synthetic input activity. The
calculation used no workload waveform, glitch activity trace, or physical
measurement. The block estimate omits external I/O pads and system power.
For reproduction, set the four paths documented in power.tcl and run
`sta -no_init -exit analysis/power.tcl`. For APEX8_NL, use the final
logical netlist with only the zero-port decap_3, fill_1, fill_2 and
tapvpwrvgnd_1 instances omitted, as in the Week 6 simulation.
