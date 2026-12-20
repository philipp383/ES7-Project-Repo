`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 04:11:39
// Design Name: 
// Module Name: Dense_Source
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


module Dense_Source(
    input clk, clk_ui, reset, en_A, en_B, ena, wea, set_up,
    input [2:0] addra,
    input [3:0] count,
    input [63:0] in,
    output [5*32-1:0] out
    );
    
    wire valid_A, valid_B;
    wire [5*32-1:0] out_A, out_B;
    
    SET_A_FINAL set_a(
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
    
    SET_B_FINAL set_b(
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .en_sig(en_B),
        .set_up(set_up),
        .wea(wea),
        .ena_sig(ena),
        .addra(addra), //3 bits
        .count(count), // 4bits
        .in(in), // 64 btis
        .valid(valid_B),
        .out(out_B) //5*32 bits
    );
    
    Shifter_SDP shifter(
        .clk(clk),
        .reset(reset),
        .valid_A(valid_A),
        .valid_B(valid_B),
        .set_up(set_up),
        .count(count), // 4 bits
        .in_A(out_A), //5*32bits
        .in_B(out_B), //5*32bits
        .out(out) // 5*32bits
    );
    
endmodule
