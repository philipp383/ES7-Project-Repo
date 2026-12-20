`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.12.2026 11:37:01
// Design Name: 
// Module Name: Data_Loader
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


module Data_Loader(
    input clk, reset, clk_n, clk_p, start,
    output ready,
    output [31:0] sp_diag, d_diag,
    output [256*32-1:0] sp_upper, d_upper, sp_lower, d_lower,
    // ddr4 interface
    // Physical DDR4 interface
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
    
    wire clk_ui, reset_ui, set_up, new_sig, en_A, en_B, calib;
    wire SPARSE_ENA, SPARSE_WEA, DENSE_ENA, DENSE_WEA;
    wire [8:0] SPARSE_ADDRA, DENSE_ADDRA, count_A;
    wire [9:0] count;
    wire [63:0] sp_data, d_data;
    
    Controller ctrl(
        .clk(clk),
        .clk_n(clk_n),
        .clk_p(clk_p),
        .reset(reset),
        .start(start),
        .clk_ui(clk_ui),
        .reset_ui(reset_ui),
        .set_up(set_up),
        .new_sig(new_sig),
        .en_A(en_A),
        .en_B(en_B),
        .calib(calib),
        .SPARSE_ENA(SPARSE_ENA),
        .SPARSE_WEA(SPARSE_WEA),
        .DENSE_ENA(DENSE_ENA),
        .DENSE_WEA(DENSE_WEA),
        .SPARSE_ADDRA(SPARSE_ADDRA),
        .DENSE_ADDRA(DENSE_ADDRA),
        .count_a(count_A),
        .count(count),
        .sp_data(sp_data),
        .d_data(d_data),
        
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
    
    Dense_Source dense(
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .en_A(en_A),
        .en_B(en_B),
        .ena(DENSE_ENA),
        .wea(DENSE_WEA),
        .set_up(set_up),
        .addra(DENSE_ADDRA), // 9 bits
        .count(count), // 10 bits
        .in(d_data), // 64 bits
        .diag(d_diag),// 32 bits
        .lower(d_lower), // 256*32 bits
        .upper(d_upper) // 256*32 bits
    );
     
    Sparse_Source sparse(
        .clk(clk),
        .clk_ui(clk_ui),
        .en_A(en_A),
        .en_B(en_B),
        .ena(SPARSE_ENA),
        .wea(SPARSE_WEA),
        .set_up(set_up),
        .reset(reset),
        .addra(SPARSE_ADDRA),
        .count_A(count_A),
        .in(sp_data), // [63:0]
        .diag(sp_diag), // [31:0]
        .upper(sp_upper), //[256*32-1:0]
        .lower(sp_lower) //[256*32-1:0]
     
    );
    
    assign ready = ~set_up;
endmodule
