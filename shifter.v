`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.10.2026 14:04:51
// Design Name: 
// Module Name: shifter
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


module shifter(
    input clk, reset, en,
    input [63:0] in_1, in_2, in_3, in_4, in_5,
    output [3:0] count,
    output [63:0] out_1, out_2, out_3, out_4, out_5
    );
    
    parameter limit = 4'b101;
    
    reg [3:0] counter;
    reg [63:0] temp_1, temp_2, temp_3, temp_4, temp_5;
    
    always @ (posedge clk) begin
        if (reset || (en && counter == limit)) begin
            temp_1 = in_1;
            temp_2 = in_2;
            temp_3 = in_3;
            temp_4 = in_4;
            temp_5 = in_5;
            counter <= 4'b1;
        end
        else begin
            if (en && counter < limit) begin
                counter <= counter + 1'b1;
            end
            else begin
                // cases --> basic FSM to "rotate" between BRAMs
                case(counter)
                    4'b1: begin
                        temp_1 = in_1;
                        temp_2 = in_2;
                        temp_3 = in_3;
                        temp_4 = in_4;
                        temp_5 = in_5;
                    end    
                    4'b10: begin
                        temp_1 = in_5;
                        temp_2 = in_1;
                        temp_3 = in_2;
                        temp_4 = in_3;
                        temp_5 = in_4;
                    end
                    4'b11: begin
                        temp_1 = in_4;
                        temp_2 = in_5;
                        temp_3 = in_1;
                        temp_4 = in_2;
                        temp_5 = in_3;
                    end
                    4'b100: begin
                        temp_1 = in_3;
                        temp_2 = in_4;
                        temp_3 = in_5;
                        temp_4 = in_1;
                        temp_5 = in_2;
                    end
                    4'b101: begin
                        temp_1 = in_2;
                        temp_2 = in_3;
                        temp_3 = in_4;
                        temp_4 = in_5;
                        temp_5 = in_1;
                    end
                endcase        
            end
        end
    end
    
    assign count = counter;
    assign out_1 = temp_1;
    assign out_2 = temp_2;
    assign out_3 = temp_3;
    assign out_4 = temp_4;
    assign out_5 = temp_5;
    
    
endmodule
