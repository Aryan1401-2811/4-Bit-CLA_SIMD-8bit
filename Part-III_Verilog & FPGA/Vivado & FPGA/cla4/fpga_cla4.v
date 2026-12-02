`timescale 1ns / 1ps
module fpga_cla4 #(
    parameter integer SLOW_DIV = 50_000_000,   
    parameter integer FAST_DIV = 100          
)(
    input  wire        clk,         
    input  wire [15:0] sw,
    input  wire [3:0]  btn,
    output wire [15:0] led,
    output reg  [3:0]  D0_AN,        
    output reg  [7:0]  D0_SEG,       
    output reg  [3:0]  D1_AN,
    output reg  [7:0]  D1_SEG,
    output wire [7:0]  ja           
);
   
    wire        auto = sw[15];
    wire        fast = sw[14];
    reg  [25:0] div  = 0;
    wire [25:0] lim  = (!auto || fast) ? FAST_DIV - 1 : SLOW_DIV - 1;
    wire        tick = (div >= lim);
    always @(posedge clk) div <= tick ? 26'd0 : div + 26'd1;



    reg  [3:0] idx = 0;
    reg  [8:0] vec;                  
    always @(*) begin
        case (idx)                   //   cin  B      A          A + B + Cin
            4'd0 : vec = {1'b0, 4'h0, 4'h0};   //  0 + 0 + 0 = 00   nothing switches
            4'd1 : vec = {1'b1, 4'h0, 4'hF};   //  F + 0 + 1 = 10   Cin ripples through all 4 bits
            4'd2 : vec = {1'b0, 4'h0, 4'hF};   //  F + 0 + 0 = 0F   same, Cin = 0
            4'd3 : vec = {1'b1, 4'hF, 4'hF};   //  F + F + 1 = 1F   all ones
            4'd4 : vec = {1'b0, 4'hA, 4'h5};   //  5 + A + 0 = 0F   all propagate, no carry
            4'd5 : vec = {1'b1, 4'hA, 4'h5};   //  5 + A + 1 = 10   propagate chain + Cin
            4'd6 : vec = {1'b0, 4'h8, 4'h8};   //  8 + 8 + 0 = 10   carry generated in bit 3 only
            4'd7 : vec = {1'b0, 4'h1, 4'h1};   //  1 + 1 + 0 = 02   carry generated in bit 0
            4'd8 : vec = {1'b0, 4'h1, 4'h7};   //  7 + 1 + 0 = 08   g0 ripples to bit 3
            4'd9 : vec = {1'b0, 4'h1, 4'hF};   //  F + 1 + 0 = 10   g0 ripples to Cout
            4'd10: vec = {1'b1, 4'h4, 4'h3};   //  3 + 4 + 1 = 08
            4'd11: vec = {1'b1, 4'h6, 4'h9};   //  9 + 6 + 1 = 10
            4'd12: vec = {1'b0, 4'h3, 4'hC};   //  C + 3 + 0 = 0F
            4'd13: vec = {1'b1, 4'h2, 4'hE};   //  E + 2 + 1 = 11
            4'd14: vec = {1'b0, 4'h6, 4'h6};   //  6 + 6 + 0 = 0C
            default: vec = {1'b1, 4'hF, 4'h0}; //  0 + F + 1 = 10
        endcase
    end
    always @(posedge clk) if (tick && auto) idx <= idx + 4'd1;

   
    wire [3:0] a   = auto ? vec[3:0] : sw[3:0];
    wire [3:0] b   = auto ? vec[7:4] : sw[7:4];
    wire       cin = auto ? vec[8]   : sw[8];

    
    wire [3:0] q;
    wire       qc;
    cla4_top u_dut (.clk(clk), .en(tick), .a(a), .b(b), .cin(cin), .q(q), .qc(qc));


    reg [8:0] in1 = 0, in2 = 0;      // {cin, b, a}
    reg [4:0] ex1 = 0, ex2 = 0;      // expected {cout, s} = a + b + cin
    reg [3:0] id1 = 0, id2 = 0;      // vector number
    reg       err = 0;
    reg [1:0] warm = 0;              // ignore the first 2 ticks after a mode change
    reg       auto_d = 0;
    always @(posedge clk) begin
        auto_d <= auto;
        if (tick) begin
            in1 <= {cin, b, a};             in2 <= in1;
            ex1 <= a + b + cin;             ex2 <= ex1;
            id1 <= idx;                     id2 <= id1;
            if (warm != 2'd3) warm <= warm + 2'd1;
            else if ({qc, q} != ex2) err <= 1'b1;
        end
        if (btn[0] || (auto != auto_d)) begin err <= 1'b0; warm <= 2'd0; end
    end

    
    assign led[3:0]   = q;
    assign led[4]     = qc;
    assign led[7:5]   = 3'b000;
    assign led[8]     = in2[8];
    assign led[13:9]  = 5'b00000;
    assign led[14]    = ~err;
    assign led[15]    = err;

    
    assign ja[0] = auto & (id2 == 4'd0);   // SYNC: trigger the scope on this
    assign ja[1] = in2[8];                 // Cin of the addition shown
    assign ja[5:2] = q;                    // S3..S0
    assign ja[6] = qc;                     // Cout
    assign ja[7] = err;

   
    function [6:0] hex7;                   // segments g..a, 1 = ON (inverted below)
        input [3:0] h;
        case (h)
            4'h0: hex7 = 7'b0111111;  4'h1: hex7 = 7'b0000110;  4'h2: hex7 = 7'b1011011;
            4'h3: hex7 = 7'b1001111;  4'h4: hex7 = 7'b1100110;  4'h5: hex7 = 7'b1101101;
            4'h6: hex7 = 7'b1111101;  4'h7: hex7 = 7'b0000111;  4'h8: hex7 = 7'b1111111;
            4'h9: hex7 = 7'b1101111;  4'hA: hex7 = 7'b1110111;  4'hB: hex7 = 7'b1111100;
            4'hC: hex7 = 7'b0111001;  4'hD: hex7 = 7'b1011110;  4'hE: hex7 = 7'b1111001;
            default: hex7 = 7'b1110001;
        endcase
    endfunction
    reg [17:0] scan = 0;                   // ~1.5 ms per digit at 100 MHz
    always @(posedge clk) scan <= scan + 18'd1;
    wire [1:0] dig = scan[17:16];
    reg  [3:0] v0, v1;
    reg        on1;
    always @(*) begin
        case (dig)                        
            2'd3: begin v0 = in2[3:0];        v1 = id2;          on1 = auto; end   // A | vector no.
            2'd2: begin v0 = in2[7:4];        v1 = 4'h0;         on1 = 1'b0; end   // B
            2'd1: begin v0 = {3'b000, qc};    v1 = 4'h0;         on1 = 1'b0; end   // Cout
            default: begin v0 = q;            v1 = {3'b000, in2[8]}; on1 = 1'b1; end // S | Cin
        endcase
        D0_AN  = ~(4'b0001 << dig);
        D0_SEG = {1'b1, ~hex7(v0)};
        D1_AN  = on1 ? ~(4'b0001 << dig) : 4'b1111;
        D1_SEG = {1'b1, ~hex7(v1)};
    end
endmodule
