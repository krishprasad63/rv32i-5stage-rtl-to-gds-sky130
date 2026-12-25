module tb; reg [31:0] a, b ; wire [63:0] p, q, r ; integer i, bad ;
  shift_add_mul m0 (a, b, p) ; mul_V1 m1 (a, b, q) ; mul_V2 m2 (a, b, r) ;
  initial begin bad = 0 ;
    for (i = 0 ; i < 200000 ; i = i + 1) begin a = $urandom ; b = $urandom ;
      if (i % 4 == 1) a = a >> (b % 32) ;
      if (i % 4 == 2) b = b >> (a % 32) ;
      if (i < 16) begin a = i[0] ? 32'hffffffff : i[1] ? 32'h80000000 : 0 ; b = i[2] ? 32'hffffffff : i[3] ? 32'h80000000 : 1 ; end
      #1 if (p !== q || p !== r || (^p) === 1'bx) bad = bad + 1 ; end
    $display("MULTIPLIER CHECK: %0d number pairs, %0d different from your original", i, bad) ; $finish ; end
endmodule
