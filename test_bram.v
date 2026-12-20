`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2026 16:54:13
// Design Name: 
// Module Name: test_bram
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


module test_bram(
    );
    
    reg clk, clk_ui, reset, en_A, set_up, wea, ena;
    reg [2:0] addra;
    reg [3:0] count;
    reg [63:0] in;
    wire valid;
    wire [5*32-1:0] out
    
    SET_A_FINAL DUT (
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .en_sig(en_A),
        .set_up(set_up),
        .wea(wea),
        .ena_sig(ena),
        .addra(addra), //3 bits
        .count(count), // 4bits
        .in(in), // 64 btis
        .valid(valid_A),
        .out(out_A) //5*32 bits
    );
    
endmodule
