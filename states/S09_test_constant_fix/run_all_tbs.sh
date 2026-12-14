#!/bin/bash
# S01: compile and run every testbench with Icarus on the untouched design.
ROOT=/foss/designs/rv32i_rtl2gds
OUT=$ROOT/states/S09_test_constant_fix/reports
mkdir -p "$OUT/logs" /tmp/s01
cd "$ROOT/Design Sources" || exit 1
DESIGN=$(ls *.v | grep -v '^tb_')
: > "$OUT/summary.txt"
for tb in ../Testbenches/*.v tb_blt.v tb_compare_swap.v; do
  name=$(basename "$tb" .v)
  if iverilog -g2012 -s "$name" -o "/tmp/s01/$name.vvp" $DESIGN "$tb" > "$OUT/logs/$name.compile.log" 2>&1; then
    timeout 120 vvp "/tmp/s01/$name.vvp" > "$OUT/logs/$name.run.log" 2>&1
    rc=$?
    if [ $rc -eq 124 ]; then res="TIMEOUT"
    elif grep -q "FAIL" "$OUT/logs/$name.run.log"; then res="FAIL"
    elif grep -q "PASS" "$OUT/logs/$name.run.log"; then res="PASS"
    else res="NO VERDICT"; fi
  else
    res="COMPILE ERROR"
  fi
  printf "%-26s %s\n" "$name" "$res" | tee -a "$OUT/summary.txt"
done
echo "-----"
cut -c28- "$OUT/summary.txt" | sort | uniq -c
