`timescale 1ns / 1ps
module memory_stage_sram(input clk, input mem_write, input [31:0] alu_result, input [31:0] rs2_data, output [31:0] read_data_out);
  reg bank_q;
  wire [31:0] dout_b0, dout_b1;
  always @(posedge clk) bank_q <= alu_result[11];
  assign read_data_out = bank_q ? dout_b1 : dout_b0;
  sky130_sram_2kbyte_1rw1r_32x512_8 #(.VERBOSE(0)) bank0 (.clk0(clk), .csb0(alu_result[11]), .web0(~mem_write), .wmask0(4'b1111), .addr0(alu_result[10:2]), .din0(rs2_data), .dout0(dout_b0), .clk1(clk), .csb1(1'b1), .addr1(9'b0), .dout1());
  sky130_sram_2kbyte_1rw1r_32x512_8 #(.VERBOSE(0)) bank1 (.clk0(clk), .csb0(~alu_result[11]), .web0(~mem_write), .wmask0(4'b1111), .addr0(alu_result[10:2]), .din0(rs2_data), .dout0(dout_b1), .clk1(clk), .csb1(1'b1), .addr1(9'b0), .dout1());
`ifndef SYNTHESIS
  wire [31:0] Memory [0:1023];
  genvar gi;
  generate for (gi = 0; gi < 512; gi = gi + 1) begin : view
    assign Memory[gi] = bank0.mem[gi];
    assign Memory[gi+512] = bank1.mem[gi];
  end endgenerate
`endif
endmodule
