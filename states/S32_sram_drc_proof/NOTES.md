## 1. State
S32, built on S31 (fd4063d). Tests and reading only. No RTL, config or layout changed.
## 2. Goal of this step
Find the cause of the 13,628,038 Magic DRC errors of S27, which S31 only believed (about 90 percent) to be a rule mismatch.
## 3. What was run
Magic DRC on single PDK SRAM cells and sections (from .mag and from GDS), and position counts on the S27 report. Scripts are in scripts/.
## 4. Evidence
One bitcell alone gives 404 errors, same from .mag and GDS. 13,627,392 errors lie inside the memory arrays, 646 outside. Ten assembled logic sections of the 1 KB macro give 0 (.mag). See reports/.
## 5. Difficulty
The 646 outside are all "Can't overlap those layers". The 164 in the 1 KB macro sit on well tap contact_28: GDS 164 of 164 with errors, .mag 0 of 164.
## 6. Options
Edit the macro (rejected, foundry cell), load .mag views (rejected, the bitcell fails there too), or explain and record the errors (chosen).
## 7. Why edited
Nothing edited. The errors are not in our logic or routing, so there is nothing of ours to repair.
## 8. How edited
Not applicable.
## 9. Result
Explained: foundry bitcell checked with normal rules (13,627,392) and a Magic GDS reading effect on well taps (646). OpenLane OpenRAM tutorial and the OpenRAM SkyWater 130nm paper agree on special SRAM rules. Not "DRC clean".
## 10. Open points
The 482 tap errors in the 2 KB macros match by message and size only. The foundry SRAM rules were never run on this chip. Slew, cap and antenna items from S29 stay open.
