# S00 – Reference Baseline

## 1. State
- State: S00 – Reference Baseline
- Date: 2026-12-14
- Git tag: S00 (commit 008c884)
- Source: krishprasad63/riscv-rv32i-processor-mk2, commit 271d8bd (readme_updated), imported with full history (6 commits)

## 2. Goal of this step
Freeze the processor exactly as it was verified in Vivado, as the reference that every later state is compared against.

## 3. What was run
- git clone of the original repository into ~/eda/designs/rv32i_rtl2gds
- git remote rename origin upstream
- git remote set-url --push upstream NO_PUSH_TO_ORIGINAL (push to the original is blocked)
- git remote add origin https://github.com/krishprasad63/rv32i-5stage-rtl-to-gds-sky130.git
- git push -u origin main
No EDA tool has been run in this state.

## 4. Evidence
Screenshots are kept in the project evidence index, not in this repository.
- E001: new empty private repository on GitHub
- E002: clone of the original and git log (6 commits, top 271d8bd)
- E003: remotes, upstream push = NO_PUSH_TO_ORIGINAL
- E004: first push ([new branch] main -> main)

## 5. Difficulty
Two small git difficulties, no design difficulty:
- The first push needed the fine-grained access token to include the new repository.
- The first commit failed with "Author identity unknown"; user.name and user.email were then set for this repository only.
Expected difficulties for later states (from reading the code, not yet verified with tools):
- Instruction memory (1024 x 8) and data memory (1024 x 32) are register arrays with asynchronous read; the register file (32 x 32) is inlined in riscv.v.
- shift_add_mul is a single-cycle combinational 32 x 32 multiplier in the EX stage.
- The EX path runs through forwarding mux, ALU and branch compare to the PC in one cycle.

## 6. Options
Not applicable.

## 7. Why edited
No design file was edited.

## 8. How edited
No design file was edited. Only states/S00_reference_baseline/ was added.

## 9. Result
Repository copy created and pushed. RTL identical to 271d8bd.

## 10. Open / unverified points
- The testbenches were written for Vivado; they have not yet been run with Icarus Verilog.
- register_file.v, write_back_stage.v and writeback_stage.v are not instantiated (from reading the code).
- tb_blt.v and tb_compare_swap.v are in Design Sources/, not in Testbenches/.
- Note: tag S00 points to commit 008c884, whose NOTES.md contained only section 4 (pasting mistake). The complete notes were added in the next commit.
