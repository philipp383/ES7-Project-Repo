`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.10.2026 19:52:17
// Design Name: 
// Module Name: loader_BRAM_TPDs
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


module loader_BRAM_TPDs(
input clk, reset,
output en, ena_v,
output [3:0] count,
output [8:0] addy,
output [63:0] out_1, out_2, out_3, out_4, out_5
    );
    
    parameter limit = 9'b1010;
    parameter off = 9'b111111111;
    
    reg wea, ena, enb;
    reg [8:0] addr;
    
    wire en_val;
    wire [3:0] count_val;
    wire [63:0] out_1_t, out_2_t, out_3_t, out_4_t, out_5_t, out_1_f, out_2_f, out_3_f, out_4_f, out_5_f, dina;
    
    counter_bram counter(.clk(clk), .reset(reset), .en(en_val));
    
    always @ (posedge clk) begin
        if (reset) begin
            wea <= 1'b0;
            ena <= 1'b0;
            addr <= 9'b111111111;
        end
        else begin
            if (en_val == 1'b0 && addr != off) begin
                if (addr < limit) begin
                    addr <= addr + 1'b1;
                    ena <= 1'b1;
                end
                else begin
                    ena <= 1'b0;
                    addr <= 9'b111111111;
                end       
            end
            else begin 
                ena <= 1'b1;
                addr <= addr + 1'b1;
            end
        end
    end
    
    bram_1_tdp bram1tpd (.addra(addr), .clka(clk), .dina(dina), .wea(wea), .ena(ena), .douta(out_1_t));
    bram_2_tdp bram2tpd (.addra(addr), .clka(clk), .dina(dina), .wea(wea), .ena(ena), .douta(out_2_t));
    bram_3_tdp bram3tpd (.addra(addr), .clka(clk), .dina(dina), .wea(wea), .ena(ena), .douta(out_3_t));
    bram_4_tdp bram4tpd (.addra(addr), .clka(clk), .dina(dina), .wea(wea), .ena(ena), .douta(out_4_t));
    bram_5_tdp bram5tpd (.addra(addr), .clka(clk), .dina(dina), .wea(wea), .ena(ena), .douta(out_5_t));
    
    shifter shift (.clk(clk), .reset(reset), .en(en_val), .in_1(out_1_t), .in_2(out_2_t), .in_3(out_3_t), .in_4(out_4_t), .in_5(out_5_t), .count(count_val), .out_1(out_1_f), .out_2(out_2_f), .out_3(out_3_f), .out_4(out_4_f), .out_5(out_5_f));
    
    assign en = en_val;
    assign ena_v = ena;
    assign count = count_val;
    assign addy = addr;
    assign out_1 = out_1_f;
    assign out_2 = out_2_f;
    assign out_3 = out_3_f;
    assign out_4 = out_4_f;
    assign out_5 = out_5_f;
    
    
endmodule
