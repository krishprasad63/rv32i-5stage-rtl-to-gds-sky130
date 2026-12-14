## 1. State
S08 Jump wires tied off in riscv.v (second RTL edit). Based on S07.
## 2. Goal of this step
Remove the 33 undriven-wire problems that stopped the full flow in S07, without changing simulated behaviour.
## 3. What was run
Edited Design Sources/riscv.v with a small python script (3 lines inserted after line 47). Re-ran all 29 testbenches in Icarus with a copy of run_all_tbs.sh writing to this folder. Compared logs with S01 using diff -rq.
## 4. Evidence
git diff --stat: 1 file changed, 3 insertions. Verdicts: 24 PASS, 1 FAIL (tb_bubble_sort_v2, known wrong constant), 4 NO VERDICT. diff -rq vs S01: only bubble_v2_probe.log (hand-made probe, not part of the run).
## 5. Difficulty
branch_jump and branch_imm_address_jump were declared and connected to program_counter but never driven (S07 pre_synth_chk.rpt: 33 warnings).
## 6. Options
Option 1 (chosen by user): assign branch_jump = 1'b0 and branch_imm_address_jump = 32'b0. Option 2: implement JAL/JALR (user's future scope). Option 3: ignore the check (not advised).
## 7. Why edited
The full flow stops on undriven wires. In simulation the undriven jump was false anyway.
## 8. How edited
Three lines inserted in riscv.v after the declaration of branch_imm_address_jump.
## 9. Result
Simulation unchanged. Not yet known whether the full flow passes stage 8.
## 10. Open / unverified points
Corrected bubble sort copy not re-run on this RTL. Full flow not re-run. JAL/JALR still not implemented (decoder not checked).
