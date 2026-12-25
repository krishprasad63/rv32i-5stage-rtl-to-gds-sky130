## 1. State
S33, built on S32 (8b754fb). Same GDS as S27. Only the Magic DRC setting changed.
## 2. Goal of this step
A flow run that shows Magic DRC 0 while checking as much as possible, not only our own logic as in S28.
## 3. What was run
librelane --only Magic.DRC from the S27 state, 3 min 37 s. mk.py builds views/ (291 PDK .mag cells) with the two memory arrays replaced by empty placeholders (abs/).
## 4. Evidence
Clean run: No errors found, magic__drc_error__count 0. Control run with one error planted in the flip-flop cell: 870 errors. See reports/.
## 5. Difficulty
First tries gave a false 0 or kept the array, because Magic found the same cell in two folders. Fixed by keeping all cells in one folder.
## 6. Options
Whole macros excluded (S28), only the arrays excluded (chosen), or memory from flip-flops (too large, S10).
## 7. Why edited
The arrays use foundry SRAM rules that the open rule file does not have (S32).
## 8. How edited
MAGIC_DRC_MAGLEFS in config.json lists the files in views/. No GDS, RTL, placement or routing change.
## 9. Result
Magic DRC 0 on the full chip with only the foundry memory arrays excluded. Without this setting the count is still 13,628,038 (S27).
## 10. Open points
SRAM logic was checked from .mag views, not GDS. Spacing between the arrays and their neighbours is not checked. Slew, cap and antenna are next.
