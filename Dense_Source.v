module Dense_Source(
    input clk, clk_ui, reset, en_A, en_B, ena, wea, set_up,
    input [8:0] addra,
    input [9:0] count,
    input [63:0] in,
    output [31:0] diag,
    output [256*32-1:0] lower, upper
    );
    
    wire valid_A, valid_B;
    wire [513*32-1:0] out_A, out_B, out;
    
    SET_A_FINAL set_a(
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .en_sig(en_A),
        .set_up(set_up),
        .wea(wea),
        .ena_sig(ena),
        .addra(addra), //3 bits
        .count(count), // 4bits
        .in(in), // 64 btis
        .valid(valid_A),
        .out(out_A) //5*32 bits
    );
    
    SET_B_FINAL set_b(
        .clk(clk),
        .clk_ui(clk_ui),
        .reset(reset),
        .en_sig(en_B),
        .set_up(set_up),
        .wea(wea),
        .ena_sig(ena),
        .addra(addra), //3 bits
        .count(count), // 4bits
        .in(in), // 64 btis
        .valid(valid_B),
        .out(out_B) //5*32 bits
    );
    
    Shifter_SDP shifter(
        .clk(clk),
        .reset(reset),
        .valid_A(valid_A),
        .valid_B(valid_B),
        .set_up(set_up),
        .count(count), // 4 bits
        .in_A(out_A), //5*32bits
        .in_B(out_B), //5*32bits
        .out(out) // 5*32bits
    );


    assign lower = out[8191:0];
    assign diag  = out[8223:8192];
    assign upper = out[16415:8224];
    
endmodule
