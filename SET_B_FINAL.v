`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.12.2026 04:12:12
// Design Name: 
// Module Name: SET_B_FINAL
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

// NB!: Muss dass bissl ändern wegen den preloading und reloading phasen

module SET_B_FINAL(
    input clk, clk_ui, reset, en_sig, set_up,
    input wea, ena_sig,
    input [2:0] addra,
    input [3:0] count,
    input [63:0] in,
    output valid,
    output [5*32-1:0] out
);

    reg [3:0] addrb, index;
    wire ena [0:4];
    wire [31:0] doutb [0:4];
    reg enb, valid_sig;
    reg [1:0]  delay_a, delay_b;
    
    
    integer i;
    
    genvar k;
    
    // rotates BRAM being reloaded
    generate
        for (k = 0; k < 5; k = k + 1) begin: BRAM_ENABLE
            assign ena[k] = (index == k) && ena_sig && ((set_up && en_sig) || (!set_up && !en_sig));
        end
    endgenerate
        
    always @ (posedge clk) begin
        if(reset) begin
            enb = 1'b0;
            addrb = 4'b0;
            index = 4'b0001;
            delay_a = 2'b01;
            delay_b = 2'b00;
            valid_sig = 1'b0;
            
        end
        else begin
            if (set_up) begin             
                    if (en_sig) begin
                    delay_a = 1'b0;
                end
                else begin  // adjusts index and resets ena to 0 to avoid incorrect writes regardless of AXI 
                            // adjust index when done = 1 (for a full cycle)
                    if (delay_a == 2'b0) begin
                        delay_a = delay_a + 2'b1;
                        if (index >= 4'b100) //index incremented during inactive port a to target next BRAM
                            index = 4'b0;
                        else
                            index = index + 1'b1;
                    end
                end           
                
                // brauchen wir nicht fürs preloading (im endeffekt alles was in port B reinkommt)
                enb = 1'b0;
                delay_b = 1'b0;
                addrb = 4'b0;
            end
            else if (en_sig) begin // reading begins
                enb = 1'b1;
                addrb = count;
                delay_b = 2'b0;
                
                if (delay_a == 2'b0) begin
                    delay_a = delay_a + 2'b1;
                end
                else if (delay_a == 2'b1) begin
                    delay_a = delay_a + 2'b1;
                    
                    if (index >= 4'b100) //index for writing into next bram
                        index = 4'b0;
                    else
                        index = index + 1'b1;
                end
                else
                    valid_sig = 1'b1;  //notwendig?
            end
            else begin // hier writen wir neue Daten --> muss die daten 
                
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
            end
        end
    end   

    
    BRAM_ASYM_SDP BRAM_1 (.clka(clk_ui), .clkb(clk), .ena(ena[0]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(in), .doutb(doutb[0]));
    BRAM_ASYM_SDP BRAM_2 (.clka(clk_ui), .clkb(clk), .ena(ena[1]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(in), .doutb(doutb[1]));
    BRAM_ASYM_SDP BRAM_3 (.clka(clk_ui), .clkb(clk), .ena(ena[2]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(in), .doutb(doutb[2]));
    BRAM_ASYM_SDP BRAM_4 (.clka(clk_ui), .clkb(clk), .ena(ena[3]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(in), .doutb(doutb[3]));
    BRAM_ASYM_SDP BRAM_5 (.clka(clk_ui), .clkb(clk), .ena(ena[4]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(in), .doutb(doutb[4]));

    assign valid = valid_sig;
    assign out = {doutb[0], doutb[1], doutb[2], doutb[3], doutb[4]};
endmodule

