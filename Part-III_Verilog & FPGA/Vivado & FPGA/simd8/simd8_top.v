`timescale 1ns / 1ps
module simd8_top (
    input  wire       clk,
    input  wire       en,
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    input  wire       simd_mode,
    output reg  [7:0] q,          
    output reg        qc4,        
    output reg        qc8         
);
    reg  [7:0] ra, rb;
    reg        rcin, rmode;
    wire [7:0] s;
    wire       c4, c8;

    (* keep_hierarchy = "yes" *)
    simd8 u_simd8 (.a(ra), .b(rb), .cin(rcin), .simd_mode(rmode), .s(s), .c4(c4), .c8(c8));

    always @(posedge clk) begin
        if (en) begin
            ra <= a;  rb <= b;  rcin <= cin;  rmode <= simd_mode;   
            q  <= s;  qc4 <= c4;  qc8 <= c8;                        
        end
    end

    initial begin
        ra = 0; rb = 0; rcin = 0; rmode = 0; q = 0; qc4 = 0; qc8 = 0;
    end
endmodule
