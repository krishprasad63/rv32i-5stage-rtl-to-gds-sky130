## 1. State
S14 verdict script. Based on S13 (2bc3a73). RTL and tests untouched.
## 2. Goal of this step
Give the 4 tests with no verdict (testing_loop, tb_branch_loop, tb_fibonacci, tb_riscv) a PASS or FAIL.
## 3. What was run
Read the 4 test files, searched the S09 logs for the printed values, ran check_verdicts.sh on the S09 logs and on a folder that does not exist.
## 4. Evidence
S09 logs: testing_loop and tb_branch_loop FINAL x1 = 4. tb_fibonacci x1 = 55, x2 = 89, x3 = 89, x4 = 0. tb_riscv write-back x1 = 5, x2 = 0000000a, x3 = 0000000f. Script on S09 logs: 4 PASS, exit 0. On a missing folder: 4 FAIL, exit 1.
## 5. Difficulty
The 4 tests print values but no PASS or FAIL, so the Icarus regression listed them as NO VERDICT.
## 6. Options
A: edit the 4 test files so they print PASS or FAIL. B: a separate script that searches the saved logs for the expected values (chosen, the user suggested a text search).
## 7. Why edited
Nothing in the RTL or the tests was edited. A new script gives a verdict without touching them.
## 8. How edited
New file states/S14_verdict_script/check_verdicts.sh (11 lines). The function chk takes a test name and some patterns and prints PASS only if every pattern is found in that test's run.log. Usage: bash check_verdicts.sh <logs folder>.
## 9. Result
On the S09 logs: 4 PASS, exit 0. On a missing folder: 4 FAIL, exit 1. The 4 NO VERDICT tests now have a verdict.
## 10. Open / unverified points
The expected values are what the current design prints, so the script says unchanged, not proven correct by another method. It is not yet called from run_all_tbs.sh. The x1 = 5 line appears 3 times in the tb_riscv table, cause not checked.
