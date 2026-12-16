## 1. State
S30, Gate 4b experiment: S24 with RUN_POST_GRT_DESIGN_REPAIR switched on, resumed from S24 step 38-openroad-stamidpnr-2. Parent S29 (2147d87). The run did NOT finish: my timeout of 7200 s stopped it in OpenROAD.DetailedRouting (29th stubborn tiles iteration, 1 met1 short left). No Flow complete.
## 2. Goal of this step
Test whether the repair after global routing removes the slew, cap and fanout violations seen after routing in S26 (3,209 / 207 / 85).
## 3. What was run
mk.py = S24 mk.py with one added line: c[RUN_POST_GRT_DESIGN_REPAIR] = True. Command: librelane config.json --from OpenROAD.GlobalRouting --to OpenROAD.IRDropReport --with-initial-state S24 38-openroad-stamidpnr-2/state_out.json --run-tag s30_grtrepair, timeout 7200, console in grtrepair_console.log.
## 4. Evidence
Mid-flow timing step (estimates from global routing), counts slew / fanout / cap: S24 step 43 before detailed routing 192 / 60 / 14; S30 step 06 after the repair 183 / 57 / 16. S24 step 31 (before placement repair) 7,159 / 1 / 108; S24 steps 36 and 38 (after clock tree) 34 / 0 / 0. S26 final after detailed routing 3,209 / 85 / 207. Detailed routing in S30: 29 iterations, 1 met1 short left, wire length 1,106,055 um (S24 final 1,102,675), 134,061 vias (S24 132,010), peak memory 3.2 GB.
## 5. Difficulty
The run was stopped by my timeout of 7200 s, so there is no post-route timing and no final violation count for S30. My guesses that it would be shorter than S24 and that the slew count would end under 500 were not tested. The router did not clear the last short in 29 iterations (S24 needed about 15).
## 6. Options
Continue detailed routing with a longer timeout (DRT_OPT_ITERS is 64; reaching 0 is not known). Try to reduce the detours, for example a lower GRT_ADJUSTMENT or a lower utilization (not tried, effect unknown). Or accept the violations as a known limit of this typical-corner result.
## 7. Why edited
One switch only, so the effect of the repair step could be seen alone. Nothing else was changed.
## 8. How edited
One line added after line 8 of mk.py (RUN_POST_GRT_DESIGN_REPAIR set to True). S1 to S29 untouched.
## 9. Result
The repair changed almost nothing where it can see: slew 192 to 183, fanout 60 to 57, cap 14 to 16 (estimates from global routing). The big rise to 3,209 / 85 / 207 appears only after detailed routing, where this step does not run. So the switch does not fix the violations. The run itself was stopped at 2 h with 1 short left.
## 10. Open points
Unproven: that the rise comes from the detailed router (detours) and not only from different parasitic data in the two timing steps. Not known whether S30 would reach 0 violations with more time, and whether lower congestion settings help. No final S30 timing or violation count exists. Typical corner only.
