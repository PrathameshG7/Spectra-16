# M4: Single-Cycle Reference CPU

After checking the individual blocks, I connected them into a single-cycle reference CPU. This gave me a working processor to compare against while developing the pipelined version.

## Top-level module

`spectra16_core`

## Program used in the integration test

The test program performs the following operations:

1. Loads values into R1 and R2.
2. Adds the two values and writes the result to R3.
3. Stores the result in data memory.
4. Loads the stored value into R4.
5. Uses BEQ to skip an instruction.
6. Executes the instruction at the branch target.
7. Reaches HALT.

## What I checked

- Register writes from arithmetic instructions
- ADD result
- Store and load behaviour
- BEQ branch decision and skipped instruction
- HALT state
- Program counter stopping at the expected address

This test program exercises BEQ. It does not by itself demonstrate that every instruction in the ISA, such as BNE, J, or JAL, was tested in the reference-core regression.

## Result

**PASS**

The single-cycle CPU integration test was recorded as passing during development.

Testbench: `testbench/tb_spectra16_core.v`
Simulation environment: ChipXpert Lab.
