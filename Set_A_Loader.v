`timescale 1ns / 1ps

module Set_A_Loader(
    input clk, reset, en_sig, set_up,
    input [3:0] count,
    output [63:0] out1, out2, out3, out4, out5
)

    wire [3:0] addra, addrb;
    wire [63:0] dina, doutb1, doutb2, doutb3, doutb4, doutb5;
    wire ena, enb, wea;
    
    always @ (posedge clk) begin
        if(reset) begin
            ena = 1'b0;
            enb = 1'b0;
            wea = 1'b0;
            addra = 4'b0;
            addrb = 4'b0;
        end
        else begin
            if (!set_up) begin
                // ohne preloading fürs erste
                ena = 1'b0;
                enb = 1'b0;
                wea = 1'b0;
                addra = 4'b0;
                addrb = 4'b0;
            end
            else if (en_sig) begin
                enb = 1'b0;
                addrb = count;
            end
            else begin
                
                // fürs erste auch kein reload --> kommt später lol
                enb = 1'b0;
                addrb = 4'b0;
                // ena = 1'b1;
                // wea = 1'b1;
                // addra = count;
            end
        end
    end   
    
    BRAM_SDP_1 BRAM_1 (.clka(clk), .clka(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb1));
    BRAM_SDP_2 BRAM_2 (.clka(clk), .clka(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb2));
    BRAM_SDP_3 BRAM_3 (.clka(clk), .clka(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb3));
    BRAM_SDP_4 BRAM_4 (.clka(clk), .clka(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb4));
    BRAM_SDP_5 BRAM_5 (.clka(clk), .clka(clk), .ena(ena), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina), .doutb(doutb5));

    assign out1 = doutb1;
    assign out2 = doutb2;
    assign out3 = doutb3;
    assign out4 = doutb4;
    assign out5 = doutb5;
endmodule