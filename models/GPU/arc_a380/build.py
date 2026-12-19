"""
Arc A380 พัดลมเดี่ยว
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  arc_a380.blend / arc_a380.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง ASRock Intel Arc A380 Challenger ITX 6GB OC: 190 x 124 x 39 มม. 2 สล็อต
HDMI 1 + DisplayPort 3 / ไฟเลี้ยง 8 พิน (หน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.asrock.com/Graphics-Card/Intel/Intel%20Arc%20A380%20Challenger%20ITX%206GB%20OC/index.us.asp
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (44, 47, 55), 0.0, 0.45)
material("Panel", (74, 80, 94), 0.5, 0.4)      # แผ่นซ้อนมุมฝาครอบ
material("Blue", (28, 122, 224), 0.1, 0.35)    # สีเด่นของการ์ดใบนี้
material("PCB", (24, 27, 34), 0.0, 0.5)
material("Socket", (70, 72, 80), 0.0, 0.5)     # หัวไฟ 8 พิน

FX, FY, HOLE_R = 77.0, 59.0, 49.0  # กลางฝาครอบ = กลางพัดลม / รัศมีช่องพัดลม


def at(points, s=1):
    """จุดเทียบกลางพัดลม / s = -1 คือหมุนไปอีกมุมตรงข้าม"""
    return [(FX + s * x, FY + s * y) for x, y in points]


pcb(-19, 150, 105)

# ฮีตซิงก์: ฐาน + ครีบตั้งขวางความยาว
box("Heatsink", 10, 144, 12, 102, 2.4, 5.0)
box("Plastic", 60, 94, 37, 71, 0.8, 2.6)  # ตัวชิป
for i in range(40):
    x = -7 + i * 4.2
    low = max(8, x - 141)                                   # หลบมุมล่างที่ตัด
    high = 93 if 121 < x < 147 else min(109, x + 105)       # หลบหัวไฟ / มุมบนที่ตัด
    box("Heatsink", x, x + 1.0, low, high, 5.0, 19.5)

# ฝาครอบ: กล่องเหลี่ยม ตัดมุมใหญ่ 2 มุมตรงข้ามกัน
outline = at([(-91, -57), (73, -57), (91, -39), (91, 57), (-73, 57), (-91, 39)])
shroud = plate("Shroud", outline, 11.5, 35.5, 4.0)
cut(shroud, cyl("_", FX, FY, HOLE_R, 8, 60, 56))
cut_prism(shroud, [(FX + (x - FX) * 0.965, FY + (y - FY) * 0.95) for x, y in outline], 5, 30)
for s in (-1, 1):
    # ช่องลมเฉียง 4 ช่อง ขนานกับมุมที่ตัด มองทะลุเห็นครีบ
    for c in (86, 95, 104, 113):
        cut_prism(shroud, at([(c - 50, -50), (c - 45.5, -50), (84, 79.5 - c), (84, 84 - c)], s), 20, 50)
    # แผ่นซ้อนอีก 2 มุม + แถบสีน้ำเงิน
    plate("Panel", at([(86, 52), (30, 52), (72, 10), (86, 10)], s), 34.6, 36.4, 0.6)
    plate("Blue", at([(43, 52), (38, 52), (80, 10), (85, 10)], s), 35.5, 36.9, 0.3)
    for x, y in ((81, 47), (81, 27), (61, 47)):
        cyl("Plastic", FX + s * x, FY + s * y, 1.7, 35.5, 36.8, 12, chamfer=0.3)
ring("Blue", FX, FY, [(HOLE_R - 0.2, 31.5), (HOLE_R - 0.2, 35.9), (HOLE_R + 0.5, 36.4), (HOLE_R + 1.6, 36.4), (HOLE_R + 2.2, 35.3)])

# พัดลมแบบมีวงแหวนเชื่อมปลายใบ (หมุนไปด้วยกัน)
fan(FX, FY, 45.4, 28.4, blades=9, hub_r=18.5, half_deg=(17.5, 14.5), sweep_deg=30, cap_r=12.5, motor_r=50)
ring("Fan", FX, FY, [(45.0, 25.4), (47.2, 25.4), (47.2, 31.4), (45.0, 31.4), (45.0, 25.4)])

# หัวไฟ 8 พิน ด้านบนปลายบอร์ด
box("Socket", 125, 144.5, 95, 108, 1.0, 11.2, 0.4)
for i in range(4):
    for j in range(2):
        x, z = 126.9 + i * 4.2, 2.1 + j * 4.3
        box("Plastic", x, x + 3.1, 107, 108.15, z, z + 3.2)

# ขาเหล็ก: ช่องลมหกเหลี่ยมสลับแถว + HDMI 1 / DisplayPort 3
hexes = []
for row, z in enumerate((20.5, 29.5)):
    for i in range(9):
        cy = 12 + i * 10.4 + row * 5.2
        hexes.append([(cy + 4.1 * math.cos(math.radians(60 * k)), z + 4.1 * math.sin(math.radians(60 * k))) for k in range(6)])
bracket(112, hexes)
port(9, 24, 3.2, 9.4)
for y in (33, 57, 81):
    port(y, y + 16.5, 3.2, 9.2)

# ชิ้นเล็กบนแผ่นวงจร + ด้านหลัง
cooler_brace(FX, 54)
smd(380, 60, -12, 142, 8, 100, (FX, 54, 27, 32), (124, 30, 16, 9))
box("Text", 109, 139, 23, 37, -1.05, -0.8)  # สติกเกอร์ขาวหลังบอร์ด
for i in range(7):
    box("Plastic", 112 + i * 3.6, 113.6 + i * 3.6 + (i % 3) * 0.5, 26, 32, -1.2, -1.0)

text("ARC A380", 13, 50, 116.0, 22.5)
finish("Arc_A380", "arc_a380", HERE)
