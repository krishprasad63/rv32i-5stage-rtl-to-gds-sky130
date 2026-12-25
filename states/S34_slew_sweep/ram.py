import re
exec(open('capread.py').read().split('lim = {}')[0].replace('K_reh', 'P_reh'))
pins = {}
for p, n in pn.items(): pins.setdefault(n, []).append(p.replace('\\', ''))
r = []
for p, n in pn.items():
    q = p.replace('\\', '')
    if re.search(r'(macro|bank[01])/addr[01]\[', q):
        d = [x for x in pins[n] if x.split('/')[-1] in ('X', 'Y', 'Q')]
        c = cell.get(d[0].split('/')[0], '?').replace('sky130_fd_sc_hd__', '') if d else 'none'
        r.append((round(wl[n]), q, c, len(pins[n])))
print('address pins', len(r), 'drivers', Counter(x[2] for x in r).most_common(8))
for x in sorted(r)[::-1][:8] + sorted(r)[:4]: print('RAM wire um', x[0], x[1], 'driver', x[2], 'connections', x[3])
