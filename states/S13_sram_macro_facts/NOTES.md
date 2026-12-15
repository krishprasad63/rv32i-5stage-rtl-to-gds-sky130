# S13 SRAM macro facts and flow requirements (notes only)

## 1. State
Tag S13, parent S12 (480cba8). Notes only: no RTL, test, config or run was changed.

## 2. Goal of this step
Before any SRAM change, read what the macros and the flow require, so that nothing unverified surprises us in a multi-hour run.

## 3. What was run
Only read-only commands (ls, zcat, grep, sed, awk) in the container terminal on 2026-12-15, about 07:55 to 10:25 UTC. No EDA tool was run and no file was changed.

## 4. Evidence (user screenshots, logged by the documents thread)
Macro model (sky130_sram_1kbyte_1rw1r_32x256_8.v): inputs registered at posedge clk0/clk1 (lines 50, 69); the read happens at negedge: dout0 <= #(DELAY) mem[addr0_reg] (lines 84-103), dout1 likewise (108-111); DELAY = 3, T_HOLD = 1. Ports: clk0, csb0, web0, wmask0[3:0], addr0, din0, dout0; read-only port 1: clk1, csb1, addr1, dout1 (active-low csb/web).
Timing file of the 2 KB macro (typical corner only): time_unit 1 ns; cell_rise 0.383 / 0.412 / 0.529; setup 0.103; hold -0.056; minimum_period 1.956 and min_pulse_width 0.978 (both clk0 and clk1); area 284538.474 um2; fall_power 13.8084 (unit not checked).
Macros present: sky130_sram_1kbyte_1rw1r_32x256_8, sky130_sram_1kbyte_1rw1r_8x1024_8, sky130_sram_2kbyte_1rw1r_32x512_8 (typical corner file only) and sram_1rw1r_32_256_8_sky130 (7 corner files: FF, SS, TT 0C/25C/100C, TT 1.7V/1.9V). The last one is a second 1 KB macro. All four have a LEF.
LEF of the 2 KB macro: obstructions on met1, met2, met3, met4. Power pins: vccd1 (POWER), vssd1 (GROUND). Design nets in S10: VPWR and VGND (PSM-0040 lines of stage 21); VDD_NETS and GND_NETS were null.
LibreLane code (python3.12 dist-packages/librelane): Macro class needs at least one GDS and one LEF; lib is a dict of corner wildcards to file lists (fnmatch); get_timing_files warns "No libs found for macro X at corner Y. The module will be black-boxed." and skips the macro for that corner; filter_views itself is silent; EXTRA_LIBS is read at every corner (io.tcl); synthesis asks macro views by priority (header, netlist, lib) and reads them as empty boxes, at DEFAULT_CORNER = nom_tt_025C_1v80; macro placement is by hand (MACROS instance location or MACRO_PLACEMENT_CFG, step skipped if both are None); PDN_MACRO_CONNECTIONS entry format: <instance_rx> <vdd_net> <gnd_net> <vdd_pin> <gnd_pin>.
Core RTL: program_counter.v resets pc to base_address, a taken branch loads imm_address, else pc + 4, all only when enable && pc_write. instruction_memory.v reads 4 bytes at any byte address; memory_stage.v reads Memory[alu_result[11:2]] combinationally.
Tests: all 29 start at base_pc 0 (27 files in Testbenches plus tb_blt.v and tb_compare_swap.v in Design Sources). 65 timescale lines, all 1ns/1ps; the macro model has no timescale line.

## 5. Difficulty
S10 stopped at global routing with congestion (164% demand); 97% of the flops are the memory arrays. SRAM macros are a candidate fix, but their read is synchronous (falling edge) while the core reads combinationally.

## 6. Options
Nothing is decided; the user calls SRAM only an opinion. To decide later: which memories get macros (data only, or both), which 1 KB macro for instructions, the timing key for one-corner macros (a wildcard for all corners, or typical only with warnings), and how the pipeline gets its address one stage earlier.

## 7. Why edited
Nothing edited. This state only saves facts.

## 8. How edited
Only this NOTES.md was added.

## 9. Result
The list of open facts is closed except for the points below. User predictions: read delay about 5 ns (actual about 0.4 ns); minimum period under 10 ns (actual 1.956 ns, right); macro blocks up to met4 (right); the two 1 KB macros are one macro (wrong, two different cells); synthesis gets macros as empty boxes (right).

## 10. Open / unverified points
- The RTL change for one-cycle reads is not designed.
- Die size, macro coordinates and halo are not chosen.
- Branch offsets multiple of 4: to be checked by an alarm in the first simulation.
- Macro model needs a wrapper that sets timescale 1ns/1ps before including it (to test).
- Pins, size and behaviour of sram_1rw1r_32_256_8_sky130 are not read; the 1 KB size of sky130_sram_1kbyte macros is from memory (479.78 x 397.5 um, not rechecked).
- What OpenROAD does with a macro black-boxed at a corner is read from the message only.
- Unit of fall_power not checked.
