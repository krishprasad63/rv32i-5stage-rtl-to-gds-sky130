import glob, json, os, re, shutil
S = '/foss/designs/rv32i_rtl2gds/states/'
N = 'S33_drc_array_excluded'
M = '/foss/pdks/sky130A/libs.ref/sky130_sram_macros/mag/'
V = S + N + '/views/'
T = ['sky130_sram_1kbyte_1rw1r_32x256_8', 'sky130_sram_2kbyte_1rw1r_32x512_8']
skip = re.compile(r'(bitcell_array|replica_column|dummy_array|row_cap_array|col_cap_array|dp_cell)')
shutil.rmtree(V, ignore_errors=True)
os.makedirs(V)
for t in T:
    shutil.copyfile(S + N + '/abs/' + t + '_replica_bitcell_array.mag', V + t + '_replica_bitcell_array.mag')
for p in ['sky130_fd_bd_sram__', T[0], T[1]]:
    for f in glob.glob(M + p + '*.mag'):
        if not skip.search(os.path.basename(f)):
            shutil.copyfile(f, V + os.path.basename(f))
c = json.loads(open(S + 'S28_gate5c_drc_blackbox/config.json').read().replace('S28_gate5c_drc_blackbox', N))
c['MAGIC_DRC_MAGLEFS'] = sorted(glob.glob(V + '*.mag'))
json.dump(c, open(S + N + '/config.json', 'w'), indent=2)
print(len(c['MAGIC_DRC_MAGLEFS']), 'cell views')
