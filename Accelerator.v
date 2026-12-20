`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Institution: Trinity College Dublin 
// Designer: Philipp Pramberger 
// 
// Create Date: 04.02.2026 14:23:29
// Design Name: 
// Module Name: Accelerator
// Project Name: BAI_Project_Designs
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


module Accelerator(
    input clk, reset, clk_n, clk_p, start,
    output ready,
    output signed [63:0] result,
    output [16:0] c0_ddr4_adr,
    output [1:0] c0_ddr4_ba,
    output [1:0] c0_ddr4_bg,
    output [0:0] c0_ddr4_cke,
    output [0:0] c0_ddr4_cs_n,
    output [0:0] c0_ddr4_odt,
    output [0:0] c0_ddr4_ck_t,
    output [0:0] c0_ddr4_ck_c,
    output c0_ddr4_reset_n,
    output c0_ddr4_act_n,
    inout [63:0] c0_ddr4_dq,
    inout [7:0] c0_ddr4_dqs_t,
    inout [7:0] c0_ddr4_dqs_c,
    inout [7:0] c0_ddr4_dm_dbi_n
    );
    
    wire signed [31:0] sp_d, dense_d;
    wire signed [256*32-1:0] sp_u, dense_u, sp_l, dense_l;
    
    // Data Loader loading new sparse values every 2048 cycles and 513 new dense values every cycle
    Data_Loader data(
        .clk(clk),
        .clk_n(clk_n),
        .clk_p(clk_p),
        .reset(reset),
        .start(start),
        .ready(ready),
        .sp_diag(sp_d),
        .sp_upper(sp_u),
        .sp_lower(sp_l),
        .d_diag(dense_d),
        .d_upper(dense_u),
        .d_lower(dense_l),
        // Physical AXI Interface
        .c0_ddr4_adr(c0_ddr4_adr),
        .c0_ddr4_ba(c0_ddr4_ba),
        .c0_ddr4_bg(c0_ddr4_bg),
        .c0_ddr4_cke(c0_ddr4_cke),
        .c0_ddr4_cs_n(c0_ddr4_cs_n),
        .c0_ddr4_odt(c0_ddr4_odt),
        .c0_ddr4_ck_t(c0_ddr4_ck_t),
        .c0_ddr4_ck_c(c0_ddr4_ck_c),
        .c0_ddr4_reset_n(c0_ddr4_reset_n),
        .c0_ddr4_act_n(c0_ddr4_act_n),
        .c0_ddr4_dq(c0_ddr4_dq),
        .c0_ddr4_dqs_t(c0_ddr4_dqs_t),
        .c0_ddr4_dqs_c(c0_ddr4_dqs_c),
        .c0_ddr4_dm_dbi_n(c0_ddr4_dm_dbi_n)
    );

    // Mac Units receiving sparse values from Sparse_Loader
    Total_MAC MAC (.clk(clk), .reset(reset), .sp_diag(sp_d), .d_diag(dense_d), .sp_Upper(sp_u), .sp_Lower(sp_l), .d_Upper(dense_u), .d_Lower(dense_l), .result(result));
endmodule
