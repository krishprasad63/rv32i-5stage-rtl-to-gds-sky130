import glob, re, sys
t = [open(f, errors='ignore').read().replace('\\', '') for f in sorted(glob.glob('runs/' + sys.argv[1] + '_margin/*stapostpnr*/*/sta.log'))] ; t = t[-1] if t else ''
get = lambda k: sorted(((float(a), b) for a, b in re.findall(r'MARGIN ' + k + r' (\S+) (\S+)', t)), reverse=True)
r, p = get('RAM'), get('PIN') ; al = re.search(r'MARGIN ALL (\d+)', t) ; al = int(al[1]) if al else 0 ; c, f, s = [], [], ''
for l in (t.split('MARGIN CHECKS')[1].split('MARGIN END')[0] if 'MARGIN END' in t else '').split('\n'):
    m = re.match(r'max (cap|fanout)', l) ; s = m[1] if m else s
    if 'VIOLATED' in l: x = l.split() ; (c if s == 'cap' else f).append((float(x[2]), x[0]))
u = [(100 * q[0][0] / k, q[0][1]) for q, k in ((r, 0.04), (p, 0.75), (sorted(c)[::-1], 0.2)) if q]
print('pins read', al, '| slowest memory pins ps (limit 40):', [round(1000 * x[0], 1) for x in r[:5]], '| slowest other pins ns (limit 0.75):', [(round(x[0], 3), x[1]) for x in p[:3]])
print('largest capacitance (limit 0.20):', sorted(c)[::-1][:2], '| wires at fanout 10:', len(f), '| closest to a limit: %.1f percent' % max(x[0] for x in u) if u else '')
sys.exit(0 if al > 30000 and len(r) > 33 and len(p) and max(x[0] for x in u) < 98.5 else 1)
