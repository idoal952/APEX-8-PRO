# APEX-8 PRO interview notes

## Two-minute walkthrough

I designed an 8-bit signed streaming multiply-accumulate core in
SystemVerilog. It sign-extends the product and accumulates it in 24 bits.
A pending-result bit and a ready/valid handshake let the core hold its
output under backpressure or deliver one result and accept the next
input on the same edge.

I verified arithmetic and handshake behavior with directed checks and an
independent Python scoreboard. I reused a seeded 3,539-cycle regression
at RTL and on both the mapped and routed netlists. The scoreboard also
accounted for results flushed by reset, so it checked transaction
conservation as well as arithmetic.

I mapped the design with Yosys and routed it with LibreLane and OpenROAD
on SKY130. The first routed variant had positive setup and hold slack
but up to 219 slew violations. I targeted the slow corner in the resizer,
then repaired the remaining multi-load net after global routing. The
final design reports zero slew, DRC, and LVS errors in the checks I ran.
I kept the 20 MHz design target and used extracted STA to test shorter
periods. At 43.48 MHz the same layout still met the specified interface
budget. At 44.44 MHz, it started failing setup.

## Questions to practice

| Question | Answer to build on |
| --- | --- |
| Why use a 16-bit product? | The largest positive product is `(-128) × (-128) = 16,384`, which exceeds the signed 15-bit range. |
| What happens on a stall? | A pending result with `out_ready = 0` drives `in_ready` low. It holds accumulator data and validity. |
| What was the verification strategy? | Directed arithmetic and protocol tests, followed by model-based cycle checks and transaction accounting at RTL and gate level. |
| How can setup pass while slew fails? | Setup checks the arrival time relative to the capture edge. Slew checks transition duration on individual pins. A slow edge can still arrive by its deadline. |
| What was traded away? | Worst hold slack fell by about 61 ps versus the first routed variant. The final hold margin is still positive, at about 59 ps. |
| What is the timing limit? | 23 ns was the shortest tested passing period under the fixed 10 ns external input and output constraints. It is an STA result for this layout. |
| What would you improve next? | Try a multiplier/accumulator pipeline if the throughput target changes, then re-verify latency, valid alignment, and backpressure. |

## CV bullets

- Designed and verified an 8-bit signed streaming MAC in SystemVerilog with
  a 24-bit accumulator, ready/valid flow control, and a Python scoreboard.
- Implemented the core in SKY130A HD with LibreLane/OpenROAD, closed 219
  max-transition violations, and delivered routed GDSII with clean
  Magic/KLayout DRC and Netgen LVS checks.
- Ran extracted static timing analysis across nine timing corners and
  characterized clock and area trade-offs across three routed variants.
