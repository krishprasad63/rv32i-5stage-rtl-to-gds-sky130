`timescale 1ns / 1ps
module glcheck;
  wire clk = `D.clk ;
  wire #1 reset = `D.reset ; wire #1 load_enable = `D.load_enable ; wire #1 fetch_enable = `D.fetch_enable ; wire #1 reg_write_enable = `D.reg_write_enable ;
  wire [31:0] #1 load_address = `D.load_address ; wire [31:0] #1 load_data = `D.load_data ; wire [31:0] #1 base_pc = `D.base_pc ;
  wire [31:0] c, g ; reg [31:0] d ; integer n, bad, unk, mb, i, j, k ;
  riscv core (.clk(clk), .reset(reset), .load_enable(load_enable), .fetch_enable(fetch_enable), .reg_write_enable(reg_write_enable),
    .load_address(load_address), .load_data(load_data), .base_pc(base_pc), .write_back_data(c)) ;
  riscv_gate gate (.clk(clk), .reset(reset), .load_enable(load_enable), .fetch_enable(fetch_enable), .reg_write_enable(reg_write_enable),
    .load_address(load_address), .load_data(load_data), .base_pc(base_pc), .write_back_data(g)) ;
  function [31:0] known(input [31:0] x) ; known = (^x === 1'bx) ? 32'b0 : x ; endfunction
  initial begin
    n = 0 ; bad = 0 ; unk = 0 ; mb = 0 ;
    for (i = 0 ; i < 256 ; i = i + 1) begin core.fetch.m2.macro.mem[i] = 0 ; gate.\fetch.m2.macro .mem[i] = 0 ; end
    for (i = 0 ; i < 512 ; i = i + 1) begin core.mem_stage.bank0.mem[i] = 0 ; core.mem_stage.bank1.mem[i] = 0 ; gate.\mem_stage.bank0 .mem[i] = 0 ; gate.\mem_stage.bank1 .mem[i] = 0 ; end
  end
  always @(negedge `D.reset or posedge `D.fetch_enable) begin
    #2 for (j = 0 ; j < 512 ; j = j + 1) begin
      d = known(`D.mem_stage.bank0.mem[j]) ; core.mem_stage.bank0.mem[j] = d ; gate.\mem_stage.bank0 .mem[j] = d ;
      d = known(`D.mem_stage.bank1.mem[j]) ; core.mem_stage.bank1.mem[j] = d ; gate.\mem_stage.bank1 .mem[j] = d ;
    end
  end
  always @(negedge clk) begin
    #4 if (reset === 1'b0) begin
      n = n + 1 ; d = c ^ g ;
      if ((|d) === 1'b1) begin bad = bad + 1 ; if (bad < 4) $display("GLDIFF %0t core %h netlist %h", $time, c, g) ; end
      else if ((|d) !== 1'b0 && (^c) !== 1'bx) unk = unk + 1 ;
    end
  end
  final begin
    for (k = 0 ; k < 512 ; k = k + 1) begin
      d = core.mem_stage.bank0.mem[k] ^ gate.\mem_stage.bank0 .mem[k] ; if ((|d) !== 1'b0) mb = mb + 1 ;
      d = core.mem_stage.bank1.mem[k] ^ gate.\mem_stage.bank1 .mem[k] ; if ((|d) !== 1'b0) mb = mb + 1 ;
      if (k < 256) begin d = core.fetch.m2.macro.mem[k] ^ gate.\fetch.m2.macro .mem[k] ; if ((|d) !== 1'b0) mb = mb + 1 ; end
    end
    $display("GL cycles %0d different %0d unknown %0d memory %0d", n, bad, unk, mb) ;
  end
endmodule
