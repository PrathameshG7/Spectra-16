# M6: Hazard Detection and Forwarding

After integrating the pipeline, I added separate logic for detecting load-use hazards and forwarding values to instructions that need them.

## Modules

- `spectra16_hazard_unit`
- `spectra16_forwarding_unit`

## Hazard detection checks

The hazard testbench checks dependencies involving:

- ADDI reading a register being loaded
- An R-type instruction reading the loaded value as its second source
- A store using the loaded value as store data
- A branch using a loaded value as a source

It also checks cases where a stall should not happen, including non-load producers, disabled register writes, invalid pipeline entries, LUI, and HALT.

## Forwarding checks

The forwarding testbench checks:

- EX/MEM priority over MEM/WB
- Forwarding from MEM/WB
- Forwarding both operands independently
- Blocking an EX/MEM load result from the normal ALU forwarding path
- No forwarding when there is no matching valid producer

The integrated pipeline regression also checks ALU forwarding, store-data forwarding, and branch forwarding.

## Result

**PASS**

The standalone hazard-unit and forwarding-unit testbenches passed, along with the integrated pipeline checks.

Testbenches:
- `testbench/tb_spectra16_hazard_unit.v`
- `testbench/tb_spectra16_forwarding_unit.v`
- `testbench/tb_spectra16_pipeline_core.v`
