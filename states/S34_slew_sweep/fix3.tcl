read_db $::env(ODB)
set block [ord::get_db_block] ; set db [ord::get_db] ; set T $::env(TAG) ; set cut 0 ; set up {} ; set n 0
foreach net [$block getNets] {
  if {[$net isSpecial]} { continue }
  set w [$net getWire] ; if {$w ne "NULL"} { odb::dbWire_destroy $w ; incr cut }
}
proc put {name x y o st} {
  set i [$::block findInst $name] ; $i setPlacementStatus PLACED ; $i setOrient $o ; $i setLocation $x $y ; $i setPlacementStatus $st
}
put ramdrv_25 857440 35360 MX FIRM ; put raminv_25 851460 32640 R0 PLACED ; put ramin_25 856060 29920 MX PLACED
put ramdrv_26 868940 35360 MX FIRM ; put raminv_26 868940 32640 R0 PLACED ; put ramin_26 868940 29920 MX PLACED
proc bigger m {
  if {[regexp {^(.*)_(\d+)$} $m - a s] == 0} { return NULL }
  foreach q {1 2 4 6 8 12 16} { if {$q > $s && $q >= 2 * $s} { set x [$::db findMaster ${a}_$q] ; if {$x ne "NULL"} { return $x } } }
  return NULL
}
set f [open $::env(LOG)] ; set txt [string map {\\ {}} [read $f]] ; close $f
foreach {- v i p} [regexp -all -inline -line {^MARGIN PIN (\S+) (\S+)/(\S+)$} $txt] {
  set i [$block findInst $i] ; if {$v < 0.64 || $i eq "NULL"} { continue }
  set d NULL ; foreach t [[[$i findITerm $p] getNet] getITerms] { if {[$t isOutputSignal]} { set d [$t getInst] } }
  if {$d eq "NULL" || [lsearch $up [$d getName]] >= 0 || [string match "ram*" [$d getName]]} { continue }
  set m [bigger [[$d getMaster] getName]] ; if {$m ne "NULL"} { $d swapMaster $m ; lappend up [$d getName] }
}
proc pt t { set b [$t getBBox] ; return [list [$b xMin] [$b yMin]] }
proc far {p q} { return [expr {abs([lindex $p 0] - [lindex $q 0]) + abs([lindex $p 1] - [lindex $q 1])}] }
proc near {l p} { set o {} ; foreach t $l { lappend o [list [far [pt $t] $p] $t] } ; set r {} ; foreach x [lsort -integer -index 0 $o] { lappend r [lindex $x 1] } ; return $r }
proc clamp {v l} { set l [lsort -integer $l] ; return [expr {min(max($v, [lindex $l 0]), [lindex $l end])}] }
foreach net [$block getNets] {
  set nn [$net getName]
  if {[$net isSpecial] || [$net getSigType] in {POWER GROUND CLOCK} || [string match "ramnet*" $nn] || [string match "*clk*" $nn]} { continue }
  set dio {} ; set real {} ; set d NULL ; set xs {} ; set ys {}
  foreach t [$net getITerms] {
    lassign [pt $t] x y ; lappend xs $x ; lappend ys $y
    if {[$t isOutputSignal]} { set d $t } elseif {[string match "*diode*" [[[$t getInst] getMaster] getName]]} { lappend dio $t } else { lappend real $t }
  }
  set all [expr {[llength $dio] + [llength $real]}] ; if {$d eq "NULL" || $all < 9 || [llength $real] < 2} { continue }
  set xs [lsort -integer $xs] ; set ys [lsort -integer $ys]
  if {$all < 10 && [lindex $xs end] - [lindex $xs 0] + [lindex $ys end] - [lindex $ys 0] < 250000} { continue }
  array unset g ; foreach r $real { set g($r) $r } ; foreach q $dio { lappend g([lindex [near $real [pt $q]] 0]) $q }
  set move {} ; set left [llength $real]
  foreach r [near $real [pt [lindex [near $real [pt $d]] end]]] {
    if {[llength $move] >= $all / 2 || $left == 1} { break }
    lappend move {*}$g($r) ; incr left -1
  }
  set xs {} ; set ys {} ; foreach t $move { lassign [pt $t] x y ; lappend xs $x ; lappend ys $y } ; lassign [pt $d] x y
  set i [odb::dbInst_create $block [$db findMaster sky130_fd_sc_hd__buf_8] split_${T}_$n] ; set w [odb::dbNet_create $block splitnet_${T}_$n]
  foreach t $move { odb::dbITerm_disconnect $t ; odb::dbITerm_connect $t $w }
  odb::dbITerm_connect [$i findITerm A] $net ; odb::dbITerm_connect [$i findITerm X] $w
  $i setLocation [clamp $x $xs] [clamp $y $ys] ; $i setPlacementStatus PLACED ; incr n
}
set k 0 ; foreach i [$block getInsts] { if {[regexp {^ANTENNA_[0-9]+$} [$i getName]]} { $i rename ANTENNA_${T}_$k ; incr k } }
write_db $::env(OUT)
puts "FIX test wires removed $cut, slow drivers made stronger [llength $up]: $up, full wires split $n, diodes renamed $k"
