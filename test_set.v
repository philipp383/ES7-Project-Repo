`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.12.2026 02:12:53
// Design Name: 
// Module Name: test_set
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


module test_set(

    );

    reg clk, clk_ui;
    reg reset, en_sig, set_up;
    reg wea, ena_sig;
    reg [2:0] addra;
    reg [3:0] count;
    reg [63:0] in;

    wire valid;
    wire [159:0] out;

    integer i, j;

    SET_A_FINAL DUT (
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .en_sig(en_sig),
        .set_up(set_up),
        .wea(wea),
        .ena_sig(ena_sig),
        .addra(addra),
        .count(count),
        .in(in),
        .valid(valid),
        .out(out)
    );

    // System clock: 100 MHz
    initial clk = 0;
    always #5 clk = ~clk;

    // UI clock: approximately 300 MHz
    initial clk_ui = 0;
    always #1.667 clk_ui = ~clk_ui;

    // Individual BRAM outputs
    wire [31:0] out_1 = out[159:128];
    wire [31:0] out_2 = out[127:96];
    wire [31:0] out_3 = out[95:64];
    wire [31:0] out_4 = out[63:32];
    wire [31:0] out_5 = out[31:0];

    // Simulate five AXI write transfers
    task load_bram;
        input [31:0] base;
        integer k;

        begin
            @(negedge clk_ui);

            ena_sig = 1;
            wea = 1;

            for (k = 0; k < 5; k = k + 1) begin

                addra = k;

                in[31:0]  = base + 2*k;
                in[63:32] = base + 2*k + 1;

                @(negedge clk_ui);

            end

            ena_sig = 0;
            wea = 0;
            addra = 0;

        end
    endtask

    initial begin

        reset = 1;
        en_sig = 0;
        set_up = 1;

        wea = 0;
        ena_sig = 0;
        addra = 0;
        count = 0;
        in = 0;

        repeat (3) @(negedge clk);
        reset = 0;

        // Start preloading before index can advance
        en_sig = 1;

        // ==============================
        // PHASE 1: PRELOADING
        // ==============================

        for (i = 1; i < 5; i = i + 1) begin

            @(negedge clk);
            en_sig = 1;

            repeat (3) @(negedge clk);

            load_bram(i * 100);

            repeat (3) @(negedge clk);

            en_sig = 0;

            // Allow index to increment
            repeat (3) @(negedge clk);

        end

        // ==============================
        // PHASE 2: READING
        // ==============================

        @(negedge clk);
        set_up = 0;
        en_sig = 1;

        for (j = 0; j < 10; j = j + 1) begin
            @(negedge clk);
            count = j;
        end

        // Allow read pipeline to finish
        repeat (3) @(negedge clk);

        // ==============================
        // PHASE 3: REWRITING
        // ==============================

        @(negedge clk);
        en_sig = 0;

        repeat (4) @(negedge clk);

        load_bram(500);

        repeat (3) @(negedge clk);

        // ==============================
        // PHASE 4: READ AGAIN
        // ==============================

        @(negedge clk);
        en_sig = 1;

        for (j = 0; j < 10; j = j + 1) begin
            @(negedge clk);
            count = j;
        end

        repeat (10) @(negedge clk);

        $finish;

    end

endmodule
