module tb_apex8_top;
    logic clk, rst;
    logic in_valid, in_ready, out_valid, out_ready;
    logic signed [7:0] a, b;
    logic signed [23:0] result;

    apex8_top dut (
        .clk(clk), .rst(rst), .a(a), .b(b),
        .in_valid(in_valid), .in_ready(in_ready),
        .out_ready(out_ready), .out_valid(out_valid), .result(result)
    );

    task automatic check_edge(
        input string label,
        input logic expected_ready,
        input logic expected_transfer,
        input logic signed [23:0] expected_delivered,
        input logic signed [23:0] expected_result,
        input logic expected_valid
    );
        logic transfer;

        #1;
        transfer = !rst && out_valid && out_ready;
        if (in_ready !== expected_ready || transfer !== expected_transfer)
            $fatal(1, "%s: unexpected in_ready or output transfer", label);
        if (expected_transfer && result !== expected_delivered)
            $fatal(1, "%s: delivered %0d, expected %0d",
                   label, result, expected_delivered);

        clk = 1'b1;
        #1;
        if (result !== expected_result || out_valid !== expected_valid)
            $fatal(1, "%s: got result=%0d valid=%b, expected result=%0d valid=%b",
                   label, result, out_valid, expected_result, expected_valid);

        $display("PASS: %s", label);
        clk = 1'b0;
    endtask

    initial begin
        clk = 0;
        rst = 1;
        in_valid = 0;
        out_ready = 0;
        a = 8'sd1;
        b = 8'sd13;
        check_edge("setup reset", 0, 0, 0, 0, 0);

        rst = 0;
        in_valid = 1;
        check_edge("setup pending result", 1, 0, 0, 13, 1);

        rst = 1;
        out_ready = 1;
        a = 8'sd2;
        b = 8'sd4;
        check_edge("1 reset with pending result", 0, 0, 0, 0, 0);

        rst = 0;
        check_edge("2 accept first pair", 1, 0, 0, 8, 1);

        out_ready = 0;
        a = 8'sd3;
        b = -8'sd2;
        check_edge("3 stall", 0, 0, 0, 8, 1);

        out_ready = 1;
        check_edge("4 deliver 8 and accept new pair", 1, 1, 8, 2, 1);

        in_valid = 0;
        check_edge("5 deliver 2 and clear valid", 1, 1, 2, 2, 0);

        $display("PASS: APEX-8 integration");
        $finish;
    end
endmodule
