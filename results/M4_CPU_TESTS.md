# M4 — Reference CPU Integration Verification

## Configuration

- Architecture: Custom 16-bit RISC
- Execution model: Single-cycle reference CPU
- RTL top: `spectra16_core`
- Simulator: ChipXpert Lab

## Verified behavior

- Arithmetic and logical instruction execution
- Register-file reads and writes
- Data-memory load and store
- Conditional BEQ and BNE behavior
- Branch and jump redirection
- Branch skipping in the reference program
- HALT recognition and stopped program counter

## Result

**PASS** — Reference CPU integration was recorded as passing in the project verification history.

## Scope note

This is the reference single-cycle CPU milestone. The later five-stage pipelined implementation is documented separately under M5.
