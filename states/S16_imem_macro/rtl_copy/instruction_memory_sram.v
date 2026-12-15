`timescale 1ns / 1ps
module instruction_memory_sram(
    input clk,
    input write_en,
    input [31:0] next_pc,
    input [31:0] address,
    input [31:0] data_in,
    output [31:0] instruction
);
    sky130_sram_1kbyte_1rw1r_32x256_8 #(.VERBOSE(0)) macro (
        .clk0(clk), .csb0(~write_en), .web0(1'b0), .wmask0(4'b1111),
        .addr0(address[9:2]), .din0(data_in), .dout0(),
        .clk1(clk), .csb1(1'b0), .addr1(next_pc[9:2]), .dout1(instruction)
    );
endmodule
