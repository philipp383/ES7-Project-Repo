`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 04:06:05
// Design Name: 
// Module Name: Sparse_Loader_Test
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Sparse_Loader_Test(
    input clk, clk_ui, en_A, en_B, ena, wea, set_up, reset,
    input [2:0] addra, count_A,
    input [3:0] count,
    input [63:0] in,
    output [31:0] diag,
    output [4*32-1:0] upper, lower
     
    );
    wire valid;
    wire [2:0] addr;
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
    
    Value_Packer Packer(
        .clk(clk), // input
        .reset(reset), // input
        .en_a(en_A), // input
        .valid(valid),
        .set_up(set_up), 
        .addr(addr),  // [2:0] input
        .in(out_sp), // [63:0] input
        .diag(diag), //  [31:0] output
        .upper_vals(upper), // [5*32-1:0] output
        .lower_vals(lower) //  [5*32-1:0] output
    );
    
endmodule
