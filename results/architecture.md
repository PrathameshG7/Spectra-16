# SPECTRA-16 Architecture

## Overview

SPECTRA-16 is a custom 16-bit RISC processor I designed in Verilog. The repository contains a single-cycle reference core and a five-stage pipelined core. The pipelined implementation is the main processor used for the hazard, forwarding, and DOT8 integration tests.

## Main parameters

| Property | Implemented value |
|---|---|
| Datapath width | 16 bits |
| Instruction width | 16 bits |
| Program counter register | 16 bits |
| Register file | 8 x 16 bits |
| Instruction memory | 256 x 16-bit words |
| Data memory | 256 x 16-bit words |
| Pipeline stages | IF, ID, EX, MEM, WB |
| Pipeline register widths | 33, 104, 91, and 22 bits |
| Reset | Synchronous, active high |

## Processor organization

The pipelined core connects these stages:

1. **Fetch:** Reads the instruction at the low eight bits of the 16-bit PC and advances or redirects the PC.
2. **Decode:** Decodes the instruction, reads the register file, creates the immediate, and forms the ID/EX control and data bundle.
3. **Execute:** Performs ALU operations, DOT8 arithmetic, branch comparisons, jump decisions, and forwarding selection.
4. **Memory:** Performs data-memory reads and writes and forms the MEM/WB bundle.
5. **Writeback:** Writes results to the register file and records the halted state.

The processor has separate instruction and data memories. Both hold 256 16-bit words. The instruction memory is addressed by `pc[7:0]`; the data memory receives the low eight bits of the effective address.

## Register file

There are eight general-purpose 16-bit registers. R0 is writable. JAL writes `PC + 1` to R6. The design does not implement a dedicated hardwired-zero register.

## Pipeline control

The hazard unit detects a load-use dependency and can stall fetch while inserting a bubble into ID/EX. The forwarding unit selects a matching value from EX/MEM or MEM/WB. EX/MEM forwarding is not selected for a load because the loaded data is not available from that stage. The execute stage also uses forwarded operands for branch comparisons and store data.

Branch redirection and HALT control are connected to the pipeline. The integration testbench checks branch forwarding, wrong-path flushing, load-use stalling, and stopping after HALT.

## DOT8 extension

DOT8 is opcode `0xC`. It treats each source register as two signed INT8 lanes, multiplies corresponding lanes, adds the products, and writes the low 16 bits of the result to the destination register. Each DOT8 instruction produces its own result. There is no separate DOT8 accumulator in this implementation.

## Addressing details

The PC register is 16 bits wide, but the instruction memory uses only `pc[7:0]`. Data-memory addresses are also reduced to their low eight bits at the memory interface. The RTL does not implement the fault and out-of-range handling described in some earlier design drafts.

## Verification boundary

I verified the design through Verilog simulation in ChipXpert Lab. The repository does not contain an FPGA implementation, a physical prototype, or fabricated silicon measurements. For that reason I do not report physical clock frequency, chip area, power, or board-level performance.
