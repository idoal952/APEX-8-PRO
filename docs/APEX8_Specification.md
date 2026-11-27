# APEX-8 PRO — Cycle-Level Specification

## Datapath

Each accepted pair contains two signed 8-bit operands. The core computes a
signed 16-bit product, sign-extends it to 24 bits, and adds it to the signed
24-bit accumulator. The accumulator wraps modulo 2^24.

```mermaid
flowchart TD
    AB["Signed 8-bit operands"] --> MUL["Signed multiply"]
    MUL -->|16 bits| EXT["Sign extension"]
    EXT -->|24 bits| ADD["24-bit adder"]
    ADD -->|next_acc| ACC["24-bit accumulator"]
    ACC -->|acc feedback| ADD
    ACC --> RESULT["result"]
    CTRL["Transfer control and out_valid state"] -->|enable| ACC
```

## Interface and clocking

- All transfers occur on rising edges of `clk`.
- `in_ready = !rst && (!out_valid || out_ready)`.
- An input pair is accepted when `in_valid && in_ready`. On that edge,
  the accumulator stores the new sum and `out_valid` becomes 1.
- A result is delivered when `!rst && out_valid && out_ready`. The
  receiver samples the `result` value present before that edge.
- Delivery without a replacement clears `out_valid` and preserves the
  accumulator. While a result is stalled and reset is inactive, both
  `result` and `out_valid` stay stable.
- Active-high synchronous reset clears the accumulator and `out_valid`
  on the rising edge. While `rst` is high, `in_ready` is low and the
  interface counts no output transfer.

## Integration test sequence

The test first prepares a pending result of 13 through the input interface.

| Edge | Inputs before the edge | in_ready | Delivered | result after edge | out_valid after edge |
|---|---|---:|---:|---:|---:|
| 1 | Reset active, pair (2, 4), receiver ready | 0 | — | 0 | 0 |
| 2 | Pair (2, 4), receiver ready | 1 | — | 8 | 1 |
| 3 | Pair (3, -2), receiver stalled | 0 | — | 8 | 1 |
| 4 | Same pair, receiver ready | 1 | 8 | 2 | 1 |
| 5 | No valid input, receiver ready | 1 | 2 | 2 | 0 |
