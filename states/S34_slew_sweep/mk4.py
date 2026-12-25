import json, sys
N, B, S = sys.argv[1], sys.argv[2], eval(sys.argv[3])
C = ['tt_025C_1v80', 'ss_100C_1v60', 'ff_n40C_1v95']
c = json.load(open(B + '.json')) ; c.update(RSZ_DONT_TOUCH_RX='^(ramnet|raminv_|ramdrv_)', CTS_CLK_MAX_WIRE_LENGTH=450, GRT_DESIGN_REPAIR_MAX_SLEW_PCT=25, GRT_DESIGN_REPAIR_MAX_CAP_PCT=25) ; c.update(S)
def w(n, **k): json.dump(dict(c, **k), open(n + '.json', 'w'), indent=2)
w(N) ; w(N + '_p', GRT_DESIGN_REPAIR_MAX_SLEW_PCT=15, GRT_DESIGN_REPAIR_MAX_CAP_PCT=15)
for x in C: w(N + '_' + x[:2], MAX_FANOUT_CONSTRAINT=10, PNR_CORNERS=['nom_' + x])
w(N + '_reh', MAX_FANOUT_CONSTRAINT=10, DRT_OPT_ITERS=3, DRT_ANTENNA_REPAIR_ITERS=0, STA_CORNERS=[a + x for a in ('nom_', 'min_', 'max_') for x in C])
