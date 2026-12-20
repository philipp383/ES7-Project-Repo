`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.12.2026 21:27:03
// Design Name: 
// Module Name: Sparse_AXI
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


module Sparse_AXI(
    input clk, reset, en_A, set_up,
    input aresetn, calib, arready, rvalid, rlast, // AXI stuff separated for my sake
    input [1:0] rresp,
    output arvalid, rready, ena, wea,
    output [2:0] addra,
    output [7:0] arlen,
    output [31:0] araddr    
    );
    
    parameter limit = 4'b101; //limit to amount of writes into bram
    parameter init = 8'b00000011; //burst no. for majority of entries
    parameter final = 8'b00000000; // additional burst for final entry
    
    
    reg ar_valid, r_ready, asserted, pre, done, last, busy;
    reg [2:0] addr_a;
    reg [3:0] count;
    reg [7:0] ar_len, rest;
    reg [31:0] ar_addr;
    
    always @ (posedge clk) begin
        if (reset || !aresetn) begin
            // reset signals
            pre <= 1'b0;
            ar_valid <= 1'b0;
            r_ready <= 1'b0;
            asserted <= 1'b0;
            done <= 1'b0;
            busy <= 1'b0;
            
            
            ar_len <= final;
            addr_a <= 3'b000;
            count <= 4'b0000;
            ar_addr <= 32'h00100000;
            
        end
        else if (calib) begin
            if (!set_up)
                pre <= 1'b0;
                
            if ((en_A && !pre && !done) || busy) begin
                if (!asserted) begin
                    
                    ar_valid <= 1'b1;
                    r_ready <= 1'b0;
                    busy <= 1'b1;
                    
                    if (!ar_valid) begin
                        if (ar_len == init) // switches between burst lengths to ensure writing of all
                            ar_len <= final;
                        else
                            ar_len <= init;
                    end   
                    //if (arready && ar_valid) begin
                    if (arready && ar_valid) begin
                        ar_valid <= 1'b0;
                        asserted <= 1'b1;
                        ar_addr <= ar_addr + 8 * (ar_len + 1'b1); //I'll have to change this eventually, but suffices for now. increments for next assertion
                        r_ready <= 1'b1;
                    end                                
                end
                else if (rvalid && r_ready) begin
                    if (rlast) begin
                        if (ar_len == final) begin
                            done <= 1'b1;
                            busy <= 1'b0;
                            
                            if (set_up)
                                pre <= 1'b1;    // handler knows preloading is done, hence we won't need more data until set_up phase is complete
                        end
                        
                        r_ready <= 1'b0;
                        asserted <= 1'b0;
                    end
                    
                end    
                if (wea) // we know that for wea = AND(rready, rvalid) = 1 we can write and move on to the next address in the bram
                    addr_a <= addr_a + 1'b1;
            end
            else if (!en_A) begin
                done <= 1'b0;
                addr_a <= 3'b0;
            end
        end
    end
    
    assign wea = r_ready && rvalid && (rresp == 2'b00);
    assign ena = wea;
    assign arvalid = ar_valid;
    assign rready = r_ready;
    assign arlen = ar_len;
    assign araddr = ar_addr;
    assign addra = addr_a;

endmodule
