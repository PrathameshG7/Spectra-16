# M2: Register File Verification

I implemented an eight-entry register file with 16-bit registers, two asynchronous read ports, and one synchronous write port.

## Module

- RTL module: `spectra16_regfile`
- Organization: 8 x 16 bits
- Read ports: 2
- Write ports: 1

## Tests I ran

- Synchronous reset of all eight registers
- Independent reads from both read ports
- Register isolation
- Overwriting an existing register
- Write-enable behaviour
- Writing to R0
- Storing and reading a value from R7

R0 is writable in this design. It is not a hardwired zero register.

## Result

**PASS**

The register-file test was recorded as passing during development.

Testbench: `testbench/tb_spectra16_regfile.v`
