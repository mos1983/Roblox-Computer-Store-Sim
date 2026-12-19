"""
ซีพียู AMD AM5 (ใช้กับทุกรุ่นในแคตตาล็อกที่ socket = AM5 ชื่อรุ่นเปลี่ยนที่ตัวหนังสือ)
แผ่นฐาน 40 x 40 ฝาโลหะ 8 ขาเว้นช่องให้ตัวเก็บประจุ ด้านล่างเป็นจุดสัมผัส 1718 จุด ไม่มีขา (ที่มาดู cpu_common.py)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from cpu_common import *

BASE, STEP, TOP = 1.2, 2.05, 5.4
material("PCB", (12, 78, 106), 0.0, 0.5)


def octopus(e):
    """เส้นรอบฝาโลหะ e = ระยะปลายขา: ตัวกลาง +-14.8 ขามุม 4 ขากลางด้าน 4"""
    b, c, m, n = 14.8, 12.4, 1.8, 4.0  # ตัวกลาง, ขอบในของขามุม, ครึ่งกว้างขาบน-ล่าง, ครึ่งกว้างขาซ้าย-ขวา
    pts, rad = [], []
    quarter = [((-e, -e), 3.0), ((-c, -e), 0.8), ((-c, -b), 0.8), ((-m, -b), 0.8), ((-m, -e), 0.5)]
    side = [((e, -c), 0.8), ((b, -c), 0.8), ((b, -n), 0.8), ((e, -n), 0.8)]
    bottom = quarter + [((-u, v), r) for (u, v), r in reversed(quarter)]
    right = side + [((u, -v), r) for (u, v), r in reversed(side)]
    for (p, r) in bottom + right:
        pts.append(p), rad.append(r)
    for (p, r) in bottom + right:
        pts.append((-p[0], -p[1])), rad.append(r)
    return pts, rad


substrate(20, 20, BASE, (-2.65,))
slab("IHS", *octopus(19.05), BASE - 0.05, STEP, 0.2)
slab("IHS", *octopus(16.9), STEP - 0.1, TOP, 0.4)

rows = []  # 40 x 44 ระยะ 0.94 x 0.81 สลับฟันปลา เว้นร่องกลาง ตัดตรงรอยบากและมุมจนเหลือ 1718
for j in range(44):
    v = (j - 21.5) * 0.81 + (0.2 if j > 21 else -0.2)
    for i in range(40):
        rows.append(((i - 19.5) * 0.94 + (0.2 if j % 2 else -0.2), v))
spots = [p for p in rows if not (abs(p[1]) > 17.2 and abs(p[0] + 2.65) < 1.9)]
spots.sort(key=lambda p: abs(p[0]) + abs(p[1]))
assert len(spots) >= 1718, len(spots)
contacts(spots[:1718], 0.31, 0.32, -0.04)
print("CONTACTS", len(spots), "->", 1718)

for s in (-1, 1):  # ตัวเก็บประจุในช่องว่างของฝาโลหะ
    for v in (-10.2, 5.8):
        caps(s * 17.0 - 1.3, v, 3, 5, 1.3, 1.05, BASE, (0.9, 0.6, 0.5))
    caps(s * 7.0 - 2.1, -18.4, 4, 3, 1.4, 1.35, BASE, (0.8, 0.85, 0.5))
triangle("Gold", -19.6, 19.6, (2.2, -2.2), BASE - 0.05, BASE + 0.05)
triangle("Gold", -19.6, 19.6, (2.2, -2.2), -0.06, 0.05)

matrix_code(-11.0, -10.6, 6.0, TOP, 14, 5)
label_area("IHS", 14.8, 14.8, TOP)
preview("Ryzen 5", 5.2, -11.0, 8.0, TOP)
preview("7600", 4.2, -11.0, 1.6, TOP)
finish("AM5", "am5", __file__, "amd")
