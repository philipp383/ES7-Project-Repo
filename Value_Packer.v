`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 04:02:06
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
    input clk, reset, en_a, valid, set_up,
    input [2:0] addr,
    input [63:0] in,
    output [31:0] diag,
    output [4*32-1:0] upper_vals, lower_vals
    );
    
    parameter now = 2'b10;
 
    
    reg [1:0] go;
    reg [31:0] d_temp, diagonal;
    reg [4*32-1:0] up_temp, low_temp, upper, lower;
    
    reg [2:0] up_i, low_i;
    
    
    // handles loading individual sparse value pairs into output buses
    // synchronised to Counter output
    
    always @ (posedge clk) begin
        if (reset) begin
            upper <= 0;
            lower <= 0;
            up_temp <= 0;
            low_temp <= 0;
            d_temp <= 32'sd0;
            diagonal <= 32'sd0;
            low_i <= 3'b0;
            up_i <= 3'b0;
            go <= 2'b0;
        end
        else if (en_a && !set_up) begin
            if (go == now) begin
                upper <= up_temp;
                lower <= low_temp;
                diagonal <= d_temp;
                low_i <= 3'b0;
                up_i <= 3'b0;
                go <= go + 1'b1;
            end
            else if (go < now)
                go <= go + 1'b1;
        end
        else if (valid) begin
            go <= 2'b00;
            if (addr < 3'd2) begin
                low_temp[low_i*32 +: 32] <= in[63:32];
                low_temp[(low_i+1'b1)*32 +: 32] <= in[31:0];
                low_i <= low_i + 3'd2;
            end
            else if (addr == 3'd2) begin
                d_temp <= in[31:0];
            end
            else if (addr > 3'd2 && addr <= 3'd5) begin
                up_temp[up_i*32 +: 32] <= in[63:32];
                up_temp[(up_i+1'b1)*32 +: 32] <= in[31:0];
                up_i <= up_i + 3'd2;
            end
        end
    end
    
    assign upper_vals = upper;
    assign lower_vals = lower;
    assign diag = diagonal;
    
endmodule
