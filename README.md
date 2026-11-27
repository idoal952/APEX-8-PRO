# APEX-8 PRO

APEX-8 is an 8-bit signed multiply-accumulate core implemented in SystemVerilog and routed in SKY130A HD. Each accepted pair contributes a signed product to a 24-bit accumulator. The streaming interface supports backpressure and can accept one pair per cycle when the receiver is ready.

![Routed APEX-8 layout rendered from the SKY130A design](physical_design/layout/apex8_top.png)

## Results

| Metric | Result |
| --- | ---: |
| Layout and core area | 200 × 200 µm outline, 33,344.5 µm² core |
| Standard-cell area | 8,657.05 µm² after routing, excluding filler |
| Design clock | 50 ns (20 MHz) |
| Worst post-route setup / hold slack | +27.353 ns / +0.059 ns across nine corners |
| Fastest passing clock period tested on the same layout | 23 ns (43.48 MHz) |
| Slew violations in the worst corner | 219 → 11 → 0 |
| Physical verification | 0 Magic DRC, KLayout DRC, and Netgen LVS errors |
| Seeded functional regression | 3,539 cycles, 2,111 randomized accepted operations |

The clock sweep kept input and output delays fixed at 10 ns. Results are from extracted static timing analysis. The GDSII represents a routed block developed for an educational project. See the technical report for the scope of the checks.

## Architecture

The core computes `acc_next = acc + sign_extend(a * b)`, with a 16-bit product and a 24-bit two's-complement result that wraps modulo 2²⁴. The accumulator doubles as the output data register. One additional flip-flop tracks a pending result.

The receiver transfers a pending result when `out_valid && out_ready` is true on a rising edge outside reset. A stalled result remains stable until accepted or cleared by reset. The core can deliver the pending result and accept a replacement on the same edge.

| Signals | Width | Role |
| --- | ---: | --- |
| `clk`, `rst` | 1 each | Rising-edge clock, active-high synchronous reset |
| `a`, `b` | 8 each | Signed operands |
| `in_valid`, `in_ready` | 1 each | Input handshake |
| `out_valid`, `out_ready` | 1 each | Output handshake |
| `result` | 24 | Signed accumulator value, qualified by `out_valid` |

## Reproduce the checks

Run from the repository root with Verilator 5.054 on PATH. The first check needs only Verilator and a C++ toolchain.

```sh
verilator --binary -j 2 -Wall --top-module tb_apex8_top \
  rtl/mac_datapath.sv rtl/mac_accumulator.sv rtl/apex8_top.sv \
  verification/tb_apex8_top.sv
./obj_dir/Vtb_apex8_top
```

Expected output includes `PASS: APEX-8 integration`. For the full RTL regression, use the project Python environment with cocotb 2.1.0.

```sh
python verification/run_week4.py
```

For mapped synthesis and the gate-level regression, see the [synthesis instructions](synthesis/README.md). For the LibreLane 3.0.16 flow and pinned SKY130 PDK revision, see the [physical design instructions](physical_design/README.md).

## Engineering evidence

- [Cycle-level specification](docs/APEX8_Specification.md)
- [Technical report](docs/technical_report.md) and [interview notes](docs/interview_prep.md)
- [Timing, clock sweep, and power assumptions](analysis/timing_report.md)
- [Physical design comparison](analysis/design_tradeoffs.md) and [PPA data](analysis/ppa_results.csv)
- [Routed GDSII](physical_design/layout/apex8_top.gds) and [post-route metrics](physical_design/reports/postroute_metrics.json)
- [Project milestones](PROJECT_STATUS.md) and [third-party notices](THIRD_PARTY_NOTICES.md)
