`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 01:07:09
// Design Name: 
// Module Name: test_handler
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


module test_handler(

    );

    // System signals
    reg clk = 0;
    reg clk_ui = 0;
    reg reset;
    reg reset_ui;
    reg aresetn;
    reg calib;

    // Sparse AXI inputs
    reg SPARSE_ARREADY;
    reg SPARSE_RVALID;
    reg SPARSE_RLAST;
    reg [1:0] SPARSE_RRESP;

    // Dense AXI inputs
    reg DENSE_ARREADY;
    reg DENSE_RVALID;
    reg DENSE_RLAST;
    reg [1:0] DENSE_RRESP;

    // System outputs
    wire set_up, new, en_A, en_B;
    wire [3:0] count, count_a;

    // Sparse AXI outputs
    wire SPARSE_ENA, SPARSE_WEA;
    wire SPARSE_RREADY, SPARSE_ARVALID;
    wire [2:0] SPARSE_ADDRA;
    wire [7:0] SPARSE_ARLEN;
    wire [31:0] SPARSE_ARADDR;

    // Dense AXI outputs
    wire DENSE_ENA, DENSE_WEA;
    wire DENSE_RREADY, DENSE_ARVALID;
    wire [2:0] DENSE_ADDRA;
    wire [7:0] DENSE_ARLEN;
    wire [31:0] DENSE_ARADDR;

    integer dense_length;
    integer sparse_length;
    integer i, j;

    // Clock generation
    always #5 clk = ~clk;
    always #1.667 clk_ui = ~clk_ui;

    Controller_Test DUT (
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .reset_ui(reset_ui),
        .aresetn(aresetn),
        .calib(calib),

        // Sparse inputs
        .SPARSE_ARREADY(SPARSE_ARREADY),
        .SPARSE_RVALID(SPARSE_RVALID),
        .SPARSE_RLAST(SPARSE_RLAST),
        .SPARSE_RRESP(SPARSE_RRESP),

        // Dense inputs
        .DENSE_ARREADY(DENSE_ARREADY),
        .DENSE_RVALID(DENSE_RVALID),
        .DENSE_RLAST(DENSE_RLAST),
        .DENSE_RRESP(DENSE_RRESP),

        // System outputs
        .set_up(set_up),
        .new(new),
        .en_A(en_A),
        .en_B(en_B),
        .count(count),
        .count_a(count_a),

        // Sparse outputs
        .SPARSE_ENA(SPARSE_ENA),
        .SPARSE_WEA(SPARSE_WEA),
        .SPARSE_RREADY(SPARSE_RREADY),
        .SPARSE_ARVALID(SPARSE_ARVALID),
        .SPARSE_ADDRA(SPARSE_ADDRA),
        .SPARSE_ARLEN(SPARSE_ARLEN),
        .SPARSE_ARADDR(SPARSE_ARADDR),

        // Dense outputs
        .DENSE_ENA(DENSE_ENA),
        .DENSE_WEA(DENSE_WEA),
        .DENSE_RREADY(DENSE_RREADY),
        .DENSE_ARVALID(DENSE_ARVALID),
        .DENSE_ADDRA(DENSE_ADDRA),
        .DENSE_ARLEN(DENSE_ARLEN),
        .DENSE_ARADDR(DENSE_ARADDR)
    );

    // Initialisation and simulation control
    initial begin

        reset = 1;
        reset_ui = 1;
        aresetn = 0;
        calib = 0;

        DENSE_ARREADY = 0;
        DENSE_RVALID = 0;
        DENSE_RLAST = 0;
        DENSE_RRESP = 2'b00;

        SPARSE_ARREADY = 0;
        SPARSE_RVALID = 0;
        SPARSE_RLAST = 0;
        SPARSE_RRESP = 2'b00;

        repeat (5) @(negedge clk);
        reset = 0;

        @(negedge clk_ui);
        reset_ui = 0;
        aresetn = 1;

        // Emulate DDR4 calibration
        repeat (20) @(negedge clk_ui);
        calib = 1;

        // Wait until preloading is completed
        wait (set_up == 0);

        $display("Preloading completed at %t", $time);

        // Allow several computation cycles
        repeat (100) @(negedge clk);

        $display("Simulation completed at %t", $time);
        $finish;
    end


    // ========================================
    // Emulated Dense AXI Slave
    // ========================================

    initial begin
        wait (calib == 1);

        forever begin

            // Wait for address request
            wait (DENSE_ARVALID == 1);

            // Artificial address acceptance delay
            repeat (2) @(negedge clk_ui);

            DENSE_ARREADY = 1;

            @(posedge clk_ui);
            dense_length = DENSE_ARLEN + 1;

            @(negedge clk_ui);
            DENSE_ARREADY = 0;

            // Artificial memory access latency
            repeat (3) @(negedge clk_ui);

            // Transmit burst
            for (i = 0; i < dense_length; i = i + 1) begin

                DENSE_RVALID = 1;
                DENSE_RLAST = (i == dense_length - 1);

                @(posedge clk_ui);

                // Wait for master acceptance
                while (DENSE_RREADY !== 1'b1)
                    @(posedge clk_ui);

                @(negedge clk_ui);
            end

            DENSE_RVALID = 0;
            DENSE_RLAST = 0;

        end
    end


    // ========================================
    // Emulated Sparse AXI Slave
    // ========================================

    initial begin
        wait (calib == 1);

        forever begin

            // Wait for address request
            wait (SPARSE_ARVALID == 1);

            // Artificial address acceptance delay
            repeat (2) @(negedge clk_ui);

            SPARSE_ARREADY = 1;

            @(posedge clk_ui);
            sparse_length = SPARSE_ARLEN + 1;

            @(negedge clk_ui);
            SPARSE_ARREADY = 0;

            // Artificial memory access latency
            repeat (3) @(negedge clk_ui);

            // Transmit burst
            for (j = 0; j < sparse_length; j = j + 1) begin

                SPARSE_RVALID = 1;
                SPARSE_RLAST = (j == sparse_length - 1);

                @(posedge clk_ui);

                // Wait for master acceptance
                while (SPARSE_RREADY !== 1'b1)
                    @(posedge clk_ui);

                @(negedge clk_ui);
            end

            SPARSE_RVALID = 0;
            SPARSE_RLAST = 0;

        end
    end


    // Simulation timeout
    initial begin
        #20000;
        $display("ERROR: Simulation timeout");
        $finish;
    end
    /*
    reg clk, reset, done, calib;

    wire en_A, en_B, set_up, new;
    wire [3:0] count;

    integer i;

    Handler_FINAL #(
        .addy_limit(4'd9),
        .finished(4'd3)
    ) DUT (
        .clk(clk),
        .reset(reset),
        .done(done),
        .calib(calib),
        .en_A(en_A),
        .en_B(en_B),
        .set_up(set_up),
        .new(new),
        .count(count)
    );

    // 100 MHz system clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Emulate an AXI loading operation
    task load_bram;
        input integer latency;

        begin
            wait(new == 1'b1);

            // Emulate request and CDC latency
            repeat (3) @(negedge clk);
            done = 0;

            // Emulate DDR4 loading
            repeat (latency) @(negedge clk);
            done = 1;

            // Allow handler to process completion
            @(negedge clk);
        end
    endtask

    initial begin

        reset = 1;
        calib = 0;
        done = 1;

        repeat (5) @(negedge clk);
        reset = 0;

        // Wait for DDR4 calibration
        repeat (10) @(negedge clk);
        calib = 1;

        // ==========================================
        // PRELOADING PHASE
        // ==========================================

        for (i = 0; i < 7; i = i + 1) begin

            // Vary loading latency
            load_bram(8 + i);

            $display("Preloading operation %0d completed",
                     i + 1);
        end

        // Verify completion of preloading
        wait(set_up == 1'b0);

        $display("Preloading completed at %0t", $time);

        // ==========================================
        // COMPUTATION PHASE
        // ==========================================

        // Emulate six further loading operations
        for (i = 0; i < 6; i = i + 1) begin

            load_bram(4);

            $display("Computation loading operation %0d completed",
                     i + 1);
        end

        repeat (20) @(negedge clk);

        $display("Handler simulation completed.");
        $finish;

    end

    // Verify that both sets are never enabled together
    always @(negedge clk) begin
        if (!reset && en_A && en_B)
            $fatal(1, "Both sets enabled simultaneously");
    end

    // Simulation timeout
    initial begin
        #100000;
        $fatal(1, "Simulation timeout");
    end*/

endmodule
