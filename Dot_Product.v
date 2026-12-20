`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.02.2026 18:13:16
// Design Name: 
// Module Name: Dot_Product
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


module Dot_Product(
    input clk, reset,
    input signed [16*32-1:0] A,
    input signed [16*32-1:0] B,
    output signed [63:0] C 
    );
    
    wire signed [31:0] a [0:15];
    wire signed [31:0] b [0:15];
    wire signed [63:0] p [0:15];
    reg signed [63:0] reg_p [0:15];
    wire signed [63:0] acc_out;
    wire signed [16*64-1:0] products;
    
    
    genvar i;
    
    // generate 16 instances  for a and b respectively
    generate
        for (i = 0; i < 16; i = i+1) begin: UNPACK
            assign a[i] = A[i*32 +: 32];
            assign b[i] = B[i*32 +: 32];
        end
    endgenerate
    
    // products and subsequent bus
    genvar j;
    generate
        for (j = 0; j < 16; j = j+1) begin: MUL
            assign p[j] = ($signed(a[j])*$signed(b[j]));
            
            // register products to facilitate proper pipelining
            always @ (posedge clk) begin
                if (reset) begin
                    reg_p[j] <= 64'sd0;
                end
                else begin
                    reg_p[j]<= p[j];
                end
            end
            // create bus as proper input for the adder tre
            assign products[j*64 +: 64] = reg_p[j];
        end
    endgenerate
        

    // accumulates products into partial product sum
    Adder_Tree Acc (.clk(clk), .reset(reset), .p(products), .partial_result(acc_out));    
    assign C = acc_out;
    
    
endmodule
