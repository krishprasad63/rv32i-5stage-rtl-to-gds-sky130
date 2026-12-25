import glob, json, sys
m = json.load(open(sorted(glob.glob(sys.argv[1] + '/*stapostpnr*/state_out.json'))[-1]))['metrics'] ; pre = len(sys.argv) > 2 ; hard, soft = [], []
v = lambda k: float(m.get(k, 'nan')) ; A = 'antenna__violating__nets' ; D = 'design__critical_disconnected_pin__count' ; P = 'design__power_grid_violation__count'
print('routing errors', m.get('route__drc_errors'), '| antenna nets', m.get(A), '| disconnected pins', m.get(D), '| power grid', m.get(P))
if v('route__drc_errors') != 0 and not pre: hard.append('routing errors')
if not v(A) <= (5 if pre else 0): hard.append('antennas')
if not v(D) <= 0: hard.append('disconnected pins')
if v(P) > 0: hard.append('power grid')
for c in (a + '_' + b for a in ('nom', 'min', 'max') for b in ('tt_025C_1v80', 'ss_100C_1v60', 'ff_n40C_1v95')):
    hard += [t + ' ' + c for t in ('setup', 'hold') if not v('timing__%s__ws__corner:%s' % (t, c)) >= 0]
    soft += ['%s %s %s' % (t, c, m.get('design__max_%s_violation__count__corner:%s' % (t, c))) for t in ('slew', 'cap', 'fanout') if v('design__max_%s_violation__count__corner:%s' % (t, c)) != 0]
if soft: print('SMALL LEFTOVERS:', ', '.join(soft))
if pre: hard += soft
print('NOT CLEAN: ' + ', '.join(hard) if hard else 'CLEAN') ; sys.exit(1 if hard else 0)
