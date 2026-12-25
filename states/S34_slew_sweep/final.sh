L=$PWD/runs ; export TZ=IST-5:30 ; now() { date +%H:%M ; } ; stop() { echo "STOPPED at $(now): $1" ; exit ; } ; lib() { T=$1 ; shift ; timeout $T librelane "$@" ; }
trap 'kill $V 2> /dev/null' EXIT
[ -e $L/X_gpl ] && stop "runs/X_gpl exists already, nothing was run"
[ $(df -m . | awk 'END {print $4}') -lt 9000 ] && stop "less than 9 GB of free disk, nothing was run"
python3 mk7.py X W "{}" && python3 fin.py W && python3 fin.py X || stop "nothing was run"
echo "== 1 layout X, $(now)" ; mkdir -p $L/X_gpl $L/X/99-openroad-stamidpnr-3 ; S=W ; I=$(ls $L/W_reh/*detailedrouting/state_out.json)
ODB=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['odb'])" $I) OUT=$L/X_gpl/fix.odb TAG=X1 LOG=$(ls $L/W_margin/*stapostpnr*/*/sta.log | tail -1) timeout 120 /foss/tools/openroad-librelane/bin/openroad -exit -no_splash fix3.tcl > $L/X_gpl/fix.log 2>&1
grep '^FIX' $L/X_gpl/fix.log || tail -3 $L/X_gpl/fix.log
python3 -c "import json,sys;s=json.load(open(sys.argv[1]));s['odb']=sys.argv[2]+'.odb';json.dump(s,open(sys.argv[2]+'.json','w'))" $I $L/X_gpl/fix
lib 400 X_p.json --from OpenROAD.ResizerTimingPostGRT --to OpenROAD.STAMidPNR-3 --with-initial-state $L/X_gpl/fix.json --run-tag X_p1 > X_p1.log 2>&1
if E=$(ls $L/X_p1/*stamidpnr-3/state_out.json 2> /dev/null) ; then
  cp $E $L/X/99-openroad-stamidpnr-3/ ; for c in tt ss ff ; do lib 90 X_$c.json --only OpenROAD.STAMidPNR-3 --with-initial-state $E --run-tag X_${c}1 > X_${c}1.log 2>&1 ; done
  R=$(python3 cnt.py $L/X_tt1 $L/X_ss1 $L/X_ff1) ; echo "estimate at $(now): total $R"
  if [ ${R%% *} -le 15 ] ; then
    echo "== 2 rehearsal of X on real wires, $(now), about 13 minutes" ; python3 live.py $L/X_reh & V=$!
    lib 1500 X_reh.json --from OpenROAD.DetailedRouting --to OpenROAD.STAPostPNR --skip Checker.TrDRC --with-initial-state $E --run-tag X_reh > X_reh.log 2>&1 ; R=$?
    sleep 12 ; kill $V 2> /dev/null ; echo ; echo "rehearsal exit $R at $(now)"
    python3 judge.py $L/X_reh
    if python3 gate.py $L/X_reh pre ; then
      lib 400 X_margin.json --only OpenROAD.STAPostPNR --with-initial-state $(ls $L/X_reh/*rcx/state_out.json) --run-tag X_margin > X_margin.log 2>&1 ; python3 margin.py X && S=X
    fi
  fi
else grep -h -E 'ERROR|Signal' X_p1.log | head -4 | cut -c1-150 ; fi
[ $S = X ] && echo "LAYOUT X IS CLEAN with room to every limit, the long run uses X" || echo "LAYOUT X IS NOT GOOD ENOUGH, the long run uses W, which is already clean"
route() {
  python3 live.py $L/${S}_final & V=$! ; lib 7200 ${S}_final.json --from OpenROAD.DetailedRouting --to OpenROAD.STAPostPNR --with-initial-state $1 --run-tag ${S}_final > ${S}_final.log 2>&1 ; R=$?
  sleep 12 ; kill $V 2> /dev/null ; echo ; echo "routing exit $R at $(now)" ; grep -h ERROR ${S}_final.log | head -4 | cut -c1-150
}
echo "== 3 LONG RUN started $(now) from layout $S: final routing, about 25 to 65 minutes"
route $(ls $L/${S}_reh/*detailedrouting/state_out.json)
if ! grep -q 'Number of violations' $L/${S}_final/*detailedrouting/*.log ; then echo "The router could not go on from the rehearsal, it starts again from the unrouted layout" ; mv $L/${S}_final $L/${S}_tried ; route $L/$S/99-openroad-stamidpnr-3/state_out.json ; fi
A=$(ls $L/${S}_final/*stapostpnr*/state_out.json 2> /dev/null) || stop "routing did not finish cleanly"
python3 judge.py $L/${S}_final ; python3 gate.py $L/${S}_final || stop "not clean yet, the final checks were not started"
echo "== 4 routed netlist against your original core, $(now)" ; cp gl.v gl_first.v ; sed 's/wire #1 reset = `D.reset ;/wire #1 reset = `D.reset | ~`D.fetch_enable ;/' gl_first.v > gl.v
bash gls.sh $(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['nl'])" $A) net3 gls/all.txt > gls/all3.out ; cp gl_first.v gl.v ; grep -vE 'different 0 unknown 0 memory 0$' gls/all3.out | head -6 | cut -c1-150
awk '/GL cycles/ {t++ ; d += $(NF-4) ; u += $(NF-2) ; m += $NF} END {print "tests " t ", different " d ", unknown " u ", memory words different " m}' gls/all3.out
echo "== 5 GDS, DRC and LVS, $(now), about 20 to 35 minutes"
lib 4500 ${S}_final.json --from OpenROAD.IRDropReport --with-initial-state $A --run-tag ${S}_signoff > ${S}_signoff.log 2>&1 ; echo "final checks exit $? at $(now)"
grep -h ERROR ${S}_signoff.log | head -6 | cut -c1-150 ; python3 sign.py $(ls $L/${S}_signoff/final/metrics.json 2> /dev/null || ls -t $L/${S}_signoff/*/state_out.json | head -1)
