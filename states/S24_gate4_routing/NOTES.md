## 1. State
S24, Gate 4: clock tree and routing (stops after detailed routing, before the signoff checks), same design, macros and typical-corner setting as S22. Parent S22 (24ad16e). S23 is the read-only reading before it.
## 2. Goal of this step
Test, with the default GRT_ALLOW_CONGESTION false, whether global and detailed routing finish with the three SRAM macros, since S10 stopped at global routing with 164% congestion.
## 3. What was run
S23: reading.sh (read-only). S24: mk.py (copy of the S22 one, state name only); container: sak-pdk sky130A ; timeout 7200 librelane config.json --to OpenROAD.DetailedRouting --run-tag s24_route (console in route_console.log, final metrics in reports/metrics.json).
## 4. Evidence
Flow complete 80/80 in 1 h 28 min 52 s; detailed routing 19 min 34 s, DRT-0199 Number of violations = 0. Routing DRC errors per iteration 4493, 2171, 1773, 1255, 879, 716, 565, 454, 414 (iterations 0 to 8). Wire length 1,102,675 um, 132,010 vias, 26,099 instances (948 antenna cells, 163 clock buffers). Typical corner nom_tt_025C_1v80: setup worst slack +18.146 ns, hold +0.124 ns, 0 violations each, clock skew worst setup 0.549 ns, hold -0.538 ns.
## 5. Difficulty
No stop this time. Warnings kept: GRT-0243 (antennas not repaired with diodes on some nets, 4 times), GRT-0297 and GRT-0273 (special routing rule disabled on clknet_0_clk_regs because of congestion), DRT-0349 (a layer rule skipped, 10 times).
## 6. Options
GRT_ALLOW_CONGESTION: default false (chosen by the user, an honest test) or true (routing could end with congestion). Not tried: true.
## 7. Why edited
Only the state name in mk.py and the target step (DetailedRouting instead of DetailedPlacement); nothing else changed from S22.
## 8. How edited
sed copy of the S22 mk.py, line 3 only. Same die 1520 x 1020 um, same macro positions, STA_CORNERS only nom_tt_025C_1v80.
## 9. Result
Gate 4 passed: clock tree, global routing and detailed routing finish, routing DRC count 0, typical-corner setup and hold show no violations.
## 10. Open / unverified points
Timing comes from the last STA that ran (parasitic extraction and post-route STA were skipped), typical corner only. Antenna: 13 nets, 18 pins, 8 violations in the metrics, and the last antenna check was skipped, so the final state is unknown. No signoff yet (DRC, LVS, antenna, XOR, GDS). Die size and macro positions are a first guess. SRAM is still the user's opinion, not final.
