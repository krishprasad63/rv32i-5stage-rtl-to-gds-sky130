D=/usr/local/lib/python3.12/dist-packages/librelane
R=/foss/designs/rv32i_rtl2gds/states/S18_synth_both_macros/runs/s18_synth/resolved.json
echo "== 1 setting names"; grep -rhoE '"[A-Z_]*(MACRO|HALO)[A-Z_]*"|"(DIE_AREA|FP_SIZING|FP_CORE_UTIL)"' --include=*.py $D | sort | uniq -c
echo "== 2 Instance class"; sed -n '98,126p' $D/config/variable.py | cut -c1-120
echo "== 3 OpenROAD step ids"; grep -rhoE 'id = "OpenROAD\.[A-Za-z]+"' $D/steps/openroad.py
echo "== 4 macro lines in openroad.py"; grep -n -i macro $D/steps/openroad.py | cut -c1-140 | head -40
echo "== 5 variable docs"; for v in PDN_MACRO_CONNECTIONS FP_SIZING DIE_AREA FP_CORE_UTIL; do grep -rh -A9 "\"$v\"," --include=*.py $D | head -14 | cut -c1-130; echo --; done
echo "== 6 resolved values"; grep -E '"(FP_SIZING|FP_CORE_UTIL|DIE_AREA|PL_TARGET_DENSITY_PCT|PDN_MACRO_CONNECTIONS|PDN_[A-Z_]*|[A-Z_]*HALO[A-Z_]*|GRT_[A-Z_]*|RT_MAX_LAYER)"' $R | cut -c1-120 | head -40
L=/foss/pdks/sky130A/libs.ref/sky130_sram_macros/lef
for m in sky130_sram_1kbyte_1rw1r_32x256_8 sky130_sram_2kbyte_1rw1r_32x512_8; do echo "== 7 LEF $m"; grep -E "^MACRO|^ *SIZE|^ *PIN (vccd1|vssd1)" $L/$m.lef; awk '/PIN vccd1/,/END vccd1/' $L/$m.lef | grep -E "LAYER|RECT" | head -6; done
