read_db $::env(ODB)
set block [ord::get_db_block] ; set m [[ord::get_db] findMaster sky130_fd_sc_hd__buf_8] ; set n 0 ; set gone 0
foreach net [$block getNets] {
  set nn [$net getName] ; set dio {} ; set real {}
  if {[$net isSpecial] || [$net getSigType] in {POWER GROUND CLOCK}} { continue }
  if {[string match "ramnet*" $nn] || [string match "*clk*" $nn]} { continue }
  foreach t [$net getITerms] {
    if {[$t isOutputSignal]} { continue }
    if {[string match "*diode*" [[[$t getInst] getMaster] getName]]} { lappend dio $t } else { lappend real $t }
  }
  if {[llength $dio] + [llength $real] < 10 || [llength $real] == 0} { continue }
  array unset near
  foreach d $dio {
    set b [[$d getInst] getBBox] ; set best -1
    foreach r $real {
      set q [[$r getInst] getBBox] ; set far [expr {abs([$b xMin] - [$q xMin]) + abs([$b yMin] - [$q yMin])}]
      if {$best < 0 || $far < $best} { set best $far ; set who $r }
    }
    lappend near($who) [$d getInst]
  }
  foreach r [array names near] {
    if {[llength $near($r)] < 3 || [[[$r getInst] getMaster] isBlock]} { continue }
    foreach i [lrange $near($r) 1 end] { odb::dbInst_destroy $i ; incr gone }
    set q [[$r getInst] getBBox] ; set i [odb::dbInst_create $block $m antbuf_$::env(TAG)_$n] ; set w [odb::dbNet_create $block antnet_$::env(TAG)_$n]
    odb::dbITerm_disconnect $r ; odb::dbITerm_connect $r $w
    odb::dbITerm_connect [$i findITerm A] $net ; odb::dbITerm_connect [$i findITerm X] $w
    $i setLocation [$q xMin] [$q yMin] ; $i setPlacementStatus PLACED ; incr n
  }
}
foreach i [$block getInsts] { if {[regexp {^ANTENNA_([0-9]+)$} [$i getName] full k]} { $i rename ANTENNA_$::env(TAG)_$k } }
write_db $::env(OUT)
puts "DIODE groups replaced by a buffer: $n, diodes removed $gone"
