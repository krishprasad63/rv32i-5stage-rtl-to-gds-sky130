## 1. State
S29, reading only, no flow run. Parent S28 (3c7fa38). It looks at the max slew, max cap and max fanout violations of the S24 route as extracted in S26 (typical corner only).
## 2. Goal of this step
Find out what the 3,209 slew, 207 cap and 85 fanout violations are (macro pins, one overloaded net, or long wires) before choosing a fix.
## 3. What was run
Only read-only commands on checks.rpt (S26 step 11) and on riscv.def and riscv.nl.v (S24 step 44): counts by name, worst slacks, one net traced, routed length of every net and of the cap violators. Scratch files only in /tmp. Nothing in S1 to S28 changed.
## 4. Evidence
checks.rpt has 3,501 violated lines = 3,209 slew + 207 cap + 85 fanout. By name: 2,961 ordinary cell pins, 225 ANTENNA_, 139 load_slew, 84 wire, 88 macro pins (about 2.5 percent). Worst slew: _20565_/Y 4.38 ns against a limit of 0.75 ns. Its net _03342_ has 2 pins, the cells are about 229 um apart, but the routed wire is 1,116 um (met3 654, met2 328, met4 114) and the load is 0.224 pF against a limit of 0.074 pF. 13,919 nets are routed, 635 over 500 um, 146 over 1000 um. Of the cap violators, 108 nets were found: 54 over 500 um, median 589 um.
## 5. Difficulty
My first ideas (macro pins, one net with a big fanout, an overloaded upstream net) were not supported by the numbers. My first slew count was 3,294 because it included the 85 fanout lines; corrected to 3,209.
## 6. Options
Switch on RUN_POST_GRT_DESIGN_REPAIR (false in S24; it gates OpenROAD.RepairDesignPostGRT, seen in openroad.py lines 139 and 271) and rerun from global routing as a new state, or leave the violations as a known limit. The effect of the repair is not verified.
## 7. Why edited
Nothing was edited. This state only records a reading.
## 8. How edited
Not applicable. No file of S1 to S28 was changed.
## 9. Result
The violations sit mostly on ordinary logic pins, not on macro pins. At least one is a weak a21oi_1 driving a wire 5 times longer than the straight distance. Long wires are over-represented among the cap violators (about half over 500 um, against 4.6 percent of all nets). Why the router made the detours is unknown.
## 10. Open points
Not measured: how many of the 3,209 slew pins come from long wires (only the cap violators were checked), the 85 fanout violations, and the other half of the cap violators. Typical corner only. Whether post-GRT repair fixes them is untested. The 0.2 fF per um figure is a rough estimate.
