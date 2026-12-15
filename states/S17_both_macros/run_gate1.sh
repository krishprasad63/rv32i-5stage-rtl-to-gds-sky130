#!/bin/bash
# S17: run every testbench with both macros (copies in rtl_copy).
ROOT=/foss/designs/rv32i_rtl2gds; OUT=$ROOT/states/S17_both_macros/reports; CP=$ROOT/states/S17_both_macros/rtl_copy
MAC=$CP/sky130_sram_1kbyte_1rw1r_32x256_8.v
MAC2=$CP/sky130_sram_2kbyte_1rw1r_32x512_8.v
mkdir -p "$OUT/logs" /tmp/s17; cd "$ROOT/Design Sources" || exit 1
DESIGN=$(ls *.v | grep -v '^tb_' | grep -v -x -e program_counter.v -e fetch_stage.v -e instruction_memory.v -e riscv.v -e memory_stage.v)
: > "$OUT/summary.txt"
for tb in ../Testbenches/*.v tb_blt.v tb_compare_swap.v; do
  name=$(basename "$tb" .v)
  [ -f "$ROOT/states/S17_both_macros/tests_copy/$name.v" ] && tb="$ROOT/states/S17_both_macros/tests_copy/$name.v"
  if iverilog -g2012 -s "$name" -o "/tmp/s17/$name.vvp" $DESIGN $CP/program_counter.v $CP/fetch_stage.v $CP/instruction_memory_sram.v $CP/riscv.v $CP/memory_stage_sram.v $MAC $MAC2 "$tb" > "$OUT/logs/$name.compile.log" 2>&1; then
    timeout 120 vvp "/tmp/s17/$name.vvp" > "$OUT/logs/$name.run.log" 2>&1; rc=$?
    if [ $rc -eq 124 ]; then res=TIMEOUT; elif grep -q FAIL "$OUT/logs/$name.run.log"; then res=FAIL
    elif grep -q PASS "$OUT/logs/$name.run.log"; then res=PASS; else res="NO VERDICT"; fi
  else res="COMPILE ERROR"; fi
  printf "%-26s %s\n" "$name" "$res" | tee -a "$OUT/summary.txt"
done
echo -----; cut -c28- "$OUT/summary.txt" | sort | uniq -c
