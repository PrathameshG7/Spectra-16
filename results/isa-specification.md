# SPECTRA-16 ISA Specification — Draft v0.1

All instructions are exactly 16 bits. Bit 15 is the most significant bit. All memory addresses are **word addresses**, not byte addresses.

## Registers

- `R0`–`R7`: eight writable 16-bit general-purpose registers.
- `R6` is conventionally used as the link register by `JAL`.
- `R7` is conventionally used as the stack pointer.
- There is no hardwired zero register.
- `PC`: 8-bit instruction word address, covering prototype addresses 0–255.
- `ACC`: dedicated 32-bit accumulator used by DOT8.

## Instruction formats

### R-type — register ALU operations

`[15:12] opcode=0000 | [11:9] rd | [8:6] rs1 | [5:3] rs2 | [2:0] function`

### I-type — immediate and memory operations

`[15:12] opcode | [11:9] rd-or-store-source | [8:6] rs1-or-base | [5:0] imm6`

`imm6` is sign-extended for ADDI, LD, ST and address calculations. ANDI, ORI and XORI zero-extend it.

### B-type — conditional branch

`[15:12] opcode | [11:9] rs1 | [8:6] rs2 | [5:0] offset6`

`offset6` is a signed word offset relative to `PC + 1`.

### J-type — absolute jump

`[15:12] opcode | [11:4] target8 | [3:0] reserved=0000`

### LUI-type

`[15:12] opcode | [11:9] rd | [8:0] imm9`

`LUI` writes `{imm9, 7'b0}` to `rd`.

### X-type — extended arithmetic

`[15:12] opcode=1110 | [11:9] rd | [8:6] rs1 | [5:3] rs2 | [2:0] xfunction`

## Major opcodes

| Opcode | Mnemonic / format | Meaning |
|---|---|---|
| `0x0` | R-type | Register-register ALU operation |
| `0x1` | ADDI | `rd = rs1 + sext(imm6)` |
| `0x2` | ANDI | `rd = rs1 & zext(imm6)` |
| `0x3` | ORI | `rd = rs1 | zext(imm6)` |
| `0x4` | XORI | `rd = rs1 ^ zext(imm6)` |
| `0x5` | LD | `rd = MEM[rs1 + sext(imm6)]` |
| `0x6` | ST | `MEM[rs1 + sext(imm6)] = rd` (field `[11:9]` is the source register) |
| `0x7` | BEQ | Branch if `rs1 == rs2` |
| `0x8` | BNE | Branch if `rs1 != rs2` |
| `0x9` | J | `PC = target8` |
| `0xA` | LUI | Load upper immediate as specified above |
| `0xB` | JAL | `R6 = PC + 1`; `PC = target8` |
| `0xC` | Reserved | Illegal instruction in v0.1 |
| `0xD` | Reserved | Illegal instruction in v0.1 |
| `0xE` | X-type | Extended arithmetic and DOT8 operations |
| `0xF` | SYS | System instructions |

## R-type function codes

| Function | Instruction | Operation |
|---|---|---|
| `000` | ADD | `rd = rs1 + rs2` |
| `001` | SUB | `rd = rs1 - rs2` |
| `010` | AND | `rd = rs1 & rs2` |
| `011` | OR | `rd = rs1 | rs2` |
| `100` | XOR | `rd = rs1 ^ rs2` |
| `101` | SLT | `rd = signed(rs1) < signed(rs2) ? 1 : 0` |
| `110` | SLL | `rd = rs1 << rs2[3:0]` |
| `111` | SRL | `rd = rs1 >> rs2[3:0]` (logical shift) |

## X-type function codes

| X-function | Instruction | Encoding constraints and operation |
|---|---|---|
| `000` | MUL | `rd = low16(signed(rs1) × signed(rs2))` |
| `001` | ASR | `rd = signed(rs1) >>> rs2[3:0]` |
| `010` | DOT8 | `ACC = ACC + signed(rs1[7:0])×signed(rs2[7:0]) + signed(rs1[15:8])×signed(rs2[15:8])`; `rd` must be `R0` and is ignored |
| `011` | ACCCLR | Clear `ACC`; `rd`, `rs1` and `rs2` must be zero |
| `100` | GETLO | `rd = ACC[15:0]`; `rs1` and `rs2` must be zero |
| `101` | GETHI | `rd = ACC[31:16]`; `rs1` and `rs2` must be zero |
| `110–111` | Reserved | Illegal instruction |

DOT8 uses two packed signed INT8 lanes per 16-bit source register and a signed 32-bit accumulator. Accumulator overflow wraps modulo 2^32.

## System instructions

- `16'hF000`: NOP
- `16'hF001`: HALT
- Any other SYS encoding is illegal in v0.1.

## Addressing and control-flow rules

- PC increments by one word for sequential execution.
- Branch destination is `(PC + 1 + sext(offset6)) mod 256`.
- J and JAL use the 8-bit absolute target field.
- LD/ST use word addresses. Effective address is `rs1 + sext(imm6)`; only values 0–255 are valid in the prototype data memory.
- An out-of-range memory access or illegal instruction sets a sticky `fault` status and halts the reference CPU. The pipelined CPU must expose equivalent architectural behaviour.

## Arithmetic rules

- 16-bit register results wrap modulo 2^16.
- Signed values use two's-complement representation.
- SLT and MUL interpret inputs as signed.
- Shift amount is the low four bits of the second operand.
- No arithmetic flags are architecturally visible in v0.1.

## Encoding discipline

Reserved fields must be zero. The decoder must reject encodings that violate constraints. Before the full CPU decoder is written, this draft must be reviewed and frozen as ISA v1.0. If an encoding is changed later, update the version and add regression tests.
