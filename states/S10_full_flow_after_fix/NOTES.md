## 1. State
S10 Full flow on sky130A, option A (memories as flip-flops), clock 50 ns, after S08 and S09. Failing attempt.
## 2. Goal of this step
Run the full LibreLane flow (floorplan to GDS) with the jump wires tied off.
## 3. What was run
sak-pdk sky130A ; librelane config.json --run-tag s10_full (container, config copied from S03). Stopped by itself after 4 h 11 min (real 251m21s).
## 4. Evidence
Passed stage 8 (S07 problem fixed). Core area 4144154 um2, utilization 64.2%, 226862 cells, 36153 timing repair buffers. Timing repair after CTS: WNS -28.088 to -19.034 at iteration 130 (units not shown, assumed ns), 199 violating endpoints, then RSZ-0062 "Unable to repair all setup violations". Stage 39 Global Routing failed: GRT-0116 "Global routing finished with congestion". Congestion usage: met1 152.88%, met2 244.57%, met3 104.96%, met4 116.42%, met5 98.73%, total 163.95%. Wirelength 37640093 um, 172186 nets, 2093771 vias. Console log: full_console.log.
## 5. Difficulty
Two problems: (1) routing congestion, (2) setup timing not met at 50 ns (worst endpoint _217541_/D, suspected multiplier path, not confirmed).
## 6. Options
Not decided yet. Candidates: lower utilization/density in the config; smaller memories (option B); SRAM macros (option D); relax the clock period for timing; redesign the multiplier.
## 7. Why edited
No edit in this state.
## 8. How edited
Not applicable.
## 9. Result
Flow stops at stage 39 of 80 with congestion error. No GDS yet.
## 10. Open / unverified points
Cause of congestion unproven (memories as flip-flops is the hypothesis). Final WNS value not recorded. Which path is the worst one not checked. 508 lint warnings not read.
