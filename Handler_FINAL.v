`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.12.2026 02:46:12
// Design Name: 
// Module Name: Handler_FINAL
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


// es fehlen vlt ein paar konfigurationen --> checken aber es sollte sonst passen

module Handler_FINAL(
    input clk, reset, done, calib,
    output en_A, en_B, set_up, new,
    output [3:0] count, count_a
);
    parameter addy_limit = 4'b1001;
    parameter finished = 4'b0011;
    parameter calibn = 3'b000, pre_A = 3'b100, pre_B = 3'b101, load_A = 3'b110, load_B = 3'b111;
    
    reg en_a, en_b, set_up_sig, new_sig, started;
    reg [2:0] st;
    reg [3:0] counter, count_A;
    
    always @ (posedge clk) begin
        if (reset) begin
            en_a <= 1'b0;
            en_b <= 1'b0;
            set_up_sig <= 1'b1;
            counter <= 4'b0;
            count_A <= 4'b0;
            st <= 3'b0;
            new_sig <= 1'b0;
            started <= 1'b0;
        end
        else begin
            case (st)
                calibn:  begin
                            if (calib) begin
                                st <= pre_A;
                                new_sig <= 1'b1;
                            end
                        end
                pre_A:  begin                            
                            if (done && started) begin
                                started <= 1'b0;
                                new_sig <= 1'b1;
                                if (count_A == finished) begin
                                    st <= load_A;
                                    set_up_sig <= 1'b0;
                                end
                                else begin
                                    count_A = count_A + 1'b1;
                                    st <= pre_B;
                                    en_a <= 1'b0;
                                    en_b <= 1'b1;
                                end
                            end
                            else begin
                                if (!done)
                                    started <= 1'b1;
                                new_sig <= 1'b0;
                                en_a <= 1'b1;
                            end
                        end
                pre_B:  begin                            
                            if (done && started) begin
                                started <= 1'b0;  
                                st <= pre_A;
                                new_sig <= 1'b1;
                                en_a <= 1'b1;
                                en_b <= 1'b0;
                            end
                            else begin
                                if (!done)
                                    started <= 1'b1;
                                new_sig <= 1'b0;
                                en_b <= 1'b1;
                            end
                        end
                load_A: begin                            
                            if (counter == addy_limit) begin
                                st <= load_B;
                                new_sig <= 1'b1;
                                en_a <= 1'b0;
                                en_b <= 1'b1;
                                counter <= 4'b0000;
                            end
                            else begin
                                counter <= counter + 1'b1;
                                st <= st;
                                new_sig <= 1'b0;
                                en_a <= 1'b1;
                                en_b <= 1'b0;
                            end
                        end
                load_B: begin                            
                            if (counter == addy_limit) begin
                                st <= load_A;
                                new_sig <= 1'b1;
                                en_a <= 1'b1;
                                en_b <= 1'b0;
                                counter <= 4'b0000;
                            end
                            else begin
                                counter <= counter + 1'b1;
                                new_sig <= 1'b0;
                                en_a <= 1'b0;
                                en_b <= 1'b1;
                            end
                        end
            endcase
        end
        
    end
    
    assign set_up = set_up_sig;
    assign new = new_sig;
    assign en_A = en_a;
    assign en_B = en_b;
    assign count = counter;
    assign count_a = count_A;
    
endmodule
