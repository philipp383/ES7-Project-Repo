`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.02.2026 18:35:40
// Design Name: 
// Module Name: Value_Loader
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


module Value_Loader(
    input clk, reset, 
    input [10:0] count,
    output valid,
    output [8:0] add_a, add_b,
    output [31:0] outA, outB
    );
    
    // parameters to synchronise beginning and ending of read and write with count
    parameter next = 11'b11111111111;
    parameter startA = 11'b11011111010;
    parameter startB = 11'b11011111100;
    parameter endA =   11'b11111111010;
    
    // parameters necessary for BRAM to function
    reg ena, enb, val;
    reg [8:0] addr_A, addr_B;
    reg [7:0] wea;
    wire [63:0] bram_out;
    wire [63:0] dina = 64'b0;
    
    
    // main architecture to handle read and write
    // write starts at count = 1787 and ends at count 2043
    // read starts at count = 1788 and ends at count 2046
    // accounts for 2 cycles of latency for pipelined BRAM
    // account for 1 cycles needed to load last values into buses
    
    always @ (posedge clk) begin
        if (reset || count == next) begin
            ena <= 1'b0;
            enb <= 1'b0;
            val <= 1'b0;
            wea <= 8'b0;
            addr_A <= 9'b111111111;
            addr_B <= 9'b111111111;
        end
        else if (count >= startA && count < startB)begin
            addr_A <= addr_A + 9'b1;
            addr_B <= 9'b0;
            ena <= 1'b1;
            enb <= 1'b1;
            wea <= 8'b0;
            val <= 1'b1;
        end
        else if (count >= startB && count <= endA) begin
            addr_A <= addr_A + 9'b1;
            addr_B <= addr_B + 9'b1;
            ena <= 1'b1;
            enb <= 1'b1;
            wea <= 8'b0;
            val <= 1'b1;
        end
        else if (count >= endA) begin
            addr_A <= 9'b0;
            addr_B <= addr_B + 9'b1;
            ena <= 1'b0;
            enb <= 1'b1;
            wea <= 8'b0;
            val <= 1'b1; 
        end
        else begin
            wea <= 8'b0;
            ena <= 1'b1;
            enb <= 1'b0;
        end
    end
    
    BRAM36K bram(.addra(addr_A), .clka(clk), .dina(dina), .ena(ena), .wea(wea), .addrb(addr_B), .clkb(clk), .doutb(bram_out), .enb(enb));
    
   
    assign add_a = addr_A;
    assign add_b = addr_B;
    assign outA = bram_out[31:0];     //first 32 bits of bram_out
    assign outB = bram_out[63:32];     //latter 32 bits of bram_out
    assign valid = val;
endmodule
