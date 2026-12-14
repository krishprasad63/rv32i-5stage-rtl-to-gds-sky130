## 1. State
S05 Synthesis after id_ex_register fix (option A, memories as is). Clock 50 ns. Based on S04. RAN ON THE WRONG PDK (ihp-sg13g2).
## 2. Goal of this step
Check that the S04 edit gets synthesis past step 05 and measure the size of the design.
## 3. What was run
librelane config.json --to Yosys.Synthesis --run-tag s05_synth (container). PDK was not set in the command, so the container default $PDK=ihp-sg13g2 was used, not sky130A.
## 4. Evidence
Flow complete, 80/80 stages, 6 min 50 s. Before ABC: 263263 cells, 42281 flip-flops (sg13g2_dfrbpq_1), about 78000 muxes, about 80000 NANDs. resolved.json: "PDK": "ihp-sg13g2". 122 lint warnings (not read yet). Reports: stat.rpt, stat.json, chk.rpt, latch.rpt.
## 5. Difficulty
Wrong PDK: the cell name sg13g2_... showed that this was not sky130. My earlier assumption (LibreLane defaults to sky130A) was wrong. The S03 notes also say sky130A; that line is wrong too (S03 failed at step 05 on the RTL, so its result is unaffected).
## 6. Options
Stop the run and rerun with sky130A (chosen by user). Alternative: let it finish; it did finish before it could be stopped.
## 7. Why edited
No edit in this state.
## 8. How edited
Not applicable.
## 9. Result
Synthesis passes with the S04 fix, on the IHP PDK. The cell counts and areas are NOT valid for sky130.
## 10. Open / unverified points
Rerun on sky130A (next state). Lint warnings not read. Timing and area for sky130 unknown.
