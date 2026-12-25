echo "== memory model warnings in tb_add, first run" ; grep -h WARNING gls/net/tb_add.log | sort | uniq -c | head -3
echo "tests that differed: $(grep -c 'different [1-9]' gls/all.out), by more than 1 cycle: $(grep -cE 'different ([2-9]|[1-9][0-9])' gls/all.out), identical: $(grep 'different 0 unknown 0' gls/all.out | awk '{print $1}' | tr '\n' ' ')"
cp gl.v gl_first.v ; sed 's/wire #1 reset = `D.reset ;/wire #1 reset = `D.reset | ~`D.fetch_enable ;/' gl_first.v > gl.v ; echo "changed lines $(diff gl_first.v gl.v | grep -c '^>')"
echo "== all tests again, reset held until the program is loaded $(date +%T)"
bash gls.sh $(python3 -c "import json,glob;print(json.load(open(glob.glob('runs/W_reh/*stapostpnr*/state_out.json')[0]))['nl'])") net2 gls/all.txt > gls/all2.out ; cp gl_first.v gl.v
grep -vE 'different 0 unknown 0 memory 0$' gls/all2.out | head -14 | cut -c1-150
awk '/GL cycles/ {t++ ; c += $(NF-6) ; d += $(NF-4) ; u += $(NF-2) ; m += $NF} END {print "TOTAL tests compared " t ", clock cycles " c ", different " d ", unknown " u ", memory words different " m}' gls/all2.out
