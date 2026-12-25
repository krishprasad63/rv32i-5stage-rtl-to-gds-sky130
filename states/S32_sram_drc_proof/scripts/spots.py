import pya
from collections import Counter
ly = pya.Layout()
ly.read("/foss/pdks/sky130A/libs.ref/sky130_sram_macros/gds/sky130_sram_1kbyte_1rw1r_32x256_8.gds")
top = ly.cell("sky130_sram_1kbyte_1rw1r_32x256_8")
print("macro box", top.dbbox())
cells = Counter()
for n, line in enumerate(open("/tmp/spots.txt")):
    b = pya.DBox(*[float(v) for v in line.split()])
    seen = set()
    for li in ly.layer_indexes():
        it = top.begin_shapes_rec_overlapping(li, b)
        while not it.at_end():
            nm = it.cell().name.replace("sky130_sram_1kbyte_1rw1r_32x256_8", "TOP")
            seen.add(nm + " " + ly.get_info(li).to_s())
            it.next()
    for s in seen:
        cells[s] += 1
for s, c in cells.most_common(30):
    print("SPOT", c, s)
