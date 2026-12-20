`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 21:49:58
// Design Name: 
// Module Name: Set_B_Load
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


module Set_B_Load(
    input clk, reset, en_sig, set_up,
    input [3:0] count,
    output valid,
    output [5*32-1:0] out
);

    reg [3:0] addra, addrb;
    wire [31:0] dina, doutb1, doutb2, doutb3, doutb4, doutb5;
    reg ena, enb, wea, valid_sig;
    reg [1:0]  delay_a, delay_b;
    
    always @ (posedge clk) begin
        if(reset) begin
            ena = 1'b0;
            enb = 1'b0;
            wea = 1'b0;
            addra = 4'b0;
            addrb = 4'b0;
            delay_a = 1'b0;
            delay_b = 1'b0;
        end
        else begin
            if (set_up) begin
                // ohne preloading fürs erste
                ena = 1'b0;
                enb = 1'b0;
                wea = 1'b0;
                delay_a = 1'b0;
                delay_b = 1'b0;
                addra = 4'b0;
                addrb = 4'b0;
            end
            else if (en_sig) begin
                enb = 1'b1;
                addrb = count;
                delay_b = 2'b0;
                
                if (delay_a == 2'b0)
                    delay_a = delay_a + 2'b1;
                else if (delay_a == 2'b1) begin
                    ena = 1'b0;
                    delay_a = delay_a + 2'b1;
                end
                else
                    valid_sig = 1'b1;
            end
            else begin
                
                // fürs erste auch kein reload --> kommt später lol
                addrb = 4'b1111;
                
                delay_a = 2'b0;
                if (delay_b == 2'b0)
                    delay_b = delay_b + 2'b1;
                else if (delay_b == 2'b1) begin
                    enb = 1'b0;
                    delay_b = delay_b + 2'b1;
                end 
                else
                    valid_sig = 1'b0;
                // ena = 1'b1;
                // wea = 1'b1;
                // addra = count;
            end
        end
    end   
    
    BRAM_SDP_6 BRAM_1 (.clka(clk), .clkb(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb1));
    BRAM_SDP_7 BRAM_2 (.clka(clk), .clkb(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb2));
    BRAM_SDP_8 BRAM_3 (.clka(clk), .clkb(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb3));
    BRAM_SDP_9 BRAM_4 (.clka(clk), .clkb(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb4));
    BRAM_SDP_10 BRAM_5 (.clka(clk), .clkb(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb5));

    assign valid = valid_sig;
    assign out = {doutb1, doutb2, doutb3, doutb4, doutb5};
endmodule

