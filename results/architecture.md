# SPECTRA-16 Architecture — Draft v0.1

## Project goal

Design and verify a small custom 16-bit RISC processor and study the performance/area trade-off of a packed signed-INT8 dot-product instruction. The project is simulation-only: it does not claim fabricated-silicon measurements.

## Research question

For defined small quantised neural-network workloads, how does a custom packed-INT8 dot-product instruction change instruction count and cycle count, and what additional logic area and timing cost does it introduce?

## Initial architectural parameters

| Property | Initial choice |
|---|---|
| Data width | 16 bits |
| Instruction width | 16 bits, fixed length |
| General-purpose registers | 8 × 16-bit, all writable |
| Register aliases by convention | R6 = link register; R7 = stack pointer |
| Program counter | 8-bit word address |
| Instruction memory prototype | 256 × 16-bit words |
| Data address | 16-bit word address |
| Data memory prototype | 256 × 16-bit words; valid addresses 0–255 |
| Execution order | In-order |
| Reference implementation | Single-cycle / non-pipelined RTL CPU |
| Optimised implementation | Five-stage pipeline |
| Memory organisation | Harvard (separate instruction and data memories) |
| Reset | Synchronous, active-high |
| Arithmetic | 16-bit two's-complement; results wrap modulo 2^16 unless noted |
| Accelerator accumulator | 32-bit two's-complement, wraps modulo 2^32 |

The 8-bit PC and 256-word instruction memory are intentional prototype limits. They keep the first hardware model modest while the processor's data path and instructions are 16-bit. A later revision may expand program memory and PC width, but that is not part of v0.1.

## Main blocks

1. Program counter and instruction memory
2. Instruction decoder / control unit
3. Eight-register register file
4. 16-bit ALU
5. Signed 16×16 low-result multiplier
6. 32-bit DOT8 accumulator and packed dot-product unit
7. Data memory and address-range check
8. Branch/jump control
9. Pipeline registers: IF/ID, ID/EX, EX/MEM, MEM/WB
10. Hazard detection, forwarding and flush logic

## Development strategy

First make a small non-pipelined CPU that acts as the architectural reference. Then build the pipeline and compare committed architectural state after each instruction against the reference model. Add DOT8 only after normal integer instructions are stable.

## Out of scope for v0.1

- Physical fabrication or tapeout
- Operating system or cache hierarchy
- Virtual memory, interrupts and privilege modes
- Floating-point arithmetic
- DMA and external bus protocols
- Claims about real silicon power or speed
