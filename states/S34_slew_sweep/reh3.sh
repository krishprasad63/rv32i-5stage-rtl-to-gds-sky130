N=$1
python3 -c "import json;c=json.load(open('$N.json'));c['MAX_CAPACITANCE_CONSTRAINT']=0.2;c['DRT_OPT_ITERS']=3;c['DRT_ANTENNA_REPAIR_ITERS']=0;json.dump(c,open('${N}_reh.json','w'),indent=2)"
timeout 1200 librelane ${N}_reh.json --from OpenROAD.DetailedRouting --to OpenROAD.STAPostPNR --skip Checker.TrDRC --with-initial-state $(ls runs/$N/*stamidpnr-3/state_out.json) --run-tag ${N}_reh > ${N}_reh.log 2>&1 ; echo "rehearsal exit $? at $(date +%T)"
sed "s/K_reh/${N}_reh/g" reh.py | sed 's/:10/:40/' > /tmp/reh_$N.py ; python3 /tmp/reh_$N.py
echo "== all cap" ; awk '/^max cap/{s=1} /^max (slew|fanout)/{s=0} s && /VIOLATED/' runs/${N}_reh/*stapostpnr*/nom*/checks.rpt | grep -E 'macro|bank'
