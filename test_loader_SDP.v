`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.10.2026 15:14:34
// Design Name: 
// Module Name: test_loader_SDP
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


module test_loader_SDP(
    input clk, reset,
    output val_A, val_B, setup,
    output [3:0] counter,
    output [5*32-1:0] out, out_A, out_B
    );
    
    wire en_A, en_B, set_up, valid_A, valid_B;
    wire [3:0] count;
    wire [5*32-1:0] set_A, set_B, out_shift;
    
    Handler_SDP handler(.clk(clk), .reset(reset), .en_A(en_A), .en_B(en_B), .set_up(set_up), .count(count));
    Set_A_Load Set_A(.clk(clk), .reset(reset), .en_sig(en_A), .set_up(set_up), .count(count), .valid(valid_A), .out(set_A));
    Set_B_Load Set_B(.clk(clk), .reset(reset), .en_sig(en_B), .set_up(set_up), .count(count), .valid(valid_B), .out(set_B));        
    Shifter_SDP shifter(.clk(clk), .reset(reset), .valid_A(valid_A), .valid_B(valid_B), .set_up(set_up), .count(count), .in_A(set_A), .in_B(set_B), .out(out));
    
    assign setup = set_up;
    assign counter = count;
    assign val_A = valid_A;
    assign val_B = valid_B;
    assign out_A = set_A;
    assign out_B = set_B;
    assign out = out_shift;
endmodule
