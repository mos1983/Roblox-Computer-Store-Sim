"""
ซีพียู AMD AM4 (ใช้กับทุกรุ่นในแคตตาล็อกที่ socket = AM4 ชื่อรุ่นเปลี่ยนที่ตัวหนังสือ)
แผ่นฐาน 40 x 40 ฝาโลหะสี่เหลี่ยมเต็มแผ่น ด้านล่างมีขา 1331 ขา (ที่มาดู cpu_common.py)
เสียบแล้วขาจมอยู่ในตัวซ็อกเก็ตของบอร์ด มองไม่เห็น
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from cpu_common import *

BASE, TOP, PIN = 1.2, 5.4, 2.0
material("PCB", (16, 88, 72), 0.0, 0.5)
material("Pins", (206, 182, 122), 1.0, 0.35)

substrate(20, 20, BASE, ())
slab("IHS", rect(19.05, 19.05), 3.4, BASE - 0.05, TOP, 0.45, 7)

spots = []  # 39 x 39 ระยะ 1 มม. เว้นกลาง 13 x 13 ช่องกันใส่ผิดทิศ 4 จุด และมุม
key = {(10, 4), (10, 3), (10, -3), (10, -4), (-10, 5), (-10, 4), (-10, -3), (-10, -4)}
for i in range(-19, 20):
    for j in range(-19, 20):
        corner = abs(i) + abs(j) >= 37 or (i, j) == (-18, -18)  # มุมสามเหลี่ยมเว้นเพิ่ม 1 ขา
        if not (abs(i) <= 6 and abs(j) <= 6) and (i, j) not in key and not corner:
            spots.append((i, j))
assert len(spots) == 1331, len(spots)
pins(spots, 0.26, PIN)
triangle("Gold", -19.6, -19.6, (2.0, 2.0), BASE - 0.05, BASE + 0.05)
triangle("Gold", -19.6, -19.6, (2.4, 2.4), -0.06, 0.05)

triangle("Print", -16.2, -16.2, (2.4, 2.4), TOP - 0.05, TOP + 0.04)
matrix_code(-12.2, -11.0, 6.0, TOP, 14, 3)
label_area("IHS", 19.05, 19.05, TOP)
preview("Ryzen 5", 6.4, -12.2, 8.0, TOP)
preview("5600", 4.6, -12.2, 1.2, TOP)
finish("AM4", "am4", __file__, "amd")
