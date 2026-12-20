`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.02.2026 19:56:01
// Design Name: 
// Module Name: Counter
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


module Counter(
    input clk, reset,
    output [10:0] count,
    output ready
    );
    
    parameter max = 11'b11111111111;
    parameter min = 11'b00000000000;
    
    reg en;
    reg [10:0] current; 
    
    // simple counter architecture with upper limit of 2048
    always @ (posedge clk) begin
        if (reset) begin
            en <= 1'b0;
            current <= min;
        end
        else if (current == max - 11'b1) begin
            en <= 1'b1;
            current <= current + 1'b1;
        end   
        else if (current == max) begin
            en <= 1'b0;
            current <= min;
        end
        else begin
            en <= 1'b0;
            current <= current + 1'b1;
        end
    end
    
    assign ready = en;
    assign count = current;
    
endmodule
