"""
GTX 1660 พัดลมคู่
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  gtx_1660.blend / gtx_1660.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง ZOTAC GTX 1660 (ZT-T16600K-10M): 216 x 111 มม. 2 สล็อต / HDMI 1 + DisplayPort 3 / ไฟเลี้ยง 8 พิน
ความยาวตรงกับ lengthMM ของ gpu_gtx_1660 ในแคตตาล็อก (หน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.newegg.com/global/sg-en/zotac-zt-t16600k-10m-geforce-gtx-1660-6gb-graphics-card-double-fans/p/N82E16814500480
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (40, 41, 46), 0.0, 0.45)
material("Panel", (92, 96, 106), 0.55, 0.4)     # แผ่นซ้อนสีเทาปืน
material("PCB", (26, 28, 33), 0.0, 0.5)         # บอร์ดดำ
material("Copper", (190, 112, 72), 1.0, 0.3)    # ฮีตไปป์
material("Socket", (70, 72, 80), 0.0, 0.5)      # หัวไฟ 8 พิน

MID, CY, HOLE_R = 90.0, 51.5, 45.0       # กลางการ์ด / แนวกลางพัดลม / รัศมีช่องพัดลม
FANS = (MID - 49, MID + 49)

pcb(-19, 152, 101)

# ฮีตซิงก์ยาวเลยบอร์ด: ฐาน + ฮีตไปป์ 3 เส้น + ครีบตั้งขวางความยาว
box("Heatsink", 20, 100, 16, 88, 2.4, 5.0)
box("Plastic", 43, 79, 33, 69, 0.8, 2.6)  # ตัวชิป
for y in (30, 51.5, 73):
    lie = Matrix.Translation((0, y, 8.2)) @ Matrix.Rotation(math.radians(90), 4, "Y")
    cyl("Copper", 0, 0, 3.0, -6, 189, 14, chamfer=1.0, matrix=lie)
for i in range(50):
    x = -8 + i * 3.95
    box("Heatsink", x, x + 0.9, 8, 95, 5.0, 24.0)

# ฝาครอบ: ขอบบน-ล่างหยักตัว V ตรงกลาง ปลายขวาคอดเข้า
outline = [
    (-14, 12), (-4, 1), (70, 1), (82, 7), (98, 7), (110, 1), (184, 1), (194, 12),
    (194, 36), (188, 44), (188, 59), (194, 67),
    (194, 91), (184, 103), (110, 103), (98, 97), (82, 97), (70, 103), (-4, 103), (-14, 91),
]
shroud = plate("Shroud", outline, 12.5, 36.5, 4.0)
for fx in FANS:
    cut(shroud, cyl("_", fx, CY, HOLE_R, 8, 60, 56))
cut_prism(shroud, [(MID + (x - MID) * 0.972, CY + (y - CY) * 0.94) for x, y in outline], 5, 31)
for fx in FANS:
    ring("Panel", fx, CY, [(HOLE_R - 0.2, 26.0), (HOLE_R - 0.2, 36.9), (HOLE_R + 0.6, 37.5), (HOLE_R + 2.2, 37.5), (HOLE_R + 3.0, 36.3)])

# แผ่นซ้อนบนฝา: มุมนอก 4 แผ่นสีเทา + ตรงกลางตัว V สีเงินบน-ล่าง
for sy in (-1, 1):
    def at(points, sx=1):
        return [(MID + sx * x, CY + sy * y) for x, y in points]
    for sx in (-1, 1):
        plate("Panel", at([(99, 22), (99, 36), (91, 46.5), (72, 46.5), (86.5, 34.5)], sx), 35.6, 37.6, 0.7)
        plate("Plastic", at([(95.5, 30), (95.5, 33.5), (87.5, 43.2), (84, 43.2)], sx), 37.0, 37.9)  # ร่องดำ
    plate("Accent", at([(0, 15.5), (10.5, 33), (23.6, 45.6), (20.5, 45.6), (8.4, 39.6), (-8.4, 39.6), (-20.5, 45.6), (-23.6, 45.6), (-10.5, 33)]),
          35.6, 38.0, 0.8)
    plate("Plastic", at([(0, 22), (6.4, 33.4), (3.4, 36), (-3.4, 36), (-6.4, 33.4)]), 37.2, 38.3)

# พัดลมคู่ หมุนสวนทางกัน
fan(FANS[0], CY, 43.2, 29.0, blades=9, hub_r=17.5, suffix="1", spin=1, half_deg=(20, 16.5), sweep_deg=38, cap_r=9.5, motor_r=46)
fan(FANS[1], CY, 43.2, 29.0, blades=9, hub_r=17.5, suffix="2", spin=-1, half_deg=(20, 16.5), sweep_deg=38, cap_r=9.5, motor_r=46)

# หัวไฟ 8 พิน ด้านบนปลายบอร์ด
box("Socket", 127, 146.5, 91, 104, 1.0, 11.4, 0.4)
for i in range(4):
    for j in range(2):
        x, z = 128.9 + i * 4.2, 2.2 + j * 4.4
        box("Plastic", x, x + 3.1, 103, 104.15, z, z + 3.3)
box("Socket", 134, 139.5, 99, 104.8, 11.2, 12.4)  # เขี้ยวล็อก

# ขาเหล็ก: ช่องลมเฉียง + HDMI 1 / DisplayPort 3
bracket(112, [[(y, 20), (y + 5, 20), (y + 10, 33.5), (y + 5, 33.5)] for y in (9 + i * 8.6 for i in range(10))])
port(9, 24, 3.2, 9.4)
for y in (33, 57, 81):
    port(y, y + 16.5, 3.2, 9.2)

# ชิ้นเล็กบนแผ่นวงจร + ด้านหลัง
for i in range(4):
    cyl("Accent", 147, 22 + i * 9, 2.4, 0.8, 4.6, 14, chamfer=0.5)
cooler_brace(61, 51)
smd(1660, 60, -12, 144, 8, 96, (61, 51, 27, 32), (119, 70, 20, 9))
box("Text", 100, 138, 62, 78, -1.05, -0.8)  # สติกเกอร์ขาวหลังบอร์ด
for i in range(9):
    box("Plastic", 103 + i * 3.6, 104.6 + i * 3.6 + (i % 3) * 0.5, 65, 72, -1.2, -1.0)

text("GTX 1660", 13, 31, 103.0, 24.0)
finish("GTX_1660", "gtx_1660", HERE)
