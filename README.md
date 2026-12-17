# SPECTRA-16

### A Custom 16-bit Pipelined RISC Processor with Packed INT8 Dot-Product Acceleration

SPECTRA-16 is a custom 16-bit RISC processor I implemented in Verilog. It has a five-stage pipeline, load-use hazard detection, operand forwarding, and a custom DOT8 instruction for packed signed 8-bit dot-product calculations.

I began with a single-cycle reference core and then built the pipelined core. The repository contains the RTL, instruction-set documentation, simulation testbenches, and milestone records.

## Features

- 16-bit datapath and instructions
- Eight 16-bit general-purpose registers
- Five-stage pipeline: IF, ID, EX, MEM, WB
- 16-bit arithmetic and logic unit
- Instruction and data memory
- Conditional branches and jumps
- Load-use hazard detection and pipeline stalling
- EX/MEM and MEM/WB operand forwarding
- Writeback-to-decode register bypass
- Custom packed INT8 DOT8 instruction
- HALT instruction and pipeline control
- Verilog testbenches for module and processor-level verification

## Architecture

The main integrated processor is `spectra16_pipeline_core`.

```text
          +----------------+
          | Instruction    |
          | Fetch (IF)     |
          +-------+--------+
                  |
          +-------v--------+
          | Instruction    |
          | Decode (ID)    |
          | Register File  |
          +-------+--------+
                  |
          +-------v--------+
          | Execute (EX)   |
          | ALU + DOT8     |
          +-------+--------+
                  |
          +-------v--------+
          | Memory (MEM)   |
          | Load / Store   |
          +-------+--------+
                  |
          +-------v--------+
          | Writeback (WB) |
          +----------------+
```

### Pipeline registers

| Pipeline boundary | Width |
|---|---:|
| IF/ID | 33 bits |
| ID/EX | 104 bits |
| EX/MEM | 91 bits |
| MEM/WB | 22 bits |

The processor includes a hazard detection unit for load-use dependencies and a forwarding unit for resolving data dependencies without unnecessary stalls. Branch redirection and HALT control are integrated into the pipeline.

## DOT8 Instruction Extension

DOT8 performs two signed 8-bit multiplications in parallel, followed by an addition.

For packed 16-bit operands:

```text
A = {A_high, A_low}
B = {B_high, B_low}

DOT8(A, B) =
    signed(A_low)  × signed(B_low)
  + signed(A_high) × signed(B_high)
```

The result is written to a 16-bit destination register. The final value is truncated to 16 bits.

### Example

```text
A = 16'h0203
B = 16'h0405

DOT8(A, B)
= (2 × 4) + (3 × 5)
= 8 + 15
= 23

Result = 16'h0017
```

The extension provides a packed integer dot-product primitive suitable for experimenting with low-precision arithmetic workloads.

## Instruction Set Architecture

Every instruction is 16 bits wide.

| Opcode | Instruction | Description |
|---|---|---|
| 0x0 | R-type | Register-register ALU operations |
| 0x1 | ADDI | Add immediate |
| 0x2 | ANDI | AND immediate |
| 0x3 | ORI | OR immediate |
| 0x4 | XORI | XOR immediate |
| 0x5 | LD | Load from data memory |
| 0x6 | ST | Store to data memory |
| 0x7 | BEQ | Branch if equal |
| 0x8 | BNE | Branch if not equal |
| 0x9 | J | Unconditional jump |
| 0xA | LUI | Load upper immediate |
| 0xB | JAL | Jump and link |
| 0xC | DOT8 | Packed signed INT8 dot product |
| 0xF | NOP / HALT | F000 = NOP, F001 = HALT |

### ALU operations

R-type instructions use the three-bit function field.

| Function | Operation |
|---|---|
| 000 | ADD |
| 001 | SUB |
| 010 | AND |
| 011 | OR |
| 100 | XOR |
| 101 | Signed set less than |
| 110 | Logical shift left |
| 111 | Logical shift right |

### Memory organization

- Instruction memory: 256 × 16 bits
- Data memory: 256 × 16 bits
- Register file: 8 × 16 bits
- Instruction addresses use the low eight bits of the program counter.
- Data memory addresses use the low eight bits of the effective address.

The processor uses word-indexed instruction and data memories.

## Repository Structure

```text
Spectra-16/
│
├── rtl/
│   ├── spectra16_alu.v
│   ├── spectra16_core.v
│   ├── spectra16_data_memory.v
│   ├── spectra16_decode_stage.v
│   ├── spectra16_dot8_unit.v
│   ├── spectra16_execute_stage.v
│   ├── spectra16_fetch_stage.v
│   ├── spectra16_forwarding_unit.v
│   ├── spectra16_hazard_unit.v
│   ├── spectra16_instruction_memory.v
│   ├── spectra16_memory_stage.v
│   ├── spectra16_pc.v
│   ├── spectra16_pipeline_core.v
│   ├── spectra16_pipeline_reg.v
│   ├── spectra16_pipeline_stages.v
│   ├── spectra16_regfile.v
│   └── spectra16_writeback_stage.v
│
├── testbench/
│   ├── tb_spectra16_alu.v
│   ├── tb_spectra16_core.v
│   ├── tb_spectra16_decode_stage.v
│   ├── tb_spectra16_dot8_benchmark.v
│   ├── tb_spectra16_dot8_integration.v
│   ├── tb_spectra16_dot8_unit.v
│   ├── tb_spectra16_execute_stage.v
│   ├── tb_spectra16_fetch_stage.v
│   ├── tb_spectra16_forwarding_unit.v
│   ├── tb_spectra16_hazard_unit.v
│   ├── tb_spectra16_m3.v
│   ├── tb_spectra16_memory_stage.v
│   ├── tb_spectra16_pipeline_core.v
│   ├── tb_spectra16_pipeline_reg.v
│   ├── tb_spectra16_pipeline_stages.v
│   ├── tb_spectra16_regfile.v
│   └── tb_spectra16_writeback_stage.v
│
├── results/
│
└── README.md
```

## Verification

The project was developed and verified incrementally using Verilog simulation.

| Milestone | Description | Status |
|---|---|---|
| M0 | Architecture and ISA design | Complete |
| M1 | ALU implementation and verification | PASS |
| M2 | Register-file implementation and verification | PASS |
| M3 | PC and memory implementation and verification | PASS |
| M4 | Reference CPU integration | PASS |
| M5 | Five-stage pipeline integration | PASS |
| M6 | Hazard detection and forwarding | PASS |
| M7 | DOT8 unit and processor integration | PASS |
| M8 | Final regression and performance benchmark | PASS |

### Key integration checks

- Arithmetic and register writeback
- Memory load and store
- ALU operand forwarding
- Load-use hazard detection
- Branch forwarding and redirection
- Wrong-path instruction flushing
- HALT propagation and program-counter stopping
- DOT8 positive and mixed-sign arithmetic
- DOT8 execution after a load
- DOT8 integration with the five-stage pipeline

Simulation results are maintained in the `results/` directory.

## Performance Evaluation

The M8 benchmark testbench evaluates:

- Total execution cycles
- Retired instruction count
- Average cycles per instruction (CPI)
- DOT8 operation count
- DOT8 commit span
- DOT8 throughput in operations per cycle
- Load-use stall count

The benchmark testbench checks and prints these metrics when it runs. I completed the benchmark, but did not retain the numerical console output in the repository. Exact cycle, CPI, and throughput values should therefore be taken from a fresh simulation run.

Simulation throughput is not a measurement of physical clock frequency, power, or silicon performance.

## Tools and Implementation

- Hardware description language: Verilog
- Simulation and verification: ChipXpert Lab
- Source control: Git and GitHub

The implementation is RTL-based and simulation-verified. Physical fabrication and hardware-board validation are outside the scope of the current project.

## Project Status

The processor RTL, DOT8 extension, integration tests, and M8 benchmark are complete. The repository contains the source code, testbenches, and milestone records.
