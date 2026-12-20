`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 19:06:05
// Design Name: 
// Module Name: Test_Sparse_Set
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


module Test_Sparse_Set(

    );

    reg clk = 1'b0;
    reg clk_ui = 1'b0;

    reg en_A, en_B, ena, wea, set_up, reset;

    reg [2:0] addra, count_A;
    reg [3:0] count;
    reg [63:0] in;

    wire [31:0] diag;
    wire [4*32-1:0] upper, lower;

    integer i, j;
    integer value;

    // 100 MHz system clock
    always #5 clk = ~clk;

    // Approximately 300 MHz UI clock
    always #1.667 clk_ui = ~clk_ui;

    Sparse_Loader_Test DUT (
        .clk(clk),
        .clk_ui(clk_ui),
        .en_A(en_A),
        .en_B(en_B),
        .ena(ena),
        .wea(wea),
        .set_up(set_up),
        .reset(reset),
        .addra(addra),
        .count_A(count_A),
        .count(count),
        .in(in),
        .diag(diag),
        .upper(upper),
        .lower(lower)
    );

    // Individual output lanes for waveform inspection
    wire [31:0] lower_0 = lower[31:0];
    wire [31:0] lower_1 = lower[63:32];
    wire [31:0] lower_2 = lower[95:64];
    wire [31:0] lower_3 = lower[127:96];

    wire [31:0] upper_0 = upper[31:0];
    wire [31:0] upper_1 = upper[63:32];
    wire [31:0] upper_2 = upper[95:64];
    wire [31:0] upper_3 = upper[127:96];


    // ==========================================
    // Emulate sparse AXI master
    // ==========================================

    task load_sparse;
        input integer base;

        integer k;
        reg [31:0] val_A, val_B;

        begin

            for (k = 0; k < 5; k = k + 1) begin

                @(negedge clk_ui);

                ena = 1'b1;
                wea = 1'b1;
                addra = k;

                case (k)

                    0: begin
                        val_A = base + 1;
                        val_B = base + 2;
                    end

                    1: begin
                        val_A = base + 3;
                        val_B = base + 4;
                    end

                    2: begin
                        val_A = 32'b0;
                        val_B = base + 5;
                    end

                    3: begin
                        val_A = base + 6;
                        val_B = base + 7;
                    end

                    4: begin
                        val_A = base + 8;
                        val_B = base + 9;
                    end

                endcase

                in = {val_A, val_B};

            end

            @(negedge clk_ui);

            ena = 1'b0;
            wea = 1'b0;
            addra = 3'b000;

        end
    endtask


    // ==========================================
    // Simulation
    // ==========================================

    initial begin

        reset = 1'b1;
        set_up = 1'b1;

        en_A = 1'b0;
        en_B = 1'b0;
        ena = 1'b0;
        wea = 1'b0;

        addra = 3'b000;
        count_A = 3'b000;
        count = 4'b0000;
        in = 64'b0;

        value = 10;

        repeat (5) @(negedge clk);

        reset = 1'b0;


        // ======================================
        // PHASE 1: PRELOADING
        // ======================================

        $display("Starting preloading");

        for (i = 0; i < 7; i = i + 1) begin

            @(negedge clk);

            if (i % 2 == 0) begin

                en_A = 1'b1;
                en_B = 1'b0;

                count_A = i / 2;

                // Only preload sparse BRAM once
                if (i == 0) begin

                    repeat (2) @(negedge clk);

                    load_sparse(0);

                end

            end
            else begin

                en_A = 1'b0;
                en_B = 1'b1;

            end

            repeat (10) @(negedge clk);

        end


        // ======================================
        // PHASE 2: COMPUTATION
        // ======================================

        @(negedge clk);

        set_up = 1'b0;

        $display("Preloading complete");
        $display("Starting computation");

        for (i = 0; i < 20; i = i + 1) begin

            if (i % 2 == 0) begin
                en_A = 1'b1;
                en_B = 1'b0;
            end
            else begin
                en_A = 1'b0;
                en_B = 1'b1;
            end

            count = 4'b0000;

            fork

                // System clock counter
                begin

                    for (j = 0; j < 10; j = j + 1) begin

                        count = j;

                        @(negedge clk);

                    end

                end

                // Reload sparse BRAM during en_A
                begin

                    if (en_A) begin

                        repeat (2) @(negedge clk_ui);

                        load_sparse(value);

                        value = value + 10;

                    end

                end

            join

        end

        en_A = 1'b0;
        en_B = 1'b0;

        repeat (10) @(negedge clk);

        $display("Simulation complete");

        $finish;

    end

endmodule
