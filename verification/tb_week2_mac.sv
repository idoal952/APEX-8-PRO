
`timescale 1ns/1ps

module tb_week2_mac;

    logic clk = 0;
    logic rst = 0;
    logic enable = 0;

    logic signed [7:0] a = 0;
    logic signed [7:0] b = 0;
    logic signed [23:0] acc;

    logic signed [23:0] expected = 0;
    int checks = 0;

    always #5 clk = ~clk;

    mac_accumulator dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .a(a),
        .b(b),
        .acc(acc)
    );

    task automatic step(
        input bit reset_v,
        input bit enable_v,
        input logic signed [7:0] a_v,
        input logic signed [7:0] b_v,
        input string test_name
    );
        logic signed [31:0] product_ref;
        logic signed [31:0] sum_ref;

        @(negedge clk);

        rst = reset_v;
        enable = enable_v;
        a = a_v;
        b = b_v;

        if (reset_v) begin
            expected = 0;
        end
        else if (enable_v) begin
            product_ref = $signed(a_v) * $signed(b_v);
            sum_ref = $signed({{8{expected[23]}}, expected}) + product_ref;
            expected = sum_ref[23:0];
        end

        @(posedge clk);
        #1;

        if (acc !== expected)
            $fatal(1,
                "FAIL %s: got=%0d expected=%0d",
                test_name, $signed(acc),
                $signed(expected));

        checks++;
    endtask

    initial begin
        $dumpfile("results/waveforms/week2_mac.vcd");
        $dumpvars(0, tb_week2_mac);

        step(1, 0, 0, 0, "initial_reset");

        step(0, 1, 3, 4, "positive_1");
        step(0, 1, 5, 6, "positive_2");
        step(0, 1, -2, 7, "negative_product");

        $display("ACC after three operations = %0d",
                 $signed(acc));

        if (acc !== 24'sd28)
            $fatal(1, "Expected 28 after three operations");

        step(0, 0, 100, 100, "enable_hold");
        step(0, 1, 8'sh80, 8'sh80, "min_times_min");
        step(0, 1, 8'sh80, 8'sd127, "min_times_max");
        step(1, 1, 127, 127, "reset_priority");

        // 512 * 16384 = 8388608
        // Signed 24-bit result wraps to -8388608.

        for (int i = 0; i < 512; i++) begin
            step(0, 1, 8'sh80, 8'sh80, "overflow");
        end

        if (acc !== 24'sh800000)
            $fatal(1, "Overflow result mismatch");

        $display("Wraparound result = %0d",
                 $signed(acc));

        $display("PASS: %0d checks completed", checks);
        $finish;
    end

endmodule
