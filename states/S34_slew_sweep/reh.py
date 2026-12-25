import glob, json, re
f = sorted(glob.glob('runs/K_reh/*stapostpnr*/nom*/checks.rpt'))
if not f: print('NO TIMING REPORT'); raise SystemExit
k = {'slew': [], 'cap': [], 'fanout': []}; s = ''
for l in open(f[-1]):
    m = re.match(r'max (slew|cap|fanout)', l); s = m[1] if m else s
    if 'VIOLATED' in l and s: k[s].append(l.split()[:3])
ram = [p for p in k['slew'] if re.match(r'(fetch\.m2\.macro|mem_stage\.bank[01])/', p[0])]
logic = [p for p in k['slew'] if p not in ram]
m = json.load(open(sorted(glob.glob('runs/K_reh/*stapostpnr*/state_out.json'))[-1]))['metrics']
print('REHEARSAL slew logic', len(logic), 'slew SRAM', len(ram), 'cap', len(k['cap']), 'fanout', len(k['fanout']))
print('setup ns', m.get('timing__setup__ws'), 'hold ns', m.get('timing__hold__ws'), 'wire um', m.get('route__wirelength'))
for p in logic[:25]: print('SLEW', *p)
for p in k['cap'][:10]: print('CAP', *p)
