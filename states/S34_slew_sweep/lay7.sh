N=$1 ; B=$2 ; L=$PWD/runs ; OR=/foss/tools/openroad-librelane/bin/openroad ; python3 mk7.py $N $B "$3" || exit ; mkdir -p $L/${N}_gpl
edit() { ODB=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['odb'])" $2) OUT=$3.odb TAG=$4 timeout 90 $OR -exit -no_splash $1 > $3.log 2>&1 ; grep -E '^(DIODE|FIX)' $3.log || { tail -3 $3.log ; return 1 ; }
  python3 -c "import json,sys;s=json.load(open(sys.argv[1]));s['odb']=sys.argv[2]+'.odb';json.dump(s,open(sys.argv[2]+'.json','w'))" $2 $3 ; }
echo "== 0 worst hold path in $B" ; python3 corner.py $L/${B}_reh | grep -A2 'PATH min'
echo "== 1 stronger buffers and hold repair $(date +%T)" ; E=$L/$B/99-openroad-stamidpnr-3/state_out.json ; BEST=99999
for i in 1 2 ; do
  edit fix2.tcl $E $L/${N}_gpl/fix$i $N$i || break
  timeout 400 librelane ${N}_p.json --from OpenROAD.ResizerTimingPostGRT --to OpenROAD.STAMidPNR-3 --with-initial-state $L/${N}_gpl/fix$i.json --run-tag ${N}_p$i > ${N}_p$i.log 2>&1
  E=$(ls $L/${N}_p$i/*stamidpnr-3/state_out.json) || { grep -h -E 'ERROR|Signal' ${N}_p$i.log | head -4 | cut -c1-150 ; break ; }
  grep -rhE --include=*.log 'RSZ-0046|RSZ-0032|RSZ-0033|GRT-0018' $L/${N}_p$i/*resizertimingpostgrt* | sed 's/.*-00[0-9]*\] //' | tr '\n' '|' ; echo
  for c in tt ss ff ; do timeout 90 librelane ${N}_$c.json --only OpenROAD.STAMidPNR-3 --with-initial-state $E --run-tag ${N}_$c$i > ${N}_$c$i.log 2>&1 ; done
  R=$(python3 cnt.py $L/${N}_tt$i $L/${N}_ss$i $L/${N}_ff$i) ; echo "round $i $(date +%T) total $R"
  if [ ${R%% *} -lt $BEST ] ; then BEST=${R%% *} ; GOOD=$E ; G=$i ; fi
  [ $BEST = 0 ] && break
done
[ $BEST = 99999 ] && { echo "NO USABLE ROUND" ; exit ; }
echo "== 2 best round $G" ; python3 judge.py $L/${N}_tt$G $L/${N}_ss$G $L/${N}_ff$G
mkdir -p $L/$N/99-openroad-stamidpnr-3 ; cp $GOOD $L/$N/99-openroad-stamidpnr-3/state_out.json
if [ $BEST -gt 10 ] ; then echo "STOPPED: too much left, rehearsal skipped" ; exit ; fi
echo "== 3 rehearsal on real wires with one antenna round, started $(date +%T)"
timeout 1500 librelane ${N}_reh.json --from OpenROAD.DetailedRouting --to OpenROAD.STAPostPNR --skip Checker.TrDRC --with-initial-state $GOOD --run-tag ${N}_reh > ${N}_reh.log 2>&1 ; echo "exit $? $(date +%T)"
grep -h -E 'Number of violations|ANT-0002|GRT-0012|GRT-0015|Signal' $L/${N}_reh/*detailedrouting/*.log | sed 's/.*\] *//' | tr '\n' '|' ; echo ; grep -h ERROR ${N}_reh.log | head -3 | cut -c1-150
python3 judge.py $L/${N}_reh ; python3 tail.py $N ; sed "s/S_reh/${N}_reh/g ; s/'S_ss/'none/g" left.py > left_$N.py ; python3 left_$N.py ; python3 corner.py $L/${N}_reh | grep -A2 'PATH min'
