## 1. State
S28, Gate 5c: Magic DRC only, on the same final GDS as S27, with the two SRAM macros read as abstract views (blackboxes) through MAGIC_DRC_MAGLEFS. Parent S27 (89b2a77). Nothing else changed; the GDS is the one of S27.
## 2. Goal of this step
Find out whether the 13,628,038 Magic DRC errors of S27 come only from the inside of the SRAM macros, by checking the rest of the design without them.
## 3. What was run
mk.py (the S27 one with the state name changed and one added line: MAGIC_DRC_MAGLEFS with the .mag views of sky130_sram_1kbyte_1rw1r_32x256_8 and sky130_sram_2kbyte_1rw1r_32x512_8 from libs.ref/sky130_sram_macros/maglef). Container: sak-pdk sky130A ; timeout 3600 librelane config.json --only Magic.DRC --with-initial-state S27 run folder 07-checker-xor/state_out.json --run-tag s28_drc (console in drc_console.log). The run took 3 min 3 s.
## 4. Evidence
Both maglef views loaded (two log lines Loading maglef view). Magic DRC: No errors found, COUNT 0, metric magic__drc_error__count 0 (S27: 13,628,038). Report in reports/drc.magic.rpt, metrics in reports/metrics.json. The log also holds many lines Error while reading cell ... Warning: cell ... for sub cells of the macros; they did not stop the run.
## 5. Difficulty
None in the run itself. The meaning of the Error while reading cell messages for macro sub cells was not examined in this state.
## 6. Options
Blackboxing the macros (used), or MAGIC_DRC_USE_GDS false with the DEF view (not tried), or checking the macros with a separate rule deck (not looked at).
## 7. Why edited
To separate our logic from the SRAM macro insides in the DRC, because S27 counted 13.6 million violations, all inside the macro areas by position.
## 8. How edited
One added line in mk.py after the STA_CORNERS line: MAGIC_DRC_MAGLEFS with the two .mag files. Only the Magic DRC step was run (--only Magic.DRC) from the S27 state before it; the checkers and LVS were not rerun.
## 9. Result
With the SRAM macros as blackboxes, Magic finds 0 DRC errors in the rest of the design (S27: 13,628,038 with the macros checked). KLayout DRC was already 0 in S27. The macros themselves are treated as already verified and are not checked here.
## 10. Open / unverified points
Magic did not check the SRAM macro insides: whether the 13.6 million are false alarms of Magic's rules on the SRAM bitcells or real violations is not shown (the Unknown layer/datatype messages fit the first reading but prove nothing). The Error while reading cell messages for macro sub cells were not examined. Max slew (3,209), max cap (207) and antenna (10 nets) violations of S27 are not changed by this run. Only the typical corner. LVS compared the macros without netlists. Die size and macro positions are a first guess. SRAM is still the user's opinion, not final.
