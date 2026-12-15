## 1. State
S17, Gate 1 with both macros: 1 KB instruction macro (from S16) and two 2 KB data macros. Simulation only, all in copies. Parent S16 (10f3909).
## 2. Goal of this step
Show that all 29 tests still get a verdict when the data memory is two 2 KB macros at full speed (no stall), next to the S16 instruction macro.
## 3. What was run
New memory_stage_sram.v (17 lines); riscv.v copy with the memory stage fed from the EX side (4 changed lines); fixed copy of the 2 KB model; tb_compare_loop preload lines moved to bank0.mem; run_gate1.sh (S16 script with S17 paths); S14 verdict script on the new logs.
## 4. Evidence
run_gate1.sh: 25 PASS, 4 NO VERDICT, no COMPILE ERROR, no FAIL (same counts as S09 and S16). S14 verdict script on the S17 logs: PASS for testing_loop, tb_branch_loop, tb_fibonacci, tb_riscv, exit=0. iverilog syntax check of memory_stage_sram.v with the 2 KB model: exit=0. riscv.v copy differs from the original in 4 lines only.
## 5. Difficulty
The 2 KB model has the same use-before-declare of mem as the 1 KB model; fixed in a copy (diff 46a47 and 80d80), PDK file untouched. My predicted diff count for run_gate1.sh was 7, the real one is 8 (the vvp line also holds the path); no effect on the result.
## 6. Options
The nine tests that read mem_stage.Memory[N] stay unchanged through a simulation-only Memory view (user chose this, option a). Only the two preload lines of the tb_compare_loop copy point at bank0.mem.
## 7. Why edited
Gate 1 needs the data memory as macros. The macro captures its address at the rising edge and outputs after the falling edge, so at full speed the address comes from the EX side (one cycle earlier than the old MEM side). The bank is chosen by address bit 11; the write enable is inverted because web0 is active low.
## 8. How edited
Only inside states/S17_both_macros (rtl_copy, tests_copy): new memory_stage_sram.v by cat, 4 lines of the riscv.v copy by sed, 2 preload lines of tb_compare_loop by sed. The original repo and the S16 files are untouched.
## 9. Result
25 PASS and 4 NO VERDICT; S14 script on the S17 logs gives PASS for all 4. Gate 1 is passed for both memories in simulation (Icarus, 10 ns clock).
## 10. Open / unverified
Not checked: timing of ex_alu_result and forwarded_store_data against the macro setup 0.103 ns; stores now reach the macro one cycle earlier (passing tests support this, they do not prove it); the Memory view tracking every macro write (first evidence only); pc[1:0] and load alignment; the 35 ns write/read warning of the model; whether the flow defines SYNTHESIS. mem_mem_write is now an unused wire. Not synthesised yet (Gate 2); macro power pins, die size, placement and halo are open. SRAM macros are still the user's opinion, not a final decision.
