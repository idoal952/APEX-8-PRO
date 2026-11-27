# APEX-8 physical implementation

The routed APEX-8 MAC uses SKY130A and the sky130_fd_sc_hd cell library.
The block is 200 × 200 µm, with a 50 ns clock period, 10 ns interface
delays, and a 0.75 ns maximum transition limit.

| Post-route check | Baseline | Optimized | After global routing repair |
| --- | ---: | ---: | ---: |
| Maximum slew violations in any corner | 219 | 11 | 0 |
| Worst setup slack (ns) | +24.899 | +26.749 | +27.353 |
| Worst hold slack (ns) | +0.120 | +0.059 | +0.059 |
| Magic DRC errors | 0 | 0 | 0 |
| KLayout DRC errors | 0 | 0 | 0 |
| Netgen LVS errors | 0 | 0 | 0 |

The optimization targeted the slow corner during resizer steps and excluded
clkdlybuf cells. The final repair changed driver fanout79 from buf_1 to
clkbuf_2 before detailed routing. Router DRC, antenna, disconnected-pin,
GDS XOR, max capacitance, and max fanout checks reported zero violations.
Setup and hold passed at all nine reported corners.

The routed netlist passed the 3,539-cycle cocotb regression against the
Week 4 Python model, with zero-delay Liberty-based models. Four types of
physical cells instantiated with no signal ports were omitted from simulation.

The post-global-routing repair emitted missing-route diagnostics during
parasitic estimation. Detailed routing and final connectivity checks passed.
The worst setup corner reported three unannotated clock-load outputs and
zero partially unannotated drivers. The router warned about unsupported
LEF58 enclosure syntax. DRC results reflect the Magic and KLayout decks
used. IR drop is omitted because power source locations were unspecified.
The long-wire checker was skipped because no threshold was configured.

## Reproduce the optimized run

Use LibreLane 3.0.16 (commit 01ddb25e4424f6f5aaf6b951b14a2b6fdcf737c0)
and SKY130 PDK revision 8afc8346a57fe1ab7934ba5a6056ea8b43078e71.
From a shell with LibreLane enabled, enter the repository root and set
PDK_ROOT if the project PDK is outside the default location.

```sh
librelane --pdk sky130A --jobs 2 --condensed \
  --to OpenROAD.GlobalPlacement --run-tag replay-placement \
  physical_design/config_baseline.json

librelane --pdk sky130A --jobs 2 --condensed \
  --from OpenROAD.RepairDesignPostGPL --to OpenROAD.GlobalRouting \
  --with-initial-state physical_design/runs/replay-placement/28-openroad-globalplacement/state_out.json \
  --run-tag replay-grt physical_design/config.json

librelane --pdk sky130A --jobs 2 --condensed \
  --from OpenROAD.RepairDesignPostGRT \
  --with-initial-state physical_design/runs/replay-grt/08-openroad-globalrouting/state_out.json \
  --override-config RUN_POST_GRT_DESIGN_REPAIR=true \
  --run-tag replay-final physical_design/config.json
```

The GDS, rendering, metrics and recorded checks are under layout/ and
reports/. Generated run directories are ignored by Git.
