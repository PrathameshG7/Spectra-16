# M3: Program Counter and Memory Verification

For this milestone I checked the program counter, instruction memory, and data memory as separate blocks.

## Modules

- `spectra16_pc`
- `spectra16_instruction_memory`
- `spectra16_data_memory`

## Tests I ran

- Program-counter reset
- Sequential program-counter increment
- Redirecting the program counter to a supplied address
- Reading an instruction from instruction memory
- Writing to and reading from data memory
- Keeping values at separate data-memory addresses independent
- Confirming that a disabled write does not change memory

## Addressing

The PC register is 16 bits wide. Instruction memory is 256 words deep and is addressed using `pc[7:0]`. Data memory is also 256 words deep and receives the low eight bits of the effective address. Both memories store 16-bit words.

## Result

**PASS**

The PC and memory tests were recorded as passing during development.

Testbench: `testbench/tb_spectra16_m3.v`
