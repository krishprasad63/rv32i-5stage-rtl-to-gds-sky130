read_db $::env(ODB)
set block [ord::get_db_block] ; set db [ord::get_db] ; set weak 0 ; set ram 0
proc cell name { return [$::db findMaster sky130_fd_sc_hd__$name] }
proc width i { set b [$i getBBox] ; return [expr {[$b xMax] - [$b xMin]}] }
foreach i [$block getInsts] {
  if {[lsearch {sky130_fd_sc_hd__buf_1 sky130_fd_sc_hd__clkbuf_1} [[$i getMaster] getName]] < 0} { continue }
  set net [[$i findITerm X] getNet] ; if {$net eq "NULL" || [string match "*clk*" [$net getName]]} { continue }
  set xs {} ; set ys {} ; foreach t [$net getITerms] { set b [[$t getInst] getBBox] ; lappend xs [$b xMin] ; lappend ys [$b yMin] }
  set xs [lsort -integer $xs] ; set ys [lsort -integer $ys]
  if {[lindex $xs end] - [lindex $xs 0] + [lindex $ys end] - [lindex $ys 0] > 60000 || [string match "fanout*" [$i getName]]} { $i swapMaster [cell buf_4] ; incr weak }
}
for {set k 0} {$k < 34} {incr k} {
  set a [$block findInst ramin_$k] ; set b [$block findInst raminv_$k] ; set d [$block findInst ramdrv_$k]
  set ax [[$a getBBox] xMin] ; set ay [[$a getBBox] yMin] ; set bx [[$b getBBox] xMin] ; set by [[$b getBBox] yMin] ; set dx [[$d getBBox] xMin]
  set wa [width $a] ; set wb [width $b] ; $a swapMaster [cell buf_16] ; $b swapMaster [cell clkinv_16] ; set ga [expr {[width $a] - $wa}] ; set gb [expr {[width $b] - $wb}]
  if {$bx < $dx} { $b setLocation [expr {$bx - $gb}] $by ; $a setLocation [expr {$ax - $gb - $ga}] $ay } else { $a setLocation [expr {$ax + $gb}] $ay }
  $d setPlacementStatus FIRM ; incr ram
}
write_db $::env(OUT)
puts "FIX weak buffers made stronger: $weak, memory pin drivers made stronger: $ram"
