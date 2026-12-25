drc off
addpath /foss/pdks/sky130A/libs.ref/sky130_sram_macros/mag
drc euclidean on
drc style drc(full)
foreach s {pnand2 pnand3 pinv_10 pinv_20 control_logic_rw control_logic_r data_dff wmask_dff row_addr_dff col_addr_dff port_data port_data_0 port_address port_address_0} {
load sky130_sram_1kbyte_1rw1r_32x256_8_$s
select top cell
drc check
set t 0
set lines {}
foreach {why boxes} [drc listall why] { incr t [llength $boxes] ; lappend lines "   [llength $boxes] $why" }
puts "SECT $t $s"
foreach l $lines { puts "SECT $l" }
flush stdout
}
puts "SECT ALLDONE"
quit -noprompt
