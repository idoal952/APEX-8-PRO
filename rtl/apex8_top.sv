module apex8_top (
    input  logic               clk,
    input  logic               rst,
    input  logic signed [7:0]  a,
    input  logic signed [7:0]  b,
    input  logic               in_valid,
    output logic               in_ready,
    input  logic               out_ready,
    output logic               out_valid,
    output logic signed [23:0] result
);
    logic accept_input;
    logic take_output;

    assign in_ready = !rst && (!out_valid || out_ready);
    assign accept_input = in_valid && in_ready;
    assign take_output = !rst && out_valid && out_ready;

    mac_accumulator accumulator (
        .clk(clk),
        .rst(rst),
        .enable(accept_input),
        .a(a),
        .b(b),
        .acc(result)
    );

    always_ff @(posedge clk) begin
        if (rst)
            out_valid <= 1'b0;
        else if (accept_input)
            out_valid <= 1'b1;
        else if (take_output)
            out_valid <= 1'b0;
    end
endmodule
