import json, os, re
v = json.load(open('runs/P/resolved.json'))['VERILOG_FILES'] ; old = [f for f in v if f.endswith('/shift_add_mul.v')][0]
s = open(old, newline='').read() ; os.makedirs('mul', exist_ok=True)
one, n = re.subn(r"if\s*\(\s*multiplier\[0\]\s*\)\s*product\s*=\s*product\s*\+\s*multiplicand\s*;", "product = product + (multiplier[0] ? multiplicand : 64'b0);", s)
assert n == 1, 'multiplier line not found'
two = "module shift_add_mul(input wire [31:0] A, input wire [31:0] B, output reg [63:0] product);\n  always @(*) product = A * B;\nendmodule\n"
c = json.load(open('R.json'))
for k, t in (('V1', one), ('V2', two)):
    f = os.path.abspath('mul/' + k + '/shift_add_mul.v') ; os.makedirs(os.path.dirname(f), exist_ok=True) ; open(f, 'w', newline='').write(t)
    json.dump(dict(c, VERILOG_FILES=[f if x == old else x for x in v]), open(k + '.json', 'w'), indent=2)
    open('mul/sim_' + k + '.v', 'w').write(re.sub(r'module\s+shift_add_mul\b', 'module mul_' + k, t))
json.dump(dict(c, VERILOG_FILES=v, SYNTH_STRATEGY='DELAY 1'), open('V3.json', 'w'), indent=2)
open('mul/sim_V0.v', 'w').write(s)
open('mul/tb.v', 'w').write('''module tb; reg [31:0] a, b ; wire [63:0] p, q, r ; integer i, bad ;
  shift_add_mul m0 (a, b, p) ; mul_V1 m1 (a, b, q) ; mul_V2 m2 (a, b, r) ;
  initial begin bad = 0 ;
    for (i = 0 ; i < 200000 ; i = i + 1) begin a = $urandom ; b = $urandom ;
      if (i % 4 == 1) a = a >> (b % 32) ;
      if (i % 4 == 2) b = b >> (a % 32) ;
      if (i < 16) begin a = i[0] ? 32'hffffffff : i[1] ? 32'h80000000 : 0 ; b = i[2] ? 32'hffffffff : i[3] ? 32'h80000000 : 1 ; end
      #1 if (p !== q || p !== r || (^p) === 1'bx) bad = bad + 1 ; end
    $display("MULTIPLIER CHECK: %0d number pairs, %0d different from your original", i, bad) ; $finish ; end
endmodule
''')
