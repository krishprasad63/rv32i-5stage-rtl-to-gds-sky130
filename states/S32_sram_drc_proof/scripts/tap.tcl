drc off
set T sky130_sram_1kbyte_1rw1r_32x256_8
if {$::env(SRC) eq "gds"} {
gds noduplicates true
gds readonly true
gds maskhints true
gds read /foss/pdks/sky130A/libs.ref/sky130_sram_macros/gds/$T.gds
} else {
addpath /foss/pdks/sky130A/libs.ref/sky130_sram_macros/mag
}
drc euclidean on
drc style drc(full)
foreach s {contact_28 delay_chain control_logic_r control_logic_rw} {
load ${T}_$s
select top cell
foreach {why boxes} [drc listall why] { puts "TAP $s [llength $boxes] $why" }
puts "TAP $s checked"
}
load $T
set hit 0
set n 0
array set rules {}
set fh [open /tmp/spots.txt]
while {[gets $fh line] >= 0} {
lassign $line x1 y1 x2 y2
box [expr {$x1-0.1}]um [expr {$y1-0.1}]um [expr {$x2+0.1}]um [expr {$y2+0.1}]um
incr n
set bad 0
foreach {why boxes} [drc listall why] { incr rules($why) ; set bad 1 }
incr hit $bad
}
puts "TAP macro spots tested $n with errors $hit"
foreach k [array names rules] { puts "TAP macro rule $rules($k) $k" }
puts "TAP ALLDONE"
quit -noprompt
