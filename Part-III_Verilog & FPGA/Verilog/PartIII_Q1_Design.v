`timescale 1ns/1ps
module CLA4_CORE (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire  Cin,
    output wire [3:0] Sum,
    output wire  Cout
);
    wire [3:0] P;
    wire [3:0] G;
    wire [4:0] C;

    assign P = A ^ B;
    assign G = A & B;

    assign C[0] = Cin;
    assign C[1] = G[0] | (P[0] & C[0]);
    assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & C[0]);
    assign C[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) |
                  (P[2] & P[1] & P[0] & C[0]);
    assign C[4] = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) |
                  (P[3] & P[2] & P[1] & G[0]) |
                  (P[3] & P[2] & P[1] & P[0] & C[0]);

    assign Sum  = P ^ C[3:0];
    assign Cout = C[4];
endmodule
module CLA4_REGISTERED (
    input  wire       clk,
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output reg  [3:0] Sum,
    output reg        Cout
);
    reg  [3:0] QA;
    reg  [3:0] QB;
    wire [3:0] Sum_comb;
    wire       Cout_comb;

    CLA4_CORE CLA_CORE (
        .A(QA),
        .B(QB),
        .Cin(Cin),
        .Sum(Sum_comb),
        .Cout(Cout_comb)
    );

    always @(posedge clk) begin
        QA<=A;
        QB<=B;
        Sum<=Sum_comb;
        Cout<=Cout_comb;
    end
endmodule
module SIMD_CLA8_REGISTERED (
    input  wire       clk,
    input  wire       SIMD_MODE,
    input  wire [7:0] A,
    input  wire [7:0] B,
    input  wire       Cin,
    output reg  [7:0] Sum,
    output reg        Cout0,
    output reg        Cout1
);
    reg  [7:0] A_reg;
    reg  [7:0] B_reg;
    reg        mode_reg;
    wire [3:0] Sum0_comb;
    wire [3:0] Sum1_comb;
    wire       Carry0_comb;
    wire       Carry1_comb;
    wire       Cin1_gated;
    assign Cin1_gated = Carry0_comb & (~mode_reg);

    CLA4_CORE CLA0 (
        .A(A_reg[3:0]),
        .B(B_reg[3:0]),
        .Cin(Cin),
        .Sum(Sum0_comb),
        .Cout(Carry0_comb)
    );

    CLA4_CORE CLA1 (
        .A(A_reg[7:4]),
        .B(B_reg[7:4]),
        .Cin(Cin1_gated),
        .Sum(Sum1_comb),
        .Cout(Carry1_comb)
    );

    always @(posedge clk) begin
        A_reg  <= A;
        B_reg  <= B;
        mode_reg <= SIMD_MODE;

        Sum   <= {Sum1_comb, Sum0_comb};
        Cout0 <= Carry0_comb;
        Cout1 <= Carry1_comb;
    end
endmodule
