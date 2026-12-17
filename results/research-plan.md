# SPECTRA-16 Research Plan — Draft

## Research question

For the same small quantised neural-network workloads, what are the changes in instruction count, cycle count, throughput, synthesized logic area and critical-path timing when a custom packed signed-INT8 DOT8 instruction is added to a 16-bit processor?

## Hypothesis

DOT8 will reduce dynamic instruction count and execution cycles for dot-product-heavy workloads. It will add hardware logic and may affect the critical path. The experiment must measure both benefits and costs; no improvement is assumed in advance.

## Baselines

1. Software baseline: use ordinary SPECTRA-16 instructions to perform two signed INT8 products and accumulation.
2. Accelerated version: use the DOT8 instruction for the same mathematical operation.
3. Optional pipeline comparison: non-pipelined reference CPU versus five-stage pipelined CPU.

## Workloads

- Small vector dot products
- Small matrix-vector multiplication
- Quantised dense-layer inference with fixed weights and inputs
- General integer programs that do not use DOT8

## Measurements

- Correctness against an independent software reference
- Dynamic instruction count
- Clock cycles per workload
- Operations per cycle
- Synthesized generic gate/cell count
- If a real open PDK flow is available: standard-cell area and static timing under documented constraints

Power is not claimed unless a defensible switching-activity and library-based power flow is run. Simulator runtime is not a hardware speed measurement.

## Controls for fair comparison

- Identical input tensors, weights and expected outputs
- Identical memory assumptions and compiler/assembler rules
- Same clock and reset conventions
- Multiple workload sizes
- Report both absolute measurements and relative change
- Include workloads where DOT8 is not useful
- Publish scripts, source, logs and tool versions

## Deliverables

1. RTL processor and testbenches
2. ISA document and assembler
3. Independent software reference simulator
4. Formal properties and verification report
5. Reproducible benchmark programs and results
6. Technical report describing method, limitations and findings

A research paper is written only after experiments produce defensible results. Do not claim novelty, silicon performance or measured power without evidence.
