`timescale 1ns / 1ps
module simd8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    input  wire       simd_mode,
    output wire [7:0] s,
    output wire       c4,          
    output wire       c8           
);
    wire cin1;

    (* keep_hierarchy = "yes" *)
    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),  .s(s[3:0]), .cout(c4));

    assign cin1 = c4 & ~simd_mode;

    (* keep_hierarchy = "yes" *)
    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(cin1), .s(s[7:4]), .cout(c8));
endmodule
