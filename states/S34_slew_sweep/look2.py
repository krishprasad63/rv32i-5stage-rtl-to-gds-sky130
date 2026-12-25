import glob, os, re, subprocess
from collections import Counter
R = glob.glob('runs/W_reh/*detailedrouting')[0] ; X = 'runs/W_margin/run0'
open(X + '.tcl', 'w').write('read_db %s/drt-run-0/riscv.odb\nwrite_def %s.def\n' % (R, X))
subprocess.run(['/foss/tools/openroad-librelane/bin/openroad', '-exit', '-no_splash', X + '.tcl'], stdout=subprocess.DEVNULL, timeout=120)
def load(f):
    c, n, w, sec, net = {}, {}, {}, '', None
    for l in open(f):
        s = l.strip().replace('\\', '') ; t = s.split()
        if s.startswith(('COMPONENTS ', 'NETS ')): sec = s[0]
        elif s.startswith('END '): sec = ''
        elif sec == 'C' and s.startswith('- '):
            p = re.search(r'(PLACED|FIXED) \( (-?\d+) (-?\d+) \) (\S+)', s) ; c[t[1]] = (t[2].replace('sky130_fd_sc_hd__', ''), int(p[2]) / 1000, int(p[3]) / 1000, p[4], p[1])
        elif sec == 'N' and t:
            if t[0] == '-': net = t[1] ; n[net] = [] ; w[net] = []
            if 'ROUTED' in s or t[0] == 'NEW':
                p = re.findall(r'\( (\S+) (\S+)(?: \S+)? \)', s)
                if len(p) == 2 and 'RECT' not in s:
                    (a, b), (u, v) = p ; a, b = int(a) / 1000, int(b) / 1000 ; u, v = a if u == '*' else int(u) / 1000, b if v == '*' else int(v) / 1000
                    w[net].append((re.search(r'(li1|met\d)', s)[1], a, b, u, v))
            else: n[net] += re.findall(r'\( (\S+) (\S+) \)', s)
    return c, n, w
c0, n0, w0 = load(X + '.def') ; c, n, w = load(R + '/riscv.def') ; L = lambda q: sum(abs(x[1] - x[3]) + abs(x[2] - x[4]) for x in q)
of = {(i, p): k for k, q in n.items() for i, p in q} ; isdrv = lambda i, p: p in ('X', 'Y', 'Q', 'Q_N', 'HI', 'LO', 'COUT', 'SUM') or p.startswith('dout') or i == 'PIN'
t = open(sorted(glob.glob('runs/W_margin/*stapostpnr*/*/sta.log'))[-1], errors='ignore').read().replace('\\', '')
s = {b: float(a) for a, b in re.findall(r'MARGIN (?:RAM|PIN|OUT) (\S+) (\S+)', t)}
print('== memory pins: slew ps, last wire um before and after the antenna round, driver place')
for k in sorted(range(34), key=lambda k: -max(s.get('/'.join(x), 0) for x in n['ramnet_%d' % k])):
    e = 'ramnet_%d' % k ; p = ['/'.join(x) for x in n[e] if x[1].startswith('addr')][0] ; d = c['ramdrv_%d' % k] ; print(' ', k, p, round(1000 * s.get(p, 0), 1), round(L(w0[e]), 1), round(L(w[e]), 1), d[1:4], dict(Counter(x[0] for x in w[e])))
for p in ('addr0[0]', 'addr0[1]'):
    e = of[('mem_stage.bank1', p)] ; print('route of', p, [(x[0],) + tuple(round(y, 2) for y in x[1:]) for x in w[e]])
print('cells near them:', sorted((v[2], v[1], i[:14], v[0], v[4][0], v[3]) for i, v in c.items() if 845 < v[1] < 892 and 29 < v[2] < 41 and 'fill' not in v[0]))
print('== wire change in the antenna round, nets over 100 um') ; g = []
for k in w:
    a, b = L(w0.get(k, [])), L(w[k])
    if a > 100: g.append((abs(b - a) / a, k, a, b, len(n[k]) - len(n0[k])))
for z, y in (('without new diodes', [x for x in g if x[4] == 0]), ('with new diodes', [x for x in g if x[4]])): print(' ', z, len(y), 'nets, changed over 1 / 3 / 5 / 10 percent:', [sum(x[0] > q for x in y) for q in (.01, .03, .05, .1)], 'largest', [(x[1], round(x[2]), round(x[3])) for x in sorted(y)[::-1][:4]])
print('  new diodes per net', sorted(Counter(x[4] for x in g if x[4]).items()))
def show(k):
    d = [x for x in n[k] if isdrv(*x)][:1] ; d = d[0][0] if d else '?' ; z = sum(i.startswith('ANTENNA') for i, p in n[k]) ; return '%s %s (%s) sinks %d diodes %d wire %d' % (k, d, c.get(d, ('?',))[0], len(n[k]) - 1 - z, z, L(w[k]))
print('== slowest nets') ; seen = []
for p, v in sorted(s.items(), key=lambda x: -x[1]):
    k = of.get(tuple(p.split('/')), p)
    if k not in seen and k in n: seen.append(k) ; print('  %.3f' % v, show(k)) if len(seen) < 17 else 0
print('  nets over 0.60:', len(seen)) ; f = {k: len(q) - 1 for k, q in n.items() if 'clk' not in k} ; print('== loads per net', sorted(Counter(v for v in f.values() if v > 6).items()))
for k in f:
    if f[k] > 9: print('  ', show(k), 'new', len(n[k]) - len(n0.get(k, n[k])))
