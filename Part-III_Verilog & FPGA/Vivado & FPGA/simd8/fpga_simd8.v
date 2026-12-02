`timescale 1ns / 1ps
module fpga_simd8 #(
    parameter integer SLOW_DIV = 50_000_000,  
    parameter integer FAST_DIV = 100,         
    parameter integer DEB_DIV  = 1_000_000     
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
    
    reg  [19:0] dcnt = 0;
    reg  [3:0]  bs = 0, bp = 0;              // sampled / previous sample
    reg         t_cin = 0, t_mode = 0, t_auto = 0, t_fast = 0;
    wire        dtick = (dcnt >= DEB_DIV - 1);
    always @(posedge clk) begin
        dcnt <= dtick ? 20'd0 : dcnt + 20'd1;
        if (dtick) begin
            bs <= btn;  bp <= bs;
            if (bs[0] & ~bp[0]) t_cin  <= ~t_cin;
            if (bs[1] & ~bp[1]) t_mode <= ~t_mode;
            if (bs[2] & ~bp[2]) t_auto <= ~t_auto;
            if (bs[3] & ~bp[3]) t_fast <= ~t_fast;
        end
    end

    
    reg  [25:0] div = 0;
    wire [25:0] lim = (!t_auto || t_fast) ? FAST_DIV - 1 : SLOW_DIV - 1;
    wire        tick = (div >= lim);
    always @(posedge clk) div <= tick ? 26'd0 : div + 26'd1;

    
    
    reg  [3:0]  idx = 0;
    reg  [17:0] vec;
    always @(*) begin
        case (idx)          //  mode  cin   B      A          mode 0: {c8,s} | mode 1: {c8,s_hi} {c4,s_lo}
            4'd0 : vec = {1'b0, 1'b0, 8'h00, 8'h00};  // 00+00+0 = 000
            4'd1 : vec = {1'b0, 1'b1, 8'h00, 8'hFF};  // FF+00+1 = 100 : carry through all 8 bits
            4'd2 : vec = {1'b1, 1'b1, 8'h00, 8'hFF};  // same, 2x4-bit: lo F+0+1 = 10, hi F+0 = 0F
            4'd3 : vec = {1'b0, 1'b0, 8'h01, 8'h0F};  // 0F+01 = 010 : carry crosses into bit 4
            4'd4 : vec = {1'b1, 1'b0, 8'h01, 8'h0F};  // same, 2x4-bit: carry blocked, S = 00, C4 = 1
            4'd5 : vec = {1'b0, 1'b1, 8'hFF, 8'hFF};  // FF+FF+1 = 1FF
            4'd6 : vec = {1'b1, 1'b1, 8'hFF, 8'hFF};  // lo F+F+1 = 1F, hi F+F = 1E
            4'd7 : vec = {1'b0, 1'b0, 8'h88, 8'h88};  // 88+88 = 110
            4'd8 : vec = {1'b1, 1'b0, 8'h88, 8'h88};  // lo 8+8 = 10, hi 8+8 = 10
            4'd9 : vec = {1'b0, 1'b1, 8'hA5, 8'h5A};  // 5A+A5+1 = 100 : all propagate
            4'd10: vec = {1'b1, 1'b1, 8'hA5, 8'h5A};  // lo A+5+1 = 10, hi 5+A = 0F
            4'd11: vec = {1'b0, 1'b0, 8'h01, 8'h7F};  // 7F+01 = 080
            4'd12: vec = {1'b1, 1'b0, 8'h01, 8'h7F};  // lo F+1 = 10, hi 7+0 = 07
            4'd13: vec = {1'b0, 1'b0, 8'h47, 8'h39};  // 39+47 = 080
            4'd14: vec = {1'b1, 1'b1, 8'h3B, 8'hC8};  // lo 8+B+1 = 14, hi C+3 = 0F
            default: vec = {1'b0, 1'b1, 8'hFF, 8'h00};// 00+FF+1 = 100
        endcase
    end
    always @(posedge clk) if (tick && t_auto) idx <= idx + 4'd1;

    
    wire [7:0] a    = t_auto ? vec[7:0]  : sw[7:0];
    wire [7:0] b    = t_auto ? vec[15:8] : sw[15:8];
    wire       cin  = t_auto ? vec[16]   : t_cin;
    wire       mode = t_auto ? vec[17]   : t_mode;

    
    wire [7:0] q;
    wire       qc4, qc8;
    (* keep_hierarchy = "yes" *)
    simd8_top u_dut (.clk(clk), .en(tick), .a(a), .b(b), .cin(cin), .simd_mode(mode),
                     .q(q), .qc4(qc4), .qc8(qc8));

    
    function [9:0] ref_add;                  
        input [7:0] ra, rb;
        input       rc, rm;
        reg   [4:0] lo, hi;
        begin
            lo = ra[3:0] + rb[3:0] + rc;
            hi = ra[7:4] + rb[7:4] + (rm ? 1'b0 : lo[4]);
            ref_add = {hi[4], lo[4], hi[3:0], lo[3:0]};
        end
    endfunction
    reg [17:0] in1 = 0, in2 = 0;             
    reg [9:0]  ex1 = 0, ex2 = 0;
    reg [3:0]  id1 = 0, id2 = 0;
    reg        err = 0;
    reg [1:0]  warm = 0;
    reg        auto_d = 0;
    always @(posedge clk) begin
        auto_d <= t_auto;
        if (tick) begin
            in1 <= {mode, cin, b, a};       in2 <= in1;
            ex1 <= ref_add(a, b, cin, mode); ex2 <= ex1;
            id1 <= idx;                     id2 <= id1;
            if (warm != 2'd3) warm <= warm + 2'd1;
            else if ({qc8, qc4, q} != ex2) err <= 1'b1;
        end
        if (t_auto != auto_d) begin err <= 1'b0; warm <= 2'd0; end
    end

    
    assign led[7:0] = q;
    assign led[8]   = qc4;
    assign led[9]   = qc8;
    assign led[10]  = in2[16];               
    assign led[11]  = in2[17];               
    assign led[12]  = t_auto;
    assign led[13]  = t_fast;
    assign led[14]  = ~err;
    assign led[15]  = err;

    
    wire sync = t_auto & (id2 == 4'd0);
    assign ja[0] = sync;
    assign ja[1] = in2[16];                  
    assign ja[2] = in2[17];                  
    assign ja[3] = qc4;                      
    assign ja[4] = q[3];                     
    assign ja[5] = q[4];                    
    assign ja[6] = qc8;                      
    assign ja[7] = q[7];                     

    
    function [6:0] hex7;                     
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
    reg [17:0] scan = 0;
    always @(posedge clk) scan <= scan + 18'd1;
    wire [1:0] dig = scan[17:16];
    reg  [3:0] v0, v1;
    reg        dp1;
    always @(*) begin
        dp1 = 1'b0;
        case (dig)                           
            2'd3: begin v0 = in2[7:4];   v1 = {3'b000, qc8}; dp1 = sync; end
            2'd2: begin v0 = in2[3:0];   v1 = {3'b000, qc4}; end
            2'd1: begin v0 = in2[15:12]; v1 = q[7:4];        end
            default: begin v0 = in2[11:8]; v1 = q[3:0];      end
        endcase
        D0_AN  = ~(4'b0001 << dig);
        D0_SEG = {1'b1, ~hex7(v0)};
        D1_AN  = ~(4'b0001 << dig);
        D1_SEG = {~dp1, ~hex7(v1)};
    end
endmodule
