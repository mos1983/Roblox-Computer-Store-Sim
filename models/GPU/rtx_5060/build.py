"""
RTX 5060 8GB พัดลมคู่ตัวสั้น ธีมรังผึ้งหกเหลี่ยม สีครีม-เขียวอมฟ้า-ส้ม
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  rtx_5060.blend / rtx_5060.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง MSI GeForce RTX 5060 8G VENTUS 2X OC: 197 x 120 x 41 มม.
DisplayPort 3 + HDMI 1 / ไฟเลี้ยง 8 พิน / แผ่นหลังมีช่องลมทะลุ (สีและหน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.msi.com/Graphics-Card/GeForce-RTX-5060-8G-VENTUS-2X-OC/Specification
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (222, 211, 188), 0.0, 0.45)   # ครีม
material("Panel", (30, 108, 112), 0.1, 0.4)      # เขียวอมฟ้า
material("Orange", (236, 122, 52), 0.05, 0.4)
material("Backplate", (36, 70, 76), 0.5, 0.42)
material("Copper", (190, 112, 72), 1.0, 0.3)
material("PCB", (24, 26, 31), 0.0, 0.5)
material("Text", (24, 74, 80), 0.0, 0.45)

X0, X1, Y0, Y1 = -13.0, 175.0, 1.0, 112.0   # ขอบฝาครอบ
MID, CY = (X0 + X1) / 2, (Y0 + Y1) / 2
GAP, HOLE_R = 47.0, 40.5                    # ระยะพัดลมจากกลาง / รัศมีช่องพัดลม
TAN30 = math.tan(math.radians(30))
CHIP = (60.0, 54.0)


def hexagon(cx, cy, r, turn=90):
    """หกเหลี่ยม r = กลางถึงมุม / turn 90 = ปลายแหลมชี้ขึ้น, 0 = ด้านเรียบอยู่บน"""
    return [(cx + r * math.cos(math.radians(turn + 60 * i)), cy + r * math.sin(math.radians(turn + 60 * i))) for i in range(6)]


def body(inset):
    """ฝาครอบทรงหกเหลี่ยมยืดยาว ปลายสองข้างลาด 30 องศา (inset = หดเข้าทุกด้านเท่ากัน)"""
    x, y = (X1 - X0) / 2 - inset, (Y1 - Y0) / 2 - inset
    side = (Y1 - Y0) / 2 - GAP * TAN30 - inset / math.cos(math.radians(30)) + inset * TAN30  # ครึ่งสูงของขอบปลาย
    flat = x - (y - side) / TAN30                                                            # ครึ่งยาวของขอบบน
    pts = [(x, side), (flat, y), (-flat, y), (-x, side), (-x, -side), (-flat, -y), (flat, -y), (x, -side)]
    return [(MID + px, CY + py) for px, py in pts]


def slope(x):
    """ที่ตำแหน่ง x ขอบบน-ล่างของฝาครอบลาดเข้ามากี่ มม."""
    return max(abs(x - MID) - GAP, 0) * TAN30


pcb(-19, 128, 105)

# ฮีตซิงก์: ฐาน + ฮีตไปป์ 3 เส้น + ครีบตั้งขวางความยาว
box("Heatsink", 22, 104, 16, 92, 2.4, 5.0)
box("Plastic", CHIP[0] - 15, CHIP[0] + 15, CHIP[1] - 15, CHIP[1] + 15, 0.8, 2.6)  # ตัวชิป
for y in (36, CY, 77):
    cyl("Copper", 0, 0, 3.0, -6, 167, 12, matrix=Matrix.Translation((0, y, 8.4)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
for i in range(44):
    x = -5 + i * 4.0
    inset = slope(x if x < MID else x + 0.9)
    high = Y1 - 7 - inset
    if 101 < x < 127:
        high = 97  # หลบหัวไฟ
    box("Heatsink", x, x + 0.9, Y0 + 6 + inset, high, 5.0, 20.5)

# ฝาครอบ
shroud = loft("Shroud", [(body(0), 12.5), (body(0), 33.2), (body(0.9), 35.0), (body(2.4), 36.0)], 25)
for s in (-1, 1):
    cut(shroud, cyl("_", MID + s * GAP, CY, HOLE_R, 8, 60, 56))
cut_prism(shroud, body(2.6), 5, 33.4)
for s in (-1, 1):  # ช่องลมรังผึ้งในสามเหลี่ยมระหว่างพัดลม (บนและล่าง)
    for y, xs in ((33.5, (0,)), (40.5, (-12.15, -4.05, 4.05, 12.15)), (47.5, (-24.3, -16.2, -8.1, 0, 8.1, 16.2, 24.3))):
        for x in xs:
            cut_prism(shroud, hexagon(MID + x, CY + s * y, 3.2), 25, 60)

# แผ่นหกเหลี่ยมรอบพัดลม + น็อตหกเหลี่ยมที่มุม + ขอบช่องลมสีส้ม
for s in (-1, 1):
    cx = MID + s * GAP
    panel = plate("Panel", hexagon(cx, CY, 50.8), 35.6, 37.2, 0.7)
    cut(panel, cyl("_", cx, CY, HOLE_R, 8, 60, 56))
    ring("Orange", cx, CY, [(HOLE_R - 0.1, 27.0), (HOLE_R - 0.1, 37.2), (HOLE_R + 0.2, 37.5), (HOLE_R + 1.0, 37.5), (HOLE_R + 1.2, 36.9)], 56)
    for k in range(6):
        a = math.radians(30 + 60 * k)
        plate("Accent", hexagon(cx + 45.6 * math.cos(a), CY + 45.6 * math.sin(a), 2.1, 0), 37.0, 37.5, 0.25)

# พัดลมคู่ 9 ใบ
for n, s in (("1", -1), ("2", 1)):
    fan(MID + s * GAP, CY, 39.0, 29.6, blades=9, hub_r=15.0, suffix=n, spin=-s, half_deg=(18, 14.5), sweep_deg=36, cap_r=10, motor_r=42, strut="Plastic")
    material_of["FanCap" + n] = "Orange"

power_socket(104, 112.0)

# แผ่นหลัง: ช่องหกเหลี่ยมตรงชิป + รังผึ้งตรงปลายการ์ด (ลมทะลุได้)
back = add(bm_prism([(-18, 3), (MID + GAP, 3), (172, 28.4), (172, 84.6), (MID + GAP, 110), (-18, 110)], -3.0, -1.9), "Backplate")
cut_prism(back, hexagon(*CHIP, 45, 0), -6, 0)
for col in range(4):
    x = 135.5 + col * 9.6
    for row in range(-4, 5):
        y = CY + (row + (0.5 if col % 2 else 0)) * 11.1
        if abs(y - CY) < 47 - slope(x + 4.5):
            cut_prism(back, hexagon(x, y, 5.2, 0), -6, 0)
ring("Orange", *CHIP, [(45.2, -2.5), (45.2, -3.3), (47.2, -3.3), (47.2, -2.5)], 6)
for x, y in ((-11, 10), (-11, 103), (122, 10), (122, 103)):
    cyl("Plastic", x, y, 2.4, -3.5, -2.9, 12)
cooler_brace(*CHIP)

# ขาเหล็ก: ช่องลมรังผึ้ง + DisplayPort x3 + HDMI
vents = [hexagon(y, z, 3.7) for row, z in enumerate((17.0, 24.2, 31.4)) for y in (14 + (row % 2) * 4.15 + i * 8.3 for i in range(10))]
bracket(113, vents)
for y0, y1 in ((10, 26), (32, 48), (54, 70), (77, 91)):
    port(y0, y1, 3.2, 9.2)

text("RTX 5060", 13, 68, Y1, 23.0)
finish("RTX_5060", "rtx_5060", HERE)
