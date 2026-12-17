# M7: DOT8 Arithmetic and Pipeline Integration

For M7 I added DOT8 as an instruction in the SPECTRA-16 instruction set and connected its arithmetic unit to the execute stage.

## Instruction

- Opcode: `0xC`
- Destination: `instruction[11:9]`
- First source: `instruction[8:6]`
- Second source: `instruction[5:3]`

Each source register contains two signed 8-bit values. DOT8 calculates:

`result = signed(A[7:0]) * signed(B[7:0]) + signed(A[15:8]) * signed(B[15:8])`

The result is written to the destination register and truncated to 16 bits. It is an individual dot-product result, not a cumulative accumulator operation.

## Unit tests

I checked positive values, mixed signs, negative lane combinations, signed boundary values, zero inputs, and 16-bit wraparound.

Examples include:

- `16'h0203` with `16'h0405` gives `16'h0017` (23).
- `16'hFE03` with `16'h0405` gives `16'h0007` (7).

## Pipeline integration

I also checked:

- DOT8 instruction decode and register writeback
- Correct positive and mixed-sign results
- Store and load of packed input data
- DOT8 immediately after a load
- The load-use stall when DOT8 needs a value that has just been loaded

The DOT8-after-load test checks for exactly one load-use stall.

## Result

**PASS**

I reported the DOT8 unit tests and the pipeline integration test passing.

Testbenches:
- `testbench/tb_spectra16_dot8_unit.v`
- `testbench/tb_spectra16_dot8_integration.v`
