drc off
set d /foss/pdks/sky130A/libs.ref/sky130_sram_macros/mag
addpath $d
drc euclidean on
drc style drc(full)
foreach f [lsort [concat [glob $d/sky130_fd_bd_sram__*.mag] [glob $d/sky130_sram_1kbyte_1rw1r_32x256_8_*.mag]]] {
if {[file size $f] > 20000} continue
set c [file rootname [file tail $f]]
load $c
select top cell
drc check
set t 0
foreach {why boxes} [drc listall why] { incr t [llength $boxes] }
puts "BLOCK $t $c"
}
puts "ALLDONE"
quit -noprompt
