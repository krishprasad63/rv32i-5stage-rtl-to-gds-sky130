import json, sys
N, V, S = sys.argv[1], sys.argv[2], eval(sys.argv[3])
C = ['tt_025C_1v80', 'ss_100C_1v60', 'ff_n40C_1v95']
c = json.load(open('R.json')) ; c['VERILOG_FILES'] = json.load(open(V + '.json'))['VERILOG_FILES']
c.update(PL_RESIZER_HOLD_SLACK_MARGIN=0.05, DESIGN_REPAIR_MAX_WIRE_LENGTH=500, GRT_ANTENNA_REPAIR_DIODE_ONLY=True, GRT_ANTENNA_REPAIR_MARGIN=30, GRT_ANTENNA_REPAIR_ITERS=5, GRT_ALLOW_CONGESTION=True)
c.update(S)
def w(n, **k): json.dump(dict(c, **k), open(n + '.json', 'w'), indent=2)
w(N)
for x in C: w(N + '_' + x[:2], MAX_FANOUT_CONSTRAINT=10, PNR_CORNERS=['nom_' + x])
w(N + '_reh', MAX_FANOUT_CONSTRAINT=10, DRT_OPT_ITERS=3, DRT_ANTENNA_REPAIR_ITERS=0, STA_CORNERS=[a + x for a in ('nom_', 'min_', 'max_') for x in C])
