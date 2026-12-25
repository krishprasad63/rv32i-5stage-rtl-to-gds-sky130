set w [worst_slack -corner $corner_name -max] ; set all 0
foreach p [get_pins */*] {
  set v [get_property $p slew_max] ; if {[string is double -strict $v] == 0 || $v <= 0 || $v > 100} { continue }
  incr all ; set n [get_property $p full_name]
  if {[regexp {(macro|bank[01])/addr[01]} $n]} { puts "MARGIN RAM $v $n" } elseif {[regexp {(macro|bank[01])/dout} $n]} { puts "MARGIN OUT $v $n" } elseif {$v > 0.6} { puts "MARGIN PIN $v $n" }
}
puts "MARGIN ALL $all"
puts "MARGIN ROOM" ; report_check_types -max_capacitance -corner $corner_name
set_max_capacitance 0.17 [current_design] ; set_max_fanout 9 [current_design]
puts "MARGIN CHECKS" ; report_check_types -max_capacitance -max_fanout -violators -corner $corner_name ; puts "MARGIN END"
set_max_capacitance 0.2 [current_design] ; set_max_fanout 10 [current_design]
