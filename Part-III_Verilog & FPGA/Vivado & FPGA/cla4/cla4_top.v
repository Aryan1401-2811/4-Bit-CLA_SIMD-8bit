
`timescale 1ns / 1ps
module cla4_top (
    input  wire       clk,
    input  wire       en,
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output reg  [3:0] q,       
    output reg        qc      
);
    reg  [3:0] ra, rb;        
    reg        rc0;
    wire [3:0] s;
    wire       c4;

    cla4 u_cla4 (.a(ra), .b(rb), .cin(rc0), .s(s), .cout(c4));

    always @(posedge clk) begin
        if (en) begin
            ra  <= a;   rb <= b;   rc0 <= cin;     
            q   <= s;   qc <= c4;                  
        end
    end

    initial begin               
        ra = 0; rb = 0; rc0 = 0; q = 0; qc = 0;
    end
endmodule
