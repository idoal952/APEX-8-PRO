
module tb_week3_handshake;

    logic clk = 0;
    logic rst = 0;
    logic signed [7:0] a = 0, b = 0;
    logic in_valid = 0, in_ready;
    logic out_valid, out_ready = 0;
    logic signed [23:0] result;

    logic signed [23:0] expected_acc = 0;
    logic expected_valid = 0;

    int cycle_count = 0;
    int accepted_count = 0;
    int delivered_count = 0;
    int discarded_count = 0;
    int check_count = 0;
    int pending_count = 0;

    apex8_top dut (
        .clk(clk),
        .rst(rst),
        .a(a),
        .b(b),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_ready(out_ready),
        .out_valid(out_valid),
        .result(result)
    );

    task automatic step(
        input logic reset_i,
        input logic valid_i,
        input logic ready_i,
        input logic signed [7:0] a_i,
        input logic signed [7:0] b_i
    );
        logic expected_ready;
        logic accept;
        logic deliver;
        logic signed [23:0] next_acc;
        logic next_valid;

        // Drive inputs while the clock is low.
        clk = 0;
        rst = reset_i;
        in_valid = valid_i;
        out_ready = ready_i;
        a = a_i;
        b = b_i;

        #1;

        // Check current state before rising clock edge.
        if (result !== expected_acc ||
            out_valid !== expected_valid)
            $fatal(1,
                "Cycle %0d: pre-edge state mismatch",
                cycle_count);

        expected_ready = !rst &&
                         (!expected_valid || out_ready);

        if (in_ready !== expected_ready)
            $fatal(1,
                "Cycle %0d: in_ready mismatch",
                cycle_count);

        accept = in_valid && expected_ready;
        deliver = !rst && expected_valid && out_ready;

        // Track pending transactions independently.
        if (rst) begin
            discarded_count += pending_count;
            pending_count = 0;
        end
        else begin
            if (accept)
                pending_count++;
            if (deliver)
                pending_count--;
        end

        if (pending_count < 0 || pending_count > 1)
            $fatal(1,
                "Cycle %0d: protocol accounting failure",
                cycle_count);

        // Calculate expected next state.
        next_acc = expected_acc;
        next_valid = expected_valid;

        if (rst) begin
            next_acc = 0;
            next_valid = 0;
        end
        else begin
            if (accept) begin
                next_acc = expected_acc +
                           ($signed(a) * $signed(b));
                next_valid = 1;
            end
            else if (deliver) begin
                next_valid = 0;
            end
        end

        // Advance DUT by one rising clock edge.
        clk = 1;
        #1;

        expected_acc = next_acc;
        expected_valid = next_valid;

        // Compare DUT against reference model.
        if (result !== expected_acc ||
            out_valid !== expected_valid)
            $fatal(1,
                "Cycle %0d: got acc=%0d valid=%b, expected acc=%0d valid=%b",
                cycle_count,
                result,
                out_valid,
                expected_acc,
                expected_valid);

        // Validate transaction accounting.
        if (pending_count != int'(expected_valid))
            $fatal(1,
                "Cycle %0d: pending count mismatch",
                cycle_count);

        if (accept)
            accepted_count++;

        if (deliver)
            delivered_count++;

        if (accepted_count !=
            delivered_count + discarded_count + pending_count)
            $fatal(1,
                "Cycle %0d: transaction conservation failure",
                cycle_count);

        check_count++;
        cycle_count++;

        clk = 0;
        #1;
    endtask

    initial begin

        $dumpfile("results/waveforms/week3_handshake.vcd");
        $dumpvars(0, tb_week3_handshake);

        $display("APEX-8 Week 3 Handshake Regression");

        // Test 1: Reset and first operation.
        step(1, 0, 0, 0, 0);
        step(0, 1, 1, 3, 4);

        // Test 2: Ten-cycle output stall.
        repeat (10)
            step(0, 1, 0, 7, -3);

        // Test 3: Consume and replace.
        step(0, 1, 1, -2, 5);

        // Test 4: Continuous input stream.
        repeat (100)
            step(0, 1, 1, 2, 3);

        // Test 5: No valid input.
        repeat (10)
            step(0, 0, 1, 100, -100);

        // Test 6: Mixed deterministic traffic.
        for (int i = 0; i < 200; i++) begin
            step(
                0,
                (i % 5 != 0),
                (i % 7 != 0),
                8'(i * 17),
                8'(i * 29)
            );
        end

        // Test 7: Reset while output is pending.
        step(0, 1, 1, 12, -8);
        step(0, 1, 0, 3, 7);
        step(1, 1, 1, 5, 6);

        // Test 8: Recovery after reset.
        step(0, 1, 1, -128, -128);
        step(0, 0, 1, 0, 0);

        $display("------------------------------");
        $display("PASS: Week 3 Handshake Regression");
        $display("Cycles checked: %0d", check_count);
        $display("Inputs accepted: %0d", accepted_count);
        $display("Outputs delivered: %0d", delivered_count);
        $display("Outputs discarded by reset: %0d",
                 discarded_count);
        $display("Pending outputs: %0d", pending_count);
        $display("------------------------------");

        $finish;
    end

endmodule
