## 1. State
S16 Gate 1 for the instruction memory macro. Based on S15 (dc7e378). The existing RTL, tests and PDK files are untouched; every change is a copy inside this folder.
## 2. Goal of this step
Check in simulation that the 1 KB macro can replace the instruction memory at full speed, before any synthesis.
## 3. What was run
run_gate1.sh (29 tests, Icarus, with copies of program_counter and fetch_stage, the new instruction_memory_sram and a copy of the macro model), an experiment with two copied tests, and the S14 verdict script.
## 4. Evidence
First run: 29 COMPILE ERROR (the macro model declares mem after using it). After moving the declaration in a copy: 23 PASS, 2 FAIL (tb_loop_blt, tb_compare_loop), 4 NO VERDICT. tb_loop_blt ended with x1 = 1, x2 = 0, x3 = 123 (expected 5, 5, 123). With reset <= 0 and fetch_enable <= 1 in copies of the two tests, both PASS. Final run: 25 PASS, 4 NO VERDICT, and the S14 script gave 4 PASS, exit 0.
## 5. Difficulty
First, Icarus rejects the model: mem is used in a $display before it is declared. Second, two tests release reset at the exact clock edge, and with the macro the instruction at address 4 was skipped.
## 6. Options
For the first: fix a copy of the model (chosen) or use another simulator. For the second: change the two tests to a non-blocking release (chosen as an experiment) or change the design. The user guessed yes for both tests passing.
## 7. Why edited
Only copies were edited, so the original design, the original tests and the PDK model stay untouched.
## 8. How edited
New instruction_memory_sram.v (15 lines). A next_pc output in the copy of program_counter. Four changed places in the copy of fetch_stage. In the copy of the macro model, the mem declaration moved to line 42. Two copied tests in tests_copy. run_gate1.sh (18 lines).
## 9. Result
With these copies, all 29 tests have a pass verdict in simulation: 25 PASS plus the 4 tests judged by the S14 script.
## 10. Open / unverified points
The reset explanation is supported by one experiment, not proven. Nothing was synthesized. A write and a read of address 0 at 35 ns gave a model warning during loading, not looked into. Timing of next_pc against the macro setup (0.103 ns) is unknown. The data memory is still the original arrays. Loads at multiples of 4 and pc[1:0] were not checked. The two test copies and the new files are not yet part of the main design.
