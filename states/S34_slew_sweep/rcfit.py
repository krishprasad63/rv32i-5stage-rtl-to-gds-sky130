import glob, re, sys
R = sys.argv[1]; L = ['met1', 'met2', 'met3', 'met4', 'met5']; w = {}; net = None; on = 0
for s in open(glob.glob(R + '/*detailedrouting/riscv.def')[0]):
    s = s.strip()
    if s.startswith('NETS '): on = 1
    if s.startswith('END NETS'): break
    if on and s.startswith('- '): net = s.split()[1].replace('\\', ''); w[net] = [0.0] * 5
    if 'NONDEFAULTRULE' in s: w.pop(net, 0)
    k = re.match(r'(?:\+ ROUTED|NEW) (met\d)', s); p = re.findall(r'\( (\S+) (\S+)(?: \S+)? \)', s)
    if on and k and net in w and len(p) == 2 and 'RECT' not in s:
        (a, b), (c, d) = p; c = a if c == '*' else c; d = b if d == '*' else d
        w[net][L.index(k[1])] += (abs(int(c) - int(a)) + abs(int(d) - int(b))) / 1000
nm, C, O, cur, sec = {}, {}, {}, None, ''
for l in open(glob.glob(R + '/*rcx/nom/*.spef')[0]):
    t = l.split()
    if not t: continue
    if t[0] == '*D_NET': cur = nm.get(t[1], t[1]); C[cur] = float(t[2]) * 1000; O[cur] = 0; sec = ''
    elif t[0] in ('*CONN', '*CAP', '*RES', '*END'): sec = t[0]
    elif sec == '*RES' and len(t) == 4: O[cur] += float(t[3])
    elif cur is None and len(t) == 2 and re.match(r'\*\d+$', t[0]): nm[t[0]] = t[1].replace('\\', '')
use = [n for n in w if n in C and sum(w[n]) > 50]
def fit(y):
    A = [[sum(w[n][i] * w[n][j] for n in use) for j in range(5)] + [sum(w[n][i] * y[n] for n in use)] for i in range(5)]
    for i in range(5):
        for j in range(5):
            if j != i and A[i][i]: f = A[j][i] / A[i][i]; A[j] = [x - f * z for x, z in zip(A[j], A[i])]
    return [A[i][5] / A[i][i] if A[i][i] else 0 for i in range(5)]
print('nets', len(use), 'wire um', [round(sum(w[n][i] for n in use)) for i in range(5)])
print('real fF per um ', dict(zip(L, [round(x, 4) for x in fit(C)])), 'average %.4f' % (sum(C[n] for n in use) / sum(sum(w[n]) for n in use)))
print('real ohm per um', dict(zip(L, [round(x, 4) for x in fit(O)])))
