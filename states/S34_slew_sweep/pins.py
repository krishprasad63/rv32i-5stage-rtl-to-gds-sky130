import glob, re
from collections import Counter
c, n, wl, sec, net = {}, {}, {}, '', None
for l in open(sorted(glob.glob('runs/U_reh/*detailedrouting/riscv.def'))[-1]):
    s = l.strip().replace('\\', '') ; t = s.split()
    if s.startswith(('COMPONENTS ', 'NETS ')): sec = s[0]
    elif s.startswith('END '): sec = ''
    elif sec == 'C' and s.startswith('- '): c[t[1]] = t[2].replace('sky130_fd_sc_hd__', '')
    elif sec == 'N' and t:
        if t[0] == '-': net = t[1] ; n[net] = [] ; wl[net] = 0
        if 'ROUTED' in s or t[0] == 'NEW':
            p = re.findall(r'\( (\S+) (\S+)(?: \S+)? \)', s)
            if len(p) == 2 and 'RECT' not in s: (a, b), (u, v) = p ; wl[net] += (0 if u == '*' else abs(int(u) - int(a))) / 1000 + (0 if v == '*' else abs(int(v) - int(b))) / 1000
        else: n[net] += re.findall(r'\( (\S+) (\S+) \)', s)
def slews(k):
    o, s = {}, ''
    for l in open(glob.glob('runs/U_reh/*stapostpnr*/%s_ss_100C_1v60/checks.rpt' % k)[0]):
        m = re.match(r'max (slew|cap|fanout)', l) ; s = m[1] if m else s
        if s == 'slew' and 'VIOLATED' in l: o[l.replace('\\', '').split()[0]] = float(l.split()[2])
    return o
b = {k: slews(k) for k in ('max', 'nom', 'min')} ; r = []
for k in range(34):
    p = ['/'.join(x) for x in n['ramnet_%d' % k] if not x[0].startswith('ramdrv')][0] ; r.append((round(wl['ramnet_%d' % k]), round(wl['ramnetB_%d' % k]), round(wl['ramnetA_%d' % k]), p, [round(1000 * b[q][p], 1) for q in b if p in b[q]]))
print('memory pins failing on a slow chip (limit 40 ps), last wire / middle wire / first wire um:')
for x in sorted(r)[::-1]:
    if x[4]: print('  %s ps %s um %d / %d / %d' % (x[3], x[4], x[0], x[1], x[2]))
print('passing pins, last / middle um:', [x[:2] for x in sorted(r)[::-1] if not x[4]])
w = [(round(wl[k]), i, c[i]) for k, q in n.items() for i, p in q if p in 'XY' and c.get(i) in ('buf_1', 'clkbuf_1')]
print('weakest buffers:', len(w), 'with wire over 80 um:', sum(x[0] > 80 for x in w), 'over 120 um:', sum(x[0] > 120 for x in w), '| names', Counter(re.sub(r'\d.*', '', x[1]) for x in w).most_common(6))
q = [int(i[8:]) for i in c if re.fullmatch(r'ANTENNA_\d+', i)] ; print('diodes', len(q), 'highest number', max(q), 'gaps in the numbering', max(q) - len(q))
