## 1. State
S04 id_ex_register flush fix (first RTL edit). Based on S03.
## 2. Goal of this step
Remove the Yosys error from S03 without changing simulated behaviour.
## 3. What was run
Edited Design Sources/id_ex_register.v with a small python script. Re-ran all 29 testbenches in Icarus (container) with a copy of run_all_tbs.sh that writes to this folder. Compared logs with S01 using diff -r. Ran the corrected bubble sort copy (S02) on the new RTL.
## 4. Evidence
Verdicts: 24 PASS, 1 FAIL (tb_bubble_sort_v2), 4 NO VERDICT, same as S01. git diff --stat: 1 file changed, 28 insertions, 1 deletion. diff -r of the log folders showed no differing file; only bubble_v2_probe.log exists in S01 only (hand-made probe, not part of the run). Corrected copy tb_bubble_sort_v2_fixed: MEM 10, 20, 30, 40, 50, RESULT PASS (log: reports/logs/tb_bubble_sort_v2_fixed.run.log).
## 5. Difficulty
Same as S03: Yosys "Multiple edge sensitive events" at step 05.
## 6. Options
Option 1 (chosen, user proposed): if (reset) ... else if (flush) ... else ..., as in if_id_register. Option 2: make flush asynchronous (rejected: changes behaviour). Option 3: make reset synchronous everywhere (not chosen: changes reset behaviour).
## 7. Why edited
flush was inside the asynchronous reset condition; it must act only at the clock edge.
## 8. How edited
Line 86 changed to if (reset) begin; the 27-line clear block was copied as else if (flush) begin, before the existing else begin.
## 9. Result
Simulation unchanged: logs of all 29 tests identical to S01, corrected bubble sort passes. Not yet known whether synthesis passes step 05.
## 10. Open / unverified points
Synthesis not re-run (next state). The wrong constant in Testbenches/tb_bubble_sort_v2.v is still there on purpose, to be fixed in its own state. Comment in the flush branch still says "On reset". Other modules may have the same pattern.
