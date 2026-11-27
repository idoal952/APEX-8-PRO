module mac_accumulator (
    input  logic               clk,
    input  logic               rst,
    input  logic               enable,
    input  logic signed [7:0]  a,
    input  logic signed [7:0]  b,
    output logic signed [23:0] acc
);
    logic signed [23:0] next_acc;

    mac_datapath datapath (
        .a(a),
        .b(b),
        .acc(acc),
        .next_acc(next_acc)
    );

    always_ff @(posedge clk) begin
        if (rst)
            acc <= '0;
        else if (enable)
            acc <= next_acc;
    end
endmodule
