import glob, gzip, json, os, re, shutil, subprocess, sys
S = 'X' if glob.glob('runs/X_signoff/*') else 'W' ; F, G = 'runs/%s_final/' % S, 'runs/%s_signoff/' % S ; os.makedirs('reports', exist_ok=True) ; miss = []
take = {'timing_9_corners.rpt': F + '*stapostpnr*/summary.rpt', 'antennas.rpt': F + '*checkantennas*/reports/antenna_summary.rpt', 'drc_magic.rpt': G + '*magic-drc/reports/drc.magic.rpt',
        'drc_klayout.json': G + '*klayout-drc/reports/drc.klayout.json', 'lvs.rpt': G + '*netgen-lvs/reports/lvs.netgen.rpt', 'manufacturability.rpt': G + '*manufacturability*/manufacturability.rpt',
        'ir_drop.rpt': G + '*irdrop*/irdrop.rpt', 'metrics.json': G + 'final/metrics.json', 'chip.png': G + '*render*/*.png', 'netlist_simulation.txt': 'gls/all3.out'}
for n, p in take.items():
    q = sorted(glob.glob(p))
    if q: shutil.copyfile(q[-1], 'reports/' + n)
    else: miss.append(n)
for n, a in (('nine_corners.txt', ['judge.py', F[:-1]]), ('final_checks.txt', ['sign.py', G + 'final/metrics.json'])):
    open('reports/' + n, 'w').write(subprocess.run([sys.executable] + a, capture_output=True, text=True).stdout)
m = json.load(open(G + 'final/metrics.json')) ; print('layout', S, '| reports', len(os.listdir('reports')), 'files,', sum(os.path.getsize('reports/' + f) for f in os.listdir('reports')) // 1024, 'KB | missing', miss or 'none')
for t, k, u in (('die area um2', 'design__die__area', 0), ('standard cells', 'design__instance__count__stdcell', 0), ('standard cell area um2', 'design__instance__area__stdcell', 0), ('flip-flops', 'design__instance__count__class:sequential_cell', 0),
                ('antenna diodes', 'design__instance__count__class:antenna_cell', 0), ('wire um', 'route__wirelength', 0), ('vias', 'route__vias', 0), ('power W typical', 'power__total', 5)):
    print('  %-24s%s' % (t, round(float(m[k]), u or None) if k in m else 'no number'))
for t in ('setup', 'hold'):
    q = sorted((float(v), k.split(':')[1]) for k, v in m.items() if k.startswith('timing__%s__ws__corner:' % t)) ; print('  worst', t, 'ns', [(round(a, 3), b) for a, b in q[:1] + q[-1:]])
os.makedirs('final', exist_ok=True)
for f in glob.glob(G + 'final/gds/riscv.gds')[:1]: open('final/riscv.gds.gz', 'wb').write(gzip.compress(open(f, 'rb').read(), 9, mtime=0)) ; print('  GDS MB', os.path.getsize(f) // 10**6, 'compressed', round(os.path.getsize('final/riscv.gds.gz') / 1e6, 1))
def msgs(p):
    s, k = set(), 0
    for f in glob.glob(p):
        for c, x in re.findall(r'Error while reading cell "(\S+?)"[^:\n]*:([^\n]*)', open(f, errors='ignore').read()): s.add((c, x.strip())) ; k += 1
    return s, k
(a, i), (b, j) = msgs(G + '*magic-streamout/*.log'), msgs('../S27_gate5b_gds_drc_lvs/runs/s27_gds/*magic-streamout/*.log')
r = 'Magic read messages while writing the GDS: now %d (%d kinds), S27 %d (%d kinds), kinds that are new now %d' % (i, len(a), j, len(b), len(a - b)) ; print(r)
print('  cells:', ' '.join(sorted({c for c, x in a})) or 'none')
open('reports/gds_read_messages.txt', 'w').write(r + '\n' + '\n'.join('%s: %s' % x for x in sorted(a)) + '\n')
