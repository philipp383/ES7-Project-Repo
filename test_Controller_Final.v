`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 23:03:02
// Design Name: 
// Module Name: test_Controller_Final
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


module test_Controller_Final(

    );

    import arch_package::*;

    // System signals
    reg clk = 1'b0;
    reg clk_p = 1'b0;
    wire clk_n;

    reg reset = 1'b1;
    reg start = 1'b0;

    wire clk_ui, reset_ui, calib;

    // 100 MHz system clock
    always #5 clk = ~clk;

    // DDR4 reference clock
    always #2.4985 clk_p = ~clk_p;

    assign clk_n = ~clk_p;
    
    
        // ==========================================
    // Micron DDR4 memory models
    // ==========================================

    bit en_model = 1'b0;
    tri model_enable = en_model;

    initial begin
        #0.205;
        en_model = 1'b1;
    end

    wire [16:0] DDR4_ADRMOD;

    assign DDR4_ADRMOD =
        (c0_ddr4_act_n &&
        ((c0_ddr4_adr[16:14] == 3'b100) ||
         (c0_ddr4_adr[16:14] == 3'b101)))
        ? (c0_ddr4_adr & 17'h1C7FF)
        : c0_ddr4_adr;

    // Four x16 devices = 64-bit DDR4 bus
    DDR4_if #(
        .CONFIGURED_DQ_BITS(16)
    ) iDDR4[0:3]();

    genvar m, b;

    generate
        for (m = 0; m < 4; m++) begin: memory_chip

            ddr4_model #(
                .CONFIGURED_DQ_BITS(16),
                .CONFIGURED_DENSITY(_8G)
            ) memory_model (
                .model_enable(model_enable),
                .iDDR4(iDDR4[m])
            );

            // Bidirectional data bus
            for (b = 0; b < 16; b++) begin: data_bits

                short bidiDQ(
                    iDDR4[m].DQ[b],
                    c0_ddr4_dq[m*16+b]
                );

            end

            // Bidirectional strobes and masks
            for (b = 0; b < 2; b++) begin: strobes

                short bidiDQS_t(
                    iDDR4[m].DQS_t[b],
                    c0_ddr4_dqs_t[m*2+b]
                );

                short bidiDQS_c(
                    iDDR4[m].DQS_c[b],
                    c0_ddr4_dqs_c[m*2+b]
                );

                short bidiDM(
                    iDDR4[m].DM_n[b],
                    c0_ddr4_dm_dbi_n[m*2+b]
                );

            end

            // Address signals
            assign iDDR4[m].BG = c0_ddr4_bg;
            assign iDDR4[m].BA = c0_ddr4_ba;
            assign iDDR4[m].ADDR_17 = 1'b0;
            assign iDDR4[m].ADDR = DDR4_ADRMOD[13:0];

            // Clock signals
            assign iDDR4[m].CK =
                {c0_ddr4_ck_t[0], c0_ddr4_ck_c[0]};

            // Command signals
            assign iDDR4[m].ACT_n = c0_ddr4_act_n;
            assign iDDR4[m].RAS_n_A16 = DDR4_ADRMOD[16];
            assign iDDR4[m].CAS_n_A15 = DDR4_ADRMOD[15];
            assign iDDR4[m].WE_n_A14 = DDR4_ADRMOD[14];

            assign iDDR4[m].CS_n = c0_ddr4_cs_n[0];
            assign iDDR4[m].CKE = c0_ddr4_cke[0];
            assign iDDR4[m].ODT = c0_ddr4_odt[0];
            assign iDDR4[m].RESET_n = c0_ddr4_reset_n;

            // Remaining model signals
            assign iDDR4[m].PARITY = 1'b0;
            assign iDDR4[m].TEN = 1'b0;
            assign iDDR4[m].ZQ = 1'b1;
            assign iDDR4[m].PWR = 1'b1;
            assign iDDR4[m].VREF_CA = 1'b1;
            assign iDDR4[m].VREF_DQ = 1'b1;

        end
    endgenerate

    // Handler signals
    wire set_up, new_sig, en_A, en_B;
    wire [3:0] count, count_a;

    // Sparse BRAM interface
    wire SPARSE_ENA, SPARSE_WEA;
    wire [2:0] SPARSE_ADDRA;
    wire [63:0] sp_data;

    // Dense BRAM interface
    wire DENSE_ENA, DENSE_WEA;
    wire [2:0] DENSE_ADDRA;
    wire [63:0] d_data;

    // Physical DDR4 interface
    wire [16:0] c0_ddr4_adr;
    wire [1:0] c0_ddr4_ba;
    wire [0:0] c0_ddr4_bg;
    wire [0:0] c0_ddr4_cke;
    wire [0:0] c0_ddr4_cs_n;
    wire [0:0] c0_ddr4_odt;
    wire [0:0] c0_ddr4_ck_t;
    wire [0:0] c0_ddr4_ck_c;
    wire c0_ddr4_reset_n;
    wire c0_ddr4_act_n;

    wire [63:0] c0_ddr4_dq;
    wire [7:0] c0_ddr4_dqs_t;
    wire [7:0] c0_ddr4_dqs_c;
    wire [7:0] c0_ddr4_dm_dbi_n;

    // AXI write address channel
    reg [31:0] awaddr = 0;
    reg [7:0] awlen = 0;
    reg awvalid = 0;
    wire awready;

    // AXI write data channel
    reg [63:0] wdata = 0;
    reg [7:0] wstrb = 8'hFF;
    reg wlast = 0;
    reg wvalid = 0;
    wire wready;

    // AXI write response channel
    wire [1:0] bresp;
    wire bvalid;
    reg bready = 0;

    // DDR4 base addresses
    localparam [31:0] DENSE_BASE  = 32'h00000000;
    localparam [31:0] SPARSE_BASE = 32'h00100000;

    // DUT
    Controller_Test DUT (

        // System signals
        .clk(clk),
        .clk_n(clk_n),
        .clk_p(clk_p),
        .reset(reset),
        .start(start),
        .clk_ui(clk_ui),
        .reset_ui(reset_ui),
        .calib(calib),

        // Handler
        .set_up(set_up),
        .new_sig(new_sig),
        .en_A(en_A),
        .en_B(en_B),
        .count(count),
        .count_a(count_a),

        // Sparse BRAM
        .SPARSE_ENA(SPARSE_ENA),
        .SPARSE_WEA(SPARSE_WEA),
        .SPARSE_ADDRA(SPARSE_ADDRA),
        .sp_data(sp_data),

        // Dense BRAM
        .DENSE_ENA(DENSE_ENA),
        .DENSE_WEA(DENSE_WEA),
        .DENSE_ADDRA(DENSE_ADDRA),
        .d_data(d_data),

        // Physical DDR4 interface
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
        .c0_ddr4_dm_dbi_n(c0_ddr4_dm_dbi_n),

        // AXI write address channel
        .awaddr(awaddr),
        .awlen(awlen),
        .awvalid(awvalid),
        .awready(awready),

        // AXI write data channel
        .wdata(wdata),
        .wstrb(wstrb),
        .wlast(wlast),
        .wvalid(wvalid),
        .wready(wready),

        // AXI write response channel
        .bresp(bresp),
        .bvalid(bvalid),
        .bready(bready)
    );


    // ==================================================
    // DDR4 MEMORY MODEL
    // ==================================================

    // Copy the complete DDR4_if, ddr4_model and
    // physical memory connections from your previous
    // successful testbench into this section.
    //
    // No changes should be required if the physical
    // signal names remain identical.


    // ==================================================
    // AXI WRITE TASK
    // ==================================================

    task automatic write_burst(
        input [31:0] address,
        input integer beats,
        input integer first_value
    );

        integer i;
        reg [31:0] lower_word;
        reg [31:0] upper_word;

        begin

            // Write address
            @(negedge clk_ui);

            awaddr  = address;
            awlen   = beats - 1;
            awvalid = 1'b1;

            // Wait for AW handshake
            do begin
                @(posedge clk_ui);
            end while (awready !== 1'b1);

            @(negedge clk_ui);
            awvalid = 1'b0;

            // Write data
            for (i = 0; i < beats; i = i + 1) begin

                lower_word = first_value + 2*i;
                upper_word = first_value + 2*i + 1;

                wdata  = {upper_word, lower_word};
                wstrb  = 8'hFF;
                wvalid = 1'b1;
                wlast  = (i == beats - 1);

                // Wait for W handshake
                do begin
                    @(posedge clk_ui);
                end while (wready !== 1'b1);

                @(negedge clk_ui);

            end

            wvalid = 1'b0;
            wlast  = 1'b0;

            // Write response
            bready = 1'b1;

            do begin
                @(posedge clk_ui);
            end while (bvalid !== 1'b1);

            if (bresp !== 2'b00)
                $fatal(1,
                    "DDR4 write failed at address %h",
                    address
                );

            @(negedge clk_ui);
            bready = 1'b0;

        end

    endtask


    // ==================================================
    // SIMULATION SEQUENCE
    // ==================================================

    initial begin

        reset = 1'b1;
        start = 1'b0;

        // System reset
        repeat (20) @(negedge clk);

        reset = 1'b0;

        // Wait for DDR4 calibration
        wait (calib === 1'b1 &&
              reset_ui === 1'b0);

        repeat (10) @(posedge clk_ui);

        $display("[%0t] DDR4 calibration complete",
                 $time);


        // Initialise dense matrix region
        // 256 x 64-bit words
        // Contains values 1 through 512

        write_burst(DENSE_BASE, 256, 1);

        $display("[%0t] Dense data initialised",
                 $time);


        // Initialise sparse matrix region
        // 256 x 64-bit words
        // Contains values 1001 through 1512

        write_burst(SPARSE_BASE, 256, 1001);

        $display("[%0t] Sparse data initialised",
                 $time);


        // Start handler
        @(negedge clk);
        start = 1'b1;

        $display("[%0t] Controller started",
                 $time);


        // Wait for BRAM preloading to complete
        wait (set_up === 1'b0);

        $display("[%0t] Preloading complete",
                 $time);


        // Observe 10 loading intervals
        repeat (100) @(posedge clk);

        $display("[%0t] Simulation complete",
                 $time);

        $finish;

    end


    // ==================================================
    // MONITOR BRAM WRITE TRANSACTIONS
    // ==================================================

    always @(posedge clk_ui) begin

        if (!reset_ui) begin

            if (DENSE_ENA && DENSE_WEA)
                $display(
                    "[%0t] DENSE: ADDR=%0d DATA=%h",
                    $time, DENSE_ADDRA, d_data
                );

            if (SPARSE_ENA && SPARSE_WEA)
                $display(
                    "[%0t] SPARSE: ADDR=%0d DATA=%h",
                    $time, SPARSE_ADDRA, sp_data
                );

        end

    end

    always @(posedge clk_ui) begin

        if (awvalid && awready)
            $display("AW: ADDR=%h LEN=%d", awaddr, awlen);
    
        if (wvalid && wready)
            $display("W: DATA=%h LAST=%b", wdata, wlast);
    
        if (DUT.M_ARVALID && DUT.M_ARREADY)
            $display("AR: ADDR=%h LEN=%d",
                     DUT.M_ARADDR, DUT.M_ARLEN);
    
        if (DUT.M_RVALID && DUT.M_RREADY)
            $display("R: DATA=%h RESP=%b LAST=%b",
                     DUT.M_RDATA, DUT.M_RRESP, DUT.M_RLAST);
    
    end

    // ==================================================
    // SIMULATION TIMEOUT
    // ==================================================

    initial begin

        #10_000_000;

        $fatal(1, "Simulation timeout");

    end

endmodule
