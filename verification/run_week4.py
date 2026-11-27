
"""Build and run APEX-8 Week 4 verification."""

import sys
from pathlib import Path
import xml.etree.ElementTree as ET

from cocotb_tools.runner import get_runner


ROOT = Path(__file__).resolve().parent.parent
VERIFY = ROOT / "verification"
BUILD = ROOT / "build" / "week4_cocotb"

SOURCES = [
    ROOT / "rtl" / "mac_datapath.sv",
    ROOT / "rtl" / "mac_accumulator.sv",
    ROOT / "rtl" / "apex8_top.sv",
]


def main():

    runner = get_runner("verilator")

    print("Building APEX-8 RTL with Verilator...")

    runner.build(
        sources=SOURCES,
        hdl_toplevel="apex8_top",
        build_dir=BUILD,
        always=True,
    )

    print("Starting cocotb randomized regression...")

    sys.path.insert(0, str(VERIFY))

    results_file = runner.test(
        hdl_toplevel="apex8_top",
        test_module="test_week4_cocotb",
        build_dir=BUILD,
        test_dir=BUILD,
        seed=20261117,
    )

    # Confirm that cocotb reported actual passing tests.
    tree = ET.parse(results_file)
    testcases = tree.findall(".//testcase")

    if not testcases:
        raise RuntimeError("No cocotb test results found")

    failures = [
        case for case in testcases
        if any(case.find(tag) is not None for tag in ("failure", "error", "skipped"))
    ]

    if failures:
        raise RuntimeError(
            f"{len(failures)} cocotb test(s) failed or were skipped"
        )

    print("PASS: Week 4 cocotb regression")
    print(f"Results XML: {results_file}")


if __name__ == "__main__":
    main()
