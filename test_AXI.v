`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.12.2026 16:43:47
// Design Name: 
// Module Name: test_AXI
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


module test_AXI(
    );
    // System Signals
    reg clk, reset, en_A, set_up;
    reg aresetn, calib, arready, rvalid, rlast;
    reg [1:0] rresp;

    wire arvalid, rready, ena, wea;
    wire [2:0] addra;
    wire [7:0] arlen;
    wire [31:0] araddr;

    Sparse_AXI DUT (
        .clk(clk),
        .reset(reset),
        .en_A(en_A),
        .set_up(set_up),
        .aresetn(aresetn),
        .calib(calib),
        .arready(arready),
        .rvalid(rvalid),
        .rlast(rlast),
        .rresp(rresp),
        .arvalid(arvalid),
        .rready(rready),
        .ena(ena),
        .wea(wea),
        .addra(addra),
        .arlen(arlen),
        .araddr(araddr)
    );

    // Approximately 300 MHz
    initial clk = 0;
    always #1.667 clk = ~clk;

    // Emulate an AXI read transaction
    task burst;
        input [7:0] expected_len;
        input [31:0] expected_addr;
        input integer first_bram_addr;

        integer i;

        begin
            wait(arvalid == 1'b1);

            // Deliberately delay ARREADY
            repeat (5) begin
                @(negedge clk);

                if (arvalid !== 1'b1 ||
                    arlen !== expected_len ||
                    araddr !== expected_addr)
                    $fatal(1, "Incorrect AXI address signals");
            end

            arready = 1;

            @(negedge clk);
            arready = 0;

            // Emulate DDR4 read latency
            repeat (8) @(negedge clk);

            // Return requested number of beats
            for (i = 0; i <= expected_len; i = i + 1) begin

                rvalid = 1;
                rlast = (i == expected_len);
                rresp = 2'b00;

                @(posedge clk);

                while (!rready)
                    @(posedge clk);

                if (wea !== 1'b1 ||
                    ena !== 1'b1 ||
                    addra !== (first_bram_addr + i))
                    $fatal(1, "Incorrect BRAM write");

                @(negedge clk);
            end

            rvalid = 0;
            rlast = 0;

            repeat (3) @(negedge clk);
        end
    endtask

    // Verify that no additional requests occur
    task check_idle;
        input integer cycles;
        integer i;

        begin
            for (i = 0; i < cycles; i = i + 1) begin
                @(negedge clk);

                if (arvalid || rready || wea)
                    $fatal(1, "Unexpected additional transaction");
            end
        end
    endtask

    initial begin

        reset = 1;
        aresetn = 0;
        calib = 0;
        en_A = 0;
        set_up = 1;

        arready = 0;
        rvalid = 0;
        rlast = 0;
        rresp = 2'b00;

        repeat (5) @(negedge clk);

        reset = 0;
        aresetn = 1;

        repeat (10) @(negedge clk);

        calib = 1;

        repeat (5) @(negedge clk);

        // ==========================================
        // TEST 1: Initial preloading
        // ==========================================

        en_A = 1;

        burst(8'd3, 32'h00000000, 0);
        burst(8'd0, 32'h00000020, 4);

        check_idle(20);

        if (DUT.pre !== 1'b1 || DUT.done !== 1'b1)
            $fatal(1, "Preloading flags incorrect");

        // Verify that pre prevents another preload
        en_A = 0;

        repeat (10) @(negedge clk);

        en_A = 1;

        check_idle(20);

        // ==========================================
        // TEST 2: First computation phase
        // ==========================================

        en_A = 0;
        set_up = 0;

        repeat (10) @(negedge clk);

        en_A = 1;

        burst(8'd3, 32'h00000028, 0);
        burst(8'd0, 32'h00000048, 4);

        check_idle(20);

        // ==========================================
        // TEST 3: Second computation phase
        // ==========================================

        en_A = 0;

        repeat (20) @(negedge clk);

        en_A = 1;

        burst(8'd3, 32'h00000050, 0);
        burst(8'd0, 32'h00000070, 4);

        check_idle(20);

        en_A = 0;

        repeat (10) @(negedge clk);

        $display("All Sparse_AXI tests passed.");
        $finish;

    end

    // Simulation timeout
    initial begin
        #100000;
        $fatal(1, "Simulation timeout");
    end
endmodule
