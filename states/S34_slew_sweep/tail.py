import glob, json, re, sys
from collections import Counter
n = sys.argv[1]
m = json.load(open(sorted(glob.glob('runs/%s/*stamidpnr-3/state_out.json' % n))[-1])) ; k = Counter()
for l in open(m['def']):
    q = re.match(r'\s*- (\S+) (sky130_\S+) ', l)
    if q and 'tap' not in l and 'decap' not in l: k[re.sub(r'\d.*', '', q[1])] += 1 ; k['slow delay cells'] += 'hd__clkdlybuf' in l or 'hd__dly' in l
print('cells', sum(k.values()) - k['slow delay cells'], 'slow delay cells', k['slow delay cells'], k.most_common(12))
r = json.load(open(sorted(glob.glob('runs/%s_reh/*stapostpnr*/state_out.json' % n))[-1]))['metrics']
print('routing errors after 3 rounds', r.get('route__drc_errors'), '(P had 1330) | wire um', r.get('route__wirelength'))
for t in (n + '_reh', 'P_reh'):
    a = [l.split('\u2502') for l in open(sorted(glob.glob('runs/%s/*checkantennas*/reports/antenna_summary.rpt' % t))[-1]) if 'met' in l]
    a = [[x.strip() for x in q if x.strip()] for q in a]
    print('antennas', t, 'pins', len(a), 'nets', len(set(q[3] for q in a)), '| no diode', sum(q[2] == '400.00' for q in a), 'wire too long', sum(q[2] != '400.00' for q in a), '| worst', a[:3])
