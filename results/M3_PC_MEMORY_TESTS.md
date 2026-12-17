# M3 — Program Counter and Memory Verification

## Modules

- `spectra16_pc`
- `spectra16_instruction_memory`
- `spectra16_data_memory`

## Test coverage

- Program-counter reset
- Sequential program-counter increment
- Redirect to a supplied address
- Instruction-memory read
- Data-memory write and read
- Isolation between data-memory addresses
- Disabled data-memory write behavior

## Memory organization

- Instruction memory: 256 × 16 bits, addressed by the low eight bits of the PC
- Data memory: 256 × 16 bits, addressed by an 8-bit address

## Result

**PASS** — PC and memory milestone was recorded as complete in the project verification history.

Testbench: `testbench/tb_spectra16_m3.v`.
