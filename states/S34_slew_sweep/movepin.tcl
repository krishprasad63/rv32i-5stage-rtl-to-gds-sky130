read_db $::env(ODB)
set bt [[ord::get_db_block] findBTerm clk]
foreach p [$bt getBPins] { odb::dbBPin_destroy $p }
place_pin -layer met2 -location {900 1020} -pin_name clk -force_to_die_boundary
set b [$bt getBBox]
puts "PIN clk now at [expr {[$b xMin]/1000.0}] [expr {[$b yMin]/1000.0}] to [expr {[$b xMax]/1000.0}] [expr {[$b yMax]/1000.0}] shapes [llength [$bt getBPins]]"
foreach t [[ord::get_db_block] getBTerms] { set q [$t getBBox] ; if {[$t getName] ne "clk" && [$q yMax] > 1015000 && abs([$q xMin]-900000) < 5000} { puts "PIN near: [$t getName] [expr {[$q xMin]/1000.0}]" } }
write_db runs/pin/moved.odb
