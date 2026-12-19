"""
RX 9070 XT 16GB พัดลม 3 ตัว หนา 3 สล็อต สีแดงเข้มตัดเกราะเทาเหล็ก ทรงเหลี่ยมลบมุม
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  rx_9070_xt.blend / rx_9070_xt.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง Sapphire PULSE Radeon RX 9070 XT 16GB: 320 x 120.25 x 61.6 มม. / HDMI 2 + DisplayPort 2
https://www.sapphiretech.com/en/consumer/pulse-radeon-rx-9070-xt-16g-gddr6
พัดลม 3 ตัว / ไฟเลี้ยง 8 พิน 2 ช่อง / แผ่นหลังโลหะ: https://www.techpowerup.com/review/sapphire-radeon-rx-9070-xt-pulse/4.html
(สีและหน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (150, 26, 36), 0.1, 0.38)     # แดงเข้ม
material("Armor", (58, 61, 68), 0.6, 0.4)        # เกราะเทาเหล็ก
material("Stripe", (236, 238, 242), 0.0, 0.4)    # เส้นขาว
material("Backplate", (46, 48, 54), 0.7, 0.4)
material("Copper", (190, 112, 72), 1.0, 0.3)
material("PCB", (24, 26, 31), 0.0, 0.5)

X0, X1, Y0, Y1 = -13.0, 298.0, 1.0, 112.25   # ขอบฝาครอบ
MID, CY = (X0 + X1) / 2, (Y0 + Y1) / 2
PITCH, HOLE_R = 101.0, 44.0                  # ระยะห่างพัดลม / รัศมีช่องพัดลม
FACE = 56.1                                  # ผิวหน้าฝาครอบ (61.6 - แผ่นหลัง 3.5 - ลายที่ยื่นออกมา 2.0)
CUT = 16.0                                   # ลบมุม 45 องศา
CHIP = (74.0, 54.0)
FANS = [MID - PITCH, MID, MID + PITCH]


def body(inset):
    a, b, c, d, k = X0 + inset, X1 - inset, Y0 + inset, Y1 - inset, CUT - inset * 0.4142
    return [(b, c + k), (b, d - k), (b - k, d), (a + k, d), (a, d - k), (a, c + k), (a + k, c), (b - k, c)]


def corner_inset(x):
    return max(CUT + 2.6 - min(x - X0, X1 - x), 0)


def holes(target, margin=0.0):
    for cx in FANS:
        cut(target, cyl("_", cx, CY, HOLE_R + margin, 8, 80, 60))


def line(group, a, b, half, z0, z1):
    """แถบตรงจากจุด a ถึง b กว้าง 2*half"""
    dx, dy = b[0] - a[0], b[1] - a[1]
    n = math.hypot(dx, dy)
    nx, ny = -dy / n * half, dx / n * half
    return plate(group, [(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)], z0, z1)


pcb(-19, 212, 105)

# ฮีตซิงก์: ฐาน + ฮีตไปป์ 6 เส้น + ครีบตั้งขวางความยาว
box("Heatsink", 22, 170, 12, 96, 2.4, 5.0)
box("Plastic", CHIP[0] - 19, CHIP[0] + 19, CHIP[1] - 19, CHIP[1] + 19, 0.8, 2.6)  # ตัวชิป
for y in (24, 37, 50, 63, 76, 89):
    cyl("Copper", 0, 0, 3.0, -4, 290, 12, matrix=Matrix.Translation((0, y, 8.6)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
for i in range(75):
    x = -6 + i * 4.0
    inset = corner_inset(x if x < MID else x + 0.9)
    high = Y1 - 6 - inset
    if 167 < x < 214:
        high = 97  # หลบหัวไฟ
    box("Heatsink", x, x + 0.9, Y0 + 6 + inset, high, 5.0, 40.0)

# ฝาครอบแดง ลบมุม 45 องศา
shroud = loft("Shroud", [(body(0), 12.5), (body(0), FACE - 1.8), (body(1.6), FACE)], 30)
holes(shroud)
cut_prism(shroud, body(2.4), 5, FACE - 2.4)

# เกราะเทาเหล็ก: หัวลูกศรที่ปลายสองข้าง + ทรงนาฬิกาทรายระหว่างพัดลม
for s in (-1, 1):
    ex = X0 if s < 0 else X1
    pts = [(ex, Y0 + CUT + 3), (ex - s * (CUT + 3), Y0), (ex - s * 40, Y0), (ex - s * 12, CY), (ex - s * 40, Y1), (ex - s * (CUT + 3), Y1), (ex, Y1 - CUT - 3)]
    pts = [(x, min(max(y, Y0 + 2.6), Y1 - 2.6)) for x, y in pts]
    pts = [(min(max(x, X0 + 2.6), X1 - 2.6), y) for x, y in pts]
    cap = plate("Armor", pts if s > 0 else pts[::-1], FACE - 0.4, FACE + 1.6, 0.6)
    cut(cap, cyl("_", FANS[0 if s < 0 else 2], CY, HOLE_R + 2.0, 8, 80, 60))
    for k in (0, 1):  # เส้นขาวคู่ขนานกับมุมที่ลบไว้ บนเกราะมุมบนและมุมล่าง (ไม่ทับช่องพัดลม)
        off = 24 + k * 5
        line("Stripe", (ex - s * off, Y1 - 7), (ex - s * (off - 10), Y1 - 17), 0.9, FACE + 1.4, FACE + 2.0)
        line("Stripe", (ex - s * off, Y0 + 7), (ex - s * (off - 10), Y0 + 17), 0.9, FACE + 1.4, FACE + 2.0)
for gx in (MID - PITCH / 2, MID + PITCH / 2):
    tie = plate("Armor", [(gx - 24, Y0 + 2.6), (gx + 24, Y0 + 2.6), (gx + 4, CY), (gx + 24, Y1 - 2.6), (gx - 24, Y1 - 2.6), (gx - 4, CY)], FACE - 0.4, FACE + 1.6, 0.6)
    holes(tie, 2.0)
    box("Stripe", gx - 0.8, gx + 0.8, Y0 + 5, Y0 + 15, FACE + 1.4, FACE + 2.0)
    box("Stripe", gx - 0.8, gx + 0.8, Y1 - 15, Y1 - 5, FACE + 1.4, FACE + 2.0)

# พัดลม 3 ตัว: ตัวกลางหมุนสวนสองตัวข้าง
for n, cx in enumerate(FANS, 1):
    ring("Armor", cx, CY, [(HOLE_R - 0.1, 46.0), (HOLE_R - 0.1, FACE + 1.0), (HOLE_R + 0.3, FACE + 1.4), (HOLE_R + 1.6, FACE + 1.4), (HOLE_R + 1.9, FACE)], 60)
    fan(cx, CY, 42.4, 49.0, blades=9, hub_r=16.0, suffix=str(n), spin=-1 if n == 2 else 1, half_deg=(18, 15), sweep_deg=36, cap_r=11, motor_r=45, strut="Plastic")
    material_of["FanCap" + str(n)] = "Shroud"

power_socket(168, 104.5)
power_socket(190, 104.5)

# แผ่นหลัง: ช่องตรงชิป + บั้งแดง + ช่องลมเฉียงที่ปลายการ์ด (ลมทะลุได้)
back = add(bm_prism([(-18, 3), (X1 - CUT, 3), (X1 - 2, 3 + CUT - 2), (X1 - 2, 110 - CUT + 2), (X1 - CUT, 110), (-18, 110)], -3.0, -1.9), "Backplate")
cut_prism(back, [(CHIP[0] - 30, CHIP[1] - 36), (CHIP[0] + 30, CHIP[1] - 36), (CHIP[0] + 30, CHIP[1] + 36), (CHIP[0] - 30, CHIP[1] + 36)], -6, 0)
for i in range(11):
    x = 222 + i * 6.4
    cut_prism(back, [(x, 16), (x + 3.2, 16), (x + 3.2 + 14, 96), (x + 14, 96)], -6, 0)
for k in range(3):  # บั้ง >>> ชี้ไปทางขาเหล็ก
    x = 140 + k * 14
    for sy in (-1, 1):
        a, b = (x + 20, CY + sy * 32), (x, CY)
        dx, dy = b[0] - a[0], b[1] - a[1]
        n = math.hypot(dx, dy)
        nx, ny = -dy / n * 2.2, dx / n * 2.2
        add(bm_prism([(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)][::sy], -3.3, -2.9), "Shroud")
for x, y in ((-11, 10), (-11, 103), (204, 10), (204, 103)):
    cyl("Plastic", x, y, 2.4, -3.5, -2.9, 12)
cooler_brace(*CHIP)

# ขาเหล็ก: ช่องลมเฉียง + HDMI x2 + DisplayPort x2
vents = [[(y, 14), (y + 3.4, 14), (y + 9.4, 35), (y + 6, 35)] for y in (6 + i * 7.0 for i in range(14))]
bracket(113, vents)
for y0, y1 in ((10, 25), (31, 46), (53, 69), (75, 91)):
    port(y0, y1, 3.2, 9.2)

text("RX 9070 XT", 14, 66, Y1, 35.0)
material_of["Text"] = "Stripe"
finish("RX_9070_XT", "rx_9070_xt", HERE)
