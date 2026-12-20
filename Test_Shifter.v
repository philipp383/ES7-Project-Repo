`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.11.2026 12:13:52
// Design Name: 
// Module Name: Test_Shifter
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


module Test_Shifter(
    );

    reg clk = 1'b0;
    reg clk_ui = 1'b0;
    reg reset;

    reg en_A, en_B;
    reg ena, wea, set_up;

    reg [2:0] addra;
    reg [3:0] count;
    reg [63:0] in;

    wire [5*32-1:0] out;

    reg [31:0] lower_word;
    reg [31:0] upper_word;

    integer value;
    integer i, j;

    // 100 MHz
    always #5 clk = ~clk;

    // Approximately 300 MHz
    always #1.667 clk_ui = ~clk_ui;

    Dense_Source DUT (
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .en_A(en_A),
        .en_B(en_B),
        .ena(ena),
        .wea(wea),
        .set_up(set_up),
        .addra(addra),
        .count(count),
        .in(in),
        .out(out)
    );

    // ==========================================
    // Emulate AXI master writing five 64-bit words
    // ==========================================

    task load_bram;
        integer k;
        begin

            for (k = 0; k < 5; k = k + 1) begin

                @(negedge clk_ui);

                ena = 1'b1;
                wea = 1'b1;

                addra = k;

                lower_word = value;
                upper_word = value + 1;

                in = {upper_word, lower_word};

                value = value + 2;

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
        count = 4'b0000;
        in = 64'b0;

        value = 1;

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
            end
            else begin
                en_A = 1'b0;
                en_B = 1'b1;
            end

            // Allow BRAM selection to settle
            repeat (2) @(negedge clk);

            load_bram;

            repeat (2) @(negedge clk);

        end


        // ======================================
        // PHASE 2: COMPUTATION
        // ======================================

        @(negedge clk);

        set_up = 1'b0;

        $display("Preloading complete");
        $display("Starting computation");

        // Twenty loading intervals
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

                // Reload inactive BRAM set
                begin

                    // Emulate short AXI access latency
                    repeat (2) @(negedge clk_ui);

                    load_bram;

                end

            join

        end

        en_A = 1'b0;
        en_B = 1'b0;

        repeat (10) @(posedge clk);

        $display("Simulation complete");

        $finish;

    end

    
    /*
    reg clk, reset, set_up, valid_A, valid_B;
    reg [3:0] count;
    reg [5*32-1:0] set_A, set_B;
    wire [5*32-1:0] out;
    
    Shifter_SDP dut1(.clk(clk), .reset(reset), .count(count), .set_up(set_up), .valid_A(valid_A), .valid_B(valid_B), .in_A(set_A), .in_B(set_B), .out(out));
    
    initial clk = 1'b0;
    always #5 clk = ~clk;
    
    
    initial begin
        reset = 1'b1;
        set_up = 1'b0;
        valid_A = 1'b0;
        valid_B = 1'b0;
        count = 4'b0;
        set_A = 160'b0;
        set_B = 160'b0;
        
        @(posedge clk);
        reset = 1'b0;
        set_A = 40'hAAAAAA00AAAAAA01AAAAAA02AAAAAA03AAAAAA04;
        set_B = 40'hAAAAAA05AAAAAA06AAAAAA07AAAAAA08AAAAAA09;
        
        repeat(5) @(posedge clk); // count = 0
        set_up = 1'b1;
        valid_A = 1'b1;
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 1
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 2
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 3
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 4
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 5
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 6
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 7
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 8
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 9
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 0
        valid_A = 1'b0;
        valid_B = 1'b1;
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 1
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 2
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 3
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 4
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 5
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 6
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 7
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 8
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 9
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 0
        valid_A = 1'b1;
        valid_B = 1'b0;
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 1
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 2
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 3
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 4
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 5
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 6
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 7
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 8
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 9
        
        @(posedge clk);
        count = (count + 1'b1) % 10; // count 0
        valid_A = 1'b0;
        valid_B = 1'b0;
        
        repeat (10) @ (posedge clk);
        $finish;
    end*/
endmodule
