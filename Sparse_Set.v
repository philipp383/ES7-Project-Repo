`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 01:24:58
// Design Name: 
// Module Name: Sparse_Set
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


module Sparse_Set(
    input clk, clk_ui, reset, en_A, en_B, set_up, ena, wea,
    input [8:0] addra, count_A,
    input [63:0] in,
    output valid,
    output [8:0] addrb,
    output [63:0] out
    
    );
    parameter limit = 9'd256;
    
    reg enb, delay, pre, done, valid_d1, valid_d2;
    reg [8:0] addr, addr_d1, addr_d2;
    
    always @ (posedge clk) begin
        if (reset) begin
            pre <= 1'b0;
            done <= 1'b0;
            enb <= 1'b0;
            delay <= 1'b0;
            addr <= 9'b111111111;
             
        end
        else if (delay) begin
                enb <= 1'b0;
                delay <= ~delay;
                addr <= 9'b111111111;
        end
        else if (en_B && (!set_up || (!pre && count_A == 9'd1))) begin
            if (addr == limit) begin
                delay <= 1'b1;
                
                done <= 1'b1;
                if (!pre)
                    pre <= 1'b1;
            end
            else if (!done) begin
                enb <= 1'b1;
                addr <= addr + 1'b1;
            end      
        end
        else if (!en_B)
            done <= 1'b0;
    end
    
    always @(posedge clk) begin
        if (reset) begin
            addr_d1 <= 9'b0;
            addr_d2 <= 9'b0;
            valid_d1 <= 1'b0;
            valid_d2 <= 1'b0;
        end
        else begin
            addr_d1 <= addr;
            addr_d2 <= addr_d1;
            valid_d1 <= enb && !delay;
            valid_d2 <= valid_d1;
        end
    end
    
    BRAM_SPARSE Set(.clka(clk_ui), .clkb(clk), .ena(ena), .wea(wea), .enb(enb), .addra(addra), .addrb(addr), .dina(in), .doutb(out));
    
    assign valid = valid_d2;
    assign addrb = addr_d2; 
endmodule
