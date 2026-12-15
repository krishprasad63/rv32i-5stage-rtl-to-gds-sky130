## 1. State
S27, Gate 5b: GDS stream-out (Magic and KLayout), XOR, DRC (Magic and KLayout), spice extraction, LVS and the final checks, started with --from Magic.StreamOut from the S26 result (state of the IR drop step). Same design, macros and typical-corner setting as S26. Parent S26 (ff6b5bd). The flow ended with one deferred error: 13,628,038 Magic DRC errors.
## 2. Goal of this step
Produce the GDS and run the signoff checks, and see which of the risks found in S25 (macro boundary in Magic, DRC inside the SRAM macros, LVS without macro netlists) are real.
## 3. What was run
Container: sak-pdk sky130A ; timeout 7200 librelane config.json --from Magic.StreamOut --with-initial-state S26 run folder 12-openroad-irdropreport/state_out.json --run-tag s27_gds (console in gds_console.log). mk.py is the S26 one with the state name changed. About 50 minutes in total, the Magic DRC step about 23 minutes; Magic and then librelane each held 4.5 to 4.9 GB of the VM's 5.9 GB.
## 4. Evidence
Final GDS riscv.gds 57 MB (final/riscv.gds.gz, 11,014,201 bytes, is kept here). LVS: Circuits match uniquely. KLayout DRC 0 errors, XOR difference 0, illegal overlaps 0, critical disconnected pins 0 (143 other disconnected pins). Magic DRC 13,628,038 errors; counted by position, all 13,628,038 lie inside the three macro areas and 0 outside (areas from our macro positions and the LEF sizes; anything of ours drawn over a macro counts as inside). Typical corner: setup worst slack +13.607 ns, hold +0.138 ns, 0 violations; max slew violations 3,209 and max cap violations 207; antenna 10 nets and 14 pins still violating; 47 input pins of riscv have no antenna gate information.
## 5. Difficulty
Memory: the VM has 5.9 GB and was almost full during the DRC step; the browser window with the container desktop got stuck, the run kept going. The flow does not stop at a failing checker: errors are deferred and reported at the end. Checker.MaxCapViolations logged "No max cap violations found" while the metric counts 207. error.log holds Unknown layer/datatype messages from Magic reading the SRAM bitcell cells.
## 6. Options
Magic DRC on the macro areas: report it as it is (done here), or rerun DRC with the macros as abstract views (MAGIC_DRC_USE_GDS false, not tried, not verified), or exclude the macro cells (not looked at). LVS with macro netlists (LVS_INCLUDE_MARCO_NETLISTS true) not tried.
## 7. Why edited
Nothing was edited: this state only continues S26 with a different start step; no design or setting changed.
## 8. How edited
mk.py is a copy of the S26 one with the state name changed; the librelane command starts at Magic.StreamOut with the state of S26 step 12 as the initial state.
## 9. Result
A GDS exists and LVS passes. DRC does not pass: KLayout 0, Magic 13.6 million, all inside the three SRAM macro areas by position. The flow ended with that one deferred error. This is not a clean signoff.
## 10. Open / unverified points
Why Magic flags the SRAM areas is not shown (the Unknown layer/datatype messages fit but prove nothing). Max slew (3,209), max cap (207) and antenna (10 nets) not examined. LVS compared the macros without their netlists, so the macro insides are not checked by LVS. Only the typical corner. Die size and macro positions are a first guess. SRAM is still the user's opinion, not final.
