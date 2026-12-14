## 1. State
S07 Full flow on sky130A, option A (memories as is), clock 50 ns. Based on S06. Failing attempt.
## 2. Goal of this step
Run the whole LibreLane flow (floorplan to GDS) on the unchanged design.
## 3. What was run
sak-pdk sky130A, then librelane config.json --run-tag s07_full (container). First attempt with && after sak-pdk did not start (sak-pdk exits non-zero); second attempt with ; started.
## 4. Evidence
Stopped after 4 min 18 s at Stage 8 (Yosys Synth Checks), 7 of 80 stages: "33 Yosys check errors found". 06-yosys-synthesis/reports/chk.rpt: 0 problems. pre_synth_chk.rpt: 33 warnings, "Wire riscv.branch_jump is used but has no driver" and the same for branch_imm_address_jump[31:0]. Chip area after synthesis again 2075091 um2.
## 5. Difficulty
Two wires in riscv.v (lines 46-47, used at 65 and 67 as jump inputs of program_counter) are never driven. Simulation treats the undriven jump as false, so tests pass. The full flow stops on it.
## 6. Options
Tie to zero; implement JAL/JALR; ignore the check (not advised). Decision in the next state.
## 7. Why edited
No edit in this state.
## 8. How edited
Not applicable.
## 9. Result
Flow stops at step 8. No RAM problem so far.
## 10. Open / unverified points
Whether jumps are handled elsewhere in the decoder (not checked). Floorplan and later stages not reached.
