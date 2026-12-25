BEGIN {A["i"]=188.2;C["i"]=392.6;B["i"]=650.4;D["i"]=907.0; A["b1"]=923.4;C["b1"]=1327.4;B["b1"]=147.3;D["b1"]=403.9; A["b0"]=190.3;C["b0"]=594.3;B["b0"]=148.9;D["b0"]=403.9}
/^-+$/ {next}
!/^ *[0-9.]+um/ {p=($0 ~ /overlap those layers/); next}
p {x=$1+0; y=$2+0; x2=$3+0; y2=$4+0; m=(y>=566)?"i":((x>=783)?"b1":"b0")
 if (x>=A[m]-2 && y>=B[m]-2 && x2<=C[m]+2 && y2<=D[m]+2) {n[m]++; next}
 s=""; g=0
 if (x2>C[m]+2) {s=s "right"; g=x2-C[m]} else if (x<A[m]-2) {s=s "left"; g=A[m]-x}
 if (y2>D[m]+2) {s=s "top"; if (y2-D[m]>g) g=y2-D[m]} else if (y<B[m]-2) {s=s "bottom"; if (B[m]-y>g) g=B[m]-y}
 k=sprintf("%s %s size %.2fx%.2f", m, s, x2-x, y2-y); q[k]++
 if (!(k in lo) || g<lo[k]) lo[k]=g; if (g>hi[k]) hi[k]=g; ex[k]=x " " y}
END {for (m in n) print "INSIDE", m, n[m]; for (k in q) printf "%d %s distance %.1f-%.1f example %s\n", q[k], k, lo[k], hi[k], ex[k]}
