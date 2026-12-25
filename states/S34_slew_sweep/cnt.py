import glob, re, sys
n = dict(slew=0, cap=0, fanout=0, ram=0) ; k = 0
for d in sys.argv[1:]:
    for f in glob.glob(d + '/*stamidpnr*/checks.rpt'):
        s = '' ; k += 1
        for l in open(f):
            m = re.match(r'max (slew|cap|fanout)', l) ; s = m[1] if m else s
            if s and 'VIOLATED' in l: n['ram' if re.match(r'(fetch\.m2\.macro|mem_stage\.bank)', l) else s] += 1
print(n['slew'] + n['cap'] + n['fanout'] if k == 3 else 99999, 'left: slew', n['slew'], 'cap', n['cap'], 'fanout', n['fanout'], '| memory pins', n['ram'], '| speeds read', k)
