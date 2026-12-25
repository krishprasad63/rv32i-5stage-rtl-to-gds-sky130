echo "== why R did not fit" ; for n in P R ; do echo "-- $n" ; grep -h -A11 -i 'final congestion report' runs/$n/*globalrouting/*.log | grep -E 'met|Total' | cut -c1-95 ; grep -h -E 'RSZ-00(34|36|38|39)|RSZ-0032|RSZ-0046' runs/$n/*repairdesignpostgpl/*.log runs/$n/*resizertimingpostcts/*.log | cut -c1-90 ; done
python3 look.py
echo "== same answers? $(date +%T)" ; python3 variants.py || exit
iverilog -g2012 -s tb -o mul/tb.vvp mul/tb.v mul/sim_V0.v mul/sim_V1.v mul/sim_V2.v && timeout 120 vvp -n mul/tb.vvp ; diff mul/sim_V0.v mul/V1/shift_add_mul.v
echo "== speed before layout $(date +%T): V0 your original, V1 one line changed, V2 A * B, V3 original with another synthesis setting"
timeout 100 librelane R.json --only OpenROAD.STAPrePNR --with-initial-state $(ls ../S24_gate4_routing/runs/s24_route/*yosys-synthesis/state_out.json) --run-tag V0_syn > V0_syn.log 2>&1
for v in V1 V2 V3 ; do timeout 240 librelane $v.json --to OpenROAD.STAPrePNR --run-tag ${v}_syn > ${v}_syn.log 2>&1 || grep -h ERROR ${v}_syn.log | head -3 | cut -c1-150 ; done
python3 - <<'PY'
import glob, json, re
from collections import Counter
for v in ('V0', 'V1', 'V2', 'V3'):
    d = glob.glob('runs/%s_syn/*staprepnr' % v)
    if not d or not glob.glob(d[0] + '/nom_ss*/max.rpt'): print(v, 'NO RESULT') ; continue
    m = json.load(open((glob.glob('runs/%s_syn/*yosys-synthesis/state_out.json' % v) or glob.glob('../S24_gate4_routing/runs/s24_route/*yosys-synthesis/state_out.json'))[0]))['metrics']
    w = {c: float(re.search(r'\w+: (-?[\d.]+)', open(glob.glob(d[0] + '/nom_%s*/ws.max.rpt' % c)[0]).read())[1]) for c in ('ss', 'tt', 'ff')}
    t = open(glob.glob(d[0] + '/nom_ss*/max.rpt')[0]).read() ; t = t[t.index('Startpoint:'):] ; a = t[:t.index('data arrival time')]
    k = Counter(g.replace('sky130_fd_sc_hd__', '') for g in re.findall(r'[\^v] \S+ \((sky130_fd_sc_hd__\w+)\)', a))
    print(v, 'setup: slow %.2f typical %.2f fast %.2f' % (w['ss'], w['tt'], w['ff']), '| cells', m.get('design__instance__count'), 'area', round(float(m.get('design__instance__area', 0))), '| slowest path', re.search(r'Startpoint: (\S+)', t)[1], 'to', re.search(r'Endpoint: (\S+)', t)[1], sum(k.values()) // 2, 'cells', [(g, n // 2) for g, n in k.most_common(5)])
PY
for f in $(ls ../S24_gate4_routing/runs/s24_route/*yosys-synthesis/*.log runs/V?_syn/*yosys-synthesis/*.log) ; do echo "adders merged: $(grep -c 'merging .macc model' $f) booth: $(grep -c 'Booth multiplier' $f) $(echo $f | grep -oE 's24_route|V._syn')" ; done
