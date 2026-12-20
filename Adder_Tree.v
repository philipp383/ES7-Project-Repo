`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.02.2026 20:11:58
// Design Name: 
// Module Name: Adder_Tree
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


module Adder_Tree(
    input clk, reset,
    input signed [16*64-1:0] p,
    output reg signed [63:0] partial_result
    );
    
    wire signed [63:0] p0  = p[0*64  +: 64];
    wire signed [63:0] p1  = p[1*64  +: 64];
    wire signed [63:0] p2  = p[2*64  +: 64];
    wire signed [63:0] p3  = p[3*64  +: 64];
    wire signed [63:0] p4  = p[4*64  +: 64];
    wire signed [63:0] p5  = p[5*64  +: 64];
    wire signed [63:0] p6  = p[6*64  +: 64];
    wire signed [63:0] p7  = p[7*64  +: 64];
    wire signed [63:0] p8  = p[8*64  +: 64];
    wire signed [63:0] p9  = p[9*64  +: 64];
    wire signed [63:0] p10 = p[10*64 +: 64];
    wire signed [63:0] p11 = p[11*64 +: 64];
    wire signed [63:0] p12 = p[12*64 +: 64];
    wire signed [63:0] p13 = p[13*64 +: 64];
    wire signed [63:0] p14 = p[14*64 +: 64];
    wire signed [63:0] p15 = p[15*64 +: 64];
    
    reg signed [63:0] e0, e1, e2, e3, e4, e5 ,e6 ,e7;
    reg signed [63:0] q0, q1, q2, q3;
    reg signed [63:0] h0, h1;
    
    
    // adder tree to produce one single output sum
    always @ (posedge clk) begin
        if (reset) begin
            e0 <= 64'sd0;
            e1 <= 64'sd0;
            e2 <= 64'sd0;
            e3 <= 64'sd0;
            e4 <= 64'sd0;
            e5 <= 64'sd0;
            e6 <= 64'sd0;
            e7 <= 64'sd0;
    
            q0 <= 64'sd0;
            q1 <= 64'sd0; 
            q2 <= 64'sd0; 
            q3 <= 64'sd0;    
    
            h0 <= 64'sd0;
            h1 <= 64'sd0;
            
            partial_result <= 64'sd0;
        end
        else begin
            e0 <= p0 + p1;
            e1 <= p2 + p3;
            e2 <= p4 + p5;
            e3 <= p6 + p7;
            e4 <= p8 + p9;
            e5 <= p10 + p11;
            e6 <= p12 + p13;
            e7 <= p14 + p15;
    
            q0 <= e0 + e1;
            q1 <= e2 + e3; 
            q2 <= e4 + e5; 
            q3 <= e6 + e7;     
    
            h0 <= q0 + q1;
            h1 <= q2 + q3;
            
            partial_result <= h0 + h1;
        end
    end
    

endmodule
