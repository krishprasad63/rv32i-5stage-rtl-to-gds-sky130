import glob, json, os, re, subprocess
w = json.load(open('W_reh.json')) ; s = json.load(open('../S33_drc_array_excluded/config.json'))
short = lambda x: (json.dumps(x)[:90])
print('== settings of the last good signoff (S33) that W does not have') ; [print('  ', k, short(s[k])) for k in s if k not in w]
print('== settings with another value, S33 then W') ; [print('  ', k, short(s[k]), '|', short(w[k])) for k in s if k in w and s[k] != w[k] and k != 'VERILOG_FILES']
print('== only in W') ; print('  ', ' '.join(k for k in w if k not in s))
print('core files', [os.path.basename(f) for f in w['VERILOG_FILES'] if 'S34' in f])
t = open('runs/W/99-openroad-stamidpnr-3/state_out.json').read() ; used = set(re.findall(r'/runs/([^/"]+)/', t)) ; print('== run folders that the W layout still needs', sorted(used))
gone = [f for f in re.findall(r'"(/[^"]+)"', t) if not os.path.exists(f)] ; print('files missing', gone[:3])
z = [(int(subprocess.run(['du', '-sm', d], capture_output=True, text=True).stdout.split()[0]), os.path.basename(d)) for d in glob.glob('runs/*')]
print('== folder sizes MB', sum(x[0] for x in z), 'total') ; print('  ', ' '.join('%s:%d' % (n, m) for m, n in sorted(z, reverse=True)))
