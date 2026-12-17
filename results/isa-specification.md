# SPECTRA-16 Instruction Set Specification

This document describes the instruction encodings implemented in the current SPECTRA-16 RTL.

All instructions are 16 bits wide. The opcode is `instruction[15:12]`.

## Registers

- R0 through R7 are eight 16-bit general-purpose registers.
- R0 is writable. It is not a hardwired zero register.
- JAL writes the return address, `PC + 1`, to R6.
- The RTL does not enforce a special role for R7.

## Instruction formats

### R-type

`[15:12] opcode | [11:9] rd | [8:6] rs1 | [5:3] rs2 | [2:0] function`

### Immediate and memory instructions

`[15:12] opcode | [11:9] rd or store source | [8:6] rs1 or base | [5:0] immediate`

ADDI, LD, and ST sign-extend the six-bit immediate. ANDI, ORI, and XORI zero-extend it.

### Conditional branches

`[15:12] opcode | [11:9] rs1 | [8:6] rs2 | [5:0] offset`

The six-bit offset is sign-extended. The target is calculated relative to `PC + 1`.

### Jump and jump-and-link

`[15:12] opcode | [11:0] target`

The 12-bit target is zero-extended to the 16-bit PC. JAL also writes `PC + 1` to R6.

### LUI

`[15:12] opcode | [11:9] rd | [8:0] immediate`

LUI writes `{instruction[8:0], 7'b0}` to the destination register.

### DOT8

`[15:12] opcode=1100 | [11:9] rd | [8:6] rs1 | [5:3] rs2 | [2:0] unused`

The low three bits are not used as an ALU function for DOT8.

## Opcode table

| Opcode | Mnemonic | Operation |
|---|---|---|
| `0x0` | R-type | Register-register ALU operation |
| `0x1` | ADDI | `rd = rs1 + sign_extend(imm6)` |
| `0x2` | ANDI | `rd = rs1 & zero_extend(imm6)` |
| `0x3` | ORI | `rd = rs1 | zero_extend(imm6)` |
| `0x4` | XORI | `rd = rs1 ^ zero_extend(imm6)` |
| `0x5` | LD | Load from `MEM[rs1 + sign_extend(imm6)]` |
| `0x6` | ST | Store the register in `[11:9]` to `MEM[rs1 + sign_extend(imm6)]` |
| `0x7` | BEQ | Branch if `rs1 == rs2` |
| `0x8` | BNE | Branch if `rs1 != rs2` |
| `0x9` | J | Jump to the zero-extended 12-bit target |
| `0xA` | LUI | Write `{imm9, 7'b0}` to `rd` |
| `0xB` | JAL | Write `PC + 1` to R6 and jump to the target |
| `0xC` | DOT8 | Two-lane signed INT8 dot product |
| `0xF` | NOP / HALT | `16'hF000` is NOP; `16'hF001` is HALT |

## R-type functions

| Function | Operation |
|---|---|
| `000` | ADD |
| `001` | SUB |
| `010` | AND |
| `011` | OR |
| `100` | XOR |
| `101` | Signed set-less-than |
| `110` | Logical shift left |
| `111` | Logical shift right |

The shift amount is taken from the low four bits of the second operand.

## DOT8 operation

For 16-bit source operands A and B:

`result = signed(A[7:0]) * signed(B[7:0]) + signed(A[15:8]) * signed(B[15:8])`

The result is written to `rd`. The output is 16 bits, so the final sum is truncated to 16 bits. There is no architectural accumulator and no accumulation between separate DOT8 instructions.

## Memory and PC behaviour

- The PC register is 16 bits wide and advances by one for a sequential instruction.
- Instruction memory contains 256 16-bit words and is addressed using `PC[7:0]`.
- Data memory contains 256 16-bit words and is addressed using the low eight bits of the effective address.
- Addresses are word-indexed in this RTL. There is no byte-addressed memory interface.
- The RTL does not implement the sticky fault mechanism or out-of-range access trap described in an earlier ISA draft.

## Arithmetic behaviour

- Register and ALU results are 16 bits wide.
- Signed comparisons use two's-complement interpretation.
- ADD, SUB, and DOT8 results retain the low 16 bits.
- Logical shifts fill with zeros.
