
"""APEX-8 PRO — Independent Python Golden Model.

Cycle-accurate reference for an 8-bit signed MAC
with a 24-bit wrapping accumulator and a single
registered valid/ready output slot.
"""


def signed_wrap(value: int, bits: int) -> int:
    """Convert an integer to a signed two's-complement value."""
    mask = (1 << bits) - 1
    value &= mask

    if value & (1 << (bits - 1)):
        value -= 1 << bits

    return value


class APEX8GoldenModel:
    """Reference model for the APEX-8 streaming MAC."""

    def __init__(self):
        self.acc = 0
        self.out_valid = False

        self.accepted = 0
        self.delivered = 0
        self.discarded = 0

    def get_outputs(self, rst: bool, out_ready: bool):
        """Return the combinational ready and registered outputs."""
        in_ready = (
            not rst and
            (not self.out_valid or out_ready)
        )

        return {
            "in_ready": bool(in_ready),
            "out_valid": self.out_valid,
            "result": self.acc,
        }

    def tick(
        self,
        rst: bool,
        in_valid: bool,
        out_ready: bool,
        a: int,
        b: int,
    ):
        """Advance the reference by one rising clock edge."""

        outputs_before = self.get_outputs(rst, out_ready)

        accept = in_valid and outputs_before["in_ready"]
        deliver = self.out_valid and out_ready and not rst

        if rst:
            if self.out_valid:
                self.discarded += 1

            self.acc = 0
            self.out_valid = False

        else:
            if deliver:
                self.delivered += 1

            if accept:
                a_signed = signed_wrap(a, 8)
                b_signed = signed_wrap(b, 8)

                product = a_signed * b_signed
                self.acc = signed_wrap(self.acc + product, 24)

                self.accepted += 1
                self.out_valid = True

            elif deliver:
                self.out_valid = False

        return {
            "accepted": bool(accept),
            "delivered": bool(deliver),
            "result": self.acc,
            "out_valid": self.out_valid,
        }

    def check_accounting(self):
        """Verify transaction conservation."""
        pending = int(self.out_valid)

        assert (
            self.accepted ==
            self.delivered + self.discarded + pending
        ), "Transaction conservation failed"

        return pending


if __name__ == "__main__":

    model = APEX8GoldenModel()

    # Reset
    model.tick(True, False, False, 0, 0)
    assert model.acc == 0

    # First MAC: 3 * 4 = 12
    model.tick(False, True, True, 3, 4)
    assert model.acc == 12

    # Backpressure: result must remain stable
    for _ in range(10):
        model.tick(False, True, False, 7, -3)
        assert model.acc == 12
        assert model.out_valid

    # Consume and replace: 12 + (-2 * 5) = 2
    model.tick(False, True, True, -2, 5)
    assert model.acc == 2

    # Consume output without new input
    model.tick(False, False, True, 0, 0)
    assert model.acc == 2
    assert not model.out_valid

    # Signed corner case after reset
    model.tick(True, False, False, 0, 0)
    model.tick(False, True, True, -128, -128)
    assert model.acc == 16384

    # Wraparound after 512 accumulated products
    model.tick(True, False, False, 0, 0)

    for _ in range(512):
        model.tick(False, True, True, -128, -128)

    assert model.acc == -8388608

    # Drain the last pending output
    model.tick(False, False, True, 0, 0)

    assert model.check_accounting() == 0

    print("PASS: APEX-8 Python Golden Model")
    print("PASS: Signed arithmetic")
    print("PASS: Backpressure")
    print("PASS: Consume and replace")
    print("PASS: 24-bit wraparound")
    print("PASS: Transaction conservation")
