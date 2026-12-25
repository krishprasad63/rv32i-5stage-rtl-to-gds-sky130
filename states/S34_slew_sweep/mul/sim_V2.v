module mul_V2(input wire [31:0] A, input wire [31:0] B, output reg [63:0] product);
  always @(*) product = A * B;
endmodule
