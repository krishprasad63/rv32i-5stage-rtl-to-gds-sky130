export W=$PWD/gls V=/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/verilog L=$2 ; mkdir -p $W/$L
sed -E 's/^module riscv( |\()/module riscv_gate\1/' $1 | grep -vE '^ *sky130_(fd_sc_hd__(fill|decap|tapvpwrvgnd)|ef_sc_hd__)' > $W/$L/gate.v
one() { n=$(basename "$1" .v) ; i=$(grep -m1 -oE '^\s*riscv +\w+' "$1" | awk '{print $2}') ; o=$W/$L/$n
  iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY='#1' -DD=$n.$i -s $n -s glcheck -o $o.vvp $W/rtl/*.v "$1" gl.v $W/$L/gate.v $V/primitives.v $V/sky130_fd_sc_hd.v > $o.compile 2>&1 || { echo "$n COMPILE ERROR" ; grep -i -m4 error $o.compile | cut -c1-160 ; return ; }
  timeout 300 vvp -n $o.vvp > $o.log 2>&1 ; rm -f $o.vvp
  echo "$n $(grep -oE 'PASS|FAIL' $o.log | sort -u | tr '\n' ' ')$(grep '^GL ' $o.log)" ; grep -m1 GLDIFF $o.log ; }
export -f one ; xargs -P 3 -I{} bash -c 'one "{}"' < $3
