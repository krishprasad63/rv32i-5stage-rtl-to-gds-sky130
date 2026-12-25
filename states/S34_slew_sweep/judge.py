import glob, os, re, sys
from collections import Counter
ram = re.compile(r'(fetch\.m2\.macro|mem_stage\.bank[01])/'); bad, rows = [], []
print('%-18s%8s%8s | slew: logic  ram | cap: logic  ram | fanout' % ('chip speed', 'setup', 'hold'))
for f in sorted(q for a in sys.argv[1:] for q in glob.glob(a + '/*stamidpnr*/checks.rpt') + glob.glob(a + '/*stapostpnr*/*/checks.rpt')):
    d = os.path.dirname(f); n = Counter(); s = ''
    c, su = re.search(r'(\w+): (\S+)', open(d + '/ws.max.rpt').read()).groups(); ho = re.search(r'\w+: (\S+)', open(d + '/ws.min.rpt').read())[1]
    for l in open(f):
        m = re.match(r'max (slew|cap|fanout)', l); s = m[1] if m else s
        if 'VIOLATED' in l and s:
            p = l.split(); r = 'ram' if ram.match(p[0]) else 'logic'; n[s + r] += 1
            if r == 'logic': bad.append((float(p[2]) / float(p[1]), s, c, p[0], p[1], p[2]))
    print('%-18s%8.2f%8.3f | %11d%5d | %10d%5d | %6d' % (c, float(su), float(ho), n['slewlogic'], n['slewram'], n['caplogic'], n['capram'], n['fanoutlogic']))
    rows.append((float(su), d))
if not rows: sys.exit('NO TIMING REPORTS')
t = open(min(rows)[1] + '/max.rpt').read(); t = t[t.index('Startpoint:'):]; q, k = Counter(), Counter()
for v, g in re.findall(r'^((?:\s+-?[\d.]+)+) [\^v] \S+ \((\S+)\)', t[:t.index('data arrival time')], re.M):
    v = v.split(); g = g.replace('sky130_fd_sc_hd__', '')
    if len(v) > 4: q[g] += float(v[-2]); k[g] += 1
print('slowest path', re.search(r'Startpoint: (\S+)', t)[1], 'to', re.search(r'Endpoint: (\S+)', t)[1], 'cells', sum(k.values()), '|', ', '.join('%s x%d %.1f' % (g, k[g], x) for g, x in q.most_common(7)))
seen = {}
for b in sorted(bad)[::-1]: seen.setdefault((b[1], b[3]), b)
for b in list(seen.values())[:12]: print('  ', *b[1:])
