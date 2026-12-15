# S12 - copy of the S10 reports, and findings since S11

## 1. State
S12. No RTL, no config, no tool run. Contains reports/ (163 small text files of the S10 run, plain, paths as in runs/s10_full) and big_reports.tar.gz (24 files over 2 MB, compressed, about 24 MB). runs/ itself stays git-ignored (2.8 GB).

## 2. Goal of this step
Protect the evidence of the 4 h 11 min S10 run in the repo, and record the findings made after S11 was saved.

## 3. What was run
Read commands in the container terminal (grep, sed, cat, head, find, du) and one copy and compress step in the host terminal.

## 4. Evidence (values read from the reports)
- Yosys stage 06: one FSM only; id_ex_reg.out_alu_op was detected as an FSM state register and recoded to one-hot (FSM_RECODE, "mapping auto encoding to one-hot"): 7 RTL bits became 12 flops (13 minus 1). This resolves the S11 open point about out_alu_op[0..11] and the set flop at bit 0.
- Yosys MEMORY_MAP converted exactly two memories to flip-flops and logic: fetch.m2.mem and mem_stage.Memory. The register file stayed as flip-flops.
- Typical-corner worst setup slack: stage 31 -252.78 ns, stage 36 +10.79 ns, stage 38 +22.12 ns.
- Global routing: all 50 extra iterations ran (GRT-0102 1/50 to 50/50); the log prints no overflow per iteration; final vias 2,093,771; usage stayed 163.95%.
- Stage 38 (corner nom_tt_025C_1v80): violator_list: setup violators 0, hold violators 0, setup r2r ws 22.120398, hold r2r ws 0.306987; unpropagated.rpt empty; skew.max: worst setup skew 0.499925 ns = 2.246453 - 1.920904 + 0.25 uncertainty - 0.075624 CRPR; checks.rpt shows the reset recovery check (reset to _175290_, group asynchronous).
- Lint (508): 494 TIMESCALEMOD, 11 UNUSEDSIGNAL, 1 WIDTHTRUNC (decode_stage.v:110, 33-bit replicate, the dropped bit is a sign copy), 1 UNUSEDPARAM (ALU_NOR), 1 SYNCASYNCNET (reset: synchronous in program_counter.v, asynchronous in the pipeline registers). Also unused: mul_product[63:32], alu_result[31:12] and [1:0].
- Stage 12 has STA logs at three corners (nom_ss_100C_1v60, nom_tt_025C_1v80, nom_ff_n40C_1v95): not read yet.
- Archive: 187 files, 358 MB uncompressed; 163 small files 2.1 MB; 24 big files compress to 25,362,331 bytes.

## 5. Difficulty
Searches on guessed formats printed nothing twice (warning format, JSON keys); a first screenshot cut off the second part of a command. Both fixed by reading the real lines.

## 6. Options (user first)
Memory choice still open (SRAM macros, bigger die, smaller memories). Nothing decided.

## 7. Why edited
Nothing edited in the design.

## 8. How edited
Only copies of report files were made.

## 9. Result
The one-hot recoding is explained; both memories are flip-flops because nothing maps them to RAM; the typical corner is clean at every stage after the buffer repair (it was -252.78 ns before repair); global routing used all its iterations and still failed.

## 10. Open / unverified points
- Share of the congestion caused by the memories: not measured (needs a congestion map).
- The slow-corner final slack: the final all-corner STA never ran; stage 12 corner logs unread.
- Critical path hypothesis (branch flush path) comes from RTL plus cell types, not from a path trace.
- Equivalence after one-hot recoding was not checked (the flow never reached that step).
- CTS-0099 "Sinks 42688" vs 42,281 unexplained.
- Not read: min.rpt, placement logs, CTS_ and RSZ_ settings, rest of the hold repair table.
