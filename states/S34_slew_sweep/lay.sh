N=$1 ; V=$2 ; L=$PWD/runs ; OR=/foss/tools/openroad-librelane/bin/openroad ; python3 mk2.py $N $V "$3" || exit
key() { python3 -c "import json,sys;print(json.load(open(sys.argv[1]))[sys.argv[2]])" $1 $2 ; }
put() { python3 -c "import json,sys;s=json.load(open(sys.argv[1]));s['odb']=sys.argv[2];json.dump(s,open(sys.argv[3],'w'))" $1 $2 $3 ; }
echo "== 1 floorplan, pins, placement $(date +%T)"
timeout 200 librelane $N.json --from OpenROAD.Floorplan --to Odb.ApplyDEFTemplate --with-initial-state $(ls $L/${V}_syn/*staprepnr/state_out.json) --run-tag ${N}_fp > ${N}_fp.log 2>&1
F=$(ls $L/${N}_fp/*applydeftemplate/state_out.json) || { grep -h ERROR ${N}_fp.log | head -4 | cut -c1-150 ; exit ; }
ODB=$(key $F odb) OUT=$L/${N}_fp/pin.odb timeout 60 $OR -exit -no_splash movepin2.tcl > $L/${N}_fp/pin.log 2>&1 ; grep '^PIN' $L/${N}_fp/pin.log || { tail -3 $L/${N}_fp/pin.log ; exit ; }
put $F $L/${N}_fp/pin.odb $L/${N}_fp/state.json
timeout 200 librelane $N.json --only OpenROAD.GlobalPlacement --with-initial-state $L/${N}_fp/state.json --run-tag ${N}_gpl > ${N}_gpl.log 2>&1
G=$(ls $L/${N}_gpl/*globalplacement/state_out.json) || { grep -h ERROR ${N}_gpl.log | head -4 | cut -c1-150 ; exit ; }
ODB=$(key $G odb) OUT=$L/${N}_gpl/ram.odb timeout 60 $OR -exit -no_splash rambuf.tcl > $L/${N}_gpl/ram.log 2>&1 ; grep '^RAM' $L/${N}_gpl/ram.log || { tail -3 $L/${N}_gpl/ram.log ; exit ; }
put $G $L/${N}_gpl/ram.odb $L/${N}_gpl/state.json
echo "== 2 repair at slow, typical and fast $(date +%T)"
timeout 900 librelane $N.json --from OpenROAD.RepairDesignPostGPL --to OpenROAD.STAMidPNR-3 --with-initial-state $L/${N}_gpl/state.json --run-tag $N > $N.log 2>&1 ; echo "exit $?"
grep -h ' final |' $L/$N/*resizertimingpostcts/*.log | cut -c1-110 | uniq
grep -h -A11 -i 'final congestion report' $L/$N/*globalrouting/*.log | grep -E 'met|Total' | cut -c1-95 ; grep -rhE --include=*.log 'GRT-0012|GRT-0015' $L/$N/*repairantennas* | tr '\n' ' ' ; echo
E=$(ls $L/$N/*stamidpnr-3/state_out.json) || { grep -h ERROR $N.log | head -4 | cut -c1-150 ; exit ; }
for c in tt ss ff ; do timeout 90 librelane ${N}_$c.json --only OpenROAD.STAMidPNR-3 --with-initial-state $E --run-tag ${N}_$c > ${N}_$c.log 2>&1 ; done
echo "== 3 estimate before detailed routing $(date +%T)" ; python3 judge.py $L/${N}_tt $L/${N}_ss $L/${N}_ff
timeout 900 librelane ${N}_reh.json --from OpenROAD.DetailedRouting --to OpenROAD.STAPostPNR --skip Checker.TrDRC --with-initial-state $E --run-tag ${N}_reh > ${N}_reh.log 2>&1
echo "== 4 rehearsal on real wires, exit $? $(date +%T)" ; python3 judge.py $L/${N}_reh ; python3 tail.py $N
