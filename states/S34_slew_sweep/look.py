import glob, json, re
from collections import Counter
for n in ('P', 'R'):
    k, b = Counter(), Counter()
    for l in open(json.load(open(sorted(glob.glob('runs/%s/*resizertimingpostcts/state_out.json' % n))[-1]))['def']):
        m = re.match(r'\s*- (\S+) sky130_\S+ .*?\( (-?\d+) (-?\d+) \)', l)
        if not m or 'tap' in l or 'decap' in l: continue
        k[re.sub(r'\d.*', '', m[1])] += 1 ; b[(int(m[2]) // 60000 * 60, int(m[3]) // 60000 * 60)] += 1
    print(n, 'cells', sum(k.values()), k.most_common(12))
    print(n, 'fullest 60 um squares', [(x, y, c) for (x, y), c in b.most_common(8)])
