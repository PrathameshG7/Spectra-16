# M2 — Register File Verification

- Module: `spectra16_regfile`
- Organization: 8 registers × 16 bits
- Read ports: 2 asynchronous read ports
- Write port: 1 synchronous write port

## Test coverage

- Synchronous reset of all eight registers
- Independent simultaneous reads
- Register isolation
- Overwrite of an existing register
- Write to register zero (R0 is writable in this design)
- Storage of a value in R7
- Write-enable behavior

## Result

**PASS** — Register-file milestone was recorded as complete in the project verification history.

Testbench: `testbench/tb_spectra16_regfile.v`.
