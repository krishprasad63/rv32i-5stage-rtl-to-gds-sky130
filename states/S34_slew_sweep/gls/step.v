module step(input [63:0] p, input [63:0] x, input m, output ok) ;
  wire [63:0] a = m ? p + x : p ; wire [63:0] b = p + (m ? x : 64'b0) ; assign ok = (a == b) ;
endmodule
