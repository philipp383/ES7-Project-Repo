`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.10.2026 21:00:05
// Design Name: 
// Module Name: Set_A_Load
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


module Set_A_Load(
    input clk, clk_ui, reset, en_sig, set_up,
    // input wea_sig, ena_sig, // --> muss ich noch dynamisch einstellen. sollte recht einfach gehen
    // input [2:0] addra,
    input [3:0] count,
    input [31:0] in,
    output valid,
    output [5*32-1:0] out
);

    reg [3:0] addra, addrb, index;
    reg ena [0:4];
    reg [31:0] dina [0:4];
    wire [31:0] doutb [0:4];
    reg enb, wea, valid_sig,done;
    reg [1:0]  delay_a, delay_b;
    
    
    integer i;
    
    always @ (posedge clk) begin
        if(reset) begin
            enb = 1'b0;
            wea = 1'b0;
            addra = 4'b0;
            addrb = 4'b0;
            index = 4'b0001;
            delay_a = 2'b0;
            delay_b = 2'b0;
            valid_sig = 1'b0;
                
            for (i = 0; i < 5; i = i+1) begin
                ena[i] = 1'b0;
                dina[i] = 32'b0;
            end
        end
        else begin
            if (set_up) begin
                // sehr ähnlich wie davor, nur mit index, bei dort wo BRAMs nicht null einträge haben sollen
                // und es soll nur writes geben, keine READS. 
                // kann die restlich vor index auf 0 initialisieren
                
                // Konzept: Handler sagt En_A während set_up
                // nur dann akzeptieren wir signale von Loader
                
               
                // brauchen wir nicht fürs preloading (im endeffekt alles was in port B reinkommt)
                enb = 1'b0;
                delay_a = 1'b0;
                delay_b = 1'b0;
                addrb = 4'b0;
            end
            else if (en_sig) begin // reading begins
                enb = 1'b1;
                addrb = count;
                delay_b = 2'b0;
                
                if (delay_a == 2'b0) begin
                    delay_a = delay_a + 2'b1;
                    ena[index] = 1'b0;
                    wea = 1'b0;
                end
                else if (delay_a == 2'b1) begin
                    delay_a = delay_a + 2'b1;
                    
                    if (index >= 4'b100) //index for writing into next bram
                        index = 4'b0;
                    else
                        index = index + 1'b1;
                end
                else
                    valid_sig = 1'b1;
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
                // vlt sollten diese in den always block? damit sie einmal drinnen sind und
                wea = 1'b1;
                addra = count;
                ena[index] = 1'b1;
                dina[index] = in;
            end
        end
    end   
    
    BRAM_SDP_1 BRAM_1 (.clka(clk_ui), .clkb(clk), .ena(ena[0]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina[0]), .doutb(doutb[0]));
    BRAM_SDP_2 BRAM_2 (.clka(clk_ui), .clkb(clk), .ena(ena[1]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina[1]), .doutb(doutb[1]));
    BRAM_SDP_3 BRAM_3 (.clka(clk_ui), .clkb(clk), .ena(ena[2]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina[2]), .doutb(doutb[2]));
    BRAM_SDP_4 BRAM_4 (.clka(clk_ui), .clkb(clk), .ena(ena[3]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina[3]), .doutb(doutb[3]));
    BRAM_SDP_5 BRAM_5 (.clka(clk_ui), .clkb(clk), .ena(ena[4]), .enb(enb), .wea(wea), .addra(addra), .addrb(addrb), .dina(dina[4]), .doutb(doutb[4]));

    assign valid = valid_sig;
    assign out = {doutb[0], doutb[1], doutb[2], doutb[3], doutb[4]};
endmodule
