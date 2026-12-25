N=$1 ; B=$2 ; L=$PWD/runs ; OR=/foss/tools/openroad-librelane/bin/openroad ; python3 mk5.py $N $B "$3" || exit ; mkdir -p $L/${N}_gpl
edit() { ODB=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['odb'])" $2) OUT=$3.odb TAG=$4 timeout 90 $OR -exit -no_splash $1 > $3.log 2>&1 ; grep -E '^DIODE' $3.log || { tail -3 $3.log ; return 1 ; }
  python3 -c "import json,sys;s=json.load(open(sys.argv[1]));s['odb']=sys.argv[2]+'.odb';json.dump(s,open(sys.argv[2]+'.json','w'))" $2 $3 ; }
echo "== 1 clock tree, routing plan, repair $(date +%T)"
timeout 900 librelane $N.json --from OpenROAD.CTS --to OpenROAD.STAMidPNR-3 --with-initial-state $(ls $L/$B/*-openroad-detailedplacement/state_out.json | head -1) --run-tag $N > $N.log 2>&1 ; echo "exit $?"
E=$(ls $L/$N/*stamidpnr-3/state_out.json) || { grep -h ERROR $N.log | head -4 | cut -c1-150 ; exit ; }
echo "routing rounds to clear jams: $(cat $L/$N/*openroad-globalrouting/*.log | grep -c 'Start extra iteration') (T had 11)"
BEST=99999
for i in 0 1 2 3 4 ; do
  if [ $i -gt 0 ] ; then
    edit dio2.tcl $E $L/${N}_gpl/dio$i $i || break
    timeout 400 librelane ${N}_p.json --from OpenROAD.RepairDesignPostGRT --to OpenROAD.STAMidPNR-3 --skip OpenROAD.RepairAntennas --with-initial-state $L/${N}_gpl/dio$i.json --run-tag ${N}_p$i > ${N}_p$i.log 2>&1
    E=$(ls $L/${N}_p$i/*stamidpnr-3/state_out.json) || { grep -h ERROR ${N}_p$i.log | head -3 | cut -c1-150 ; break ; }
  fi
  for c in tt ss ff ; do timeout 90 librelane ${N}_$c.json --only OpenROAD.STAMidPNR-3 --with-initial-state $E --run-tag ${N}_$c$i > ${N}_$c$i.log 2>&1 ; done
  R=$(python3 cnt.py $L/${N}_tt$i $L/${N}_ss$i $L/${N}_ff$i) ; echo "round $i $(date +%T) total $R"
  if [ ${R%% *} -lt $BEST ] ; then BEST=${R%% *} ; GOOD=$E ; G=$i ; fi
  [ $BEST = 0 ] && break
done
[ $BEST = 99999 ] && { echo "NO USABLE ROUND" ; exit ; }
echo "== 2 best round $G" ; python3 judge.py $L/${N}_tt$G $L/${N}_ss$G $L/${N}_ff$G
mkdir -p $L/$N/99-openroad-stamidpnr-3 ; cp $GOOD $L/$N/99-openroad-stamidpnr-3/state_out.json
if [ $BEST -gt 30 ] ; then echo "STOPPED: too much left, rehearsal skipped" ; exit ; fi
echo "== 3 rehearsal on real wires started $(date +%T)"
timeout 900 librelane ${N}_reh.json --from OpenROAD.DetailedRouting --to OpenROAD.STAPostPNR --skip Checker.TrDRC --with-initial-state $GOOD --run-tag ${N}_reh > ${N}_reh.log 2>&1 ; echo "exit $? $(date +%T)"
python3 judge.py $L/${N}_reh ; python3 tail.py $N ; sed "s/S_reh/${N}_reh/g ; s/'S_ss/'none/g" left.py > left_$N.py ; python3 left_$N.py
