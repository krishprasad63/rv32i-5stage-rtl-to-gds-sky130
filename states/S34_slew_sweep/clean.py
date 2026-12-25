import glob, json, os, re, shutil
keep = {'V1_syn', 'V', 'V_p2', 'P', 'P_reh', 'T_p1'} ; t = open('W_reh.json').read() ; o, gone = {}, []
for f in ['runs/W/99-openroad-stamidpnr-3/state_out.json'] + glob.glob('runs/W_reh/*/state_out.json'): t += open(f).read()
keep |= set(re.findall(r'/runs/([^/"]+)/', t))
for d in sorted(x for x in os.listdir('runs') if os.path.isdir('runs/' + x)):
    q = sorted(glob.glob('runs/' + d + '/*/state_out.json')) ; o[d] = json.load(open(q[-1])).get('metrics', {}) if q else {}
if not os.path.exists('old_tests.json'): json.dump(o, open('old_tests.json', 'w'), indent=1)
for d in o:
    if d not in keep and d[0] != 'W': shutil.rmtree('runs/' + d) ; gone.append(d)
print('old test layouts deleted:', len(gone), '| kept:', ' '.join(d for d in o if d not in gone))
