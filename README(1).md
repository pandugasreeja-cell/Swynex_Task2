# Task 2: Write Verilog (simulated digital controller)

## Files
| File | Purpose |
|---|---|
| controller.v | Synthesizable Verilog source |
| controller_tb.v | Testbench that reads practice-data.csv |
| practice-data.csv | Supplied synthetic input |
| simulation_log.txt | Icarus Verilog simulation output |
| synthesis_log.txt | Yosys synthesis check output |

## Design
On each rising edge of `clk`, `out` becomes `enable & input_a & input_b`.
If `reset` is 1, `out` becomes 0 instead (synchronous, active-high, highest priority).
The clock and reset behavior are assumptions, because the data has no timing information.

## Workflow (original to output)
1. Input: `practice-data.csv` (16 synthetic cases).
2. Specification: truth table from Task 1.
3. Implementation: `controller.v`.
4. Simulation: `controller_tb.v` applies each CSV row and compares `out` with `expected_output`.
5. Synthesis check: Yosys reports 0 problems and maps the design to one flip-flop and two logic cells.

## Validation (Icarus Verilog)
| Case | reset, enable, a, b | Expected | Observed | Evidence |
|---|---|---|---|---|
| T07 | 0,1,1,0 | 0 | 0 | simulation_log.txt |
| T08 | 0,1,1,1 | 1 | 1 | simulation_log.txt |
| T16 | 1,1,1,1 | 0 | 0 | simulation_log.txt |

All 16 cases passed.

## Reproduce
**Icarus Verilog** (run in this folder):

    iverilog -o sim controller.v controller_tb.v
    vvp sim

**Vivado:** create an RTL project, add `controller.v` as a design source, add `controller_tb.v` and `practice-data.csv` as simulation sources, set `controller_tb` as top, run behavioral simulation, then type `run all` if needed.

**Synthesis check:**

    yosys -p "read_verilog controller.v; synth; check -assert; stat"

## Limitations
- Behavioral simulation and a generic synthesis check only: no timing analysis or FPGA board test.
- The testbench changes inputs on the falling edge; setup and hold violations are not tested.
- Only the supplied 16 cases are applied, in file order.
