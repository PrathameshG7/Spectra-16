# M5 — Pipeline Register Verification

## Pipeline boundaries

| Boundary | Width |
|---|---:|
| IF/ID | 33 bits |
| ID/EX | 104 bits |
| EX/MEM | 91 bits |
| MEM/WB | 22 bits |

## Test coverage

- Reset behavior
- Data propagation
- Pipeline-register enable/stall behavior
- Pipeline flush behavior

## Result

**PASS** — Pipeline-register verification was recorded as passing in the project history.

The MEM/WB width is 22 bits in the implemented RTL.
