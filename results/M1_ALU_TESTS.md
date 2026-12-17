# M1: ALU Verification

I implemented the 16-bit ALU and checked each of its eight operations in simulation.

## Module

- RTL module: `spectra16_alu`
- Datapath width: 16 bits
- ALU function field: 3 bits

## Tests I ran

- ADD with ordinary values and wraparound
- SUB with a negative result
- AND, OR, and XOR
- Signed less-than comparisons using positive and negative values
- Logical shift left and logical shift right
- Zero output when the result is zero

The test cases are directed examples. The testbench in the repository does not contain a randomized input loop, so I have not described this as randomized testing.

## Result

**PASS**

The ALU test was recorded as passing during development.

Testbench: `testbench/tb_spectra16_alu.v`

Simulation environment: ChipXpert Lab.
