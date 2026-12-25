import json, sys
N, B, S = sys.argv[1], sys.argv[2], eval(sys.argv[3])
C = ['tt_025C_1v80', 'ss_100C_1v60', 'ff_n40C_1v95']
c = json.load(open(B + '.json')) ; c.update(GRT_ADJUSTMENT=0.25) ; c.update(S)
def w(n, **k): json.dump(dict(c, **k), open(n + '.json', 'w'), indent=2)
w(N + '_p', GRT_DESIGN_REPAIR_MAX_SLEW_PCT=30, GRT_DESIGN_REPAIR_MAX_CAP_PCT=20)
for x in C: w(N + '_' + x[:2], MAX_FANOUT_CONSTRAINT=10, PNR_CORNERS=['nom_' + x])
w(N + '_reh', MAX_FANOUT_CONSTRAINT=10, DRT_OPT_ITERS=3, DRT_ANTENNA_REPAIR_ITERS=1, DRT_ANTENNA_REPAIR_DIODE_ONLY=True, STA_CORNERS=[a + x for a in ('nom_', 'min_', 'max_') for x in C])
