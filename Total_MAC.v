`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.02.2026 18:12:11
// Design Name: 
// Module Name: Total_MAC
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


module Total_MAC(
    input clk, reset,
    input signed [31:0] sp_diag, d_diag,
    input signed [256*32-1:0] sp_Upper, sp_Lower, d_Upper, d_Lower,
    output signed [63:0] result
    );
    
    wire signed [63:0] upper_pr, lower_pr;
    reg signed [63:0] res, buffer;
    
    // splits sparse matrix into upper and lower half and computes partial results
    Upper_MAC upper (.clk(clk), .reset(reset), .A(sp_Upper), .B(d_Upper), .A_diag(sp_diag), .B_diag(d_diag), .partial_result(upper_pr));
    Lower_MAC lower (.clk(clk), .reset(reset), .A(sp_Lower), .B(d_Lower), .partial_result(lower_pr));
    
    
    // buffers lower output by one cycle for synchronisation purposes
    always @ (posedge clk) begin
        if (reset) begin
            res <= 64'b0;
            buffer <= 64'b0;
        end
        else begin
            res <= upper_pr + buffer;
            buffer <= lower_pr;
        end
    end
    
    assign result = res;
    
endmodule
