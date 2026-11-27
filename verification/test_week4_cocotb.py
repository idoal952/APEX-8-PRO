
"""APEX-8 PRO — Week 4 cocotb verification."""

import random

import cocotb
from cocotb.triggers import Timer

from golden_model import APEX8GoldenModel, signed_wrap


SEED = 20261117
RANDOM_CYCLES = 3000


@cocotb.test()
async def randomized_mac_verification(dut):

    rng = random.Random(SEED)
    model = APEX8GoldenModel()

    cycles = 0
    randomized_accepted = 0

    dut._log.info("APEX-8 Week 4 verification started")
    dut._log.info("Random seed: %d", SEED)

    dut.clk.value = 0

    async def step(rst, valid, ready, a, b):
        nonlocal cycles

        # Drive all inputs while the clock is low.
        dut.clk.value = 0
        dut.rst.value = int(rst)
        dut.in_valid.value = int(valid)
        dut.out_ready.value = int(ready)
        dut.a.value = a & 0xFF
        dut.b.value = b & 0xFF

        await Timer(2, unit="ns")

        # Compare pre-edge outputs.
        expected = model.get_outputs(rst, ready)

        actual_ready = int(dut.in_ready.value)
        actual_valid = int(dut.out_valid.value)
        actual_result = signed_wrap(
            int(dut.result.value), 24
        )

        assert actual_ready == int(expected["in_ready"]), (
            f"Cycle {cycles}: in_ready mismatch"
        )

        assert actual_valid == int(expected["out_valid"]), (
            f"Cycle {cycles}: pre-edge valid mismatch"
        )

        assert actual_result == expected["result"], (
            f"Cycle {cycles}: pre-edge result mismatch"
        )

        # Update independent Python reference.
        transaction = model.tick(
            rst=bool(rst),
            in_valid=bool(valid),
            out_ready=bool(ready),
            a=a,
            b=b,
        )

        # Advance the actual RTL clock.
        dut.clk.value = 1
        await Timer(2, unit="ns")

        # Compare post-edge outputs.
        actual_valid = int(dut.out_valid.value)
        actual_result = signed_wrap(
            int(dut.result.value), 24
        )

        assert actual_valid == int(transaction["out_valid"]), (
            f"Cycle {cycles}: post-edge valid mismatch"
        )

        assert actual_result == transaction["result"], (
            f"Cycle {cycles}: post-edge result mismatch. "
            f"Got {actual_result}, "
            f"expected {transaction['result']}"
        )

        # Check transaction conservation.
        model.check_accounting()

        cycles += 1

        return transaction

    # -----------------------------------------
    # Test 1: Reset and signed arithmetic
    # -----------------------------------------

    await step(1, 0, 0, 0, 0)
    await step(0, 1, 1, 3, 4)

    assert model.acc == 12

    # -----------------------------------------
    # Test 2: Extended backpressure
    # -----------------------------------------

    for _ in range(20):
        await step(0, 1, 0, -7, 9)

    assert model.acc == 12
    assert model.out_valid

    # Consume the old result and accept a new one.
    await step(0, 1, 1, -2, 5)

    assert model.acc == 2

    # -----------------------------------------
    # Test 3: Signed extreme values
    # -----------------------------------------

    await step(1, 0, 0, 0, 0)
    await step(0, 1, 1, -128, -128)

    assert model.acc == 16384

    # -----------------------------------------
    # Test 4: Accumulator wraparound
    # -----------------------------------------

    await step(1, 0, 0, 0, 0)

    for _ in range(512):
        await step(0, 1, 1, -128, -128)

    assert model.acc == -8388608, (
        "24-bit wraparound failed"
    )

    dut._log.info("Directed arithmetic tests passed")

    # -----------------------------------------
    # Test 5: Randomized verification
    # -----------------------------------------

    for i in range(RANDOM_CYCLES):

        # Occasionally reset during activity.
        rst = (rng.randrange(251) == 0)

        # Independent random input/output control.
        valid = rng.random() < 0.88
        ready = rng.random() < 0.78

        # Random signed 8-bit operands.
        a = rng.randint(-128, 127)
        b = rng.randint(-128, 127)

        transaction = await step(
            rst, valid, ready, a, b
        )

        if transaction["accepted"]:
            randomized_accepted += 1

        if (i + 1) % 500 == 0:
            dut._log.info(
                "Random cycles completed: %d/%d",
                i + 1,
                RANDOM_CYCLES,
            )

    # -----------------------------------------
    # Test 6: Drain pending output
    # -----------------------------------------

    await step(0, 0, 1, 0, 0)

    pending = model.check_accounting()

    assert pending == 0, (
        "Pending output remains after drain"
    )

    # Require at least 1000 randomized accepted inputs.
    assert randomized_accepted >= 1000, (
        f"Insufficient randomized operations: "
        f"{randomized_accepted}"
    )

    # -----------------------------------------
    # Final verification summary
    # -----------------------------------------

    dut._log.info("--------------------------------")
    dut._log.info("PASS: APEX-8 Week 4 cocotb")
    dut._log.info("Seed: %d", SEED)
    dut._log.info("Cycles checked: %d", cycles)
    dut._log.info(
        "Randomized inputs accepted: %d",
        randomized_accepted,
    )
    dut._log.info(
        "Total inputs accepted: %d",
        model.accepted,
    )
    dut._log.info(
        "Total outputs delivered: %d",
        model.delivered,
    )
    dut._log.info(
        "Discarded by reset: %d",
        model.discarded,
    )
    dut._log.info("Pending outputs: %d", pending)
    dut._log.info("--------------------------------")
