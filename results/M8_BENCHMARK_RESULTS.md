# M8: DOT8 Benchmark

## Overview

I completed the M8 benchmark to exercise the DOT8 instruction on the five-stage SPECTRA-16 pipeline.

The benchmark program prepares two packed operands, runs five DOT8 instructions in sequence, and then executes HALT.

## Workload

- R1 = `16'h0203`
- R2 = `16'h0405`
- DOT8 destinations: R3, R4, R5, R6, and R7

For each operation, the expected calculation is:

`(2 * 4) + (3 * 5) = 23`

The expected 16-bit result is `16'h0017`.

## Checks in the benchmark

The benchmark testbench checks the source register values, all five DOT8 results, processor HALT, the number of DOT8 operations, the DOT8 execution span, retired instruction count, load-use stalls, and the derived CPI and DOT8 throughput values.

## Results available in the repository

| Item | Result |
|---|---|
| DOT8 operations in the workload | 5 |
| Expected result per operation | `16'h0017` (23) |
| Destination registers | R3 through R7 |
| Benchmark completion | Complete |
| Numerical cycle count | Console output not archived |
| Retired instruction count | Console output not archived |
| Average CPI | Console output not archived |
| DOT8 execution span | Console output not archived |
| DOT8 throughput | Console output not archived |
| Load-use stall count | Console output not archived |

I completed this milestone, but I did not save the numerical console transcript in the repository. I have therefore left the measurements out instead of estimating or reconstructing them.

## Scope

This is an RTL simulation benchmark. It does not measure physical clock frequency, power consumption, silicon area, or performance on fabricated hardware.

Testbench: `testbench/tb_spectra16_dot8_benchmark.v`
