"""
RTX 3050 6GB พัดลมคู่ขนาดเล็ก สีขาว
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  rtx_3050_6gb.blend / rtx_3050_6gb.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง MSI GeForce RTX 3050 VENTUS 2X 6G OC: 189 x 109 x 42 มม.
DisplayPort 1 + HDMI 2 / 70 วัตต์ ไม่มีหัวต่อไฟ (สีและหน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.msi.com/Graphics-Card/GeForce-RTX-3050-VENTUS-2X-6G-OC/Specification
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (214, 217, 222), 0.0, 0.4)   # ฝาครอบขาว
material("Panel", (38, 40, 46), 0.0, 0.45)      # หน้ากากดำรอบพัดลม
material("Green", (70, 176, 96), 0.0, 0.4)      # สีเด่นของการ์ดใบนี้
material("PCB", (24, 26, 31), 0.0, 0.5)
material("Text", (30, 32, 37), 0.0, 0.45)       # ตัวหนังสือเข้มบนฝาขาว
material("Label", (232, 234, 238), 0.0, 0.5)    # สติกเกอร์หลังบอร์ด

MID, CY = 77.0, 51.0           # กลางฝาครอบ
HALF_W, HALF_H = 90.0, 50.0    # ครึ่งกว้าง / ครึ่งสูงของฝาครอบ
GAP, HOLE_R, FACE_R = 42.0, 39.5, 43.5  # ระยะพัดลมจากกลาง / รัศมีช่องพัดลม / รัศมีหน้ากาก


def at(points):
    return [(MID + x, CY + y) for x, y in points]


def arc(cx, cy, r, a0, a1, n):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


pcb(-19, 142, 99)

# ฮีตซิงก์: ฐาน + ครีบตั้งขวางความยาว
box("Heatsink", 12, 142, 14, 88, 2.4, 5.0)
box("Plastic", 62, 92, 36, 66, 0.8, 2.6)  # ตัวชิป
for i in range(42):
    x = -6 + i * 4.0
    box("Heatsink", x, x + 0.9, 9, 93, 5.0, 21.5)

# ฝาครอบ: สี่เหลี่ยมมุมโค้ง
CORNER = 15.0


def rounded(inset):
    """สี่เหลี่ยมมุมโค้ง หดเข้าจากขอบ inset มม."""
    u, v, r = HALF_W - CORNER, HALF_H - CORNER, CORNER - inset
    return at(arc(u, v, r, 0, 90, 7) + arc(-u, v, r, 90, 180, 7) + arc(-u, -v, r, 180, 270, 7) + arc(u, -v, r, 270, 360, 7))


outline = rounded(0)
shroud = loft("Shroud", [(outline, 12.5), (outline, 34.0), (rounded(1.0), 36.4), (rounded(3.4), 37.5)], 40)
for s in (-1, 1):
    cut(shroud, cyl("_", MID + s * GAP, CY, HOLE_R + 1.2, 8, 60, 52))
cut_prism(shroud, [(MID + (x - MID) * 0.965, CY + (y - CY) * 0.94) for x, y in outline], 5, 32)
# ช่องลมตั้ง 3 ช่องตรงกลาง ทั้งบนและล่าง
for sy in (-1, 1):
    for x, low in ((-9, 34), (0, 28), (9, 34)):
        cut_prism(shroud, at([(x - 2, sy * low), (x + 2, sy * low), (x + 2, sy * 44), (x - 2, sy * 44)][::sy]), 20, 50)

# หน้ากากดำรูปเลข 8 ครอบพัดลมสองตัว
a = math.degrees(math.asin(22 / FACE_R))
face = plate("Panel", at(arc(-GAP, 0, FACE_R, a, 360 - a, 44) + arc(GAP, 0, FACE_R, 180 + a, 540 - a, 44)), 36.8, 38.8, 0.7, 30)
for s in (-1, 1):
    cut(face, cyl("_", MID + s * GAP, CY, HOLE_R, 8, 60, 52))
    ring("Panel", MID + s * GAP, CY, [(HOLE_R, 37.2), (HOLE_R, 24.0), (HOLE_R + 1.1, 24.0)], 52)  # ผนังในช่องพัดลม
for sy in (-1, 1):
    plate("Green", at([(0, sy * 11), (5, sy * 20), (-5, sy * 20)][::sy]), 38.0, 39.4, 0.3)
# น็อต 4 มุม
for sx in (-1, 1):
    for sy in (-1, 1):
        cyl("Plastic", MID + sx * 80.5, CY + sy * 40.5, 1.9, 36.5, 38.0, 12, chamfer=0.4)

# พัดลมคู่ ใบแคบ 13 ใบ
for n, s in (("1", -1), ("2", 1)):
    fan(MID + s * GAP, CY, 37.9, 30.0, blades=13, hub_r=14.5, suffix=n, spin=-s, half_deg=(12.5, 11.2), sweep_deg=26, cap_r=8.5, motor_r=40, strut="Panel")

# ขาเหล็ก: ช่องลมยาว 3 แถว + HDMI / DisplayPort / HDMI
bracket(112, [[(y, z), (y + 42, z), (y + 42, z + 3.4), (y, z + 3.4)] for y in (9, 57) for z in (20, 26, 32)])
port(13, 28, 3.2, 9.4)
port(43, 59.5, 3.2, 9.2)
port(75, 90, 3.2, 9.4)

# ชิ้นเล็กบนแผ่นวงจร + ด้านหลัง
cooler_brace(MID, 51)
smd(3050, 55, -12, 134, 8, 94, (MID, 51, 27, 32), (121, 76, 15, 9))
box("Label", 107, 135, 69, 83, -1.05, -0.8)
for i in range(6):
    box("Plastic", 110 + i * 3.8, 111.6 + i * 3.8 + (i % 3) * 0.5, 72, 78, -1.2, -1.0)

text("RTX 3050", 13, 42, CY + HALF_H, 23.0)
finish("RTX_3050_6GB", "rtx_3050_6gb", HERE)
