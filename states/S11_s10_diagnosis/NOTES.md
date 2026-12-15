# S11 - diagnosis of the S10 full-flow run

## 1. State
S11. Read-only analysis of the S10 run (states/S10_full_flow_after_fix/runs/s10_full, git-ignored, on the VM). No RTL, no config, no tool run in this state.

## 2. Goal of this step
Read as much of the 4 h 11 min run as possible before choosing the next change, so the next long run is not wasted.

## 3. What was run
Only read commands (ls, grep, sed, cat) in the container terminal, on the S10 run folder.

## 4. Evidence (values read from the reports; evidence IDs to be added by the documents thread)
- Run: sky130A, CLOCK_PERIOD 50 ns, IO_DELAY_CONSTRAINT 20, FP_CORE_UTIL 50, PNR_SDC_FILE null (generic SDC). Stopped by itself after 4 h 11 min at stage 39 (global routing), GRT-0116 (GRT_ALLOW_CONGESTION false).
- Stage times: synthesis 4:06; stages 01-34 about 21 min; CTS 10:19; stage 37 timing repair 1:41:31; stage 39 about 1:56 (derived by subtraction).
- Die: core 4,144,154 um2 = synthesis area 2,075,091 / 0.5. Stage 32 (repair_design, max_fanout 10) found 21,506 slew, 5,190 capacitance and 1,057 fanout violations and inserted 36,093 buffers (about +449,000 um2); utilization 64.2% at placement.
- Routing: demand 4,543,788 vs resource 2,771,495 = 163.95%; met1 152.88, met2 244.57, met3 104.96, met4 116.42, met5 98.73 percent; max H/V 43/71; total congestion 1,914,766. Capacity derated 31-47% on met2-met5 (GRT_ADJUSTMENT 0.3 plus blockages).
- Memories: 40,960 of 42,281 flip-flops = IMEM 8,192 + DMEM 32,768 bits (arithmetic). 32 nets out_store_data have fanout 1025. Clock net: 42,281 sinks, 4,234 clusters, 4,841 clock nets, latency 1.904 to 2.246 ns.
- Timing: stage 37 defines 9 corners. Its repair table (worst over corners): WNS -28.088 to -2.568 ns, TNS -5270.9 to -412.1, 187 endpoints left, RSZ-0062. Typical corner (nom_tt_025C_1v80): worst setup slack +10.787 ns at stage 36, +22.120 ns at stage 38, WNS 0; hold WNS 0, worst hold slack +0.307 ns.
- Critical path at typical corner: launch flop _216492_ = mem_wb_reg.out_mem_to_reg, capture flop _216502_ = id_ex_reg.out_alu_op[9] (netlist name), data arrival 29.643713 ns, required 51.764111 ns, slack 22.120398 ns. Cells on path: buf, xnor/xor, maj3, a21oi, o31a, or3, nand2, clkdlybuf4s25; no multiplexers in the top 15.
- Power (typical corner, default activity): total 88.58 mW; sequential 45.1%, clock 32.2%, combinational 22.7%, macro 0%.
- Logs: warning.log 500 lines, error.log 1 line; most warnings are STA-1171 (I/O pad library); 508 lint warnings; PDN: no instances for macro grid.

## 5. Difficulty
The first estimate of the timing miss was wrong: a mid-run table row (-19 ns) was read as the final one, then the repair table (worst corner) was compared with typical-corner reports. Resolved: the repair table is the worst over 9 corners. Several greps on guessed formats printed nothing and were replaced after reading real lines.

## 6. Options (user first)
Memory options: SRAM macros (user's leaning, stated as only an opinion), bigger die (lower FP_CORE_UTIL), smaller memories (user does not want to limit capacity), lower GRT_ADJUSTMENT (risky). Nothing decided.

## 7. Why edited
Nothing edited.

## 8. How edited
Nothing edited.

## 9. Result
Congestion is widespread (demand 164% of supply). The memory arrays are the largest block by every count (97% of flip-flops, 1025-load nets, most of the clock and power, about 60% of cell area as an estimate), but their share of the congestion is NOT measured. Typical-corner timing is met by 22 ns; the slow-corner estimate is about 52.6 ns (19 MHz), unverified. The critical path is the branch-flush path (hypothesis from RTL and cell types), not the multiplier.

## 10. Open / unverified points
- Share of congestion caused by the memories: not measured.
- Which corner gives -2.568 ns (assumed slow corner); the final signoff STA never ran.
- Endpoint _217541_ (worst at the end of the repair) not identified.
- Netlist shows id_ex_reg.out_alu_op[0..11] but the RTL declares [6:0]: unexplained.
- CTS-0099 "Sinks 42688" vs 42,281, and clock.rpt "Virtual: yes / Propagated: no": unexplained.
- The area share of the memories (about 60%) assumed a mux4 area from memory of the library.
- Not read yet: skew, checks, violator_list, min.rpt, placement logs, 508 lint warnings.
