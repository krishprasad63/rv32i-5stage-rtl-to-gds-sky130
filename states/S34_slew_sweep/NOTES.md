# S34 clean final layout: slew, capacitance, fanout and antennas to 0

## 1. State
S34, folder states/S34_slew_sweep, parent S33 (5926bad), 2026-12-25. Working copy only, the original repository is untouched.

## 2. Goal of this step
Bring the open violations of S24 to S27 (3,209 slew, 207 capacitance, 85 fanout, 10 antenna nets) to 0, meet setup and hold at the slow, typical and fast corners, and keep Magic DRC (S33 setting), KLayout DRC and LVS at 0.

## 3. What was run
Test layouts K to X, each routed in 3 passes, extracted and timed at 9 corners (scripts lay*.sh, mk*.py, fix*.tcl). Then final.sh: final routing with up to 4 antenna rounds, netlist simulation, GDS, Magic DRC, KLayout DRC, LVS and GDS compare. final.sh ran from 18:36 to 19:08 IST. It first tried layout X (two memory drivers moved closer), which ended with one wire at fanout 11 and 3 antenna nets, so it used layout W.

## 4. Evidence
reports/ (9 corner table, antennas, DRC, LVS, netlist simulation, metrics, picture, GDS read messages), final/riscv.gds.gz, old_tests.json (numbers of all test layouts), outputs pasted in the chat on 2026-12-25.

## 5. Difficulty
(1) The flow assumed wires 2.5 times lighter than the extracted ones (0.078 against 0.193 fF/um), so repair stopped too early. (2) The slow corner missed 50 ns by 27 ns: the multiplier was a chain of 32 adders, and delay cells had been placed as normal buffers (at least 226). (3) The 34 active SRAM address pins have a slew limit of 40 ps, which a single buffer does not meet on a slow chip. (4) Antenna diodes count as fanout and load. (5) OpenROAD crashed after diodes were deleted, because their numbering then had gaps.

## 6. Options
Original RTL with other settings (K to Q, slow corner fails), synthesis strategy DELAY 1 (worse, -29.29 ns before layout), multiplier as A * B, or one multiplier line rewritten. The last two give the same timing before layout.

## 7. Why edited
The one-line rewrite keeps the shift and add structure and lets synthesis merge 30 adders into one tree: slow corner before layout from -4.39 to +23.41 ns, 12,796 to 11,877 cells. The clock target stays 50 ns.

## 8. How edited
mul/V1/shift_add_mul.v (copy): product = product + (multiplier[0] ? multiplicand : 64'b0); replaces the if statement. Layout: measured wire values, repair at 3 corners, delay cells excluded, a three stage driver (buf_16, clkinv_16, clkinv_16) beside each active SRAM address pin, clk pin on the top edge, weak drivers on long wires replaced, groups of antenna diodes replaced by a buffer, clock wires limited to 300 um.

## 9. Result
All final checks 0: Magic DRC (S33 setting), KLayout DRC, LVS, GDS compare, illegal overlaps, routing errors, antennas, disconnected pins, power grid, slew, capacitance and fanout. Timing passes at 9 corners with a 50 ns clock: worst setup slack +18.37 ns (max_ss), typical +21.20 ns (max_tt), worst hold slack +0.041 ns (min_ff). Changed line: SAT proof passed, 200,000 random pairs equal. Routed netlist against the original core: 34 tests, 0 different. A planted wrong gate was caught in 5 of 5 programs. Size: die 1.55 mm2, 1,276 flip-flops, 1,651 antenna diodes, 1.24 m of wire, 6.24 mW at the typical corner, GDS 59 MB (11.1 MB compressed).

## 10. Open points
LVS treats the SRAM macros as black boxes. Magic DRC leaves out the two foundry memory arrays (S33), and spacing at their edges is not checked. The SRAM timing model exists only for the typical corner. Two SRAM address pins are close to their limit (39.7 and 39.5 of 40 ps, measured before the final routing, which still passed). Magic prints 560 read messages for cells of the foundry memories and of the PDK I/O pad library, which this chip does not use. S27 printed the same 63 kinds, none is new (reports/gds_read_messages.txt). Hold reset while a program is loaded. Correction to S29: detours are a minor cause (24 of 15,528 nets have wire over 1.8 times their span), weak drivers were the main one.
