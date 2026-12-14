## 1. State
S06 Synthesis only on sky130A (option A, memories as is). Clock 50 ns (20 MHz). Based on S05.
## 2. Goal of this step
Measure the size of the synthesized design on the sky130 PDK, before any floorplan or routing.
## 3. What was run
In the container: sak-pdk sky130A (PDK=sky130A, STD_CELL_LIBRARY=sky130_fd_sc_hd, first line of synth_console.log), then librelane config.json --to Yosys.Synthesis --run-tag s06_synth.
## 4. Evidence
Flow complete, 80/80 stages, 4 min 7 s. stat.rpt: 42281 flip-flops (dfrtp_1 1300, dfstp_1 1, dfxtp_1 10, edfxtp_1 40970), mux4_2 18210, mux2i_1 6636, mux2_2 127. Chip area for module riscv: 2075091 um2 (about 2.08 mm2), cells only, before placement. Lint warnings: 510 (S05 on IHP: 122), not read yet.
## 5. Difficulty
S05 ran on the wrong PDK (container default ihp-sg13g2). Fixed by sak-pdk sky130A, as in the alu8 README. Note: the S03 notes say sky130A; that line is wrong (S03 failed at step 05 on the RTL anyway).
## 6. Options
Select PDK with sak-pdk (chosen, worked before) or with librelane --pdk sky130A (not tried; help shows default sky130A, but the PDK environment variable won in S05).
## 7. Why edited
No RTL edit in this state.
## 8. How edited
Not applicable.
## 9. Result
Synthesis passes on sky130A. About 60 percent of the cell area is flip-flops (the memories). Flip-flop count equals S05 (42281), as predicted by the user.
## 10. Open / unverified points
Real die size after floorplan unknown. Timing not measured. 510 lint warnings not read. edfxtp_1 meaning (enable flip-flop) inferred from the name. Next: decide memory option (A, B or D).
