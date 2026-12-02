# VLSI Design – Project

**Name:** Aryan Jhawar  
**Roll Number:** 2025102082

## Project Overview

This project implements and verifies:

1. **Part I:** Registered 4-bit Carry Look-Ahead Adder (CLA), including transistor-level design, MAGIC layout, parasitic extraction and NGSPICE simulation.
2. **Part II:** SIMD-reconfigurable 8-bit CLA using two 4-bit CLA blocks and a CMOS carry-gating circuit.
3. **Part III:** Behavioural Verilog implementation, simulation and FPGA hardware verification of both adders.

## Technology and Tools

- **Technology:** TSMC 180 nm CMOS
- **Supply voltage:** 1.8 V
- **Lambda:** 0.09 µm
- **Channel length:** 0.18 µm
- **Layout and extraction:** MAGIC
- **Circuit simulation:** NGSPICE
- **RTL simulation:** Icarus Verilog 13.0
- **Waveform analysis:** GTKWave 3.4.0
- **FPGA implementation:** AMD Vivado, Real Digital Boolean board (Spartan-7, xc7s50csga324-1)

## Part I – Registered 4-bit CLA

| Performance metric | Pre-layout | Post-layout |
|---|---:|---:|
| Functional test vectors passed | 15/15 | 15/15 |
| Maximum propagation delay | 523.670 ps | 614.702 ps |
| Worst-case setup time | 75 ps | 70 ps |
| Worst signed hold time | −28 ps | −40 ps |
| Conservative maximum frequency | 1.67037 GHz | 1.46049 GHz |
| Average power at conservative fmax | 4.01236 mW | 4.14864 mW |
| Power-delay product (PDP) | 2.10115 pJ | 2.55018 pJ |

**Additional signed-hold frequency results:**
- Pre-layout: 1.75233 GHz
- Post-layout: 1.55110 GHz

The exhaustive timing analysis covered all 256 operand combinations and produced 992 valid delay measurements.

## Part II – SIMD-Reconfigurable 8-bit CLA

- **Mode 0:** Both 4-bit blocks operate together as one 8-bit adder.
- **Mode 1:** Both blocks operate independently as two 4-bit adders.

### Pre-layout propagation delay

| Configuration | Worst-case delay |
|---|---:|
| Baseline 8-bit CLA | 948.590 ps |
| SIMD Mode 0 | 1044.800 ps |
| SIMD Mode 1 | 540.081 ps |

For the specified `Cin,0` rising-to-`S7` falling transition:
- Baseline delay: 846.870 ps
- SIMD Mode 0 delay: 931.668 ps
- Delay penalty: 84.7978 ps (10.0131%)

### Post-layout propagation delay

| Configuration | Worst-case delay |
|---|---:|
| Baseline 8-bit CLA | 1113.886 ps |
| SIMD Mode 0 | 1268.869 ps |
| SIMD Mode 1 | 591.326 ps |

For the specified `Cin,0` rising-to-`S7` falling transition:
- Baseline delay: 995.018 ps
- SIMD Mode 0 delay: 1129.305 ps
- Delay penalty: 134.287 ps (13.496%)

### Pre-layout power and EDP

| Timing case | Metric | Baseline | SIMD Mode 0 | SIMD Mode 1 |
|---|---|---:|---:|---:|
| Zero hold | Power (mW) | 5.39656 | 5.49902 | 3.76430 |
| Signed hold | Power (mW) | 5.51110 | 5.61128 | 3.83754 |
| Zero hold | EDP (10⁻²¹ J·s) | 4.85594 | 6.00277 | 1.09800 |
| Signed hold | EDP (10⁻²¹ J·s) | 4.95902 | 6.12531 | 1.11936 |

### Post-layout power and EDP

| Timing case | Metric | Baseline | SIMD Mode 0 | SIMD Mode 1 |
|---|---|---:|---:|---:|
| Zero hold | Power (mW) | 6.81648 | 6.99076 | 4.75385 |
| Signed hold | Power (mW) | 7.02569 | 7.07063 | 4.89857 |
| Zero hold | EDP (10⁻²¹ J·s) | 8.45749 | 11.2553 | 1.66226 |
| Signed hold | EDP (10⁻²¹ J·s) | 8.71706 | 11.3839 | 1.71287 |

### Post-layout maximum operating frequencies

| Configuration | Signed hold | Zero hold |
|---|---:|---:|
| Baseline Mode 0 | 874.213 MHz | 844.676 MHz |
| SIMD Mode 0 | 769.901 MHz | 746.899 MHz |
| SIMD Mode 1 | 1609.460 MHz | 1512.110 MHz |

**Post-layout power and EDP comparison:**
- Mode 0 power penalty: 0.639660% (signed hold), 2.55678% (zero hold).
- Mode 1 power saving: 30.2763% (signed hold), 30.2595% (zero hold).
- Mode 0 EDP penalty: 30.5935% (signed hold), 33.0812% (zero hold).
- Mode 1 EDP saving: 80.3504% (signed hold), 80.3457% (zero hold).

Both baseline and SIMD implementations passed all 10 post-layout functional test vectors.

## Part III – Verilog and FPGA Verification

**Behavioural Verilog simulation:**
- Registered 4-bit CLA: 15/15 test cases passed.
- SIMD-reconfigurable 8-bit CLA: 9/9 test cases passed.
- **Total: 24/24 test cases passed, with zero failures.**

**FPGA hardware verification:**
- Both designs synthesized and implemented on the AMD Spartan-7 FPGA.
- FPGA clock constraint: 10 ns (100 MHz).
- Five directed manual tests were performed for the 4-bit CLA.
- Six directed manual tests were performed for the SIMD adder across both operating modes.
- Pmod signal checks and oscilloscope measurements verified carry propagation, carry isolation and mode switching.

---

**Key result:** The project demonstrates the design, transistor-level implementation, layout, parasitic extraction, simulation and FPGA verification of a registered 4-bit CLA and a SIMD-reconfigurable 8-bit CLA.
