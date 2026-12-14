`timescale 1ns / 1ps
// Read-only probe: prints loads (WB), stores (MEM) and taken branches (EX).
module probe;
  always @(posedge tb_bubble_sort_v2.clk) begin
    if (tb_bubble_sort_v2.dut.wb_reg_write && tb_bubble_sort_v2.dut.wb_mem_to_reg && tb_bubble_sort_v2.dut.wb_rd != 0)
      $display("LOAD  t=%0t x%0d = %0d", $time, tb_bubble_sort_v2.dut.wb_rd, tb_bubble_sort_v2.dut.wb_read_data);
    if (tb_bubble_sort_v2.dut.mem_mem_write)
      $display("STORE t=%0t addr=%0d data=%0d", $time, tb_bubble_sort_v2.dut.mem_alu_result, tb_bubble_sort_v2.dut.mem_store_data);
    if (tb_bubble_sort_v2.dut.branch_beq | tb_bubble_sort_v2.dut.branch_bneq | tb_bubble_sort_v2.dut.branch_blt | tb_bubble_sort_v2.dut.branch_bge)
      $display("TAKEN t=%0t target=%0d", $time, tb_bubble_sort_v2.dut.branch_target);
  end
endmodule
