`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.12.2026 12:15:29
// Design Name: 
// Module Name: Packer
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


module Packer(
    input clk, reset, en_a, valid, set_up,
    input [8:0] addr,
    input [63:0] in,
    output [31:0] diag,
    output [256*32-1:0] upper_vals, lower_vals
    );
    
    parameter now = 2'b10;
    parameter centre = 9'd128;
    
    reg [1:0] go;
    reg [31:0] d_temp, diagonal;
    reg [256*32-1:0] up_temp, low_temp, upper, lower;
    
    reg [8:0] up_i, low_i;
    
    
    // handles loading individual sparse value pairs into output buses
    // synchronised to Counter output
    
    always @ (posedge clk) begin
        if (reset) begin
            upper <= {256*32{1'b0}};
            lower <= {256*32{1'b0}};
            up_temp <= {256*32{1'b0}};
            low_temp <= {256*32{1'b0}};
            d_temp <= 32'd0;
            diagonal <= 32'd0;
            low_i <= 9'b0;
            up_i <= 9'b0;
            go <= 2'b0;
        end
        else if (en_a && !set_up) begin
            if (go == now) begin
                upper <= up_temp;
                lower <= low_temp;
                diagonal <= d_temp;
                low_i <= 9'b0;
                up_i <= 9'b0;
                go <= go + 1'b1;
            end
            else if (go < now)
                go <= go + 1'b1;
        end
        else if (valid) begin
            go <= 2'b00;
            if (addr < centre) begin
                low_temp[low_i*32 +: 32] <= in[63:32];
                low_temp[(low_i+1'b1)*32 +: 32] <= in[31:0];
                low_i <= low_i + 9'd2;
            end
            else if (addr == centre) begin
                d_temp <= in[31:0];
            end
            else if (addr > centre && addr <= 9'd256) begin
                up_temp[up_i*32 +: 32] <= in[63:32];
                up_temp[(up_i+1'b1)*32 +: 32] <= in[31:0];
                up_i <= up_i + 9'd2;
            end
        end
    end
    
    assign upper_vals = upper;
    assign lower_vals = lower;
    assign diag = diagonal;
    
endmodule
