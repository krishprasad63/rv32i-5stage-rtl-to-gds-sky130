D=/usr/local/lib/python3.12/dist-packages/librelane
R=/foss/designs/rv32i_rtl2gds/states/S24_gate4_routing/runs/s24_route/resolved.json
echo "== 1 signoff steps in the Classic flow"
grep -n -E 'Magic|KLayout|Netgen|RCX|STAPostPNR|IRDrop|Antenna|Checker|XOR|Report' $D/flows/classic.py | cut -c1-110 | head -60
echo "== 2 run and quit switches resolved in S24"
grep -E '"(RUN|MAGIC|KLAYOUT|LVS|QUIT_ON|ERROR_ON)_[A-Z_0-9]+"' $R | cut -c1-110
echo "== 3 how signoff steps use macros"
grep -n -i 'macro' $D/steps/netgen.py $D/steps/magic.py $D/steps/klayout.py 2>&1 | cut -c1-140 | head -40
echo "== 4 resume options of librelane"
librelane --help 2>&1 | grep -i -E 'from|to |state|last-run|run-tag|resume' | cut -c1-130
