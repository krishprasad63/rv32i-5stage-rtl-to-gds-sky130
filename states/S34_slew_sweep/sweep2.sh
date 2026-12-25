S=/foss/designs/rv32i_rtl2gds/states ; N=$1 ; SET=$2
python3 -c "import json;c=json.load(open('$S/S24_gate4_routing/config.json'));c.update($SET);json.dump(c,open('$N.json','w'),indent=2)
for l in ('0.3','0.4'): c['MAX_TRANSITION_CONSTRAINT']=float(l);json.dump(c,open('${N}_'+l+'.json','w'),indent=2)"
timeout 420 librelane $N.json --from OpenROAD.GlobalPlacement --to OpenROAD.STAMidPNR-3 --with-initial-state $(ls $S/S24_gate4_routing/runs/s24_route/27-*/state_out.json) --run-tag $N > $N.log 2>&1 || { echo "$N FAILED $(date +%T)"; grep -h ERROR $N.log | head -3 | cut -c1-140; exit; }
O=$(ls -d runs/$N/*repairantennas | tail -1)/state_out.json
for l in 0.3 0.4; do timeout 60 librelane ${N}_$l.json --only OpenROAD.STAMidPNR-3 --with-initial-state $O --run-tag ${N}_$l > ${N}_$l.log 2>&1; done
python3 - $N <<'PY'
import sys, glob, json, re
n = sys.argv[1]; r = []
for t in (n, n + '_0.4', n + '_0.3'):
    f = sorted(glob.glob('runs/' + t + '/*stamidpnr*/checks.rpt'))[-1]; k = {'slew': 0, 'cap': 0, 'fanout': 0}; s = ''
    for l in open(f):
        m = re.match(r'max (slew|cap|fanout)', l); s = m[1] if m else s
        if 'VIOLATED' in l and s: k[s] += 1
    r.append(k)
m = json.load(open(sorted(glob.glob('runs/' + n + '/*stamidpnr*/state_out.json'))[-1]))['metrics']
g = lambda k: m.get(k)
print(n, 'slew>0.75:', r[0]['slew'], ' >0.4:', r[1]['slew'], ' >0.3:', r[2]['slew'], '| cap', r[0]['cap'], 'fanout', r[0]['fanout'], '| setup ns', g('timing__setup__ws'), 'hold ns', g('timing__hold__ws'), '| cells', g('design__instance__count'), 'util', g('design__instance__utilization'), '| antenna nets', g('antenna__violating__nets'))
PY
grep -h "Total wirelength" runs/$N/*globalrouting/*.log | tail -1 ; date +%T
