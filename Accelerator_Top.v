`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.03.2026 14:15:03
// Design Name: 
// Module Name: Accelerator_Top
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


module Accelerator_Top(
    input clk, reset,
    output ready,
    output signed [63:0] result
    );
    
    reg signed [31:0] dense_d;
    reg signed [256*32-1:0] dense_u, dense_l;
    
    always @(posedge clk) begin
        if (reset) begin
            dense_d <= 32'sd0;
            dense_u <= {256*32{1'b0}};
            dense_l <= {256*32{1'b0}};
        end else begin
            dense_d <= dense_d + 1;
            dense_u <= {dense_u[256*32-33:0], dense_d}; // shift in something
            dense_l <= {dense_l[256*32-33:0], ~dense_d};
        end
    end
    
    Accelerator top (.clk(clk), .reset(reset), .dense_d(dense_d), .dense_u(dense_u), .dense_l(dense_l), .ready(ready), .result(result));
    
endmodule
