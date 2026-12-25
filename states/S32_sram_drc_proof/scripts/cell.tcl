drc off
if {$::env(SRC) eq "gds"} {
gds noduplicates true
gds readonly true
gds maskhints true
gds read /foss/pdks/sky130A/libs.ref/sky130_sram_macros/gds/sky130_sram_1kbyte_1rw1r_32x256_8.gds
} else {
addpath /foss/pdks/sky130A/libs.ref/sky130_sram_macros/mag
}
load sky130_fd_bd_sram__openram_dp_cell
select top cell
drc euclidean on
drc style drc(full)
drc check
set total 0
foreach {why boxes} [drc listall why] { puts "RULE [llength $boxes] $why" ; incr total [llength $boxes] }
puts "RESULT: $total"
quit -noprompt
