"""
GTX 1050 Ti พัดลมเดี่ยว
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  gtx_1050ti.blend / gtx_1050ti.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง MSI GeForce GTX 1050 Ti 4G V1: 177 x 116 x 36 มม. (หน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.msi.com/Graphics-Card/GeForce-GTX-1050-Ti-4G-V1/Specification
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

FX, FY, HOLE_R = 70.0, 52.0, 46.5  # จุดกลางพัดลม / รัศมีช่องพัดลม

pcb(-19, 149, 103)

# ฮีตซิงก์: ฐาน + ครีบขนานความยาว
box("Heatsink", -6, 135, 12, 94, 2.2, 5.5)
box("Plastic", 52, 88, 34, 70, 0.8, 2.4)  # ตัวชิป
for i in range(21):
    y = 12 + i * 4.1
    box("Heatsink", -8, 137, y, y + 1.1, 5.5, 19.5)

# ฝาครอบ: แผ่นเหลี่ยมมุมตัด เจาะวงพัดลม
outline = [
    (-13, 14), (-3, 3), (22, 3), (32, -1), (108, -1), (118, 3), (145, 3), (155, 14),
    (155, 40), (150, 46), (150, 62), (155, 68),
    (155, 94), (145, 105), (118, 105), (108, 108), (32, 108), (22, 105), (-3, 105), (-13, 94),
    (-13, 68), (-8, 62), (-8, 46), (-13, 40),
]
shroud = plate("Shroud", outline, 11.5, 34.5, 4.5)
cut(shroud, cyl("_", FX, FY, HOLE_R, 8, 60, 56))
# คว้านข้างใต้ให้เห็นครีบ
cut_prism(shroud, [(FX + (x - FX) * 0.965, FY + (y - FY) * 0.95) for x, y in outline], 5, 30)
# ช่องเฉียงบนฝาครอบ มองทะลุเห็นฮีตซิงก์
for sx in (-1, 1):
    for k in range(3):
        cx = FX + sx * (55 + k * 6.5)
        cut_prism(shroud, [(cx - 2, 36), (cx + 2, 36), (cx + 2 + sx * 5, 54), (cx + 2, 72), (cx - 2, 72), (cx - 2 + sx * 5, 54)], 20, 50)
ring("Accent", FX, FY, [(HOLE_R - 0.2, 24.0), (HOLE_R - 0.2, 35.2), (HOLE_R + 0.8, 36.0), (HOLE_R + 2.6, 36.0), (HOLE_R + 3.6, 34.3)])

# แผ่นแต่งสีเงิน 4 มุม
for sx in (-1, 1):
    for sy in (-1, 1):
        def at(points):
            return [(FX + sx * x, FY + 1.5 + sy * y) for x, y in points]
        plate("Accent", at([(76.5, 36.5), (69.5, 44.5), (50, 44.5), (45, 40), (59, 25), (76.5, 25)]), 33.6, 35.6, 0.7)
        plate("Plastic", at([(70.5, 40.2), (68, 40.2), (57.4, 30.0), (59.0, 28.6)]), 35.0, 35.9)  # ร่องดำ
        cyl("Plastic", FX + sx * 76.5, FY + 1.5 + sy * 19, 1.8, 33, 35.1, 12, chamfer=0.4)       # น็อต

fan(FX, FY, 44.6, 27.6, blades=11)

# ขาเหล็ก: ช่องลม 9 ช่อง + DVI-D / HDMI / DisplayPort
bracket(112, [[(y, 21), (y + 5.6, 21), (y + 5.6, 33.5), (y, 33.5)] for y in (14 + i * 9.6 for i in range(9))])
port(11, 48, 2.2, 12.8, 1.2)
for i in range(8):
    for j in range(3):
        box("Gold", -24.25, -24.0, 16 + i * 2.6, 17.1 + i * 2.6, 4.7 + j * 2.3, 5.7 + j * 2.3)
for y in (8.3, 50.7):
    box("Accent", -25.2, -22, y - 2, y + 2, 5.5, 9.5, 0.6)
port(59, 74, 3.2, 9.4)
port(84, 100.5, 3.2, 9.2)

# ชิ้นเล็กบนแผ่นวงจร
for i in range(4):
    cyl("Accent", 143, 24 + i * 9, 2.6, 0.8, 9.5, 14, chamfer=0.5)
for i in range(3):
    box("Plastic", 143, 149, 64 + i * 9, 71 + i * 9, 0.8, 6, 0.5)
cooler_brace(FX, FY)
smd(1050, 46, -12, 142, 8, 98, (FX, FY, 27, 32))

text("GTX 1050 Ti", 13, 70, 108.0, 22.5)
finish("GTX_1050_Ti", "gtx_1050ti", HERE)
