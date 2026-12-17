# M7 — DOT8 Arithmetic Unit and Pipeline Integration

## Instruction

Opcode: `0xC`

DOT8 interprets each 16-bit source register as two signed 8-bit lanes and computes:

`result = signed(A[7:0]) × signed(B[7:0]) + signed(A[15:8]) × signed(B[15:8])`

The architectural result is 16 bits; the sum is truncated to 16 bits.

## Unit test coverage

- Positive dot product: `16'h0203 · 16'h0405 = 16'h0017` (23)
- Mixed-sign lanes: `16'hFE03 · 16'h0405 = 16'h0007` (7)
- Negative lane combinations
- Signed boundary values
- Zero inputs
- 16-bit wraparound behavior

## Pipeline integration coverage

- DOT8 instruction decode and register writeback
- Operand forwarding into DOT8
- Positive and mixed-sign arithmetic results
- Store/load of packed input data
- DOT8 immediately after a load
- Load-use hazard stall for a DOT8 consumer

## Result

**PASS** — The project owner reported that all DOT8 unit tests passed and the DOT8 pipeline integration test passed.

Testbenches:
- `testbench/tb_spectra16_dot8_unit.v`
- `testbench/tb_spectra16_dot8_integration.v`
