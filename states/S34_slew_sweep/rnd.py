import random
R = lambda f7, b, a, f3, d: f7 << 25 | b << 20 | a << 15 | f3 << 12 | d << 7 | 0x33
I = lambda m, a, f3, d, op=0x13: (m & 4095) << 20 | a << 15 | f3 << 12 | d << 7 | op
S = lambda m, b, a: (m >> 5 & 127) << 25 | b << 20 | a << 15 | 2 << 12 | (m & 31) << 7 | 0x23
B = lambda m, b, a, f3: (m >> 12 & 1) << 31 | (m >> 5 & 63) << 25 | b << 20 | a << 15 | f3 << 12 | (m >> 1 & 15) << 8 | (m >> 11 & 1) << 7 | 0x63
for seed in range(1, 6):
    random.seed(seed); r = lambda: random.randrange(1, 16); c = random.choice; m = lambda: random.randrange(-2048, 2048)
    p = [I(2047, 0, 0, 31), I(1, 31, 0, 31)] + [I(m(), 0, 0, k) for k in range(1, 16)] + [S(4 * k, r(), b) for b in (0, 31) for k in range(8)]
    while len(p) < 250:
        k = random.random()
        if k < .5: f = c([(0, 0), (32, 0), (1, 0), (1, 0), (0, 7), (0, 6), (0, 4), (0, 2), (0, 1), (0, 5), (32, 5)]); p.append(R(f[0], r(), r(), f[1], r()))
        elif k < .75: f = c([0, 7, 6, 4, 2, 1, 5]); p.append(I(random.randrange(32) | (c([0, 1024]) if f == 5 else 0) if f in (1, 5) else m(), r(), f, r()))
        elif k < .85: p.append(I(4 * random.randrange(8), c([0, 31]), 2, r(), 3))
        elif k < .93: p.append(S(4 * random.randrange(8), r(), c([0, 31])))
        else: p.append(B(c([8, 12]), r(), r(), c([0, 1, 4, 5])))
    p += [I(0, 0, 0, 0)] * 3 + [B(0, 0, 0, 0)]
    t = '`timescale 1ns / 1ps\nmodule tb_rand_%d ;\n  reg clk, reset, load_enable, fetch_enable, reg_write_enable ; reg [31:0] load_address, load_data, base_pc ; wire [31:0] write_back_data ;\n' % seed
    t += '  riscv dut (' + ', '.join('.%s(%s)' % (x, x) for x in 'clk reset load_enable fetch_enable reg_write_enable load_address load_data base_pc write_back_data'.split()) + ') ;\n'
    t += '  always #5 clk = ~clk ;\n  task load(input [31:0] a, input [31:0] x) ; begin @(posedge clk) ; load_enable <= 1 ; load_address <= a ; load_data <= x ; end endtask\n'
    t += '  initial begin clk = 0 ; reset = 1 ; load_enable = 0 ; fetch_enable = 0 ; reg_write_enable = 1 ; load_address = 0 ; load_data = 0 ; base_pc = 0 ; repeat (2) @(posedge clk) ;\n'
    t += ''.join("    load(%d, 32'h%08X) ;\n" % (4 * i, x) for i, x in enumerate(p))
    t += '    @(posedge clk) ; load_enable <= 0 ; repeat (2) @(posedge clk) ; reset <= 0 ; fetch_enable <= 1 ; repeat (420) @(posedge clk) ; $display("RANDOM done") ; $finish ; end\nendmodule\n'
    open('gls/tb_rand_%d.v' % seed, 'w').write(t)
