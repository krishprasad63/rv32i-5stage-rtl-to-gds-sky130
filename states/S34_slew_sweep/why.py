import glob, re
from collections import Counter
def load(f):
    c, n, sec, net = {}, {}, '', None
    for l in open(f):
        s = l.strip().replace('\\', '') ; t = s.split()
        if s.startswith(('COMPONENTS ', 'NETS ')): sec = s[0]
        elif s.startswith('END '): sec = ''
        elif sec == 'C' and s.startswith('- '):
            p = re.search(r'\( (-?\d+) (-?\d+) \)', s) ; c[t[1]] = (t[2].replace('sky130_fd_sc_hd__', ''), int(p[1]) / 1000, int(p[2]) / 1000) if p else (t[2], 0, 0)
        elif sec == 'N' and t:
            if t[0] == '-': net = t[1] ; n[net] = []
            if 'ROUTED' not in s and t[0] != 'NEW': n[net] += re.findall(r'\( (\S+) (\S+) \)', s)
    return c, n
last = None
for f in sorted(glob.glob('runs/T/[0-9][0-9]-*/*.def')):
    c, n = load(f) ; last = c, n ; of = {i: k for k, q in n.items() for i, p in q if p in ('X', 'Y', 'Q')} ; o = []
    for i in ('_17870_', '_18172_', 'wire1362', 'max_length1975'):
        if i not in c or i not in of: o.append(i + ' -') ; continue
        q = [c[a] for a, p in n[of[i]] if a in c] ; w = max(x[1] for x in q) - min(x[1] for x in q) + max(x[2] for x in q) - min(x[2] for x in q)
        o.append('%s %s loads %d span %d um' % (i, c[i][0], len(n[of[i]]) - 1, w))
    print(f.split('/')[2][:34].ljust(34), '|', ' | '.join(o))
c, n = last ; r = []
for k in range(34):
    a, b, d = (c[x + str(k)] for x in ('ramin_', 'raminv_', 'ramdrv_')) ; far = lambda p, q: abs(p[1] - q[1]) + abs(p[2] - q[2])
    r.append((round(far(b, d), 1), round(far(a, b), 1), sum(i.startswith('ANTENNA') for i, p in n['ramnet_%d' % k]), k))
print('memory drivers, inverter to last stage um (planned 6 to 11):', sorted(x[0] for x in r)) ; print('  diodes on the last wire', sum(x[2] for x in r))
def rows(f, kind, ram):
    s = ''
    for l in open(f):
        m = re.match(r'max (slew|cap|fanout)', l) ; s = m[1] if m else s
        if s == kind and 'VIOLATED' in l and bool(re.match(r'(fetch\.m2\.macro|mem_stage\.bank)', l)) == ram: yield l.split()[:3]
v = sorted(float(x[2]) * 1000 for x in rows(glob.glob('runs/T_ss0/*/checks.rpt')[0], 'slew', True)) ; print('memory pin slew ps, slow chip, limit 40:', [round(x) for x in v])
f = glob.glob('runs/T_ss0/*/checks.rpt')[0] ; print('cap', [(x[0], x[2], c.get(x[0].split('/')[0], '?')[0]) for x in rows(f, 'cap', False)]) ; print('fanout', [(x[0], x[2]) for x in rows(f, 'fanout', False)])
