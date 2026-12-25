import glob, json, re, sys
from collections import Counter
d = sorted(glob.glob(sys.argv[1] + '/*stapostpnr*'))[-1]
m = json.load(open(d + '/state_out.json'))['metrics']
g = lambda k, c: float(m.get(k + '__corner:' + c, 0))
cs = sorted(p.split('/')[-2] for p in glob.glob(d + '/*/max.rpt'))
print('%-20s%9s%7s%9s%7s%6s%5s' % ('corner', 'setup', 'fails', 'hold', 'fails', 'slew', 'cap'))
for c in cs:
    print('%-20s%9.3f%7d%9.3f%7d%6d%5d' % (c, g('timing__setup__ws', c), g('timing__setup_vio__count', c), g('timing__hold__ws', c), g('timing__hold_vio__count', c), g('design__max_slew_violation__count', c), g('design__max_cap_violation__count', c)))
print('antenna nets', m.get('antenna__violating__nets'), 'routing errors left', m.get('route__drc_errors'))
def path(c, f):
    t = open(d + '/' + c + '/' + f).read(); t = t[t.index('Startpoint:'):]
    s = re.search(r'(-?[\d.]+)\s+slack', t); t = t[:s.end()]; a = t[:t.index('data arrival time')]
    r = re.findall(r'^((?:\s+-?[\d.]+)+) [\^v] (\S+) \((\S+)\)', a, re.M); n = Counter(); q = Counter(); wire = 0
    for v, p, k in r:
        v = v.split(); k = k.replace('sky130_fd_sc_hd__', '')
        if len(v) > 4: n[k] += 1; q[k] += float(v[-2])
        else: wire += float(v[-2])
    print('PATH', f[:3], c, 'slack', s[1], '|', re.search(r'Startpoint: (\S+)', t)[1], 'to', re.search(r'Endpoint: (\S+)', t)[1])
    print('  cells', sum(n.values()), 'cell ns %.2f wire ns %.2f' % (sum(q.values()), wire), [(k, n[k], round(x, 2)) for k, x in q.most_common(8)])
    print('  names', [x for x in re.findall(r'(\S+) \(net\)', a) if not re.match(r'(_\d+_|net\d+|clk\S*|\w*(wire|load_slew|max_cap|max_length)\d+)$', x)][:12])
path(min(cs, key=lambda c: g('timing__setup__ws', c)), 'max.rpt')
path(min(cs, key=lambda c: g('timing__hold__ws', c)), 'min.rpt')
