`timescale 1ns / 1fs

module test_DDR_whole();

    import arch_package::*;

    reg clk_sys, reset, en, clk_p, request_new;
    wire clk_n;

    wire calibrated, R_VALID, aresetn, enb;

    reg [3:0] addrb;
    wire [31:0] out;

    integer i;

    // ==========================================
    // Physical DDR4 signals
    // ==========================================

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
    
    // writing into DDR for testing purposes
    reg [31:0] awaddr;
reg [7:0] awlen;
reg awvalid;
wire awready;

reg [63:0] wdata;
reg [7:0] wstrb;
reg wlast;
reg wvalid;
wire wready;

wire [1:0] bresp;
wire bvalid;
reg bready;

    // ==========================================
    // Device under test
    // ==========================================

    DDR_Test DUT(
        .clk_sys(clk_sys),
        .reset(reset),
        .en(en),
        .clk_n(clk_n),
        .clk_p(clk_p),
        .request_new(request_new),
        .addrb(addrb),
        .out(out),
        .calibrated(calibrated),
        .R_VALID(R_VALID),
        .aresetn(aresetn),
        .enb(enb),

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
        
        //shit for writing
        .awaddr(awaddr),
.awlen(awlen),
.awvalid(awvalid),
.awready(awready),

.wdata(wdata),
.wstrb(wstrb),
.wlast(wlast),
.wvalid(wvalid),
.wready(wready),

.bresp(bresp),
.bvalid(bvalid),
.bready(bready)
        
    );
    
    

    // ==========================================
    // Clock generation
    // ==========================================

    // System clock: 100 MHz
    initial clk_sys = 1'b0;
    always #5 clk_sys = ~clk_sys;

    // DDR4 reference clock: 200.120 MHz
    initial clk_p = 1'b0;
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

    // ==========================================
    // DDR4 memory initialization
    // ==========================================

    initial begin

        void'(memory_chip[0].memory_model
            .initialize_memory_with_file("memory_0.txt"));

        void'(memory_chip[1].memory_model
            .initialize_memory_with_file("memory_1.txt"));

        void'(memory_chip[2].memory_model
            .initialize_memory_with_file("memory_2.txt"));

        void'(memory_chip[3].memory_model
            .initialize_memory_with_file("memory_3.txt"));

        $display("DDR4 memory initialization calls completed");

    end

    // ==========================================
    // Test sequence
    // ==========================================

    /*initial begin

        // Initialization
        reset = 1'b1;
        en = 1'b0;
        request_new = 1'b0;
        addrb = 4'b0000;

        repeat (20) @(negedge clk_sys);
        reset = 1'b0;

        // Wait for DDR4 calibration
        wait (DUT.calib == 1'b1 &&
              DUT.reset_ui == 1'b0);

        $display("DDR4 calibration complete at %t", $time);

        repeat (5) @(negedge DUT.clk_ui);

        // Initiate BRAM loading
        request_new = 1'b1;

        @(negedge DUT.clk_ui);
        request_new = 1'b0;

        // Wait until BRAM is fully loaded
        wait (DUT.master.done == 1'b0);
        wait (DUT.master.done == 1'b1);

        $display("BRAM loading complete at %t", $time);

        // Allow writes to settle
        repeat (5) @(negedge clk_sys);

        // Read all 10 stored 32-bit values
        en = 1'b1;

        for (i = 0; i < 10; i = i + 1) begin

            @(negedge clk_sys);
            addrb = i;

            repeat (3) @(posedge clk_sys);
            @(negedge clk_sys);

            $display("BRAM address %d: %h", addrb, out);

            if (out !== (i + 1))
                $error("Incorrect data at address %d", addrb);

        end

        en = 1'b0;

        repeat (20) @(negedge clk_sys);

        $finish;

    end*/
    
    initial begin

    reset = 1;
    en = 0;
    request_new = 0;
    addrb = 0;

    awaddr = 0;
    awlen = 0;
    awvalid = 0;

    wdata = 0;
    wstrb = 0;
    wlast = 0;
    wvalid = 0;

    bready = 0;

    repeat (20) @(negedge clk_sys);
    reset = 0;

    wait(DUT.calib == 1'b1 &&
         DUT.reset_ui == 1'b0);

    $display("DDR4 calibration complete at %t", $time);

    repeat (5) @(negedge DUT.clk_ui);

    // ----------------------------------
    // AXI WRITE ADDRESS HANDSHAKE
    // ----------------------------------

    awaddr = 32'h00000000;
    awlen = 8'd4; // Five 64-bit transfers
    awvalid = 1;

    do begin
        @(posedge DUT.clk_ui);
    end while (!awready);

    @(negedge DUT.clk_ui);
    awvalid = 0;

    // ----------------------------------
    // AXI WRITE DATA HANDSHAKES
    // ----------------------------------

    wstrb = 8'hFF;
    wvalid = 1;

    for (i = 0; i < 5; i = i + 1) begin

        case (i)
            0: wdata = 64'h0000000200000001;
            1: wdata = 64'h0000000400000003;
            2: wdata = 64'h0000000600000005;
            3: wdata = 64'h0000000800000007;
            4: wdata = 64'h0000000A00000009;
        endcase

        wlast = (i == 4);

        do begin
            @(posedge DUT.clk_ui);
        end while (!wready);

        $display("AXI write beat %d: %h", i, wdata);

        @(negedge DUT.clk_ui);

    end

    wvalid = 0;
    wlast = 0;

    // ----------------------------------
    // AXI WRITE RESPONSE
    // ----------------------------------

    bready = 1;

    do begin
        @(posedge DUT.clk_ui);
    end while (!bvalid);

    if (bresp != 2'b00)
        $fatal(1, "AXI write failed: %b", bresp);
    else
        $display("AXI write successful at %t", $time);

    @(negedge DUT.clk_ui);
    bready = 0;

    // ----------------------------------
    // TRIGGER EXISTING AXI READ MASTER
    // ----------------------------------

    repeat (5) @(negedge DUT.clk_ui);

    request_new = 1;

    @(negedge DUT.clk_ui);
    request_new = 0;

    wait(DUT.master.done == 1'b0);
    wait(DUT.master.done == 1'b1);

    $display("BRAM loading complete at %t", $time);

    // ----------------------------------
    // READ BRAM CONTENTS
    // ----------------------------------

    repeat (5) @(negedge clk_sys);
    en = 1;

    for (i = 0; i < 10; i = i + 1) begin

        @(negedge clk_sys);
        addrb = i;

        repeat (3) @(posedge clk_sys);
        @(negedge clk_sys);

        $display("BRAM address %d: %h", addrb, out);

        if (out !== (i + 1))
            $error("Incorrect data at address %d", addrb);

    end

    en = 0;

    repeat (20) @(negedge clk_sys);
    $finish;

end

    // Simulation timeout: 10 ms
    initial begin
        #10000000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule


// ==============================================
// Bidirectional connection helper for XSim
// ==============================================

module short(in1, in1);
    inout in1;
endmodule