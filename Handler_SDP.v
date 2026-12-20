module Handler_SDP(
    input clk, reset,
    output en_A, en_B, set_up,
    output [3:0] count
);
    parameter addy_limit = 4'b1001;
    parameter write_finished = 4'b1111;
    
    reg en_a, en_b, set_up;
    reg [3:0] counter;
    
    always @ (posedge clk) begin
        if (reset) begin
            en_a <= 1'b0;
            en_b <= 1'b0;
            set_up <= 1'b1;
            counter <= 4'b0;
        end
        else begin
            if (set_up) begin
                if(counter == write_finished) begin
                    counter <= 4'b0;
                    en_a <= 1'b1;
                    en_b <= 1'b0;
                    set_up <= 1'b0;
                end
                else
                    counter <= counter + 1'b1;
            end
            else begin
                if (counter == addy_limit) begin
                    if (en_a == 1) begin
                        en_a <= 1'b0;
                        en_b <= 1'b1;
                    end
                    else begin
                        en_a <= 1'b1;
                        en_b <= 1'b0;
                    end
                    counter <= 4'b0;
                end
                else
                    counter <= counter + 1'b1;
            end
                
        end
        
    end
    
    assign en_A = en_a;
    assign en_B = en_b;
    assign count = counter;
    
endmodule