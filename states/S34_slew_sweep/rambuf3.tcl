read_db $::env(ODB)
set block [ord::get_db_block] ; set db [ord::get_db] ; set n 0 ; set P {}
proc cell {name master x y} {
  set i [odb::dbInst_create $::block [$::db findMaster sky130_fd_sc_hd__$master] $name]
  $i setLocation [expr {int($x)}] [expr {int($y)}] ; $i setPlacementStatus PLACED ; return $i
}
foreach name {fetch.m2.macro mem_stage.bank0 mem_stage.bank1} {
  set b [[$block findInst $name] getBBox]
  foreach t [[$block findInst $name] getITerms] {
    set net [$t getNet] ; set tie 0
    if {$net eq "NULL" || [string match "addr*" [[$t getMTerm] getName]] == 0} { continue }
    foreach u [$net getITerms] { if {[string match "*conb*" [[[$u getInst] getMaster] getName]]} { set tie 1 } }
    if {$tie} { continue }
    set q [$t getBBox] ; set x [expr {([$q xMin] + [$q xMax]) / 2}] ; set y [expr {([$q yMin] + [$q yMax]) / 2}]
    set d [list [expr {$x - [$b xMin]}] [expr {[$b xMax] - $x}] [expr {$y - [$b yMin]}] [expr {[$b yMax] - $y}]]
    set side [lsearch $d [lindex [lsort -integer $d] 0]] ; set k 0
    foreach p $P { if {[lindex $p 0] eq "$name$side" && $side > 1 && abs([lindex $p 1] - $x) < 13000} { incr k } }
    lappend P [list $name$side $x]
    switch $side {
      0 { set x3 [expr {[$b xMin] - 21600}] ; set x2 [expr {$x3 - 6100}] ; set x1 [expr {$x2 - 7500}] ; set yy [expr {$y - 1360}] }
      1 { set x3 [expr {[$b xMax] + 10500}] ; set x2 [expr {$x3 + 11200}] ; set x1 [expr {$x2 + 6100}] ; set yy [expr {$y - 1360}] }
      2 { set x3 [expr {$x - 5500}] ; set x2 [expr {$x3 - 6100}] ; set x1 [expr {$x2 - 7500}] ; set yy [expr {[$b yMin] - 13300 - 2720 * $k}] }
      3 { set x3 [expr {$x - 5500}] ; set x2 [expr {$x3 - 6100}] ; set x1 [expr {$x2 - 7500}] ; set yy [expr {[$b yMax] + 10500 + 2720 * $k}] }
    }
    set i1 [cell ramin_$n buf_12 $x1 $yy] ; set i2 [cell raminv_$n clkinv_8 $x2 $yy] ; set i3 [cell ramdrv_$n clkinv_16 $x3 $yy]
    set wa [odb::dbNet_create $block ramnetA_$n] ; set wb [odb::dbNet_create $block ramnetB_$n] ; set wc [odb::dbNet_create $block ramnet_$n]
    odb::dbITerm_disconnect $t ; odb::dbITerm_connect $t $wc
    odb::dbITerm_connect [$i1 findITerm A] $net ; odb::dbITerm_connect [$i1 findITerm X] $wa
    odb::dbITerm_connect [$i2 findITerm A] $wa ; odb::dbITerm_connect [$i2 findITerm Y] $wb
    odb::dbITerm_connect [$i3 findITerm A] $wb ; odb::dbITerm_connect [$i3 findITerm Y] $wc
    incr n
  }
}
write_db $::env(OUT)
puts "RAM pins given a three stage driver: $n"
