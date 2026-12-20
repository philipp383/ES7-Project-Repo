`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Institution: Trinity College Dublin 
// Designer: Philipp Pramberger 
// 
// Create Date: 04.02.2026 14:23:29
// Design Name: 
// Module Name: Upper_MAC
// Project Name: BAI_Project_Designs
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


module Upper_MAC(
input clk, reset,
    input signed [256*32-1:0] A,
    input signed [256*32-1:0] B,
    input signed [31:0] A_diag, B_diag,
    output signed [63:0] partial_result
    );
    
    wire [16*32-1:0] sp_arr [0:15];
    wire [16*32-1:0] d_arr [0:15];
    wire signed [63:0] p [0:15];
    wire signed [63:0] p_r, diag_prod;
    reg signed [63:0] sum;
    
    wire signed [16*64-1:0] partials;
    
    genvar i;
    
    
    // splits 256*32 bus into multiple 16*32 buses for PEs
    generate
        for (i = 0; i < 16; i = i+1) begin: MULT
            //
            assign sp_arr[i] = A[(i*16)*32 +: (16*32)];
            assign d_arr[i] = B[(i*16)*32 +: (16*32)];
            
            Dot_Product dot (.clk(clk), .reset(reset), .A(sp_arr[i]), .B(d_arr[i]), .C(p[i]));
        
            assign partials[i*64 +: 64] = p[i];
        end
    endgenerate
    
    // accumulates partial product results 
    Adder_Tree result (.clk(clk), .reset(reset), .p(partials), .partial_result(p_r));
    
    // buffers diagonal product
    Buffer_8 buffer (.clk(clk), .reset(reset), .sparse(A_diag), .dense(B_diag), .out(diag_prod)); 
    
    // synchronised addition of diagonal product to upper sum
    always @ (posedge clk) begin
        if (reset) begin
            sum <= 64'sd0; 
        end
        else begin
            sum <= p_r + diag_prod;
        end
    end
    
    assign partial_result = sum;
endmodule