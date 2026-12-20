module Sparse_Source(
    input clk, clk_ui, en_A, en_B, ena, wea, set_up, reset,
    input [8:0] addra, count_A,
    input [63:0] in,
    output [31:0] diag,
    output [256*32-1:0] upper, lower
     
    );
    wire valid;
    wire [8:0] addr;
    wire [63:0] out_sp;
    
    Sparse_Set Source(
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .en_A(en_A),
        .en_B(en_B),
        .set_up(set_up),
        .ena(ena),
        .wea(wea),
        .addra(addra), // [2:0] input
        .count_A(count_A), // [2:0] input
        .in(in), // [63:0]  input
        .valid(valid),
        .addrb(addr), // [2:0] output
        .out(out_sp) // [63:0] output
    );
    
    Packer Packer(
        .clk(clk), // input
        .reset(reset), // input
        .en_a(en_A), // input
        .valid(valid),
        .set_up(set_up), 
        .addr(addr),  // [2:0] input
        .in(out_sp), // [63:0] input
        .diag(diag), //  [31:0] output
        .upper_vals(upper), // [256*32-1:0] output
        .lower_vals(lower) //  [256*32-1:0] output
    );
    
endmodule
