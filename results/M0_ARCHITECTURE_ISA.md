# M0: Architecture and ISA

## Architecture I settled on

SPECTRA-16 is a small 16-bit RISC processor written in Verilog. I first built a single-cycle reference core, then used it as a starting point for the five-stage pipelined core.

| Part | Implementation |
|---|---|
| Datapath width | 16 bits |
| Instruction width | 16 bits |
| Program counter | 16 bits |
| General-purpose registers | 8 registers, each 16 bits |
| Instruction memory | 256 words, 16 bits per word |
| Data memory | 256 words, 16 bits per word |
| Pipeline | IF, ID, EX, MEM, WB |
| Register file | Two asynchronous read ports and one synchronous write port |

The program counter is 16 bits wide. The instruction memory uses `pc[7:0]` as its address, so the memory contains 256 instruction words. Data-memory accesses also use the low eight bits of the effective address.

R0 is writable. JAL writes the return address to R6. These are properties of this implementation, not hardwired register rules.

## Instruction set

The opcode is stored in `instruction[15:12]`.

| Opcode | Instruction | Operation |
|---|---|---|
| `0x0` | R-type | Register-register ALU operation |
| `0x1` | ADDI | Add a sign-extended 6-bit immediate |
| `0x2` | ANDI | AND with a zero-extended 6-bit immediate |
| `0x3` | ORI | OR with a zero-extended 6-bit immediate |
| `0x4` | XORI | XOR with a zero-extended 6-bit immediate |
| `0x5` | LD | Load from data memory |
| `0x6` | ST | Store to data memory |
| `0x7` | BEQ | Branch when the two source registers are equal |
| `0x8` | BNE | Branch when the two source registers are not equal |
| `0x9` | J | Jump to the 12-bit address in the instruction |
| `0xA` | LUI | Write `{instruction[8:0], 7'b0}` to the destination register |
| `0xB` | JAL | Jump and write `PC + 1` to R6 |
| `0xC` | DOT8 | Two-lane signed INT8 dot product |
| `0xF` | NOP / HALT | `16'hF000` is NOP and `16'hF001` is HALT |

R-type instructions use `instruction[2:0]` as the ALU function field. DOT8 uses the same register fields as an R-type instruction, but its low three bits are not used as an ALU function.

## ALU functions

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

The shift amount comes from the low four bits of the second ALU operand.

## DOT8 operation

Each 16-bit source register contains two signed 8-bit values. DOT8 multiplies the low lanes together, multiplies the high lanes together, and adds the two products:

`result = signed(A[7:0]) * signed(B[7:0]) + signed(A[15:8]) * signed(B[15:8])`

The result is written to the destination register. The architectural result is 16 bits, so the final sum is truncated to 16 bits. This implementation does not use a separate architectural accumulator and does not accumulate results across multiple DOT8 instructions.

## Scope

M0 records the design that I went on to implement. This is an RTL processor verified through simulation. It is not a report of a fabricated chip or a hardware-board implementation.
