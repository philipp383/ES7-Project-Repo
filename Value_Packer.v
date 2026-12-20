`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.02.2026 20:43:19
// Design Name: 
// Module Name: Value_Packer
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


module Value_Packer(
    input clk, reset, ready,
    input [10:0] count,
    input signed [31:0] val_A, val_B,
    output signed [31:0] diag,
    output signed [256*32-1:0] upper_vals, lower_vals
    );
    
    
    parameter d_valid = 11'b11101111110;
    parameter start = 11'b11011111110;
    
    reg signed [31:0] d_temp, diagonal;
    reg signed [256*32-1:0] up_temp, low_temp, upper, lower;
    
    reg [7:0] up_i, low_i;
    
    
    // handles loading individual sparse value pairs into output buses
    // synchronised to Counter output
    
    always @ (posedge clk) begin
        if (reset) begin
            upper <= {256*32{1'b0}};
            lower <= {256*32{1'b0}};
            up_temp <= {256*32{1'b0}};
            low_temp <= {256*32{1'b0}};
            d_temp <= 32'sd0;
            diagonal <= 32'sd0;
            low_i <= 8'b0;
            up_i <= 8'b0;
        end
        else if (ready) begin
            upper <= up_temp;
            lower <= low_temp;
            diagonal <= d_temp;
            low_i <= 8'b0;
            up_i <= 8'b0;
        end
        else if (count >= start) begin
            if (count < d_valid) begin
                low_temp[low_i*32 +: 32] <= val_A;
                low_temp[(low_i+1'b1)*32 +: 32] <= val_B;
                low_i <= low_i + 8'd2;
            end
            else if (count == d_valid) begin
                d_temp <= val_B;
            end
            else if (count > d_valid) begin
                up_temp[up_i*32 +: 32] <= val_A;
                up_temp[(up_i+1'b1)*32 +: 32] <= val_B;
                up_i <= up_i + 8'd2;
            end
        end
    end
    
    assign upper_vals = upper;
    assign lower_vals = lower;
    assign diag = diagonal;
    
endmodule
