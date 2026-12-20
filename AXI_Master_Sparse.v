`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.12.2026 02:56:13
// Design Name: 
// Module Name: AXI_Master_Sparse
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


module AXI_Master_Sparse(
    input clk, reset, set_up, en_A, en_B, aresetn, calib, arready, rvalid, rlast,
    input [1:0] rresp,
    output arvalid, rready, ena, wea, finished,
    output [2:0] addra,
    output [7:0] arlen,
    output [31:0] araddr    
    )
    
    
    parameter limit = 4'b101;
    
    reg ar_valid, r_ready, asserted, done;
    reg [2:0] addr_a;
    reg [3:0] count;
    reg [7:0] ar_len, rest;
    reg [31:0] ar_addr;
    
    always @ (posedge clk) begin
        if (reset || aresetn) begin
            ar_valid <= 1'b0;
            r_ready <= 1'b0;
            asserted <= 1'b0;
            done <= 1'b1;
            
            addr_a <= 3'b000;
            count <= 4'b0000;
            ar_len <= 8'b0000000;
            ar_addr <= 32'b0;
        end
        else if (set_up) begin
            // einmal write und dann read bis set_up = 0
            if 
        end
        else begin
            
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
