D=/usr/local/lib/python3.12/dist-packages/librelane
R=/foss/designs/rv32i_rtl2gds/states/S22_gate3_typical_corner/runs/s22_place/resolved.json
echo "== 1 variable names for CTS, global routing, detailed routing"
grep -rhoE '"(CTS|GRT|DRT|RT)_[A-Z_0-9]+"' $D/steps/openroad.py | sort | uniq -c
echo "== 2 resolved values in the S22 run"
grep -E '"(CTS|GRT|DRT|RT|PL|GPL)_[A-Z_0-9]+"' $R | cut -c1-120
echo "== 3 congestion handling in the OpenROAD steps"
grep -n -i -B1 -A4 'congestion' $D/steps/openroad.py | cut -c1-140 | head -40
echo "== 4 step ids of the routing steps"
grep -n -E 'id = "OpenROAD\.(CTS|GlobalRouting|DetailedRouting|RepairDesignPostGRT|ResizerTimingPostCTS)"' $D/steps/openroad.py
