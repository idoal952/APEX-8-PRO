module tb_mac_datapath;
    logic signed [7:0] a, b;
    logic signed [23:0] acc, next_acc;

    mac_datapath dut (
        .a(a),
        .b(b),
        .acc(acc),
        .next_acc(next_acc)
    );

    initial begin
        a = 8'sd3;
        b = -8'sd2;
        acc = 24'sd8;

        #1;
        if (next_acc !== 24'sd2)
            $fatal(1, "Expected next_acc = 2, got %0d", next_acc);

        $display("PASS: next_acc = %0d", next_acc);
        $finish;
    end
endmodule
