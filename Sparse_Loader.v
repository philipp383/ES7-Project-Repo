`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.02.2026 18:19:22
// Design Name: 
// Module Name: Sparse_Loader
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


module Sparse_Loader(
    input clk, reset,
    output ready,
    output signed [31:0] diag_value,
    output signed [256*32-1:0] upper_vals, lower_vals
    );
    
    wire valid;
    wire [10:0] counter_out;
    wire [31:0] outA, outB;
    
    // Counter for scheduling purposes
    Counter counter (.clk(clk), .reset(reset), .ready(ready), .count(counter_out));
    
    // Value_Loader loads sparse values via BRAM
    Value_Loader values (.clk(clk), .reset(reset), .count(counter_out), .valid(valid), .outA(outA), .outB(outB));
    
    // Value_Packer packing sparse values into output buses
    Value_Packer packer (.clk(clk), .reset(reset), .ready(ready), .count(counter_out), .val_A(outA), .val_B(outB), .diag(diag_value), .upper_vals(upper_vals), .lower_vals(lower_vals));
    
endmodule
