import glob, re
from collections import Counter
one = lambda p: sorted(glob.glob(p))[-1]
cell, pins, wl, sec, net = {}, {}, {}, '', None
for l in open(one('runs/U_reh/*detailedrouting/riscv.def')):
    s = l.strip().replace('\\', '') ; t = s.split()
    if s.startswith(('COMPONENTS ', 'NETS ')): sec = s[0]
    elif s.startswith('END '): sec = ''
    elif sec == 'C' and s.startswith('- '): cell[t[1]] = t[2].replace('sky130_fd_sc_hd__', '')
    elif sec == 'N' and t:
        if t[0] == '-': net = t[1] ; pins[net] = [] ; wl[net] = 0
        if 'ROUTED' in s or t[0] == 'NEW':
            p = re.findall(r'\( (\S+) (\S+)(?: \S+)? \)', s)
            if len(p) == 2 and 'RECT' not in s: (a, b), (c, d) = p ; wl[net] += (0 if c == '*' else abs(int(c) - int(a))) / 1000 + (0 if d == '*' else abs(int(d) - int(b))) / 1000
        else: pins[net] += [a + '/' + b for a, b in re.findall(r'\( (\S+) (\S+) \)', s)]
of = {p: n for n, q in pins.items() for p in q}
def drv(n): return [p for p in pins[n] if p.split('/')[-1] in ('X', 'Y', 'Q', 'Q_N', 'HI', 'LO', 'COUT', 'SUM') or p.startswith('PIN/') and n in ('clk', 'reset')]
def show(n):
    d = (drv(n) or ['?'])[0] ; k = sum(p.startswith('ANTENNA') for p in pins[n])
    return '%s (%s) sinks %d diodes %d wire %d um' % (d, cell.get(d.split('/')[0], '?'), len(pins[n]) - 1 - k, k, wl[n])
def viol(f, kind):
    s, r = '', []
    for l in open(f):
        m = re.match(r'max (slew|cap|fanout)', l) ; s = m[1] if m else s
        if s == kind and 'VIOLATED' in l and not re.match(r'(fetch\.m2\.macro|mem_stage\.bank)', l): r.append(l.replace('\\', '').split()[:3])
    return r
f = one('runs/U_reh/*stapostpnr*/max_ss*/checks.rpt')
for kind in ('cap', 'fanout', 'slew'):
    g = {}
    for p, a, b in viol(f, kind): n = of.get(p, p) ; g[n] = max(g.get(n, 0), float(b))
    print('==', kind, 'nets', len(g)) ; print('  driver cells', Counter(cell.get((drv(n) or ['?'])[0].split('/')[0], '?') for n in g if n in pins).most_common(8))
    for n, v in sorted(g.items(), key=lambda x: -x[1])[:14]: print('  %.3f' % v, show(n) if n in pins else n)
a = [[x.strip().replace('\\', '') for x in l.split('\u2502') if x.strip()] for l in open(one('runs/U_reh/*checkantennas*/reports/antenna_summary.rpt')) if 'met' in l]
g = {} ; [g.setdefault(q[3], q) for q in a]
print('== antenna nets', len(g), 'already with a diode', sum(any(p.startswith('ANTENNA') for p in pins.get(n, [])) for n in g))
for n, q in list(g.items())[:12]: print('  ratio', q[0], 'pin', q[4], '|', show(n))
for t, w in (('noneb', 'after the last repair, before diodes'), ('none', 'after diodes')):
    q = glob.glob('runs/%s/*stamidpnr*/checks.rpt' % t)
    if q: print('slow chip estimate', w, {k: len(viol(q[0], k)) for k in ('slew', 'cap', 'fanout')})
