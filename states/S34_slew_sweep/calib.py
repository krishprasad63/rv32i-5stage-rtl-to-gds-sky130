import glob, re
def bad(f):
    sec, s = '', set()
    for l in open(f):
        m = re.match(r'max (slew|cap|fanout)', l)
        if m: sec = m[1]
        if sec == 'slew' and 'VIOLATED' in l: s.add(l.split()[0])
    return s
real = bad(glob.glob('../S26_gate5a_extraction_timing/runs/s26_extract/11-*/nom*/checks.rpt')[0])
print('real failures', len(real))
for f in sorted(glob.glob('runs/calib_*/*stamidpnr*/checks.rpt')):
    b = bad(f); print(f.split('/')[1], 'flagged', len(b), 'real ones caught', len(b & real), 'false alarms', len(b - real))
