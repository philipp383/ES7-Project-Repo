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
    input [9:0] count,
    input [513*32-1:0] in_A, in_B,
    output [513*32-1:0] out
    );
    
    wire [513*32-1:0] selected;
    wire [32-1:0] ins [0:512];
    wire [32-1:0] outs [0:512];
        
    // assigns either set_A or set_B values depending on which of the two is valid
    // validity determined via Set_Loaders
    assign selected = (valid_A && !set_up) ? in_A : (valid_B && !set_up) ? in_B : 160'b0;
    
    genvar i;        
    generate
        for (i = 0; i < 513; i = i + 1)begin: assign_selected
                assign ins[i] = selected[i*32 +: 32]; // davor wars assign ins[i] = selected[(i*5)*32 +: (5*32)]; --> wieso?
        end
    endgenerate

    reg [9:0] k;
    reg update, first;
    
    // reset für index k
    always @ (posedge clk) begin
        if (reset || set_up) begin
            k <= 10'b0;
            update <= 1'b1;
            first <= 1'b1;
        end
        else if (count == 10'b10 && !set_up) begin // count ist dort wo valid_B oder valid_A
            if (update) begin
                if(k == 10'd512) // if limit of k was reached, it's reset
                    k <= 10'b0;
                else if (!first)  // if k unterm limit, dann +1
                    k <= k + 1'b1;
            end
            first <= 1'b0;
            update <= ~update; // update wird jedesmal invertiert --> 1 wenn valid_B 0 werden wird
        end
    end
    
    genvar j;
    generate
        for (j = 0; j < 513; j = j + 1)begin: assign_shift
            assign outs[j] = ins[(j + 513 - k) % 513];
        end
    endgenerate

    genvar m;
    
    generate
        for (m = 0; m < 513; m = m + 1) begin: OUTPUT_PACKING
            assign out[(m)*32 +: 32] = outs[m];
        end
    endgenerate
    
endmodule
