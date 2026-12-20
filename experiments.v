`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.02.2026 20:23:38
// Design Name: 
// Module Name: experiments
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


/* 
This module is simply for testing the adder and multiplier IPs
This is for my own understanding and outside of the insights gained
from how the two work and function, this module won't be included 
in the design or the report.
I just wanted to see how to instantiate the two IPs, figure out their
latencies and determine how they work.
THIS MODULE WON'T BE INCLUDED IN THE FINAL IMPLEMENTATION!
*/

module experiments(
input clk, resetn, valid_A, valid_B,
input [31:0] test_A, test_B,
output [31:0] mul_out,
output mul_valid
    );
    
    wire ready_A, ready_B;
    
    
    // multiplier module
    floating_point_0 test_fmul(
        .aclk(clk),
        .aresetn(resetn),
        
        .s_axis_a_tvalid(valid_A),
        .s_axis_a_tready(ready_A),
        .s_axis_a_tdata(test_A),
        
        .s_axis_b_tvalid(valid_B),
        .s_axis_b_tready(ready_B),
        .s_axis_b_tdata(test_B),
        
        .m_axis_result_tvalid(mul_valid),
        .m_axis_result_tready(1'b1),
        .m_axis_result_tdata(mul_out)
    );
    
    
    // adder module
    /*floating_point_1 test_fadd(
        .aclk(clk),
        .aresetn(resetn),
        
        .s_axis_a_tvalid(valid_A),
        .s_axis_a_tready(ready_A),
        .s_axis_a_tdata(test_A),
        
        .s_axis_b_tvalid(valid_B),
        .s_axis_b_tready(ready_B),
        .s_axis_b_tdata(test_B),
        
        .m_axis_result_tvalid(add_valid),
        .m_axis_result_tready(1'b1),
        .m_axis_result_tdata(add_out)
    );*/
    
endmodule
