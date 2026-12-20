`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 21:40:20
// Design Name: 
// Module Name: DDR_Test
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


module DDR_Test(
    input clk_sys, reset, en, clk_n, clk_p, request_new,
    input [3:0] addrb,
    output calibrated, R_VALID, aresetn, enb,
    output [31:0] out, 
    // for test bench
    output [16:0] c0_ddr4_adr,
output [1:0] c0_ddr4_ba,
output [0:0] c0_ddr4_bg,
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
inout [7:0] c0_ddr4_dm_dbi_n,

// testing writing
input [31:0] awaddr,
input [7:0] awlen,
input awvalid,
output awready,

input [63:0] wdata,
input [7:0] wstrb,
input wlast,
input wvalid,
output wready,

output [1:0] bresp,
output bvalid,
input bready
    );
    
    wire clk_ui, wea, ena, enb, calib, reset_ui;
    
    // Signals for R Channel
    wire rready, rvalid, rlast;             
    wire [1:0] rresp;
    wire [3:0] rid;
    
    // Signals for AR Channel
    wire arready, arvalid;                  
    wire [7:0] arlen;                          
    wire [31:0] araddr;
    
    // Signals for BRAM
    wire [2:0] addra;                       
    wire [63:0] in;
    
    
    // AXI Master - intersection between custom logic of BRAM sets and existing AXI4 IPs
    AXI_Master master(
        // System Signals
        .clk(clk_ui),           // input 1 bit --> 300MHz UI clock
        .reset(reset_ui),       // input 1 bit --> reset signal from UI
        .calib(calib),          // input 1 bit --> high means calibration is complete
        .aresetn(aresetn),
        .new(request_new),              // input 1 bit --> signals we have a new BRAM to load
        
        // AR-Channel Signals
        .arvalid(arvalid),      // 1 bit output --> araddr is valid
        .arready(arready),      // 1 bit input --> ddr4 is ready to receive araddr
        .arlen(arlen),          // 8 bit output --> burst length i.e. number of beats = arlen + 1
        .araddr(araddr),        // 32 bit output --> address to read from
        
        // R-Channel Signals
        .rvalid(rvalid),        // 1 bit input
        .rresp(rresp),          // 2 bit input
        .rready(rready),        // 1 bit output
        .rlast(rlast),          // 1 bit input
        
        // BRAM Signals
        .ena(ena),              // 1 bit output
        .wea(wea),              // 1 bit output
        .addra(addra)           // 3 bit output
        
    );
    
    // DDR4_PL - controlls DDR4 to retrieve data
    // from Memory and outputs at 300MHz. Its also
    // slave to AXI Master
    ddr4_pl_test slave(
        // DDR4 - System signals
        .c0_sys_clk_n(clk_n),           // negative of 200.08MHz internal clk
        .c0_sys_clk_p(clk_p),           // positive of 200.08MHz internal clk
        .c0_ddr4_ui_clk(clk_ui),        // ui_clkat 300MHz --> goes to clka in BRAM
        .sys_rst(reset),                // system reset
        .c0_ddr4_aresetn(aresetn),    // AXI system reset
        .c0_init_calib_complete(calib), // calibration signal; high means calibration is complete
        .dbg_clk(),
        .dbg_bus(),
        .c0_ddr4_ui_clk_sync_rst(reset_ui),
        
        // AXI - AR Channel             
        .c0_ddr4_s_axi_arid(4'b0000),            // input wire [3 : 0] c0_ddr4_s_axi_arid
        .c0_ddr4_s_axi_araddr(araddr),        // input wire [31 : 0] c0_ddr4_s_axi_araddr
        .c0_ddr4_s_axi_arlen(arlen),          // input wire [7 : 0] c0_ddr4_s_axi_arlen
        .c0_ddr4_s_axi_arsize(3'b011),        // input wire [2 : 0] c0_ddr4_s_axi_arsize
        .c0_ddr4_s_axi_arburst(2'b01),      // input wire [1 : 0] c0_ddr4_s_axi_arburst
        .c0_ddr4_s_axi_arlock(1'b0),        // input wire [0 : 0] c0_ddr4_s_axi_arlock
        .c0_ddr4_s_axi_arcache(4'b0000),      // input wire [3 : 0] c0_ddr4_s_axi_arcache
        .c0_ddr4_s_axi_arprot(3'b000),        // input wire [2 : 0] c0_ddr4_s_axi_arprot
        .c0_ddr4_s_axi_arqos(4'b0000),          // input wire [3 : 0] c0_ddr4_s_axi_arqos
        .c0_ddr4_s_axi_arvalid(arvalid),      // input wire c0_ddr4_s_axi_arvalid
        .c0_ddr4_s_axi_arready(arready),      // output wire c0_ddr4_s_axi_arready
        
        // AXI - R Channel
        .c0_ddr4_s_axi_rready(rready),  // rready signalling that rdata can be received
        .c0_ddr4_s_axi_rlast(rlast),    // signals last output from DDR
        .c0_ddr4_s_axi_rvalid(rvalid),  // rrvalid signalling rdata is valid        
        .c0_ddr4_s_axi_rresp(rresp),    // bro keine Ahnung     
        .c0_ddr4_s_axi_rid(rid),        // no idea what this does
        .c0_ddr4_s_axi_rdata(in),       // data read from DDR4
        
        // unused signals set to constants to avoid issues
        /*.c0_ddr4_s_axi_awid(4'b0000),            // input wire [3 : 0] c0_ddr4_s_axi_awid
        .c0_ddr4_s_axi_awaddr(32'b0),        // input wire [31 : 0] c0_ddr4_s_axi_awaddr
        .c0_ddr4_s_axi_awlen(8'b00000000),          // input wire [7 : 0] c0_ddr4_s_axi_awlen
        .c0_ddr4_s_axi_awsize(3'b011),        // input wire [2 : 0] c0_ddr4_s_axi_awsize
        .c0_ddr4_s_axi_awburst(2'b01),      // input wire [1 : 0] c0_ddr4_s_axi_awburst
        .c0_ddr4_s_axi_awlock(1'b0),        // input wire [0 : 0] c0_ddr4_s_axi_awlock
        .c0_ddr4_s_axi_awcache(4'b0000),      // input wire [3 : 0] c0_ddr4_s_axi_awcache
        .c0_ddr4_s_axi_awprot(3'b000),        // input wire [2 : 0] c0_ddr4_s_axi_awprot
        .c0_ddr4_s_axi_awqos(4'b0000),          // input wire [3 : 0] c0_ddr4_s_axi_awqos
        .c0_ddr4_s_axi_awvalid(1'b0),      // input wire c0_ddr4_s_axi_awvalid
        .c0_ddr4_s_axi_awready(),      // output wire c0_ddr4_s_axi_awready
        .c0_ddr4_s_axi_wdata(64'b0),          // input wire [63 : 0] c0_ddr4_s_axi_wdata
        .c0_ddr4_s_axi_wstrb(8'b00000000),          // input wire [7 : 0] c0_ddr4_s_axi_wstrb
        .c0_ddr4_s_axi_wlast(1'b0),          // input wire c0_ddr4_s_axi_wlast
        .c0_ddr4_s_axi_wvalid(1'b0),        // input wire c0_ddr4_s_axi_wvalid
        .c0_ddr4_s_axi_wready(),        // output wire c0_ddr4_s_axi_wready
        .c0_ddr4_s_axi_bready(1'b1),        // input wire c0_ddr4_s_axi_bready
        .c0_ddr4_s_axi_bid(),              // output wire [3 : 0] c0_ddr4_s_axi_bid
        .c0_ddr4_s_axi_bresp(),          // output wire [1 : 0] c0_ddr4_s_axi_bresp
        .c0_ddr4_s_axi_bvalid(), */        // output wire c0_ddr4_s_axi_bvalid
    // Write address channel
.c0_ddr4_s_axi_awid(4'b0),
.c0_ddr4_s_axi_awaddr(awaddr),
.c0_ddr4_s_axi_awlen(awlen),
.c0_ddr4_s_axi_awsize(3'b011),
.c0_ddr4_s_axi_awburst(2'b01),
.c0_ddr4_s_axi_awlock(1'b0),
.c0_ddr4_s_axi_awcache(4'b0),
.c0_ddr4_s_axi_awprot(3'b0),
.c0_ddr4_s_axi_awqos(4'b0),
.c0_ddr4_s_axi_awvalid(awvalid),
.c0_ddr4_s_axi_awready(awready),

// Write data channel
.c0_ddr4_s_axi_wdata(wdata),
.c0_ddr4_s_axi_wstrb(wstrb),
.c0_ddr4_s_axi_wlast(wlast),
.c0_ddr4_s_axi_wvalid(wvalid),
.c0_ddr4_s_axi_wready(wready),

// Write response channel
.c0_ddr4_s_axi_bready(bready),
.c0_ddr4_s_axi_bid(),
.c0_ddr4_s_axi_bresp(bresp),
.c0_ddr4_s_axi_bvalid(bvalid),
        // for the testbench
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
    
    
    // BRAM - passt so
    BRAM_ASYM_SDP target(
        .clka(clk_ui),                  // Write clk @ 300MHz
        .wea(wea),                      // wea = 1 means writing is enabled
        .ena(ena),                      // ena = 1 means Port A is enabled
        .addra(addra),                  // address at Port A into which we write new data
        .dina(in),                      // 64 bit input to Port A
        .clkb(clk_sys),                 // read clk @ 100MHz
        .enb(enb),                      // enb = 1 means Port B is enabled
        .addrb(addrb),                  // address at Port B from which we read data
        .doutb(out)                     // 32 bit output from Port B 
    );
    
    assign calibrated = calib;
    assign R_VALID = rvalid;
    assign aresetn = ~reset_ui;
    assign enb = en;
endmodule
