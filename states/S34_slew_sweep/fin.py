import json, os, re, sys
n = sys.argv[1] ; c = json.load(open(n + '_reh.json')) ; s = json.load(open('../S33_drc_array_excluded/config.json')) ; g = s['MAGIC_DRC_MAGLEFS'] ; bad = []
if len(g) != 291 or [f for f in g + c['VERILOG_FILES'] + re.findall(r'"(/[^"]*/runs/[^"]*)"', json.dumps(c)) if not os.path.exists(f)]: bad.append('files missing')
for m, a in s['MACROS'].items():
    b = c['MACROS'].get(m, {}) ; d = {k for k in set(a) | set(b) if a.get(k) != b.get(k)}
    if d - {'lib', 'instances'}: bad.append('memory views ' + ' '.join(sorted(d)))
if [k for k in ('RUN_DRT', 'RUN_MAGIC_DRC', 'RUN_KLAYOUT_DRC', 'RUN_KLAYOUT_XOR', 'RUN_LVS', 'RUN_SPEF_EXTRACTION') if c.get(k) is False]: bad.append('a final check is off')
json.dump(dict(c, STA_CORNERS=['max_ss_100C_1v60'], STA_EXTRA_CORNER_TCL_FILE=os.path.abspath('margin.tcl')), open(n + '_margin.json', 'w'), indent=2)
c.update(DRT_OPT_ITERS=64, DRT_ANTENNA_REPAIR_ITERS=4, GRT_ANTENNA_REPAIR_MARGIN=15, MAGIC_DRC_MAGLEFS=g, TIMING_VIOLATION_CORNERS=['*'], MAX_SLEW_VIOLATION_CORNERS=['*'], MAX_CAP_VIOLATION_CORNERS=['*'])
json.dump(c, open(n + '_final.json', 'w'), indent=2)
print('settings', n, 'PROBLEM: ' + ', '.join(bad) if bad else 'OK') ; sys.exit(1 if bad else 0)
