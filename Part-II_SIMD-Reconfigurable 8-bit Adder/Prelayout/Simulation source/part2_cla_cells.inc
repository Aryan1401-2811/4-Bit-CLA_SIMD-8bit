* ---------------- Gate library ----------------

.subckt INV A Y params: LAMBDA=0.09u width_N=0.9u width_P=1.8u
MP1 Y A vdd_inv vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MN1 Y A gnd gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
.ends INV

.subckt NAND2 A B Y params: LAMBDA=0.09u width_N=1.8u width_P=1.8u
MP1 Y A vdd_inv vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MP2 Y B vdd_inv vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MN1 Y A nmid gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
MN2 nmid B gnd gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
.ends NAND2

.subckt NOR2 A B Y params: LAMBDA=0.09u width_N=0.9u width_P=3.6u
MP1 nmid A vdd_inv vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MP2 Y B nmid vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MN1 Y A gnd gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
MN2 Y B gnd gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
.ends NOR2

.subckt AND2 A B Y params: LAMBDA=0.09u width_N_inv=0.9u width_P_inv=1.8u width_N_nand=1.8u width_P_nand=1.8u
XN1 A B N NAND2 LAMBDA={LAMBDA} width_N={width_N_nand} width_P={width_P_nand}
XI1 N Y INV LAMBDA={LAMBDA} width_N={width_N_inv} width_P={width_P_inv}
.ends AND2

.subckt OR2 A B Y params: LAMBDA=0.09u width_N_inv=0.9u width_P_inv=1.8u width_N_nor=0.9u width_P_nor=3.6u
XN1 A B N NOR2 LAMBDA={LAMBDA} width_N={width_N_nor} width_P={width_P_nor}
XI1 N Y INV LAMBDA={LAMBDA} width_N={width_N_inv} width_P={width_P_inv}
.ends OR2

.subckt XOR2 A B Y params: LAMBDA=0.09u width_N=1.8u width_P=3.6u width_N_inv=0.9u width_P_inv=1.8u
XIA A Abar INV LAMBDA={LAMBDA} width_N={width_N_inv} width_P={width_P_inv}
XIB B Bbar INV LAMBDA={LAMBDA} width_N={width_N_inv} width_P={width_P_inv}
MP1 n1 A vdd_inv vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MP2 Y Bbar n1 vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MP3 n2 Abar vdd_inv vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MP4 Y B n2 vdd_inv CMOSP W={width_P} L={2*LAMBDA}
+ AS={5*width_P*LAMBDA} PS={10*LAMBDA+2*width_P}
+ AD={5*width_P*LAMBDA} PD={10*LAMBDA+2*width_P}
MN1 Y A nmid1 gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
MN2 nmid1 B gnd gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
MN3 Y Abar nmid2 gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
MN4 nmid2 Bbar gnd gnd CMOSN W={width_N} L={2*LAMBDA}
+ AS={5*width_N*LAMBDA} PS={10*LAMBDA+2*width_N}
+ AD={5*width_N*LAMBDA} PD={10*LAMBDA+2*width_N}
.ends XOR2

* ---------------- Adder blocks ----------------

.subckt PG4 A0 A1 A2 A3 B0 B1 B2 B3 P0 P1 P2 P3 G1 G2 G3 PC1 PC2 PC3 PCN0 PCN2 GN0 GN2
+ params: LAMBDA=0.09u width_N_inv=0.9u width_P_inv=1.8u width_N_xor=1.8u width_P_xor=3.6u
* P0..P3 are XOR propagate signals used only by the SUM network.
XP0 A0 B0 P0 XOR2 LAMBDA={LAMBDA} width_N={width_N_xor} width_P={width_P_xor} width_N_inv={width_N_inv} width_P_inv={width_P_inv}
XP1 A1 B1 P1 XOR2 LAMBDA={LAMBDA} width_N={width_N_xor} width_P={width_P_xor} width_N_inv={width_N_inv} width_P_inv={width_P_inv}
XP2 A2 B2 P2 XOR2 LAMBDA={LAMBDA} width_N={width_N_xor} width_P={width_P_xor} width_N_inv={width_N_inv} width_P_inv={width_P_inv}
XP3 A3 B3 P3 XOR2 LAMBDA={LAMBDA} width_N={width_N_xor} width_P={width_P_xor} width_N_inv={width_N_inv} width_P_inv={width_P_inv}
* Carry uses OR-propagate Pc=A OR B. This is valid with G=A AND B:
* Cnext = G OR (Pc AND Cprev), since G=1 already forces carry=1.
XG1 A1 B1 G1 AND2_FAST LAMBDA={LAMBDA}
XG2 A2 B2 G2 AND2_FAST LAMBDA={LAMBDA}
XG3 A3 B3 G3 AND2_FAST LAMBDA={LAMBDA}
XPC1 A1 B1 PC1 OR2_FAST LAMBDA={LAMBDA}
XPC2 A2 B2 PC2 OR2_FAST LAMBDA={LAMBDA}
XPC3 A3 B3 PC3 OR2_FAST LAMBDA={LAMBDA}
* Complemented bit-0 and bit-2 terms feed OAI21 carry stages directly.
XPCN0 A0 B0 PCN0 NOR2_FAST LAMBDA={LAMBDA}
XPCN2 A2 B2 PCN2 NOR2_FAST LAMBDA={LAMBDA}
XGN0 A0 B0 GN0 NAND2_FAST LAMBDA={LAMBDA}
XGN2 A2 B2 GN2 NAND2_FAST LAMBDA={LAMBDA}
.ends PG4

* AOI21 implements Z = NOT((A AND B) OR C); AO21 adds an inverter.
* The series devices are upsized to compensate for the two-device stack.
* Diffusion area/perimeter terms follow the same convention as the original gate library.
.subckt AOI21 A B C Z params: LAMBDA=0.09u WN_STACK=1.8u WN_SINGLE=0.9u WP_STACK=3.6u
MN1 nstack A gnd gnd CMOSN W={WN_STACK} L={2*LAMBDA}
+ AS={5*WN_STACK*LAMBDA} PS={10*LAMBDA+2*WN_STACK}
+ AD={5*WN_STACK*LAMBDA} PD={10*LAMBDA+2*WN_STACK}
MN2 Z B nstack gnd CMOSN W={WN_STACK} L={2*LAMBDA}
+ AS={5*WN_STACK*LAMBDA} PS={10*LAMBDA+2*WN_STACK}
+ AD={5*WN_STACK*LAMBDA} PD={10*LAMBDA+2*WN_STACK}
MN3 Z C gnd gnd CMOSN W={WN_SINGLE} L={2*LAMBDA}
+ AS={5*WN_SINGLE*LAMBDA} PS={10*LAMBDA+2*WN_SINGLE}
+ AD={5*WN_SINGLE*LAMBDA} PD={10*LAMBDA+2*WN_SINGLE}
MP1 npu A vdd_inv vdd_inv CMOSP W={WP_STACK} L={2*LAMBDA}
+ AS={5*WP_STACK*LAMBDA} PS={10*LAMBDA+2*WP_STACK}
+ AD={5*WP_STACK*LAMBDA} PD={10*LAMBDA+2*WP_STACK}
MP2 npu B vdd_inv vdd_inv CMOSP W={WP_STACK} L={2*LAMBDA}
+ AS={5*WP_STACK*LAMBDA} PS={10*LAMBDA+2*WP_STACK}
+ AD={5*WP_STACK*LAMBDA} PD={10*LAMBDA+2*WP_STACK}
MP3 Z C npu vdd_inv CMOSP W={WP_STACK} L={2*LAMBDA}
+ AS={5*WP_STACK*LAMBDA} PS={10*LAMBDA+2*WP_STACK}
+ AD={5*WP_STACK*LAMBDA} PD={10*LAMBDA+2*WP_STACK}
.ends AOI21


* OAI21 implements Z = NOT((A OR B) AND C).
* Its pull-down is C in series with (A parallel B); pull-up is the dual.
* Wider series PMOS devices compensate the two-device pull-up stack.
.subckt OAI21_FAST A B C Z params: LAMBDA=0.09u WN_PAR=2.7u WN_SER=2.7u WP_SER=7.2u WP_SINGLE=3.6u
MN1 Z A nmid gnd CMOSN W={WN_PAR} L={2*LAMBDA}
+ AS={5*WN_PAR*LAMBDA} PS={10*LAMBDA+2*WN_PAR}
+ AD={5*WN_PAR*LAMBDA} PD={10*LAMBDA+2*WN_PAR}
MN2 Z B nmid gnd CMOSN W={WN_PAR} L={2*LAMBDA}
+ AS={5*WN_PAR*LAMBDA} PS={10*LAMBDA+2*WN_PAR}
+ AD={5*WN_PAR*LAMBDA} PD={10*LAMBDA+2*WN_PAR}
MN3 nmid C gnd gnd CMOSN W={WN_SER} L={2*LAMBDA}
+ AS={5*WN_SER*LAMBDA} PS={10*LAMBDA+2*WN_SER}
+ AD={5*WN_SER*LAMBDA} PD={10*LAMBDA+2*WN_SER}
MP1 Z C vdd_inv vdd_inv CMOSP W={WP_SINGLE} L={2*LAMBDA}
+ AS={5*WP_SINGLE*LAMBDA} PS={10*LAMBDA+2*WP_SINGLE}
+ AD={5*WP_SINGLE*LAMBDA} PD={10*LAMBDA+2*WP_SINGLE}
MP2 npu A vdd_inv vdd_inv CMOSP W={WP_SER} L={2*LAMBDA}
+ AS={5*WP_SER*LAMBDA} PS={10*LAMBDA+2*WP_SER}
+ AD={5*WP_SER*LAMBDA} PD={10*LAMBDA+2*WP_SER}
MP3 Z B npu vdd_inv CMOSP W={WP_SER} L={2*LAMBDA}
+ AS={5*WP_SER*LAMBDA} PS={10*LAMBDA+2*WP_SER}
+ AD={5*WP_SER*LAMBDA} PD={10*LAMBDA+2*WP_SER}
.ends OAI21_FAST

.subckt NAND2_FAST A B Y params: LAMBDA=0.09u
XN A B Y NAND2 LAMBDA={LAMBDA} width_N=2.7u width_P=2.7u
.ends NAND2_FAST

.subckt NOR2_FAST A B Y params: LAMBDA=0.09u
XN A B Y NOR2 LAMBDA={LAMBDA} width_N=1.35u width_P=5.4u
.ends NOR2_FAST



* Stronger 2-input AND and OR cells used only on the carry network.
.subckt AND2_FAST A B Y params: LAMBDA=0.09u
XN1 A B N NAND2 LAMBDA={LAMBDA} width_N=2.7u width_P=2.7u
XI1 N Y INV LAMBDA={LAMBDA} width_N=1.8u width_P=3.6u
.ends AND2_FAST

.subckt OR2_FAST A B Y params: LAMBDA=0.09u
XN1 A B N NOR2 LAMBDA={LAMBDA} width_N=1.35u width_P=5.4u
XI1 N Y INV LAMBDA={LAMBDA} width_N=1.8u width_P=3.6u
.ends OR2_FAST

.subckt CLG PC1 PC2 PC3 PCN0 PCN2 GN0 GN2 G1 G2 G3 C0 C1 C2B C2 C3 C4 C0B PC23B G23B params: LAMBDA=0.09u
* C1 = G0 + Pc0*C0, implemented as OAI21 with complemented G0/Pc0/C0.
XC0B C0 C0B INV LAMBDA={LAMBDA} width_N=1.8u width_P=3.6u
XC1 PCN0 C0B GN0 C1 OAI21_FAST LAMBDA={LAMBDA}
* C2B = NOT(G1 + Pc1*C1); keep complemented carry for the next stages.
XC2B PC1 C1 G1 C2B AOI21 LAMBDA={LAMBDA} WN_STACK=2.7u WN_SINGLE=1.35u WP_STACK=5.4u
XC2 C2B C2 INV LAMBDA={LAMBDA}
* C3 = G2 + Pc2*C2, using complemented signals in OAI21.
XC3 PCN2 C2B GN2 C3 OAI21_FAST LAMBDA={LAMBDA}
* Two-bit upper block: G23 = G3 + Pc3*G2; P23 = Pc3*Pc2.
* C4 = G23 + P23*C2, implemented as OAI21 using G23B/P23B/C2B.
XPC23B PC2 PC3 PC23B NAND2_FAST LAMBDA={LAMBDA}
XG23B PC3 G2 G3 G23B AOI21 LAMBDA={LAMBDA} WN_STACK=2.7u WN_SINGLE=1.35u WP_STACK=5.4u
XC4 PC23B C2B G23B C4 OAI21_FAST LAMBDA={LAMBDA}
.ends CLG

.subckt SUM4 P0 P1 P2 P3 C0 C1 C2 C3 S0 S1 S2 S3
+ params: LAMBDA=0.09u width_N_xor=1.8u width_P_xor=3.6u width_N_inv=0.9u width_P_inv=1.8u
XS0 P0 C0 S0 XOR2 LAMBDA={LAMBDA} width_N={width_N_xor} width_P={width_P_xor} width_N_inv={width_N_inv} width_P_inv={width_P_inv}
XS1 P1 C1 S1 XOR2 LAMBDA={LAMBDA} width_N={width_N_xor} width_P={width_P_xor} width_N_inv={width_N_inv} width_P_inv={width_P_inv}
XS2 P2 C2 S2 XOR2 LAMBDA={LAMBDA} width_N={width_N_xor} width_P={width_P_xor} width_N_inv={width_N_inv} width_P_inv={width_P_inv}
XS3 P3 C3 S3 XOR2 LAMBDA={LAMBDA} width_N={width_N_xor} width_P={width_P_xor} width_N_inv={width_N_inv} width_P_inv={width_P_inv}
.ends SUM4
