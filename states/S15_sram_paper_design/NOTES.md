## 1. State
S15 paper design for the SRAM macros. Based on S14 (259157d). RTL and tests untouched. Nothing is decided.
## 2. Goal of this step
Write down, before any code, how the pipeline would use synchronous macros at full speed (no stall).
## 3. What was run
Read ex_mem_register.v, memory_stage.v, program_counter.v and the macro model, read-only. No tool was run.
## 4. Evidence
The macro captures the address at the rising edge and reads at the falling edge (model lines 50, 69, 84, 100). riscv.v lines 344 to 385: the EX/MEM input side is ex_alu_result, forwarded_store_data, ex_mem_write; mem_stage today gets mem_alu_result, mem_store_data, mem_mem_write. The EX/MEM register has no enable input.
## 5. Difficulty
The macros are synchronous: they take the address at one rising edge and give the data after the next falling edge. The core memories answer in the same cycle, so a direct swap would deliver the data one cycle late.
## 6. Options
A: stall every load and store by one cycle (simple, slower). B: feed each macro from the input side of the pipeline register, full speed (chosen by the user: no compromise; timing unverified).
## 7. Why edited
Nothing was edited. This state only records the plan.
## 8. How edited
No file was edited. The planned wiring, on paper only: the data macro gets its address from ex_alu_result, its store data from forwarded_store_data and its write enable from ex_mem_write. The instruction macro gets its address from a new wire next_pc (base_pc on reset, the branch address if a branch is taken, otherwise pc + 4, and pc itself on a stall), reads on the read-only port 1 and is loaded through port 0.
## 9. Result
A written plan only. Nothing was built or simulated.
## 10. Open / unverified points
Timing of ex_alu_result and forwarded_store_data against the macro setup time (0.103 ns) is unknown. A store would write one cycle earlier than today, which the Gate 1 simulation must test. Fetching words needs pc[1:0] = 0 (alarm planned). Not chosen yet: which 1 KB macro for instructions, how to build 4 KB of data memory from the 2 KB macros, die size, macro positions and halo. The macro model needs a timescale wrapper. The output of a macro before its first read was not examined.
