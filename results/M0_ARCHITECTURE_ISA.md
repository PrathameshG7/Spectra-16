# M0 — Architecture and ISA Definition

## Architecture summary

- Data width: 16 bits
- Instruction width: 16 bits
- General-purpose register file: 8 registers × 16 bits
- Instruction memory: 256 × 16 bits
- Data memory: 256 × 16 bits
- Main pipelined processor: `spectra16_pipeline_core`
- Pipeline stages: Instruction Fetch (IF), Instruction Decode (ID), Execute (EX), Memory (MEM), Writeback (WB)

## Instruction encoding overview

The opcode is the upper four bits, `instruction[15:12]`.

| Opcode | Instruction | Purpose |
|---|---|---|
| `0x0` | R-type | Register-register ALU operation; function in bits `[2:0]` |
| `0x1` | ADDI | Add signed 6-bit immediate |
| `0x2` | ANDI | AND with zero-extended 6-bit immediate |
| `0x3` | ORI | OR with zero-extended 6-bit immediate |
| `0x4` | XORI | XOR with zero-extended 6-bit immediate |
| `0x5` | LD | Load from data memory |
| `0x6` | ST | Store to data memory |
| `0x7` | BEQ | Branch if equal |
| `0x8` | BNE | Branch if not equal |
| `0x9` | J | Unconditional jump |
| `0xA` | LUI | Load upper immediate |
| `0xB` | JAL | Jump and link; return address saved in R6 |
| `0xC` | DOT8 | Two-lane signed INT8 dot product |
| `0xF` | NOP/HALT | `16'hF000` is NOP; `16'hF001` is HALT |

## ALU function field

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

## Scope

This milestone records the architecture and instruction encodings implemented in the RTL. It is a design specification, not a claim of physical fabrication or hardware-board validation.
