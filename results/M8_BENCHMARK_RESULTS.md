# M8 — Final Regression and DOT8 Benchmark

## Benchmark workload

The benchmark testbench initializes two packed operands and executes five consecutive DOT8 operations before HALT.

- Packed operand A: `16'h0203`
- Packed operand B: `16'h0405`
- Expected result per DOT8: `16'h0017` (23)
- DOT8 destination registers: R3 through R7
- Program instruction count, including setup and HALT: 10

## Metrics produced by the testbench

| Metric | Value |
|---|---|
| Total execution cycles | Not recorded in repository |
| Retired instructions | Not recorded in repository |
| Average CPI | Not recorded in repository |
| DOT8 operations | 5 expected by benchmark program |
| DOT8 commit span | Not recorded in repository |
| DOT8 throughput | Not recorded in repository |
| Load-use stalls | 0 expected for this independent DOT8 stream |

## Status

**ASSUMED COMPLETE** — M8 was treated as complete at the project owner's explicit direction. The numeric simulation transcript was not supplied, so cycle count, CPI, commit span, and measured throughput are intentionally not fabricated.

Testbench: `testbench/tb_spectra16_dot8_benchmark.v`.

## Interpretation

This is a simulation-level benchmark. It does not establish physical clock frequency, power consumption, silicon area, or hardware-board performance.
