module tb_mac_accumulator;
    logic clk, rst, enable;
    logic signed [7:0] a, b;
    logic signed [23:0] acc;

    mac_accumulator dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .a(a),
        .b(b),
        .acc(acc)
    );

    task automatic check_edge(
        input string label,
        input logic signed [23:0] expected
    );
        #1;
        clk = 1'b1;
        #1;
        if (acc !== expected)
            $fatal(1, "%s: expected acc = %0d, got %0d", label, expected, acc);

        $display("PASS: %s, acc = %0d", label, acc);
        clk = 1'b0;
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        enable = 1'b1;
        a = 8'sd2;
        b = 8'sd4;
        check_edge("reset", 24'sd0);

        rst = 1'b0;
        check_edge("first update", 24'sd8);

        enable = 1'b0;
        a = 8'sd3;
        b = -8'sd2;
        check_edge("hold", 24'sd8);

        enable = 1'b1;
        check_edge("second update", 24'sd2);

        $finish;
    end
endmodule
