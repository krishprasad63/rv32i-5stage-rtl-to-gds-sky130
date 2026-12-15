## 1. State
S18, Gate 2: synthesis only (stops after Yosys) with the S17 design copies and the three SRAM macros as black boxes. Parent S17 (c17f757). Run tag s18_synth. The run folder runs/ (16 MB) is not committed; a .gitignore in this folder lists it.
## 2. Goal of this step
Show that LibreLane accepts the macros and the S17 files through MACROS, and measure flops and area against S06 (42,281 flops, 2,075,091 um2 of cells).
## 3. What was run
config.json (37 lines): the S03 file list with five S17 copies, and a MACROS entry (gds, lef, vh, lib) for the 1 KB and the 2 KB macro, with absolute PDK paths. In the container: sak-pdk sky130A ; librelane config.json --to Yosys.Synthesis --run-tag s18_synth (console in synth_console.log). Copied here: reports/stat.rpt and reports/lint_summary.txt.
## 4. Evidence
Console ends with Flow complete, stage 80/80, no ERROR line in the last 30 lines. stat.rpt: 1265 dfrtp_1 + 9 dfxtp_1 + 1 edfxtp_1 = 1275 flops (S06: 42,281); 1 x sky130_sram_1kbyte_1rw1r_32x256_8 and 2 x sky130_sram_2kbyte_1rw1r_32x512_8 as black boxes (area reported as unknown); chip area of module riscv 97,288 um2 without the macros (S06: 2,075,091 um2). Lint: 550 warnings = TIMESCALEMOD 496, BLKSEQ 26, UNUSEDSIGNAL 16, PINMISSING 6, PINCONNECTEMPTY 3, WIDTHTRUNC 1, UNUSEDPARAM 1, SYNCASYNCNET 1.
## 5. Difficulty
Gate 2 passed on the first run. A git dry run showed that runs/ was not ignored (64 files would have been added); fixed with a .gitignore containing runs/ inside this state folder only. The 9 pin warnings are our three macro instances: open dout outputs on purpose, and the macro power pins vccd1 and vssd1 not connected in RTL.
## 6. Options
Yosys reads macro views in this order: vh (Verilog header), then netlist, then lib (read in yosys.py and toolbox.py of the installed LibreLane). Chosen: vh plus lib per macro with absolute PDK paths (the pdk_dir:: prefix was not checked). Fallback if the PDK model had been refused: our fixed copies from S17 as vh (not needed).
## 7. Why edited
No RTL was edited in this state. Only a new config was written, to find out before placement whether LibreLane accepts the macros and how far the flop count falls.
## 8. How edited
Only new files inside states/S18_synth_both_macros: config.json (cat in 5 pieces), .gitignore, reports copied with cp, NOTES.md. The original repo and the earlier states are untouched.
## 9. Result
Gate 2 passed on the first run: flow complete, flops 42,281 to 1,275, the three macros are black boxes in the netlist, module riscv 97,288 um2 without macros. With the three macros (LEF sizes from the S13 facts) about 0.86 mm2 in total; this is my arithmetic, not a report value.
## 10. Open / unverified
Gate 3 is still open: macro placement and halo, power connection of the macros (PDN_MACRO_CONNECTIONS pairing vccd1 and vssd1 with VPWR and VGND), die size. The macro lib is one corner only (TT 25C 1.8V, gzipped); other corners and all timing are unknown. Hypothesis, unverified: 33 of the 35 fewer dfrtp flops are the now unused EX/MEM store data (32) and write flag (1). BLKSEQ 26 and UNUSEDSIGNAL 16 were not examined. SRAM macros are still the user's opinion, not a final decision.
