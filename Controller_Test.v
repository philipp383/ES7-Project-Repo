`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 04:07:29
// Design Name: 
// Module Name: Controller_Test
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


module Controller_Test(
    input clk, clk_n, clk_p, reset, start,
    output clk_ui, reset_ui, set_up, new_sig, en_A, en_B, calib,
    output SPARSE_ENA, SPARSE_WEA, DENSE_ENA, DENSE_WEA,
    output [2:0] SPARSE_ADDRA, DENSE_ADDRA,
    output [3:0] count, count_a,
    output [63:0] sp_data, d_data,
    
    
    // for testing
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
    
    // 100MHz --> 300 MHz
    (* ASYNC_REG = "TRUE" *) reg [1:0] en_A_sync;
    (* ASYNC_REG = "TRUE" *) reg [1:0] en_B_sync;
    (* ASYNC_REG = "TRUE" *) reg [1:0] new_sync;
    (* ASYNC_REG = "TRUE" *) reg [1:0] set_up_sync;
    
    // 300MHz --> 100MHz
    (* ASYNC_REG = "TRUE" *) reg [1:0] calib_sync;
    (* ASYNC_REG = "TRUE" *) reg [1:0] done_sync;
    
    wire aresetn;
    
    // Inputs: Sparse AXI Signals
    wire SPARSE_ARREADY, SPARSE_RVALID, SPARSE_RLAST;
    wire [1:0] SPARSE_RRESP;
    
    // Inputs: Dense AXI Signals
    wire DENSE_ARREADY, DENSE_RVALID, DENSE_RLAST;
    wire [1:0] DENSE_RRESP;
    
    // Outputs: Sparse AXI Signals
    wire SPARSE_RREADY, SPARSE_ARVALID;    
    wire [7:0] SPARSE_ARLEN;
    wire [31:0] SPARSE_ARADDR;
    
    
    // Outputs: Dense AXI Signals
    wire DENSE_RREADY, DENSE_ARVALID;
    wire [7:0] DENSE_ARLEN;
    wire [31:0] DENSE_ARADDR;
    
    // Master wires
    wire M_ARLOCK, M_ARVALID, M_ARREADY, M_RREADY, M_RLAST, M_RVALID;
    wire [1:0] M_ARBURST, M_RRESP;
    wire [2:0] M_ARSIZE, M_ARPROT;
    wire [3:0] M_ARCACHE, M_ARQOS;
    wire [7:0] M_ARLEN;
    wire [31:0] M_ARADDR;
    wire [63:0] M_RDATA;
    
    reg new_delay;
    wire done;
    
    //CDC 100 --> 300 signals
    wire en_A_300, en_B_300, new_300, set_up_300;
    
    //CDC 300 --> 100 signals
    wire done_100, calib_100;
    
    Handler_FINAL handler(
        .clk(clk),                  // 1 bit input
        .reset(reset),              // 1 bit input
        .done(done_100),            // 1 bit input 
        .calib(calib_100 && start), // 1 bit input
        .en_A(en_A),                // 1 bit output
        .en_B(en_B),                // 1 bit output
        .set_up(set_up),            // 1 bit output
        .new(new_sig),                  // 1 bit output
        .count(count),              // 4 bit output
        .count_a(count_a)           // 4 bit output
    );
    
    Sparse_AXI spm(
        .clk(clk_ui),
        .reset(reset_ui),
        .en_A(en_A_300),
        .set_up(set_up_300),
        .aresetn(aresetn),
        .calib(calib),
        .arready(SPARSE_ARREADY), 
        .rvalid(SPARSE_RVALID), 
        .rlast(SPARSE_RLAST),                   
        .rresp(SPARSE_RRESP), // 2 bit inputs                  
    
        // outputs
        .arvalid(SPARSE_ARVALID),
        .rready(SPARSE_RREADY),
        .ena(SPARSE_ENA),
        .wea(SPARSE_WEA),
        .addra(SPARSE_ADDRA), // [2:0] output
        .arlen(SPARSE_ARLEN), // [7:0] output
        .araddr(SPARSE_ARADDR) // [31:0] output
    );
    
    AXI_Master dm(
        // inputs 
        .clk(clk_ui),
        .reset(reset_ui),
        .new(new_300),
        .aresetn(aresetn),
        .calib(calib),
        .arready(DENSE_ARREADY),
        .rvalid(DENSE_RVALID),
        .rlast(DENSE_RLAST),
        .rresp(DENSE_RRESP),    // 2 bit input rresp
    
        // outputs
        .arvalid(DENSE_ARVALID),
        .rready(DENSE_RREADY),
        .ena(DENSE_ENA),
        .wea(DENSE_WEA),
        .finished(done),
        .addra(DENSE_ADDRA), // [2:0] output
        .arlen(DENSE_ARLEN), // [7:0] output
        .araddr(DENSE_ARADDR) // [31:0] output
    );
    
    AXI_DDR4_SMARTCONNECT_wrapper AXI_SmartConnect(
        .M00_AXI_0_araddr(M_ARADDR),
        .M00_AXI_0_arburst(M_ARBURST),
        .M00_AXI_0_arcache(M_ARCACHE),
        .M00_AXI_0_arlen(M_ARLEN),
        .M00_AXI_0_arlock(M_ARLOCK),
        .M00_AXI_0_arprot(M_ARPROT),
        .M00_AXI_0_arqos(M_ARQOS),
        .M00_AXI_0_arready(M_ARREADY),
        .M00_AXI_0_arsize(M_ARSIZE),
        .M00_AXI_0_arvalid(M_ARVALID),
        .M00_AXI_0_rdata(M_RDATA),
        .M00_AXI_0_rlast(M_RLAST),
        .M00_AXI_0_rready(M_RREADY),
        .M00_AXI_0_rresp(M_RRESP),
        .M00_AXI_0_rvalid(M_RVALID),
        .S00_AXI_0_araddr(SPARSE_ARADDR),
        .S00_AXI_0_arburst(2'b01),
        .S00_AXI_0_arcache(4'b0000),
        .S00_AXI_0_arlen(SPARSE_ARLEN),
        .S00_AXI_0_arlock(1'b0),
        .S00_AXI_0_arprot(3'b000),
        .S00_AXI_0_arqos(4'b0000),
        .S00_AXI_0_arready(SPARSE_ARREADY),
        .S00_AXI_0_arsize(3'b011),
        .S00_AXI_0_arvalid(SPARSE_ARVALID),
        .S00_AXI_0_rdata(sp_data),
        .S00_AXI_0_rlast(SPARSE_RLAST),
        .S00_AXI_0_rready(SPARSE_RREADY),
        .S00_AXI_0_rresp(SPARSE_RRESP),
        .S00_AXI_0_rvalid(SPARSE_RVALID),
        .S01_AXI_0_araddr(DENSE_ARADDR),
        .S01_AXI_0_arburst(2'b01),
        .S01_AXI_0_arcache(4'b0000),
        .S01_AXI_0_arlen(DENSE_ARLEN),
        .S01_AXI_0_arlock(1'b0),
        .S01_AXI_0_arprot(3'b000),
        .S01_AXI_0_arqos(4'b0000),
        .S01_AXI_0_arready(DENSE_ARREADY),
        .S01_AXI_0_arsize(3'b011),
        .S01_AXI_0_arvalid(DENSE_ARVALID),
        .S01_AXI_0_rdata(d_data),
        .S01_AXI_0_rlast(DENSE_RLAST),
        .S01_AXI_0_rready(DENSE_RREADY),
        .S01_AXI_0_rresp(DENSE_RRESP),
        .S01_AXI_0_rvalid(DENSE_RVALID),
        .aclk_0(clk_ui),
        .aresetn_0(aresetn)
    );
    
    ddr4_pl_test DDR4(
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
        .c0_ddr4_s_axi_arid(4'b0000),           // input wire [3 : 0] c0_ddr4_s_axi_arid
        .c0_ddr4_s_axi_araddr(M_ARADDR),        // input wire [31 : 0] c0_ddr4_s_axi_araddr
        .c0_ddr4_s_axi_arlen(M_ARLEN),          // input wire [7 : 0] c0_ddr4_s_axi_arlen
        .c0_ddr4_s_axi_arsize(M_ARSIZE),          // input wire [2 : 0] c0_ddr4_s_axi_arsize
        .c0_ddr4_s_axi_arburst(M_ARBURST),          // input wire [1 : 0] c0_ddr4_s_axi_arburst
        .c0_ddr4_s_axi_arlock(M_ARLOCK),            // input wire [0 : 0] c0_ddr4_s_axi_arlock
        .c0_ddr4_s_axi_arcache(M_ARCACHE),        // input wire [3 : 0] c0_ddr4_s_axi_arcache
        .c0_ddr4_s_axi_arprot(M_ARPROT),          // input wire [2 : 0] c0_ddr4_s_axi_arprot
        .c0_ddr4_s_axi_arqos(M_ARQOS),          // input wire [3 : 0] c0_ddr4_s_axi_arqos
        .c0_ddr4_s_axi_arvalid(M_ARVALID),      // input wire c0_ddr4_s_axi_arvalid
        .c0_ddr4_s_axi_arready(M_ARREADY),      // output wire c0_ddr4_s_axi_arready
        
        // AXI - R Channel
        .c0_ddr4_s_axi_rready(M_RREADY),  // rready signalling that rdata can be received
        .c0_ddr4_s_axi_rlast(M_RLAST),    // signals last output from DDR
        .c0_ddr4_s_axi_rvalid(M_RVALID),  // rrvalid signalling rdata is valid        
        .c0_ddr4_s_axi_rresp(M_RRESP),    // bro keine Ahnung     
        .c0_ddr4_s_axi_rid(),      // no idea what this does
        .c0_ddr4_s_axi_rdata(M_RDATA),     // data read from DDR4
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
    
    // 100MHz --> 300MHz CDC
    always @ (posedge clk_ui) begin
        if (reset_ui) begin
            en_A_sync <= 2'b00;
            en_B_sync <= 2'b00;
            set_up_sync <= 2'b11;
            new_sync <= 2'b00;
            
            new_delay <= 1'b0;
        end
        else begin
            en_A_sync <= {en_A_sync[0], en_A};
            en_B_sync <= {en_B_sync[0], en_B};
            set_up_sync <= {set_up_sync[0], set_up};
            new_sync <= {new_sync[0], new_sig};
            
            new_delay <= new_sync[1];
        end
    end
    
    // 300MHz --> 100MHz CDC
    always @ (posedge clk) begin
        if (reset) begin
            done_sync <= 2'b11;
            calib_sync <= 2'b00;
        end
        else begin
            done_sync <= {done_sync[0], done};
            calib_sync <= {calib_sync[0], calib};
        end
    end
    
    assign en_A_300 = en_A_sync[1];
    assign en_B_300 = en_B_sync[1];
    assign new_300 = new_sync[1] && !new_delay;
    assign set_up_300 = set_up_sync[1];
    assign done_100 = done_sync[1];
    assign calib_100 = calib_sync[1];
    assign aresetn = ~reset_ui;
    
endmodule
