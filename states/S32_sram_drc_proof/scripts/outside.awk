/^-+$/ {next}
!/^ *[0-9.]+um/ {if (FNR==NR) p=($0 ~ /poly\.8\)/); else rule=$0; next}
{x=$1+0; y=$2+0; x2=$3+0; y2=$4+0; m=(y>=566)?"imem_1KB":((x>=783)?"bank1_2KB":"bank0_2KB")}
FNR==NR {if (p) {if (!(m in a)) {a[m]=x; b[m]=y; c[m]=x2; d[m]=y2}
 if (x<a[m]) a[m]=x; if (y<b[m]) b[m]=y; if (x2>c[m]) c[m]=x2; if (y2>d[m]) d[m]=y2}; next}
{if (x>=a[m]-2 && y>=b[m]-2 && x2<=c[m]+2 && y2<=d[m]+2) i[m]++; else {o[m]++; r[m" | "rule]++}}
END {for (m in a) printf "%s array x %.1f-%.1f y %.1f-%.1f inside %d outside %d\n", m,a[m],c[m],b[m],d[m],i[m],o[m]
 for (k in r) print "OUT", r[k], k}
