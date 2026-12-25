import glob
LIB = sorted(glob.glob('/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib*'))[0]
import glob, re
from collections import Counter
src = open('/tmp/detour.py').read().split('hp = {}')[0]
D0 = glob.glob('runs/K_reh/*detailedrouting/riscv.def')[0]
exec(src.replace('44-openroad-detailedrouting/riscv.def', D0))
cell = {}; pn = {}; cur = None; pin = ''
for l in open(D0):
    t = l.split()
    if len(t) > 3 and t[0] == '-' and t[2].startswith('sky130'): cell[t[1]] = t[2]
    if len(t) > 1 and t[0] == '-': cur = t[1]
    if cur in nets and 'ROUTED' not in l and not l.strip().startswith('NEW'):
        for a, b in re.findall(r'\( (\S+) (\S+) \)', l): pn[a + '/' + b] = cur
lim = {}; c = None
for l in (__import__('gzip').open(LIB, 'rt') if LIB.endswith('.gz') else open(LIB)):
    m = re.search(r'^\s*cell\s*\("?([^")]+)', l); c = m[1] if m else c
    m = re.search(r'^\s*max_capacitance\s*:\s*([0-9.]+)', l)
    if m and c: lim[c] = max(lim.get(c, 0), float(m[1]))
s = ''; caps = []
for l in open(glob.glob('runs/K_reh/*stapostpnr*/nom*/checks.rpt')[0]):
    m = re.match(r'max (slew|cap|fanout)', l); s = m[1] if m else s
    if s == 'cap' and 'VIOLATED' in l: caps.append(l.split()[:3])
print('limits used', Counter(p[1] for p in caps))
print('driver cells', Counter(cell.get(p[0].split('/')[0], '?') for p in caps).most_common(8))
over = 0
for p in caps:
    i = p[0].split('/')[0]; ct = cell.get(i, '?'); n = pn.get(p[0]); over += float(p[2]) > lim.get(ct, 0)
    if caps.index(p) < 14: print('CAP', p[0], p[2], ct.replace('sky130_fd_sc_hd__', ''), 'own limit', lim.get(ct), 'connections', len(nets.get(n, [])), 'wire um', round(wl.get(n, 0)))
print('over the own limit of the cell:', over, 'of', len(caps))
print('clk net wire um', round(wl.get('clk', 0)), [(i, cell.get(i, 'port'), place.get(i)) for i in nets.get('clk', [])])
