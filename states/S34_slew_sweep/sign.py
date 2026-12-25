import json, sys
m = json.load(open(sys.argv[1])) ; m = m.get('metrics', m) ; bad, miss = [], []
for t, k in (('Magic DRC', 'magic__drc_error__count'), ('KLayout DRC', 'klayout__drc_error__count'), ('LVS differences', 'design__lvs_error__count'), ('GDS compare (XOR)', 'design__xor_difference__count'), ('illegal overlaps', 'magic__illegal_overlap__count'),
             ('routing errors', 'route__drc_errors'), ('antenna nets', 'antenna__violating__nets'), ('disconnected pins', 'design__critical_disconnected_pin__count'), ('power grid', 'design__power_grid_violation__count'),
             ('setup violations', 'timing__setup_vio__count'), ('hold violations', 'timing__hold_vio__count'), ('slew', 'design__max_slew_violation__count'), ('capacitance', 'design__max_cap_violation__count'), ('fanout', 'design__max_fanout_violation__count')):
    x = m.get(k, 'NO NUMBER') ; print('  %-20s%s' % (t, x)) ; (miss if x == 'NO NUMBER' else bad if str(x) not in ('0', '0.0') else []).append(t)
print('RESULT: ' + ('look at ' + ', '.join(bad) if bad else 'everything is 0') + (', no number for ' + ', '.join(miss) if miss else ''))
