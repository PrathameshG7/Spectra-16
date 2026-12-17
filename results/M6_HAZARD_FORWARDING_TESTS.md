# M6 — Hazard Detection and Data Forwarding Verification

## Modules

- `spectra16_hazard_unit`
- `spectra16_forwarding_unit`

## Hazard detection coverage

- Load-to-ADDI dependency on source operand 1
- Load-to-R-type dependency on source operand 2
- Load-to-store data dependency
- Load-to-branch source dependency
- No false stall when source and destination do not match
- No stall for non-load producers
- No stall for invalid producer or consumer
- No source dependency for LUI or HALT

## Forwarding coverage

- EX/MEM forwarding priority over MEM/WB
- MEM/WB forwarding for either operand
- Independent forwarding of both operands
- Blocking an EX/MEM load result from the ALU forwarding path
- No forwarding for unmatched or invalid producers/consumers

## Integrated verification

The pipeline integration regression also checked ALU forwarding, store-data forwarding, branch forwarding, and a single load-use stall. The project owner reported both standalone unit tests and integrated M6 verification as passing.

## Result

**PASS**

Testbenches:
- `testbench/tb_spectra16_hazard_unit.v`
- `testbench/tb_spectra16_forwarding_unit.v`
- `testbench/tb_spectra16_pipeline_core.v`
