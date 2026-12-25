import glob, re, signal, sys, time
signal.signal(signal.SIGTERM, lambda *a: sys.exit(0)) ; p, part = 0, b''
def say(x): print(x, end='', flush=True)
say('errors left after each pass:')
while True:
    for f in glob.glob(sys.argv[1] + '/*detailedrouting/openroad-detailedrouting.log')[:1]:
        with open(f, 'rb') as h: h.seek(p) ; q = (part + h.read()).split(b'\n') ; p = h.tell() ; part = q.pop()
        for l in (x.decode(errors='ignore') for x in q):
            a, b, c = (re.search(r, l) for r in (r'Number of violations = (\d+)', r'antenna repair iteration (\d+)', r'ANT-0002\D+(\d+)'))
            if a: say(' ' + a[1])
            if c: say(' | antenna problems ' + c[1])
            if b: say('\n' + time.strftime('%H:%M') + ' antenna round ' + b[1] + ':')
    time.sleep(10)
