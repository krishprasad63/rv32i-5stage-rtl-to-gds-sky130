## 1. State
S26, Gate 5a: the OpenROAD steps after detailed routing (fill, parasitic extraction, post-route timing, second antenna check, IR drop), started from the S24 routing state with --from and --with-initial-state in a new run. Same design, macros and typical-corner setting as S24. Parent S24 (1bdd6e2). S25 is the read-only reading before it.
## 2. Goal of this step
Close two open points of S24: timing with extracted wire parasitics and the antenna state after detailed routing, without repeating the 1.5 hours of routing and without the GDS risks (macro PR boundary, DRC, LVS) that come in 5b.
## 3. What was run
S25: reading.sh (read-only: step order, RUN_ and ERROR_ON_ switches, how Magic, Netgen and KLayout use macros). S26: mk.py (copy of the S24 one, state name only); container: sak-pdk sky130A ; timeout 3600 librelane config.json --from Odb.RemoveRoutingObstructions --to OpenROAD.IRDropReport --with-initial-state S24 run folder 44-openroad-detailedrouting/state_out.json --run-tag s26_extract (console in extract_console.log, final metrics in reports/metrics.json).
## 4. Evidence
Flow complete in 31 s, 12 steps (Remove Obstructions to IR Drop Report). Typical corner nom_tt_025C_1v80 with extracted parasitics: setup worst slack +13.607 ns (S24 estimate +18.146 ns), hold worst slack +0.138 ns (S24 +0.124 ns), 0 setup and 0 hold violations, clock skew worst setup 0.603 ns, hold -0.648 ns. Routing DRC errors: final 0 (iterations end 25, 25, 0, 1, 0). Antenna after detailed routing: 10 violating nets, 14 violating pins (S24 check after global routing: 13 nets, 18 pins), 230 diodes, 948 antenna cells. IR drop worst 3.82e-04 V (0.02 percent), total power 5.34 mW.
## 5. Difficulty
Antenna violations remain on 10 nets; the flow does not stop on them. Checker.WireLength was skipped (no threshold set). IR drop warning: VSRC_LOC_FILES not set, so the result may be inaccurate. Setup slack fell by 4.5 ns from the estimate to the extracted value, still large against the 50 ns clock.
## 6. Options
Resume with --from and --with-initial-state (used) or repeat the whole flow (1.5 hours, not done). Antenna repair settings (GRT_ANTENNA_REPAIR_ITERS, DRT_ANTENNA_REPAIR_ITERS and others) not tried.
## 7. Why edited
Only the state name in mk.py; the run continues S24, so no design or setting changed.
## 8. How edited
sed copy of the S24 mk.py (state name only). The librelane command starts at Odb.RemoveRoutingObstructions, the first step after DetailedRouting, with the state of S24 step 44 as the initial state.
## 9. Result
Gate 5a passed: post-route timing at the typical corner has no setup or hold violation, routing DRC count 0, IR drop negligible. Antenna violations remain on 10 nets.
## 10. Open / unverified points
Typical corner only (the other eight corners are unavailable because the macro lib exists only for it). IR drop and power are rough numbers (no supply locations; how power is estimated not examined). Antenna violations not repaired, cause not examined. GDS, Magic and KLayout DRC, XOR and LVS not run: the risks are the macro PR boundary in Magic and the LVS handling of macros without netlist. Die size and macro positions are a first guess. SRAM is still the user's opinion, not final.
