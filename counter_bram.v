`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2026 17:33:11
// Design Name: 
// Module Name: counter_bram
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


module counter_bram(
    input clk, reset,
    output en
    );
    
    parameter limit = 5'b01010;
    
    reg en_val;
    reg [4:0] count;
    
    always @(posedge clk) begin
        if (reset) begin
            count <= 5'b0;
            en_val <= 1'b0;      
        end
        else begin
            if (count == limit) begin
                count <= 5'b11111;
                en_val <= 1'b1;
            end
            else begin
                count <= count + 5'b1;
                en_val <= 1'b0;
            end
        end   
    end
    
    assign en = en_val;
    
endmodule
