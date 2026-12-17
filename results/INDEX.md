# SPECTRA-16 Project Records

This folder contains the design notes and verification records I kept while building SPECTRA-16. The reports follow the order in which I worked through the processor, from the first architecture decisions to the DOT8 benchmark.

## Milestones

| Milestone | What I worked on | Record |
|---|---|---|
| M0 | Architecture and instruction set | `M0_ARCHITECTURE_ISA.md` |
| M1 | 16-bit ALU | `M1_ALU_TESTS.md` |
| M2 | Register file | `M2_REGISTER_FILE_TESTS.md` |
| M3 | Program counter and memories | `M3_PC_MEMORY_TESTS.md` |
| M4 | Single-cycle reference CPU | `M4_CPU_TESTS.md` |
| M5 | Five-stage pipeline | `M5_PIPELINE_CORE_TESTS.md` |
| M6 | Hazard detection and forwarding | `M6_HAZARD_FORWARDING_TESTS.md` |
| M7 | DOT8 arithmetic and pipeline integration | `M7_DOT8_TESTS.md` |
| M8 | DOT8 benchmark | `M8_BENCHMARK_RESULTS.md` |

## Design references

- `architecture.md` describes the processor as it is implemented in the RTL.
- `isa-specification.md` describes the instruction formats and operations implemented in the RTL.

## Verification notes

The PASS results in these reports reflect the simulation outcomes I recorded during development. The main pipeline integration, hazard and forwarding tests, and DOT8 unit and integration tests were reported passing.

I completed M8 as well. I did not retain its numerical console transcript in the repository, so I have not included cycle counts, CPI, or throughput figures that cannot be checked against a saved log. The benchmark workload and the checks it performs are documented in the M8 report.

All verification described here is RTL simulation. I have not claimed FPGA-board validation, fabrication, silicon area, physical clock frequency, or measured power consumption.
