N=$1 ; L=$PWD/runs ; python3 mkr.py $N "$2" || exit
echo "== 1 placement $(date +%T)"
timeout 180 librelane $N.json --only OpenROAD.GlobalPlacement --with-initial-state $L/pin/state.json --run-tag ${N}_gpl > ${N}_gpl.log 2>&1
G=$(ls $L/${N}_gpl/*globalplacement/state_out.json) || { grep -h ERROR ${N}_gpl.log | head -4 | cut -c1-150 ; exit ; }
export ODB=$(python3 -c "import json;print(json.load(open('$G'))['odb'])") ; export OUT=$L/${N}_gpl/ram.odb
timeout 60 /foss/tools/openroad-librelane/bin/openroad -exit -no_splash rambuf.tcl > $L/${N}_gpl/ram.log 2>&1
grep '^RAM' $L/${N}_gpl/ram.log || { tail -3 $L/${N}_gpl/ram.log ; OUT=$ODB ; }
python3 -c "import json;s=json.load(open('$G'));s['odb']='$OUT';json.dump(s,open('$L/${N}_gpl/state.json','w'))"
echo "== 2 repair at slow, typical and fast $(date +%T)"
timeout 1200 librelane $N.json --from OpenROAD.RepairDesignPostGPL --to OpenROAD.STAMidPNR-3 --with-initial-state $L/${N}_gpl/state.json --run-tag $N > $N.log 2>&1 ; echo "exit $?"
grep -h '|' $L/$N/*resizertimingpostcts/*.log | cut -c1-125 | awk '/Iteration/ {print p} NR < 4 || /final/ || /Iteration/ {print} {p = $0} END {print p}'
E=$(ls $L/$N/*stamidpnr-3/state_out.json) || { grep -h ERROR $N.log | head -4 | cut -c1-150 ; exit ; }
python3 -c "import json;s=json.load(open('$E'));m=s['metrics'];print('cells',m.get('design__instance__count'),'util',m.get('design__instance__utilization'),'antenna nets',m.get('antenna__violating__nets'),'slow delay cells left',len([1 for l in open(s['def']) if 'hd__clkdlybuf' in l or 'hd__dly' in l]))"
grep -h 'Total wirelength' $L/$N/*globalrouting/*.log | tail -1
for c in tt ss ff ; do timeout 60 librelane ${N}_$c.json --only OpenROAD.STAMidPNR-3 --with-initial-state $E --run-tag ${N}_$c > ${N}_$c.log 2>&1 ; done
echo "== 3 estimate before detailed routing $(date +%T)" ; python3 judge.py $L/${N}_tt $L/${N}_ss $L/${N}_ff
timeout 900 librelane ${N}_reh.json --from OpenROAD.DetailedRouting --to OpenROAD.STAPostPNR --skip Checker.TrDRC --with-initial-state $E --run-tag ${N}_reh > ${N}_reh.log 2>&1
echo "== 4 rehearsal on real wires, exit $? $(date +%T)" ; python3 judge.py $L/${N}_reh
