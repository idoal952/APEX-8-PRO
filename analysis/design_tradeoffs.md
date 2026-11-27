# Physical design trade-offs

All three variants use the same 50 ns clock target, 200 × 200 µm die,
and 33,344.5 µm² core. The standard-cell area in the table excludes
filler and includes tap cells. This keeps each measurement comparable
even though fillers occupy the unclaimed row area in the final layout.

| Post-route metric | Baseline | Before final repair | Final |
| --- | ---: | ---: | ---: |
| Standard-cell area (µm²) | 9,072.45 | 8,655.80 | 8,657.05 |
| Routed length (µm) | 17,263 | 17,321 | 17,310 |
| Vias | 5,027 | 5,156 | 5,156 |
| Worst setup slack (ns) | +24.899 | +26.749 | +27.353 |
| Worst hold slack (ns) | +0.120 | +0.059 | +0.059 |
| Max slew violations in any corner | 219 | 11 | 0 |

The first intervention combined slow-corner resizer targeting and an
exclusion of dedicated delay buffers. Area fell and setup slack
improved, while worst hold slack fell by 61 ps. The last repair
upsized the driver of the net responsible for the remaining slew
violations. It added 1.25 µm² and improved worst setup slack by
0.605 ns. Hold slack changed by less than 1 ps in that last step.

The final variant is the release candidate for this implementation.
Relative to the initial run, its standard-cell area fell by 4.58%
and its wire length grew by 0.27%. It passed the same DRC and LVS
checks. The hold margin is the constraint to watch if the clock
tree or physical design changes.
