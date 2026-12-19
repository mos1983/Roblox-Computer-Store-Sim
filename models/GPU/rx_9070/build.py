"""
RX 9070 16GB พัดลมใหญ่คู่ หนา 2.5 สล็อต แนวอาร์ตเดโค สีเขียวเข้ม-ทองเหลือง มุมขั้นบันได
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  rx_9070.blend / rx_9070.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง Sapphire PULSE Radeon RX 9070 16GB: 280 x 120.25 x 51.5 มม. 2.5 สล็อต
HDMI 2 + DisplayPort 2 / ไฟเลี้ยง 8 พิน 2 ช่อง / แผ่นหลังอะลูมิเนียม (สีและหน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.sapphiretech.com/en/consumer/pulse-radeon-rx-9070-16g-gddr6
พัดลม 2 ตัว: https://www.club386.com/amd-radeon-rx-9070-review
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (26, 70, 54), 0.1, 0.38)      # เขียวเข้ม
material("Panel", (13, 36, 29), 0.1, 0.45)
material("Brass", (206, 164, 84), 0.95, 0.28)
material("Backplate", (22, 54, 44), 0.6, 0.4)
material("Copper", (190, 112, 72), 1.0, 0.3)
material("PCB", (24, 26, 31), 0.0, 0.5)
material("Text", (206, 164, 84), 0.9, 0.3)

X0, X1, Y0, Y1 = -13.0, 258.0, 1.0, 112.25   # ขอบฝาครอบ
MID, CY = (X0 + X1) / 2, (Y0 + Y1) / 2
GAP, HOLE_R = 78.0, 49.0                     # ระยะพัดลมจากกลาง / รัศมีช่องพัดลม
STEP = 7.0                                   # ขนาดขั้นบันไดที่มุม (มุมละ 2 ขั้น)
CHIP = (70.0, 54.0)


def stepped(x0, x1, y0, y1, inset=0.0, left=True):
    """สี่เหลี่ยมมุมขั้นบันได (left = False ให้ด้านซ้ายเป็นมุมฉากธรรมดา)"""
    a, b, c, d, s = x0 + inset, x1 - inset, y0 + inset, y1 - inset, STEP
    pts = [(b, c + 2 * s), (b, d - 2 * s), (b - s, d - 2 * s), (b - s, d - s), (b - 2 * s, d - s), (b - 2 * s, d)]
    if left:
        pts += [(a + 2 * s, d), (a + 2 * s, d - s), (a + s, d - s), (a + s, d - 2 * s), (a, d - 2 * s),
                (a, c + 2 * s), (a + s, c + 2 * s), (a + s, c + s), (a + 2 * s, c + s), (a + 2 * s, c)]
    else:
        pts += [(a, d), (a, c)]
    return pts + [(b - 2 * s, c), (b - 2 * s, c + s), (b - s, c + s), (b - s, c + 2 * s)]


def corner_inset(x0, x1):
    """ครีบที่ x0..x1 ต้องหดบน-ล่างกี่ มม. ให้พ้นมุมขั้นบันได"""
    edge = min(x0 - X0, X1 - x1)
    return 2 * STEP if edge < STEP + 2.6 else STEP if edge < 2 * STEP + 2.6 else 0


def strip(group, x, half_w, half_h, z0, z1, chamfer=0.0):
    plate(group, [(x - half_w, CY - half_h), (x + half_w, CY - half_h), (x + half_w, CY + half_h), (x - half_w, CY + half_h)], z0, z1, chamfer)


pcb(-19, 176, 105)

# ฮีตซิงก์: ฐาน + ฮีตไปป์ 5 เส้น + ครีบตั้งขวางความยาว
box("Heatsink", 22, 150, 14, 94, 2.4, 5.0)
box("Plastic", CHIP[0] - 18, CHIP[0] + 18, CHIP[1] - 18, CHIP[1] + 18, 0.8, 2.6)  # ตัวชิป
for y in (26, 41, CY, 72, 87):
    cyl("Copper", 0, 0, 3.0, -5, 249, 12, matrix=Matrix.Translation((0, y, 8.6)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
for i in range(65):
    x = -6 + i * 4.0
    inset = corner_inset(x, x + 0.9)
    high = Y1 - 6 - inset
    if 127 < x < 176:
        high = 97  # หลบหัวไฟ
    box("Heatsink", x, x + 0.9, Y0 + 6 + inset, high, 5.0, 31.0)

# ฝาครอบมุมขั้นบันได
shroud = loft("Shroud", [(stepped(X0, X1, Y0, Y1), 12.5), (stepped(X0, X1, Y0, Y1), 44.9), (stepped(X0, X1, Y0, Y1, 1.6), 46.5)], 25)
for s in (-1, 1):
    cut(shroud, cyl("_", MID + s * GAP, CY, HOLE_R, 8, 60, 64))
cut_prism(shroud, stepped(X0, X1, Y0, Y1, 2.4), 5, 43.8)
for sx in (-1, 1):  # ช่องลมไล่ระดับเหมือนท่อออร์แกน โค้งตามพัดลม
    for sy in (-1, 1):
        for off in (25.0, 31.0, 37.0):
            low = math.sqrt(60 ** 2 - (GAP - off) ** 2) + 1.5
            xa, xb = sorted((MID + sx * (off - 1.6), MID + sx * (off + 1.6)))
            ya, yb = sorted((CY + sy * low, CY + sy * 50.5))
            cut_prism(shroud, [(xa, ya), (xb, ya), (xb, yb), (xa, yb)], 40, 60)

# ลายกลางการ์ด: แถบทองไล่ระดับบนแผ่นเข้ม + เส้นโค้งซ้อนรอบพัดลม
strip("Panel", MID, 20.2, 50.0, 46.3, 47.0, 0.4)
for k, half_h in enumerate((46.0, 37.0, 28.0, 19.0)):
    for s in ((1,) if k == 0 else (-1, 1)):
        strip("Brass", MID + s * k * 5.4, 1.9 if k == 0 else 1.4, half_h, 46.8, 48.0, 0.4)
for s in (-1, 1):
    cx = MID + s * GAP
    ring("Brass", cx, CY, [(HOLE_R - 0.1, 41.0), (HOLE_R - 0.1, 47.6), (HOLE_R + 0.2, 47.9), (HOLE_R + 1.2, 47.9), (HOLE_R + 1.4, 46.4)], 64)
    for r, spread in ((53.4, 42), (56.4, 34)):
        a = [math.radians(-spread + 2 * spread * i / 18) for i in range(19)]
        pts = [((r - 0.7) * math.cos(t), (r - 0.7) * math.sin(t)) for t in a] + [((r + 0.7) * math.cos(t), (r + 0.7) * math.sin(t)) for t in a[::-1]]
        plate("Brass", [(cx - s * x, CY + y) for x, y in pts], 46.3, 47.3)
    for sy in (-1, 1):  # น็อตที่มุมด้านนอก
        cyl("Brass", cx + s * 43.5, CY + sy * 41.0, 2.3, 46.3, 47.3, 16, chamfer=0.4)

# พัดลมใหญ่ 11 ใบ
for n, s in (("1", -1), ("2", 1)):
    fan(MID + s * GAP, CY, 47.4, 40.0, blades=11, hub_r=18.0, suffix=n, spin=-s, half_deg=(14, 12), sweep_deg=38, cap_r=12.5, motor_r=51, strut="Plastic")
    material_of["FanCap" + n] = "Brass"

# เส้นทองคู่บนสันการ์ด + หัวไฟ 2 ช่อง
for z in (17.0, 41.5):
    box("Brass", X0 + 2 * STEP + 3, X1 - 2 * STEP - 3, Y1 - 0.3, Y1 + 0.35, z, z + 1.0)
power_socket(130, 112.0)
power_socket(152, 112.0)

# แผ่นหลัง: ช่องตรงชิปกรอบทอง + แถบไล่ระดับ + ช่องลมไล่ระดับที่ปลายการ์ด
back = add(bm_prism(stepped(-18, 256, 3, 110, 0, False), -3.0, -1.9), "Backplate")
window = [(CHIP[0] - 30, CHIP[1] - 35), (CHIP[0] + 30, CHIP[1] - 35), (CHIP[0] + 30, CHIP[1] + 35), (CHIP[0] - 30, CHIP[1] + 35)]
cut_prism(back, window, -6, 0)
for i, half_h in enumerate((16, 23, 30, 37, 44, 37, 30, 23, 16)):
    x = 185 + i * 7.2
    cut_prism(back, [(x - 2.3, CY - half_h), (x + 2.3, CY - half_h), (x + 2.3, CY + half_h), (x - 2.3, CY + half_h)], -6, 0)
frame = box("Brass", CHIP[0] - 32.2, CHIP[0] + 32.2, CHIP[1] - 37.2, CHIP[1] + 37.2, -3.3, -2.6)
cut_prism(frame, window, -6, 0)
for k, half_h in enumerate((37.2, 29.0, 21.0, 13.0, 5.0)):
    for s in (-1, 1):
        x = CHIP[0] + s * (36.6 + k * 4.6)
        box("Brass", x - 1.1, x + 1.1, CHIP[1] - half_h, CHIP[1] + half_h, -3.3, -2.9)
for x, y in ((-11, 10), (-11, 103), (168, 10), (168, 103)):
    cyl("Plastic", x, y, 2.4, -3.5, -2.9, 12)
cooler_brace(*CHIP)

# ขาเหล็ก: ช่องลมแถบยาวไล่ระดับ + HDMI x2 + DisplayPort x2
vents = []
for i in range(16):
    y, top = 10 + i * 6.0, 35.0 - (0, 3.5, 7, 10.5, 7, 3.5)[i % 6]
    vents.append([(y, 13.5), (y + 3.2, 13.5), (y + 3.2, top), (y, top)])
bracket(113, vents)
for y0, y1 in ((10, 25), (31, 46), (53, 69), (75, 91)):
    port(y0, y1, 3.2, 9.2)

text("RX 9070", 14, 62, Y1, 29.8)
finish("RX_9070", "rx_9070", HERE)
