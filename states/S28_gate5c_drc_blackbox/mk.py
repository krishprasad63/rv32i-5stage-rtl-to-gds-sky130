import json, gzip, shutil, os
S = '/foss/designs/rv32i_rtl2gds/states/'
O = S + 'S28_gate5c_drc_blackbox/'
c = json.load(open(S + 'S18_synth_both_macros/config.json'))
P = {'fetch.m2.macro': ('sky130_sram_1kbyte_1rw1r_32x256_8', 50, 566.54), 'mem_stage.bank0': ('sky130_sram_2kbyte_1rw1r_32x512_8', 50, 50), 'mem_stage.bank1': ('sky130_sram_2kbyte_1rw1r_32x512_8', 783.1, 50)}
c['FP_SIZING'] = 'absolute'
c['DIE_AREA'] = [0, 0, 1520, 1020]
c['STA_CORNERS'] = ['nom_tt_025C_1v80']
c['MAGIC_DRC_MAGLEFS'] = ['/foss/pdks/sky130A/libs.ref/sky130_sram_macros/maglef/sky130_sram_1kbyte_1rw1r_32x256_8.mag', '/foss/pdks/sky130A/libs.ref/sky130_sram_macros/maglef/sky130_sram_2kbyte_1rw1r_32x512_8.mag']
c['PDN_MACRO_CONNECTIONS'] = [n + ' VPWR VGND vccd1 vssd1' for n in P]
for n, (mod, x, y) in P.items():
    c['MACROS'][mod].setdefault('instances', {})[n] = {'location': [x, y], 'orientation': 'N'}
for m in c['MACROS'].values():
    for k, v in m['lib'].items():
        out = O + os.path.basename(v[0])[:-3]
        shutil.copyfileobj(gzip.open(v[0], 'rb'), open(out, 'wb'))
        m['lib'][k] = [out]
json.dump(c, open(O + 'config.json', 'w'), indent=2)
