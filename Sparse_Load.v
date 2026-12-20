`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.12.2026 22:24:05
// Design Name: 
// Module Name: Sparse_Load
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


module Sparse_Load(
    input clk, reset, new, aresetn, calib, arready, rvalid, rlast,
    input [1:0] rresp,
    output arvalid, rready, ena, wea, finished,
    output [2:0] addra,
    output [7:0] arlen,
    output [31:0] araddr    
    );
    
    parameter limit = 4'b101;
    
    reg ar_valid, r_ready, asserted, done;
    reg [2:0] addr_a;
    reg [3:0] count;
    reg [7:0] ar_len, rest;
    reg [31:0] ar_addr;
    
    always @ (posedge clk) begin
        if (reset || !aresetn) begin
            // reset signals
            ar_valid <= 1'b0;
            r_ready <= 1'b0;
            asserted <= 1'b0;
            done <= 1'b1;
            
            addr_a <= 3'b000;
            count <= 4'b0000;
            ar_len <= 8'b0000000;
            ar_addr <= 32'b0;
            
        end
        else if (calib) begin 
            // DDR is ready for AXI comms
            if (rvalid && rready && (count < limit)) begin // data can be transferred
                if (rlast) begin// last data transferred so we can't continue writing
                    asserted <= 1'b0; // set it back to 
                    r_ready <= 1'b0;
                end
                else // nothing out of the ordinary, so we continue with rready = 1 i.e. we want more data
                    r_ready <= 1'b1;
            end
            else if (count == limit) begin
                count <= 4'b0;
                addr_a <= 3'b0;
                asserted <= 1'b0;
                r_ready <= 1'b0;
                done <= 1'b1;
            end
            else if (!asserted) begin   
                
                if (new || !done) begin
                    ar_valid <= 1'b1;
                    done <= 1'b0;
                end
                r_ready <= 1'b0;
                // ar_len and ar_addr might have to be changed dynamically, but I think this should suffice for now
                ar_len <= 8'b100; // burst length of 5 --> 10 32 bit numbers, perfect for prototype.
                
                //if (arready && ar_valid) begin
                if (arready && ar_valid) begin
                    ar_valid <= 1'b0;
                    asserted <= 1'b1;
                    ar_addr <= ar_addr + 8 * (ar_len + 1'b1); //I'll have to change this eventually, but suffices for now. increments for next assertion
                    r_ready <= 1'b1;
                end                                
            end
            
            if (wea) begin // we know that for wea = AND(rready, rvalid) = 1 we can write and move on to the next address in the bram
                count <= count + 1'b1;
                addr_a <= addr_a + 1'b1;
            end
        end
    end
    
    assign wea = r_ready && rvalid && (rresp == 2'b00);
    assign finished = done;
    assign ena = wea;
    assign arvalid = ar_valid;
    assign rready = r_ready;
    assign arlen = ar_len;
    assign araddr = ar_addr;
    assign addra = addr_a;

endmodule
    
    
endmodule
