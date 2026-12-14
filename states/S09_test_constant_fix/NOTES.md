## 1. State
S09 Test constant fixed in Testbenches/tb_bubble_sort_v2.v. Based on S08. RTL not touched.
## 2. Goal of this step
Remove the FAIL that every run since S01 carried, by correcting the test program itself.
## 3. What was run
Python script replaced 00C6D263 with 00C6D663 (one line, address 88, bge x13, x12, NO_SWAP). Re-ran all 29 testbenches in Icarus (container) with a copy of run_all_tbs.sh writing to this folder. Compared logs with S08 using diff -rq.
## 4. Evidence
git diff --stat: 1 file changed, 1 insertion, 1 deletion. Verdicts: 25 PASS, 4 NO VERDICT, no FAIL. diff -rq vs S08: only tb_bubble_sort_v2.run.log differs.
## 5. Difficulty
The test program branched with offset 4 instead of 12 (S01, S02 evidence). The hardware was not at fault.
## 6. Options
Edit the original test (chosen now, in its own state; the user's decision) or keep the corrected copy from S02 only.
## 7. Why edited
Remove the known FAIL so that a FAIL in later runs means something new.
## 8. How edited
Python script with an assert (exactly one occurrence), line endings preserved.
## 9. Result
25 PASS, 4 NO VERDICT. Old version stays in git history at tags S01 to S08.
## 10. Open / unverified points
4 tests still have no verdict (next state). Full flow not re-run since S07.
