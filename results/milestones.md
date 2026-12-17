# SPECTRA-16 Milestones and Exit Criteria

Work in order. Do not advance on a milestone until its exit criteria pass.

| ID | Milestone | Exit criteria |
|---|---|---|
| M0 | Freeze architecture and ISA v1.0 | Formats, encodings, reset, faults and memory semantics documented; no overlapping fields |
| M1 | ALU | All operations pass directed boundary and random tests |
| M2 | Sequential primitives | PC, register file, accumulator and memories pass independent tests |
| M3 | Reference CPU | Programs using all base ISA operations produce expected architectural state |
| M4 | Assembler and software model | Assembly encodings match RTL decoder; reference model passes instruction tests |
| M5 | Pipeline | Five stages execute the same programs as reference CPU |
| M6 | Hazards | Forwarding, load-use stalls, branch flushes and DOT8 dependencies pass targeted tests |
| M7 | DOT8 | Signed corner cases and accumulator wrap tests pass; reference and RTL agree |
| M8 | Verification | Random differential tests and selected formal properties pass |
| M9 | Synthesis | Yosys reports reproducible cell statistics; warnings reviewed |
| M10 | Benchmarks | Comparable baseline and DOT8 runs with saved logs and scripts |
| M11 | Research release | README, ISA, architecture, source, tests, data and report published |

## Suggested fast path

Build a correct single-cycle CPU first, then add the pipeline. Keep the first memory small (256 words). Defer caches, interrupts, privilege modes, peripherals and fabrication. A smaller fully tested processor is more valuable than a large incomplete one.
