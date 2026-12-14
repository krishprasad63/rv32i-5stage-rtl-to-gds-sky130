# S02 – Testbench Offset Fix (RTL untouched)

## 1. State
- State: S02 – Testbench Offset Fix
- Date: 2026-12-14
- Git tag: S02
- Based on: S01 Icarus Baseline (commit dfc6b77)

## 2. Goal of this step
Show that the only FAIL of S01 (tb_bubble_sort_v2) comes from the test program and not from the processor, by running a corrected copy of that test.

## 3. What was run
- sed made a copy of Testbenches/tb_bubble_sort_v2.v with the constant 00C6D263 replaced by 00C6D663 and the module renamed tb_bubble_sort_v2_fixed
- diff of original and copy (3 changed lines)
- iverilog -g2012 -s tb_bubble_sort_v2_fixed with the design files, then vvp
- Container: IIC-OSIC-TOOLS 2026.11

## 4. Evidence
Screenshots are kept in the project evidence index, not in this repository (the grep and diff of the copy, and the run of the corrected test).

## 5. Difficulty
tb_bubble_sort_v2 failed in S01: the bge x13,x12 at address 88 branched to 92 instead of 100, so the swap stores ran even when no swap was needed.

## 6. Options
- User's prediction: the corrected test passes.
- Alternative considered: change the RTL (hazard or flush logic). Rejected, because the evidence shows the processor followed the instruction it was given.

## 7. Why edited
The instruction constant in the test program encodes branch offset 4; the intended offset is 12 (target NO_SWAP at address 100). Verified by decoding both constants.

## 8. How edited
- New file: states/S02_testbench_fix/tests/tb_bubble_sort_v2_fixed.v
- Command: sed -e 's/00C6D263/00C6D663/' -e 's/tb_bubble_sort_v2/tb_bubble_sort_v2_fixed/g' Testbenches/tb_bubble_sort_v2.v
- The original Testbenches/tb_bubble_sort_v2.v is unchanged on purpose. No RTL file was edited.

## 9. Result
MEM[0..4] = 10, 20, 30, 40, 50 and RESULT : PASS. The NOP-free bubble sort passes on the untouched processor.

## 10. Open / unverified points
- The original tb_bubble_sort_v2.v still contains the wrong constant; whether to correct it in the main repository is left to the user.
- Only Icarus was used; the original verification was in Vivado.
