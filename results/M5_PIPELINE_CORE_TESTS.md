# M5: Five-Stage Pipeline Integration

Once the reference CPU was working, I split instruction execution across five stages:

1. Instruction Fetch (IF)
2. Instruction Decode (ID)
3. Execute (EX)
4. Memory Access (MEM)
5. Writeback (WB)

## Pipeline registers

| Boundary | Width |
|---|---:|
| IF/ID | 33 bits |
| ID/EX | 104 bits |
| EX/MEM | 91 bits |
| MEM/WB | 22 bits |

## Integration test

I used a short program to check that instructions could pass through the connected pipeline and update the architectural state correctly.

The regression covered:

- Arithmetic and register writeback
- Forwarding an ALU result to a following instruction
- Forwarding store data
- Store and load operations
- A load-use dependency and the required stall
- Forwarding values into a branch comparison
- Branch redirection and wrong-path instruction flushing
- HALT propagation and stopping the program counter

The load-use test checks for one stall. The wrong-path instruction is checked to make sure it does not update its destination register.

## Other stage testbenches

The repository also contains testbenches for the fetch stage, decode stage, execute stage, memory stage, pipeline registers, and combined pipeline boundaries. These are useful for focused checks. The main result recorded for this milestone is the integrated pipeline regression, rather than a claim that every standalone stage testbench was independently rerun after the later interface changes.

## Result

**PASS**

I reported the five-stage pipeline integration test passing, including a repeated successful run.

Main integration testbench: `testbench/tb_spectra16_pipeline_core.v`
