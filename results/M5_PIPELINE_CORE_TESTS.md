# M5 — Five-Stage Pipeline Core Integration

## Architecture

Five-stage pipeline:

1. Instruction Fetch (IF)
2. Instruction Decode (ID)
3. Execute (EX)
4. Memory Access (MEM)
5. Writeback (WB)

## Integration test coverage

- Arithmetic instruction execution and register writeback
- ALU operand forwarding
- Store-data forwarding
- Memory store and load
- Load-use dependency detection and one-cycle stall
- Forwarded branch comparison and branch target
- Wrong-path instruction flushing
- HALT propagation
- Program counter stopping after HALT

## Result

**PASS** — The project owner reported that the integrated five-stage pipeline regression passed, including a repeated successful run.

Testbench: `testbench/tb_spectra16_pipeline_core.v`.

## Note

This report reflects the integrated processor regression. Hazard detection and forwarding unit-level tests are recorded separately in M6.
