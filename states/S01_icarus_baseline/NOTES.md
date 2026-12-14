# S01 – Icarus Baseline (untouched RTL)

## 1. State
- State: S01 – Icarus Baseline
- Date: 2026-12-14
- Git tag: S01
- Based on: S00 Reference Baseline (RTL identical to 271d8bd)

## 2. Goal of this step
Run all 29 testbenches of the original repository with Icarus Verilog, without changing any RTL or testbench, and record which pass. This is the functional reference for every later state.

## 3. What was run
- states/S01_icarus_baseline/run_all_tbs.sh (iverilog -g2012 with the design files of "Design Sources" and one testbench at a time, then vvp; logs in reports/logs/, one line per test in reports/summary.txt)
- Read-only probe: probes/probe_bubble_v2.v, compiled as a second top module next to tb_bubble_sort_v2 (prints loads, stores and taken branches; changes nothing)
- Container: IIC-OSIC-TOOLS 2026.11

## 4. Evidence
Screenshots are kept in the project evidence index, not in this repository (entries for tb_forwarding, the 29-test summary, the bubble-sort logs, the stall count, the probe output, the offset check and the logs of the four no-verdict tests).

## 5. Difficulty
- tb_bubble_sort_v2 printed FAIL (final memory 50, 20, 30, 10, 40 instead of 10, 20, 30, 40, 50) while tb_bubble_sort with NOPs passed.
- Four testbenches (tb_branch_loop, tb_fibonacci, tb_riscv, testing_loop) have no PASS/FAIL check and only print values.
- A tag S01 was first pushed by mistake on commit ae541ec (commands were pasted in the container terminal instead of the host terminal). It was deleted locally and on GitHub, then created again on the real S01 commit.

## 6. Options
- User's reading: the missing NOPs in v2 expose a hardware problem.
- Possible causes considered: (a) hardware hazard or flush bug, (b) wrong hand-encoded instruction in the test program, (c) too few simulated cycles.
- Method chosen: read the log (10 stall cycles as expected, first stall matches the expected timeline), then a read-only probe (taken branch to target 92 instead of 100, followed by the swap stores).

## 7. Why edited
No RTL file and no existing testbench was edited.

## 8. How edited
Nothing edited. Added only: run_all_tbs.sh, probes/probe_bubble_v2.v, reports/ (logs and summary.txt).

## 9. Result
- 24 PASS, 1 FAIL, 4 NO VERDICT.
- The 4 no-verdict tests were read by hand and are correct (x1 = 4 for testing_loop and tb_branch_loop; x1 = 55, x2 = x3 = 89, x4 = 0 for tb_fibonacci; x1 = 5, x2 = 10, x3 = 15 for tb_riscv).
- The FAIL is caused by the test program: bge x13,x12 at address 88 is encoded 32'h00C6D263 (offset 4) instead of 32'h00C6D663 (offset 12). Verified by decoding both constants. Confirmed in S02 with a corrected copy of the test.

## 10. Open / unverified points
- Only Icarus was used; the original verification was in Vivado.
- Stall and forwarding behaviour was inspected in detail only for tb_bubble_sort_v2.
- tb_riscv shows unknown (x) instruction words for memory slots it never loads; harmless in simulation.
- Container default PDK is ihp-sg13g2, not sky130; sky130 must be used by path (/foss/pdks/sky130A).
