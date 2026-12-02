* ================================================================
* Registered Part-I wrapper for Part-II functional/power verification.
* DFF and TG latch topology copied from the final Part-I circuit.
* Part-I sizing is unchanged: L=2lambda, TG Wn=0.9um, Wp=1.8um,
* inverter Wn=0.9um, Wp=1.8um. 180nm, VDD=1.8V, lambda=0.09um.
* ================================================================

.subckt TG_LATCH D Q E EB params: LAMBDA=0.09u width_N_inv=0.9u width_P_inv=1.8u width_N_tg=0.9u width_P_tg=1.8u
MNIN X E D gnd CMOSN W={width_N_tg} L={2*LAMBDA}
+ AS={5*width_N_tg*LAMBDA} PS={10*LAMBDA+2*width_N_tg}
+ AD={5*width_N_tg*LAMBDA} PD={10*LAMBDA+2*width_N_tg}
MPIN X EB D vdd_inv CMOSP W={width_P_tg} L={2*LAMBDA}
+ AS={5*width_P_tg*LAMBDA} PS={10*LAMBDA+2*width_P_tg}
+ AD={5*width_P_tg*LAMBDA} PD={10*LAMBDA+2*width_P_tg}
XI1 X XB INV LAMBDA={LAMBDA} width_N={width_N_inv} width_P={width_P_inv}
XI2 XB Q INV LAMBDA={LAMBDA} width_N={width_N_inv} width_P={width_P_inv}
MNFB X EB Q gnd CMOSN W={width_N_tg} L={2*LAMBDA}
+ AS={5*width_N_tg*LAMBDA} PS={10*LAMBDA+2*width_N_tg}
+ AD={5*width_N_tg*LAMBDA} PD={10*LAMBDA+2*width_N_tg}
MPFB X E Q vdd_inv CMOSP W={width_P_tg} L={2*LAMBDA}
+ AS={5*width_P_tg*LAMBDA} PS={10*LAMBDA+2*width_P_tg}
+ AD={5*width_P_tg*LAMBDA} PD={10*LAMBDA+2*width_P_tg}
.ends TG_LATCH

.subckt DFF D CLK Q params: LAMBDA=0.09u width_N_inv=0.9u width_P_inv=1.8u width_N_tg=0.9u width_P_tg=1.8u
XCB CLK CLKB INV LAMBDA={LAMBDA} width_N={width_N_inv} width_P={width_P_inv}
XM D QM CLKB CLK TG_LATCH LAMBDA={LAMBDA} width_N_inv={width_N_inv} width_P_inv={width_P_inv} width_N_tg={width_N_tg} width_P_tg={width_P_tg}
XS QM Q CLK CLKB TG_LATCH LAMBDA={LAMBDA} width_N_inv={width_N_inv} width_P_inv={width_P_inv} width_N_tg={width_N_tg} width_P_tg={width_P_tg}
.ends DFF

* One Part-I 4-bit registered CLA slice.
* S0..S3 and C4 are combinational nets. QS0..QS3 and QC4 are
* registered outputs. C4 remains combinational for the inter-block path.
.subckt CLA4_PIPE A0 A1 A2 A3 B0 B1 B2 B3 CIN CLK S0 S1 S2 S3 C4 QS0 QS1 QS2 QS3 QC4 params: LAMBDA=0.09u
XDA0 A0 CLK QA0 DFF
XDA1 A1 CLK QA1 DFF
XDA2 A2 CLK QA2 DFF
XDA3 A3 CLK QA3 DFF
XDB0 B0 CLK QB0 DFF
XDB1 B1 CLK QB1 DFF
XDB2 B2 CLK QB2 DFF
XDB3 B3 CLK QB3 DFF

XPG QA0 QA1 QA2 QA3 QB0 QB1 QB2 QB3 P0 P1 P2 P3 G1 G2 G3 PC1 PC2 PC3 PCN0 PCN2 GN0 GN2 PG4
+ LAMBDA={LAMBDA} width_N_inv=0.9u width_P_inv=1.8u width_N_xor=1.8u width_P_xor=3.6u

XCLG PC1 PC2 PC3 PCN0 PCN2 GN0 GN2 G1 G2 G3 CIN C1 C2B C2 C3 C4 C0B PC23B G23B CLG
+ LAMBDA={LAMBDA}

XSUM P0 P1 P2 P3 CIN C1 C2 C3 S0 S1 S2 S3 SUM4
+ LAMBDA={LAMBDA} width_N_xor=1.8u width_P_xor=3.6u width_N_inv=0.9u width_P_inv=1.8u

* Required Part-I inverter loads on each sum bit and on the carry output.
XL0 S0 LOUT0 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
XL1 S1 LOUT1 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
XL2 S2 LOUT2 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
XL3 S3 LOUT3 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
XL4 C4 LOUT4 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u

* Output registers capture the loaded/inverted nodes; final inverters restore polarity.
XDS0 LOUT0 CLK QS0N DFF
XDS1 LOUT1 CLK QS1N DFF
XDS2 LOUT2 CLK QS2N DFF
XDS3 LOUT3 CLK QS3N DFF
XDC4 LOUT4 CLK QC4N DFF
XQ0 QS0N QS0 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
XQ1 QS1N QS1 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
XQ2 QS2N QS2 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
XQ3 QS3N QS3 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
XQ4 QC4N QC4 INV LAMBDA={LAMBDA} width_N=0.9u width_P=1.8u
.ends CLA4_PIPE

* Complete registered 8-bit baseline: lower carry connects directly to upper Cin.
.subckt ADD8_PIPE_BASE A0 A1 A2 A3 A4 A5 A6 A7 B0 B1 B2 B3 B4 B5 B6 B7 CIN CLK
+ BS0 BS1 BS2 BS3 BS4 BS5 BS6 BS7 BC4_0 BC4_1
+ BQS0 BQS1 BQS2 BQS3 BQS4 BQS5 BQS6 BQS7 BQC4_0 BQC4_1 params: LAMBDA=0.09u
XLOW A0 A1 A2 A3 B0 B1 B2 B3 CIN CLK BS0 BS1 BS2 BS3 BC4_0 BQS0 BQS1 BQS2 BQS3 BQC4_0 CLA4_PIPE LAMBDA={LAMBDA}
XHIGH A4 A5 A6 A7 B4 B5 B6 B7 BC4_0 CLK BS4 BS5 BS6 BS7 BC4_1 BQS4 BQS5 BQS6 BQS7 BQC4_1 CLA4_PIPE LAMBDA={LAMBDA}
.ends ADD8_PIPE_BASE

* Complete registered SIMD adder. The carry gate sits between raw C4_0 and
* the upper CLA's CIN. C4_0 is also loaded/registered as a block output.
.subckt ADD8_PIPE_SIMD A0 A1 A2 A3 A4 A5 A6 A7 B0 B1 B2 B3 B4 B5 B6 B7 CIN SIMD_MODE CLK
+ SS0 SS1 SS2 SS3 SS4 SS5 SS6 SS7 SC4_0 SC4_1
+ SQS0 SQS1 SQS2 SQS3 SQS4 SQS5 SQS6 SQS7 SQC4_0 SQC4_1 CIN_HI params: LAMBDA=0.09u
XLOW A0 A1 A2 A3 B0 B1 B2 B3 CIN CLK SS0 SS1 SS2 SS3 SC4_0 SQS0 SQS1 SQS2 SQS3 SQC4_0 CLA4_PIPE LAMBDA={LAMBDA}
XCG SC4_0 SIMD_MODE CIN_HI SIMD_CARRY_GATE LAMBDA={LAMBDA}
XHIGH A4 A5 A6 A7 B4 B5 B6 B7 CIN_HI CLK SS4 SS5 SS6 SS7 SC4_1 SQS4 SQS5 SQS6 SQS7 SQC4_1 CLA4_PIPE LAMBDA={LAMBDA}
.ends ADD8_PIPE_SIMD
