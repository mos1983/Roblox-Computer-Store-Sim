"""
RTX 3060 12GB พัดลมคู่ตัวสูง สีเทาไทเทเนียมแต่งอำพัน
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  rtx_3060_12gb.blend / rtx_3060_12gb.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง MSI GeForce RTX 3060 VENTUS 2X 12G OC: 235 x 124 x 42 มม.
DisplayPort 3 + HDMI 1 / ไฟเลี้ยง 8 พิน / มีแผ่นหลัง (สีและหน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.msi.com/Graphics-Card/GeForce-RTX-3060-VENTUS-2X-12G-OC/Specification
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (138, 142, 150), 0.35, 0.42)    # ฝาครอบเทาไทเทเนียม
material("Panel", (40, 42, 48), 0.0, 0.45)         # แผ่นซ้อนดำ
material("Amber", (240, 152, 32), 0.1, 0.35)       # สีเด่นของการ์ดใบนี้
material("Backplate", (112, 116, 124), 0.7, 0.4)
material("Copper", (190, 112, 72), 1.0, 0.3)
material("PCB", (24, 26, 31), 0.0, 0.5)
material("Text", (28, 30, 35), 0.0, 0.45)          # ตัวหนังสือเข้มบนฝาสีอ่อน

MID, CY = 100.0, 58.5      # กลางฝาครอบ
GAP, HOLE_R = 53.0, 48.0   # ระยะพัดลมจากกลาง / รัศมีช่องพัดลม
CHIP = (66.0, 54.0)


def at(points, sx=1, sy=1):
    return [(MID + sx * x, CY + sy * y) for x, y in points]


def arc(cx, r, a0, a1, n):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


pcb(-19, 166, 105)

# ฮีตซิงก์ยาวเลยบอร์ด: ฐาน + ฮีตไปป์ 3 เส้น + ครีบตั้งขวางความยาว
box("Heatsink", 24, 110, 14, 96, 2.4, 5.0)
box("Plastic", CHIP[0] - 17, CHIP[0] + 17, CHIP[1] - 17, CHIP[1] + 17, 0.8, 2.6)  # ตัวชิป
for y in (30, 58.5, 87):
    cyl("Copper", 0, 0, 3.0, -4, 203, 12, matrix=Matrix.Translation((0, y, 8.4)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
for i in range(52):
    x = -5 + i * 4.0
    high = 92 if 137 < x < 163 else 108  # หลบหัวไฟ
    box("Heatsink", x, x + 0.9, 9, high, 5.0, 21.5)

# ฝาครอบ: กล่องสูงตัดมุม ปลายทั้งสองข้างเว้าเข้า
end = [(113, -47.5), (113, -27), (107.5, -19), (107.5, 19), (113, 27), (113, 47.5), (103, 57.5)]
outline = at([(103, -57.5)] + end + [(-x, -y) for x, y in [(103, -57.5)] + end])
shroud = plate("Shroud", outline, 12.5, 37.0, 4.0)
for s in (-1, 1):
    cut(shroud, cyl("_", MID + s * GAP, CY, HOLE_R, 8, 60, 56))
cut_prism(shroud, [(MID + (x - MID) * 0.972, CY + (y - CY) * 0.945) for x, y in outline], 5, 31.5)

for s in (-1, 1):
    # มุมที่ 1: แผ่นดำ + เส้นอำพัน
    plate("Panel", at([(107, 24), (107, 45), (100, 52), (83, 52)], s, -s), 36.2, 38.2, 0.6)
    plate("Amber", at([(107, 24.5), (107, 29), (87, 52), (83.2, 52)], s, -s), 37.4, 38.9, 0.3)
    # มุมที่ 2: ช่องลมเฉียง 3 ช่อง
    for k in range(3):
        y0, x0 = 26 + 7 * k, 85 + 6 * k
        cut_prism(shroud, at([(106.5, y0), (106.5, y0 + 3.4), (x0 + 3, 51.5), (x0, 51.5)], s, s), 20, 60)
    # แผ่นดำโค้งตามพัดลม ตรงกลางบน-ล่าง + ร่องลม
    tri = arc(-GAP, 50.4, 68, 14, 12) + arc(GAP, 50.4, 166, 112, 12) + [(30, 52.3), (-30, 52.3)]
    plate("Panel", at(tri, 1, s), 36.2, 38.2, 0.5, 30)
    plate("Amber", at([(-21, 45.5), (21, 45.5), (18.6, 42.5), (-18.6, 42.5)], 1, s), 37.4, 38.9, 0.3)
    for y, w in ((36, 12), (30, 8.5), (24, 5.5)):
        plate("Plastic", at([(-w, y), (w, y), (w - 1.4, y - 2.4), (-w + 1.4, y - 2.4)], 1, s), 37.6, 38.5)
    ring("Panel", MID + s * GAP, CY, [(HOLE_R - 0.1, 24.0), (HOLE_R - 0.1, 37.4), (HOLE_R + 0.5, 37.9), (HOLE_R + 1.6, 37.9), (HOLE_R + 2.0, 36.8)], 56)

# พัดลมคู่แบบมีวงแหวนเชื่อมปลายใบ
for n, s in (("1", -1), ("2", 1)):
    fan(MID + s * GAP, CY, 44.6, 29.6, blades=10, hub_r=18, suffix=n, spin=-s, half_deg=(17.5, 14.5), sweep_deg=34, cap_r=12, motor_r=49, strut="Panel")
    ring("Fan" + n, MID + s * GAP, CY, [(44.2, 26.6), (46.3, 26.6), (46.3, 32.4), (44.2, 32.4), (44.2, 26.6)], 48)

power_socket(140.5, 108.5)

# แผ่นหลังโลหะ: เว้นช่องตรงชิป + ช่องลมรูปบั้งปลายการ์ด
back = add(bm_prism([(-18, 3), (203, 3), (211, 11), (211, 97), (203, 105), (-18, 105)], -3.0, -1.9), "Backplate")
cut_prism(back, [(CHIP[0] - 30, CHIP[1] - 35), (CHIP[0] + 30, CHIP[1] - 35), (CHIP[0] + 30, CHIP[1] + 35), (CHIP[0] - 30, CHIP[1] + 35)], -6, 0)
for i in range(4):
    x = 171 + i * 8.5
    cut_prism(back, [(x, 20), (x + 4, 20), (x + 11, 54), (x + 4, 88), (x, 88), (x + 7, 54)], -6, 0)
for y in (16, 92):  # เส้นอำพันตามยาว
    add(bm_prism([(104, y - 1.3), (160, y - 1.3), (160, y + 1.3), (104, y + 1.3)], -3.3, -2.9), "Amber")
for x, y in ((-8, 13), (-8, 95), (205, 14), (205, 94)):
    cyl("Plastic", x, y, 2.4, -3.5, -2.9, 12)
cooler_brace(*CHIP)

# ขาเหล็ก: ช่องลมข้าวหลามตัดสลับแถว + HDMI 1 / DisplayPort 3
bracket(112, [[(y + 4.4, z), (y, z + 4.4), (y - 4.4, z), (y, z - 4.4)] for row, z in enumerate((20.5, 30.5)) for y in (13 + row * 5 + i * 10 for i in range(9))])
port(9, 24, 3.2, 9.4)
for y in (33, 57, 81):
    port(y, y + 16.5, 3.2, 9.2)

text("RTX 3060", 13, 42, CY + 57.5, 23.0)
finish("RTX_3060_12GB", "rtx_3060_12gb", HERE)
