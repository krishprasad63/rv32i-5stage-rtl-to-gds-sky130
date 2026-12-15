## 1. State
S22, Gate 3: placement only (stops after detailed placement) with the S17 design copies, the three SRAM macros at fixed positions, typical corner only. Parent S18 (9e69e2f). The folders S19 to S22 are one path: S19 reading, S20 and S21 failed attempts, S22 the run that passed.
## 2. Goal of this step
Show that the macros can be placed with a power connection and that placement finishes, before clock tree and routing (S10 stopped at global routing with 164% congestion).
## 3. What was run
S19: reading.sh, a read-only look at the LibreLane macro and floorplan settings. S20: first attempt, config from mk.py without macro positions. S21: absolute die 1520 x 1020 um, macro positions, PDN_MACRO_CONNECTIONS. S22: S21 plus STA_CORNERS = nom_tt_025C_1v80. Container: sak-pdk sky130A ; librelane config.json --to OpenROAD.DetailedPlacement --run-tag s22_place (console in place_console.log).
## 4. Evidence
Run s22_place: Flow complete 80/80 in 1 min 42 s. 24,983 instances (3 macros 759,790 um2, 1,276 sequential cells), core utilization 58.35% of a 1520 x 1020 um die, detailed placement total moves 0, max displacement 10.1 um, 3,196 and 26,228 power connections made.
## 5. Difficulty
S20 stopped at Generate PDN (macros unplaced, my PDN_MACRO_CONNECTIONS had the pin order wrong). S21 stopped at stage 32: STA-1112, the macro lib exists only for the typical corner.
## 6. Options
Fix S20 with fixed macro positions and the order VPWR VGND vccd1 vssd1. Fix S21 by limiting STA_CORNERS to nom_tt_025C_1v80 (chosen) or by giving a stand-in lib for the other eight corners (not tried).
## 7. Why edited
Macro positions and die size were needed because LibreLane leaves macros unplaced otherwise and the PDN step then has no macro grid. STA_CORNERS was limited because the PDK gives the SRAM lib only at the typical corner.
## 8. How edited
mk.py builds config.json from the S18 config: absolute die 1520 x 1020 um, fetch.m2.macro at (50, 566.54), mem_stage.bank0 at (50, 50), mem_stage.bank1 at (783.1, 50), PDN_MACRO_CONNECTIONS "<name> VPWR VGND vccd1 vssd1", STA_CORNERS nom_tt_025C_1v80. Unpacked .lib files are ignored by git and rebuilt by mk.py.
## 9. Result
Gate 3 passed: placement finishes with all three macros powered (vccd1 on VPWR, vssd1 on VGND for each in riscv.pnl.v). Typical corner only.
## 10. Open / unverified points
Die size and macro positions are my first guess. Other eight timing corners are not checked. Clock tree, routing, congestion and timing are not tested yet (S10 failed at routing with 164% congestion). SRAM is still the user's opinion, not final.
