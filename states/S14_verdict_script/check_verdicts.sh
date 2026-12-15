#!/bin/bash
# usage: check_verdicts.sh <logs folder>
D="$1"; F=0
chk() { t="$1"; shift; ok=1
  for p in "$@"; do grep -qE "$p" "$D/$t.run.log" || ok=0; done
  if [ $ok = 1 ]; then echo "PASS $t"; else echo "FAIL $t"; F=1; fi; }
chk testing_loop "^FINAL x1 = 4[[:space:]]*$"
chk tb_branch_loop "^FINAL x1 = 4[[:space:]]*$"
chk tb_fibonacci "^x1 = 55[[:space:]]*$" "^x2 = 89[[:space:]]*$" "^x3 = 89[[:space:]]*$" "^x4 = 0[[:space:]]*$"
chk tb_riscv "00000005[[:space:]]+x1[[:space:]]+1" "0000000a[[:space:]]+x2[[:space:]]+1" "0000000f[[:space:]]+x3[[:space:]]+1"
exit $F
