read_db $::env(ODB)
set block [ord::get_db_block] ; set m [[ord::get_db] findMaster sky130_fd_sc_hd__buf_12] ; set n 0
foreach name {fetch.m2.macro mem_stage.bank0 mem_stage.bank1} {
  set b [[$block findInst $name] getBBox]
  foreach t [[$block findInst $name] getITerms] {
    set net [$t getNet] ; set tie 0
    if {$net eq "NULL" || [string match "addr*" [[$t getMTerm] getName]] == 0} { continue }
    foreach u [$net getITerms] { if {[string match "*conb*" [[[$u getInst] getMaster] getName]]} { set tie 1 } }
    if {$tie} { continue }
    set q [$t getBBox] ; set x [expr {([$q xMin] + [$q xMax]) / 2}] ; set y [expr {([$q yMin] + [$q yMax]) / 2}]
    set d [list [expr {$x - [$b xMin]}] [expr {[$b xMax] - $x}] [expr {$y - [$b yMin]}] [expr {[$b yMax] - $y}]]
    set side [lsearch $d [lindex [lsort -integer $d] 0]] ; set bx [expr {$x - 6500}] ; set by [expr {$y - 1360}]
    if {$side == 0} { set bx [expr {[$b xMin] - 19000}] }
    if {$side == 1} { set bx [expr {[$b xMax] + 11000}] }
    if {$side == 2} { set by [expr {[$b yMin] - 13800}] }
    if {$side == 3} { set by [expr {[$b yMax] + 11000}] }
    set i [odb::dbInst_create $block $m ramin_$n] ; set w [odb::dbNet_create $block ramnet_$n]
    odb::dbITerm_disconnect $t ; odb::dbITerm_connect $t $w
    odb::dbITerm_connect [$i findITerm A] $net ; odb::dbITerm_connect [$i findITerm X] $w
    $i setLocation $bx $by ; $i setPlacementStatus PLACED ; incr n
  }
}
write_db $::env(OUT)
puts "RAM pins given a strong buffer: $n"
