"""
RX 7600 พัดลมคู่ตัวใหญ่ มีแผ่นหลังโลหะ แต่งสีแดง
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  rx_7600.blend / rx_7600.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง Sapphire PULSE Radeon RX 7600 8G: 240 x 107.1 x 44.07 มม. 2 สล็อต
HDMI 1 + DisplayPort 3 / ไฟเลี้ยง 8 พิน / แผ่นหลังอะลูมิเนียม (หน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.sapphiretech.com/en/consumer/pulse-radeon-rx-7600-8g-gddr6
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (36, 37, 42), 0.0, 0.45)
material("Panel", (84, 87, 96), 0.6, 0.38)        # แผ่นซ้อนสีเทาปืน
material("Red", (206, 36, 40), 0.1, 0.35)         # สีเด่นของการ์ดใบนี้
material("Backplate", (58, 61, 69), 0.7, 0.4)     # แผ่นหลังโลหะ
material("Copper", (190, 112, 72), 1.0, 0.3)
material("PCB", (24, 26, 31), 0.0, 0.5)

MID, CY = 102.5, 50.0      # กลางฝาครอบ
GAP, HOLE_R = 52.0, 44.0   # ระยะพัดลมจากกลาง / รัศมีช่องพัดลม
CHIP = (66.0, 50.0)


def at(points, sx=1, sy=1):
    return [(MID + sx * x, CY + sy * y) for x, y in points]


def arc(cx, r, a0, a1, n):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


pcb(-19, 172, 98)

# ฮีตซิงก์ยาวเลยบอร์ด: ฐาน + ฮีตไปป์ 4 เส้น + ครีบตั้งขวางความยาว
box("Heatsink", 24, 110, 14, 86, 2.4, 5.0)
box("Plastic", CHIP[0] - 17, CHIP[0] + 17, CHIP[1] - 17, CHIP[1] + 17, 0.8, 2.6)  # ตัวชิป
for y in (23, 41, 59, 77):
    cyl("Copper", 0, 0, 3.0, -5, 208, 12, matrix=Matrix.Translation((0, y, 8.4)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
for i in range(54):
    x = -7 + i * 4.0
    low = max(9, 1 + (x - 194.5) * 1.15 + 6)                                     # หลบมุมล่างที่ตัด
    high = 85 if 143 < x < 169 else min(91, 99 - (x - 202.5) * 1.23 - 6)         # หลบหัวไฟ / มุมบนที่ตัด
    box("Heatsink", x, x + 0.9, low, high, 5.0, 22.5)

# ฝาครอบ: ปลายขวาตัดเฉียงเป็นหัวลิ่ม
outline = at([(-115.5, -37), (-104, -49), (92, -49), (115.5, -22), (115.5, 30), (100, 49), (-104, 49), (-115.5, 37)])
shroud = plate("Shroud", outline, 12.5, 38.5, 4.0)
for s in (-1, 1):
    cut(shroud, cyl("_", MID + s * GAP, CY, HOLE_R, 8, 60, 56))
cut_prism(shroud, [(MID + (x - MID) * 0.972, CY + (y - CY) * 0.94) for x, y in outline], 5, 33)
for s in (-1, 1):  # ช่องลมแนวนอน 4 ช่องที่ปลายทั้งสองข้าง
    for v in (-11.5, -4.5, 2.5, 9.5):
        cut_prism(shroud, at([(103.5, v - 1), (110.5, v - 1), (110.5, v + 2.5), (103.5, v + 2.5)], s), 20, 60)

# แผ่นซ้อน: ตัว X ระหว่างพัดลม / โค้งแดงด้านนอกพัดลม / ขอบเทาในช่องพัดลม
right = [(5.2, 0), (9.6, 19), (15.8, 30), (25, 38.5), (25, 44.5)]
plate("Panel", at(right + [(-x, y) for x, y in right[::-1]] + [(-x, -y) for x, y in right[1:]] + [(x, -y) for x, y in right[:0:-1]]), 37.6, 39.8, 0.7)
for sy in (-1, 1):
    for k in range(3):  # ร่องบั้งบนแผ่น X
        y = 24 + k * 6
        w = 5 + k * 3.2
        plate("Plastic", at([(-w, y + 2), (0, y - 2), (w, y + 2), (w, y + 4.2), (0, y + 0.2), (-w, y + 4.2)], 1, sy), 39.0, 40.1)
for s in (-1, 1):
    ring("Panel", MID + s * GAP, CY, [(HOLE_R - 0.1, 26.0), (HOLE_R - 0.1, 38.9), (HOLE_R + 0.4, 39.3), (HOLE_R + 1.2, 39.3), (HOLE_R + 1.6, 38.3)], 56)
    plate("Red", at(arc(GAP, 50.2, -58, 58, 22) + arc(GAP, 46.6, 58, -58, 22), s), 37.6, 40.0, 0.5, 30)
    for sy in (-1, 1):
        cyl("Plastic", MID + s * 88, CY + sy * 41.8, 1.9, 37.5, 39.0, 12, chamfer=0.4)

# พัดลมคู่ หมุนสวนทางกัน ใบเคียวกวาดยาว
for n, s in (("1", -1), ("2", 1)):
    fan(MID + s * GAP, CY, 42.3, 31.0, blades=11, hub_r=16.5, suffix=n, spin=-s, half_deg=(16.5, 12.5), sweep_deg=48, cap_r=10, motor_r=45)
    material_of["FanCap" + n] = "Panel"

power_socket(146.5, 101.5)

# แผ่นหลังโลหะ: เว้นช่องตรงชิป + ช่องระบายลมปลายการ์ด
back = add(bm_prism([(-18, 3), (194, 3), (218, 29), (218, 80), (202.5, 99), (-18, 99)], -3.0, -1.9), "Backplate")
cut_prism(back, [(CHIP[0] - 30, CHIP[1] - 35), (CHIP[0] + 30, CHIP[1] - 35), (CHIP[0] + 30, CHIP[1] + 35), (CHIP[0] - 30, CHIP[1] + 35)], -6, 0)
for i in range(7):
    y = 24 + i * 9
    cut_prism(back, [(179, y), (207, y), (210, y + 4.6), (182, y + 4.6)], -6, 0)
for x in (112, 120):  # แถบเฉียงสีแดงบนแผ่นหลัง
    add(bm_prism([(x, 12), (x + 4, 12), (x + 34, 90), (x + 30, 90)], -3.3, -2.9), "Red")
for x, y in ((-8, 12), (-8, 90), (172, 12), (172, 90)):
    cyl("Plastic", x, y, 2.4, -3.5, -2.9, 12)
cooler_brace(*CHIP)

# ขาเหล็ก: ช่องลมเฉียงกว้าง + HDMI 1 / DisplayPort 3
bracket(112, [[(y, 19), (y + 8.5, 19), (y + 3, 34), (y - 5.5, 34)] for y in (15 + i * 14.5 for i in range(6))])
port(9, 24, 3.2, 9.4)
for y in (33, 57, 81):
    port(y, y + 16.5, 3.2, 9.2)

text("RX 7600", 13, 36, 99.0, 24.0)
finish("RX_7600", "rx_7600", HERE)
