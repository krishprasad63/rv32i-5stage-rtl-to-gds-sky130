import json, sys
N, S = sys.argv[1], eval(sys.argv[2])
C = ['tt_025C_1v80', 'ss_100C_1v60', 'ff_n40C_1v95']
W = {'met1': (1.40e-3, 1.91e-4), 'met2': (1.23e-3, 1.62e-4), 'met3': (3.7e-4, 2.32e-4), 'met4': (2.7e-4, 1.79e-4), 'met5': (2.2e-4, 2.60e-4)}
c = json.load(open('P.json'))
c.update(LAYERS_RC={'*': {k: {'res': r, 'cap': f} for k, (r, f) in W.items()}}, SIGNAL_WIRE_RC_LAYERS=list(W)[:4], CLOCK_WIRE_RC_LAYERS=list(W)[:4])
c.update(EXTRA_EXCLUDED_CELLS=['sky130_fd_sc_hd__' + k for k in ('clkdlybuf4s*', 'dlygate4sd*', 'dlymetal6s*')], RSZ_DONT_TOUCH_RX='^ramnet_')
c.update(STA_CORNERS=['nom_' + x for x in C], STA_THREADS=3, MAX_CAPACITANCE_CONSTRAINT=0.2, MAX_FANOUT_CONSTRAINT=9, DESIGN_REPAIR_MAX_WIRE_LENGTH=0)
c.update(DESIGN_REPAIR_MAX_SLEW_PCT=25, DESIGN_REPAIR_MAX_CAP_PCT=25, GRT_DESIGN_REPAIR_MAX_SLEW_PCT=15, GRT_DESIGN_REPAIR_MAX_CAP_PCT=15)
c.update(PL_RESIZER_SETUP_SLACK_MARGIN=1.0, PL_RESIZER_HOLD_SLACK_MARGIN=0.15)
for x in c['MACROS'].values(): x['lib'] = {'*': list(x['lib'].values())[0]}
c.update(S)
def w(n, **k): json.dump(dict(c, **k), open(n + '.json', 'w'), indent=2)
w(N)
for x in C: w(N + '_' + x[:2], MAX_FANOUT_CONSTRAINT=10, PNR_CORNERS=['nom_' + x])
w(N + '_reh', MAX_FANOUT_CONSTRAINT=10, DRT_OPT_ITERS=3, DRT_ANTENNA_REPAIR_ITERS=0, STA_CORNERS=[a + x for a in ('nom_', 'min_', 'max_') for x in C])
