read_db $::env(ODB)
set block [ord::get_db_block] ; set m [[ord::get_db] findMaster sky130_fd_sc_hd__buf_4] ; set weak 0
foreach i [$block getInsts] {
  if {[lsearch {sky130_fd_sc_hd__buf_1 sky130_fd_sc_hd__clkbuf_1} [[$i getMaster] getName]] < 0 || [string match "hold*" [$i getName]]} { continue }
  set net [[$i findITerm X] getNet] ; if {$net eq "NULL" || [string match "*clk*" [$net getName]]} { continue }
  set xs {} ; set ys {} ; foreach t [$net getITerms] { set b [[$t getInst] getBBox] ; lappend xs [$b xMin] ; lappend ys [$b yMin] }
  set xs [lsort -integer $xs] ; set ys [lsort -integer $ys]
  if {[lindex $xs end] - [lindex $xs 0] + [lindex $ys end] - [lindex $ys 0] > 60000 || [string match "fanout*" [$i getName]]} { $i swapMaster $m ; incr weak }
}
write_db $::env(OUT)
puts "FIX weak buffers made stronger: $weak"
