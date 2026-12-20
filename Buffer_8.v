`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.02.2026 20:32:51
// Design Name: 
// Module Name: Buffer_8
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


module Buffer_8(
    input clk, reset,
    input signed[31:0] sparse, dense,
    output signed [63:0] out
    );
    
    wire signed [31:0] in_sp, in_d;
    reg signed [63:0] prod, r0, r1 ,r2, r3, r4, r5, r6, r7, r8;
    
    // Basic Shift register to act as buffer
    // Buffers output by 9 cycles --> accounts for multiplication of diagonal elements
    // not much else to it
    
    assign in_sp = sparse;
    assign in_d = dense;
    
    always @ (posedge clk) begin
        if (reset) begin
            r0 <= 64'sd0; r1 <= 64'sd0; r2 <= 64'sd0; r3 <= 64'sd0;
            r4 <= 64'sd0; r5 <= 64'sd0; r6 <= 64'sd0; r7 <= 64'sd0;
            r8 <= 64'sd0;
        end
        else begin
            prod <= (in_sp * in_d);
            r0 <= prod;
            r1 <= r0;
            r2 <= r1;
            r3 <= r2;
            r4 <= r3;
            r5 <= r4;
            r6 <= r5;
            r7 <= r6;
            r8 <= r7;
        end
    end
    
    assign out = r7;
endmodule
