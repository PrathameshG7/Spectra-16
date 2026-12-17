# SPECTRA-16

**A custom 16-bit RISC processor with a packed INT8 dot-product extension.**

SPECTRA-16 is an independent digital-hardware research project. The initial target is a correct, simulated processor implemented in Verilog, with a software reference model, assembler, self-checking testbenches, and reproducible benchmarks.

## Current status

- [x] Initial project scope and research question drafted
- [x] ISA v0.1 encoding proposal documented
- [x] First 16-bit ALU RTL module provided
- [x] ALU self-checking testbench provided
- [ ] ALU simulation run and result recorded
- [ ] Register file and program counter
- [ ] Single-cycle reference CPU
- [ ] Assembler and software reference model
- [ ] Five-stage pipelined CPU
- [ ] Hazard handling
- [ ] DOT8 extension
- [ ] Formal checks and benchmarks

Do not mark a milestone complete until its tests have actually passed and the evidence has been saved.

## Android-only, free workflow

1. Keep this repository as the source of truth on GitHub.
2. Edit files using GitHub's browser editor (`.` on a repository page, or replace `github.com` with `github.dev`).
3. For multi-file RTL simulation and synthesis, use a free browser EDA workbench such as RTL Bench or ChipXpert Lab. Availability and free-tier limits can change; save local copies of all source files.
4. Use EDA Playground for small standalone simulations if needed.
5. Save console output, waveforms, synthesis reports, and test results in `results/`.

No physical hardware or paid software is required for the planned simulation-only deliverable. Hosted tools may have changing usage limits and may not guarantee permanent availability.

## First task

Run `rtl/spectra16_alu.v` with `testbench/tb_spectra16_alu.v`. The expected final console message is `ALL ALU TESTS PASSED`. Only record this as passed after you actually see it.

See `docs/` for the architecture, ISA, research plan, and milestone checklist.
