R=/foss/designs/rv32i_rtl2gds ; T=$R/states/S17_both_macros ; mkdir -p gls/rtl
python3 - <<'PY'
import glob, json, os, shutil
v = [f for f in json.load(open('runs/P/resolved.json'))['VERILOG_FILES'] if 'sky130_sram' not in f]
for f in v: shutil.copyfile(f, 'gls/rtl/' + os.path.basename(f))
q = glob.glob('/foss/designs/rv32i_rtl2gds/states/S17_both_macros/rtl_copy/sky130_sram_*.v')
for f in q: open('gls/rtl/' + os.path.basename(f), 'w').write(open(f).read().replace('VERBOSE = 1', 'VERBOSE = 0'))
print(len(v), 'design files as used for synthesis,', len(q), 'memory models')
PY
for f in $R/Testbenches/*.v "$R/Design Sources/tb_blt.v" "$R/Design Sources/tb_compare_swap.v" ; do c=$T/tests_copy/$(basename "$f") ; if [ -f "$c" ] ; then echo "$c" ; else echo "$f" ; fi ; done > gls/tests.txt
cat > gls/step.v <<'V'
module step(input [63:0] p, input [63:0] x, input m, output ok) ;
  wire [63:0] a = m ? p + x : p ; wire [63:0] b = p + (m ? x : 64'b0) ; assign ok = (a == b) ;
endmodule
V
echo "== 0 proof that the changed line equals yours for every possible number" ; timeout 100 yosys -Q -T -p 'read_verilog gls/step.v ; proc ; sat -verify -prove ok 1 step' 2>&1 | grep -E 'proof finished|ERROR' || echo "no answer in 100 s"
python3 rnd.py ; ls gls/tb_rand_*.v > gls/rand.txt ; head -1 gls/rand.txt > gls/first.txt ; cat gls/tests.txt gls/rand.txt > gls/all.txt
NL=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['nl'])" $1) ; ls -la "$NL" | awk '{print "netlist", $NF, $5, "bytes"}'
echo "== 1 first random program $(date +%T)" ; bash gls.sh $NL net gls/first.txt | tee gls/first.out
if grep -q 'GL cycles' gls/first.out ; then
echo "== 2 all $(wc -l < gls/all.txt) tests $(date +%T)" ; bash gls.sh $NL net gls/all.txt > gls/all.out
grep -vE 'different 0 unknown 0 memory 0$' gls/all.out | head -14 | cut -c1-150
awk '/GL cycles/ {t++ ; c += $(NF-6) ; d += $(NF-4) ; u += $(NF-2) ; m += $NF ; if (/PASS/) p++ ; if (/FAIL/) f++} END {print "TOTAL tests compared " t ", clock cycles " c ", different " d ", unknown " u ", memory words different " m " | tests saying PASS " p + 0 ", FAIL " f + 0}' gls/all.out
echo "== 3 control, one wrong gate planted $(date +%T)" ; awk '/sky130_fd_sc_hd__nand2_1 / && ++k == 60 {sub(/nand2_1/, "nor2_1") ; print "planted" > "gls/planted.txt"} {print}' $NL > gls/planted.v ; cat gls/planted.txt
bash gls.sh gls/planted.v bad gls/rand.txt | grep -v GLDIFF ; fi
