# APEX-8 PRO technical report

## Implementation

APEX-8 is a single-clock MAC with signed 8-bit operands and a wrapping
24-bit accumulator. The design separates the arithmetic expression,
accumulator state, and stream control into three SystemVerilog modules.
The accumulator register also drives the result output. A pending-result
bit controls whether that value may be consumed. When the output stalls,
backpressure inhibits accumulation and holds both the result and validity.
A consuming edge can accept a replacement pair.

The unpipelined datapath keeps control and valid alignment simple.
One transaction can be accepted per clock when the output is ready.
The feedback from the accumulator couples successive operations.

## Verification and synthesis

The design passed 520 directed arithmetic checks and a 328-cycle
handshake test. A cocotb scoreboard exercised the RTL against an
independently coded Python model. The seeded regression checks reset
priority, backpressure, consume-and-replace, overflow wraparound, and
transaction conservation. In 3,539 cycles, it accepted 2,626 operations,
delivered 2,614 results, and discarded 12 pending results during reset.
It drained the queue to zero. The same regression passed on the mapped
and routed logical netlists with zero-delay cell models.

The standalone Yosys run mapped the core to 631 SKY130 HD cells,
including 25 flip-flops. That run used the TT library at 1.80 V and 25 °C.
Its 4,715.77 µm² cell area represents a standalone mapping baseline.
LibreLane used a separate synthesis and implementation flow with physical
repair, clock-tree synthesis, and tap-cell insertion. The final routed
standard-cell area, including tap cells and excluding filler, was
8,657.05 µm² in a 33,344.5 µm² core.

## Physical verification and PPA

The layout was generated with LibreLane 3.0.16 and pinned SKY130A HD data.
Magic DRC, KLayout DRC, Netgen LVS, the router DRC, and connectivity checks
all reported zero errors. The Magic and KLayout GDS streams matched under
the flow's XOR check.

The initial routed variant passed setup and hold at a 50 ns clock period
but showed 219 max-transition violations in its worst corner. A resizer
run targeting the slow corner and excluding dedicated delay buffers
reduced that count to 11. A final driver swap after global routing
eliminated the remaining violations. Against the original routed variant,
standard-cell area fell 4.58% and routed length increased 0.27%. Worst hold
slack fell from +0.120 ns to +0.059 ns.

Extracted STA showed +27.353 ns worst setup slack and +0.059 ns worst hold
slack across the nine corners at 50 ns. With the physical layout and
10 ns each of input and output delay fixed, 23 ns was the fastest
passing period tested. The 22.5 ns test had three setup violations in
the worst corner. The released layout retains its 50 ns target.

## Scope of the results

The released artifact is a routed GDSII block. The checks cover the
documented tool decks and timing models. The design has no silicon
measurements or completed formal equivalence proof. Power analysis
uses explicit synthetic input activity and nominal extracted parasitics.
The reported 0.98–2.47 mW values at 20 MHz describe the two tested
activity scenarios. Power grid voltage drop was excluded from the
conclusions because source locations were unspecified.

See the [clock sweep](../analysis/timing_report.md),
[implementation comparison](../analysis/design_tradeoffs.md), and
[physical reproduction instructions](../physical_design/README.md).
