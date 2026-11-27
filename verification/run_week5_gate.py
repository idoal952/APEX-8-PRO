"""Verify the mapped SKY130 netlist against the Week 4 Python model."""

from pathlib import Path
import subprocess
import sys
import xml.etree.ElementTree as ET

from cocotb_tools.runner import get_runner


ROOT = Path(__file__).resolve().parent.parent
BUILD = ROOT / "build" / "week5_gate"

MODEL_SCRIPT = """
read_liberty -ignore_miss_func -ignore_miss_data_latch synthesis/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_verilog synthesis/netlists/apex8_sky130.v
hierarchy -check -top apex8_top
write_verilog -noattr build/week5_gate/gate_sim.v
"""


def main():
    BUILD.mkdir(parents=True, exist_ok=True)
    sys.path.insert(0, str(ROOT / "verification"))

    subprocess.run(
        ["yosys", "-l", str(BUILD / "gate_models.log"), "-p", MODEL_SCRIPT],
        cwd=ROOT,
        check=True,
    )

    runner = get_runner("verilator")
    runner.build(
        sources=[BUILD / "gate_sim.v"],
        hdl_toplevel="apex8_top",
        build_dir=BUILD,
        build_args=["-Wno-fatal"],
        log_file=BUILD / "gate_build.log",
    )
    results = runner.test(
        hdl_toplevel="apex8_top",
        test_module="test_week4_cocotb",
        build_dir=BUILD,
        test_dir=BUILD,
        seed=20261117,
        log_file=BUILD / "gate_simulation.log",
    )
    cases = ET.parse(results).findall(".//testcase")
    if not cases or any(
        case.find(tag) is not None
        for case in cases
        for tag in ("failure", "error", "skipped")
    ):
        raise RuntimeError("Mapped-netlist verification failed or was skipped")

    print("PASS: SKY130 mapped-netlist functional verification")
    print(f"Results: {results}")


if __name__ == "__main__":
    main()
