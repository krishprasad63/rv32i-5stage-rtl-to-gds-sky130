read_db $::env(ODB)
set block [ord::get_db_block] ; set bt [$block findBTerm clk]
foreach p [$bt getBPins] { odb::dbBPin_destroy $p }
for {set x 899990} {$x < 940000} {incr x 460} {
  set near 0
  foreach t [$block getBTerms] {
    if {[$t getName] eq "clk"} { continue }
    set q [$t getBBox]
    if {[$q yMax] > 1015000 && abs(([$q xMin] + [$q xMax]) / 2 - $x) < 1100} { set near 1 }
  }
  if {$near == 0} { break }
}
place_pin -layer met2 -location [list [expr {$x / 1000.0}] 1020] -pin_name clk -force_to_die_boundary
set b [$bt getBBox]
puts "PIN clk now at [expr {[$b xMin] / 1000.0}] [expr {[$b yMax] / 1000.0}] shapes [llength [$bt getBPins]]"
write_db $::env(OUT)
