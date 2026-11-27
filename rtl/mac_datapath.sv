module mac_datapath (
    input  logic signed [7:0]  a,
    input  logic signed [7:0]  b,
    input  logic signed [23:0] acc,
    output logic signed [23:0] next_acc
);
    logic signed [15:0] product;
    logic signed [23:0] product_extended;

    assign product = a * b;
    assign product_extended = {{8{product[15]}}, product};
    assign next_acc = acc + product_extended;
endmodule
