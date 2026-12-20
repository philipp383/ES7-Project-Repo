`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.10.2026 16:54:42
// Design Name: 
// Module Name: Shifter_SDP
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


module Shifter_SDP(
    input clk, reset, valid_A, valid_B, set_up,
    input [3:0] count,
    input [5*32-1:0] in_A, in_B,
    output [5*32-1:0] out
    );
    
    wire [5*32-1:0] selected;
    wire [32-1:0] ins [0:4];
    wire [32-1:0] outs [0:4];
        
    // assigns either set_A or set_B values depending on which of the two is valid
    // validity determined via Set_Loaders
    assign selected = (valid_A && !set_up) ? in_A : (valid_B && !set_up) ? in_B : 160'b0;
    
    genvar i;        
    generate
        for (i = 0; i < 5; i = i + 1)begin: assign_selected
                assign ins[i] = selected[i*32 +: 32]; // davor wars assign ins[i] = selected[(i*5)*32 +: (5*32)]; --> wieso?
        end
    endgenerate

    reg [2:0] k;
    reg update, first;
    
    // reset für index k
    always @ (posedge clk) begin
        if (reset || set_up) begin
            k <= 3'b0;
            update <= 1'b1;
            first <= 1'b1;
        end
        else if (count == 4'b10 && !set_up) begin // count ist dort wo valid_B oder valid_A
            if (update) begin
                if(k == 3'b100) // if limit of k was reached, it's reset
                    k <= 3'b0;
                else if (!first)  // if k unterm limit, dann +1
                    k <= k + 1'b1;
            end
            first <= 1'b0;
            update <= ~update; // update wird jedesmal invertiert --> 1 wenn valid_B 0 werden wird
        end
    end
    
    genvar j;
    generate
        for (j = 0; j < 5; j = j + 1)begin: assign_shift
            assign outs[j] = ins[(j + 5 - k) % 5];
        end
    endgenerate

    //assign out = {outs[0], outs[1], outs[2], outs[3], outs[4]};    
    assign out = {outs[4], outs[3], outs[2], outs[1], outs[0]};
    
endmodule
