## 1. State
S03 Synthesis only, untouched RTL, option A (memories as is). Clock 50 ns (20 MHz).
## 2. Goal of this step
Run LibreLane up to Yosys.Synthesis to measure the size of the design before any edit.
## 3. What was run
librelane config.json --to Yosys.Synthesis --run-tag s03_synth (container, sky130A)
## 4. Evidence
Run stopped after 1.9 s at step 05 (yosys-jsonheader): "ERROR: Multiple edge sensitive events found for this signal!" Last register being created: id_ex_register out_pc (id_ex_register.v:84). Console log: synth_console.log.
## 5. Difficulty
Synthesis cannot start. Hypothesis (not confirmed by Yosys): id_ex_register uses "always @(posedge clk or posedge reset)" with "if (reset || flush)", so flush is treated like an asynchronous reset.
## 6. Options
User's reading: reset has priority; write "if (reset) ... else if (flush)", as if_id_register already does.
## 7. Why edited
No RTL edit in S03. The fix will be its own state.
## 8. How edited
Not applicable.
## 9. Result
Synthesis failed at step 05. No area numbers yet.
## 10. Open / unverified points
Which module Yosys stopped on (log lines are interleaved). 122 lint warnings not read. Other modules may have the same pattern.
