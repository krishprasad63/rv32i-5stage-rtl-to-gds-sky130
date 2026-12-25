import glob, re
from collections import Counter
c, n, rt, wl, sec, net = {}, {}, {}, {}, '', None ; mac = {}
f = sorted(glob.glob('runs/S_reh/*detailedrouting/riscv.def'))[-1]
for l in open(f):
    s = l.strip().replace('\\', '') ; t = s.split()
    if s.startswith(('COMPONENTS ', 'NETS ', 'PINS ')): sec = s[0]
    elif s.startswith('END '): sec = ''
    elif sec == 'C' and s.startswith('- '):
        p = re.search(r'\( (-?\d+) (-?\d+) \)', s) ; c[t[1]] = (int(p[1]) / 1000, int(p[2]) / 1000)
    elif sec == 'P' and s.startswith('- '): pin = t[1]
    elif sec == 'P' and 'PLACED' in s: p = re.search(r'\( (-?\d+) (-?\d+) \)', s) ; c['PIN/' + pin] = (int(p[1]) / 1000, int(p[2]) / 1000)
    elif sec == 'N' and t:
        if t[0] == '-': net = t[1] ; n[net] = [] ; rt[net] = [] ; wl[net] = 0
        if 'ROUTED' in s or t[0] == 'NEW':
            p = re.findall(r'\( (\S+) (\S+)(?: \S+)? \)', s)
            if 'RECT' in s or not p: continue
            x, y = (int(p[0][k]) / 1000 for k in (0, 1)) ; rt[net].append((x, y))
            for a, b in p[1:2]:
                u, v = x if a == '*' else int(a) / 1000, y if b == '*' else int(b) / 1000
                wl[net] += abs(u - x) + abs(v - y) ; rt[net].append((u, v))
        else: n[net] += [('PIN/' + b if a == 'PIN' else a) for a, b in re.findall(r'\( (\S+) (\S+) \)', s)]
box = lambda q: (min(x for x, y in q), min(y for x, y in q), max(x for x, y in q), max(y for x, y in q))
ram = ('fetch.m2.macro', 'mem_stage.bank0', 'mem_stage.bank1') ; r = []
for k, q in n.items():
    q = [i for i in q if i in c]
    if len(q) < 2 or not rt[k] or any(i in ram for i in q): continue
    a, b = box([c[i] for i in q]), box(rt[k]) ; h = a[2] - a[0] + a[3] - a[1]
    r.append((wl[k], h, k, len(q), a, b))
print('nets', len(r), 'sum of spans um', round(sum(x[1] for x in r)), 'real wire um', round(sum(x[0] for x in r)))
for lo, hi in ((2, 2), (3, 4), (5, 8), (9, 99)):
    q = [x for x in r if lo <= x[3] <= hi and x[1] > 100] ; print('pins %d to %d, span over 100 um: nets %d, wire / span average %.2f, over 2.0: %d' % (lo, hi, len(q), sum(x[0] for x in q) / max(1, sum(x[1] for x in q)), sum(x[0] > 2 * x[1] for x in q)))
out = lambda x: max(x[4][0] - x[5][0], x[4][1] - x[5][1], x[5][2] - x[4][2], x[5][3] - x[4][3])
g = sorted((x for x in r if x[0] > 300 and x[0] > 1.8 * x[1]), key=lambda x: x[1] - x[0]) ; print('long nets with wire over 1.8 x span:', len(g), 'extra um', round(sum(x[0] - x[1] for x in g)), '| leaving the pin area by over 50 um:', sum(out(x) > 50 for x in g))
for x in g[:14]: print('  %s pins %d span %d wire %d | pins x %d-%d y %d-%d | wire x %d-%d y %d-%d' % ((x[2], x[3], x[1], x[0]) + tuple(v for z in (x[4], x[5]) for v in (z[0], z[2], z[1], z[3]))))
print('where (100 um squares, centre of pins):', Counter((int((x[4][0] + x[4][2]) // 200 * 100), int((x[4][1] + x[4][3]) // 200 * 100)) for x in g).most_common(8))
