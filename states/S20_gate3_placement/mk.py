import json, re, glob, gzip, shutil, os
S = '/foss/designs/rv32i_rtl2gds/states/'
O = S + 'S20_gate3_placement/'
c = json.load(open(S + 'S18_synth_both_macros/config.json'))
nl = open(glob.glob(S + 'S18_synth_both_macros/runs/s18_synth/final/nl/*.nl.v')[0]).read()
names = re.findall(r'^\s*sky130_sram_\w+\s+\\?(\S+)\s*\(', nl, re.M)
c['PDN_MACRO_CONNECTIONS'] = [n + ' vccd1 vssd1 VPWR VGND' for n in names]
for m in c['MACROS'].values():
    for k, v in m['lib'].items():
        out = O + os.path.basename(v[0])[:-3]
        shutil.copyfileobj(gzip.open(v[0], 'rb'), open(out, 'wb'))
        m['lib'][k] = [out]
json.dump(c, open(O + 'config.json', 'w'), indent=2)
print(len(names), names)
