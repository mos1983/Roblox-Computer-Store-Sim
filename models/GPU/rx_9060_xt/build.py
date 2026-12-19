"""
RX 9060 XT 16GB พัดลมคู่ ทรงปลายมน แต่งเส้นม่วงรูปตัว S
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  rx_9060_xt.blend / rx_9060_xt.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง Sapphire PULSE Radeon RX 9060 XT 16GB: 240 x 111.25 x 46.08 มม. 2.3 สล็อต
HDMI 2 + DisplayPort 1 / ไฟเลี้ยง 8 พิน / แผ่นหลังอะลูมิเนียม (สีและหน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์)
https://www.sapphiretech.com/en/consumer/pulse-radeon-rx-9060-xt-16g-gddr6
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (46, 47, 56), 0.0, 0.42)
material("Panel", (104, 106, 120), 0.5, 0.38)     # เส้นรองสีเทา
material("Purple", (146, 74, 224), 0.1, 0.35)     # สีเด่นของการ์ดใบนี้
material("Backplate", (70, 72, 84), 0.7, 0.4)
material("Copper", (190, 112, 72), 1.0, 0.3)
material("PCB", (24, 26, 31), 0.0, 0.5)

X0, X1, Y0, Y1 = -13.0, 218.0, 1.0, 103.25   # ขอบฝาครอบ
MID, CY = (X0 + X1) / 2, (Y0 + Y1) / 2
CORNER = 36.0                                 # รัศมีมุมฝาครอบ
GAP, HOLE_R = 56.0, 43.4                      # ระยะพัดลมจากกลาง / รัศมีช่องพัดลม
CHIP = (64.0, 50.0)


def arc(cx, cy, r, a0, a1, n):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def rounded(x0, x1, y0, y1, left, right, n=10):
    """สี่เหลี่ยมมุมโค้ง กำหนดรัศมีด้านซ้ายกับด้านขวาแยกกัน"""
    return (arc(x1 - right, y1 - right, right, 0, 90, n) + arc(x0 + left, y1 - left, left, 90, 180, n)
            + arc(x0 + left, y0 + left, left, 180, 270, n) + arc(x1 - right, y0 + right, right, 270, 360, n))


def body(inset):
    return rounded(X0 + inset, X1 - inset, Y0 + inset, Y1 - inset, CORNER - inset, CORNER - inset)


def corner_inset(x):
    """ที่ตำแหน่ง x ขอบบน-ล่างของฝาครอบโค้งเข้ามากี่ มม."""
    d = max(X0 + CORNER - x, x - (X1 - CORNER), 0)
    return CORNER - math.sqrt(max(CORNER ** 2 - d ** 2, 0))


def ribbon(group, flip, z0, z1, half, chamfer):
    """เส้นรูปตัว S: โอบใต้พัดลมซ้าย พาดกลาง แล้วโอบเหนือพัดลมขวา (flip = -1 กลับบน-ล่าง)"""
    r = HOLE_R + 3.0
    touch = math.degrees(math.acos(r / GAP))  # มุมที่เส้นตรงกลางสัมผัสวงกลมพอดี รอยต่อจึงเรียบ
    line = arc(-GAP, 0, r, -128, -touch, 22)
    line += [(-x, -y) for x, y in line[::-1]]
    left, right = [], []
    for i, (x, y) in enumerate(line):
        ax, ay = line[max(i - 1, 0)]
        bx, by = line[min(i + 1, len(line) - 1)]
        size = math.hypot(bx - ax, by - ay)
        w = half * min(1, 0.12 + min(i, len(line) - 1 - i) / 7)  # ปลายเรียว
        nx, ny = -(by - ay) / size * w, (bx - ax) / size * w
        left.append((MID + x + nx, CY + flip * (y + ny)))
        right.append((MID + x - nx, CY + flip * (y - ny)))
    plate(group, left + right[::-1], z0, z1, chamfer, 35)


pcb(-19, 142, 101)

# ฮีตซิงก์ยาวเลยบอร์ด: ฐาน + ฮีตไปป์ 4 เส้น + ครีบตั้งขวางความยาว
box("Heatsink", 22, 108, 14, 88, 2.4, 5.0)
box("Plastic", CHIP[0] - 17, CHIP[0] + 17, CHIP[1] - 17, CHIP[1] + 17, 0.8, 2.6)  # ตัวชิป
for y in (28, 44, 60, 76):
    cyl("Copper", 0, 0, 3.0, 0, 207, 12, matrix=Matrix.Translation((0, y, 8.4)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
for i in range(54):
    x = -5 + i * 4.0
    inset = corner_inset(x if x < MID else x + 1)
    high = Y1 - 8 - inset
    if 111 < x < 136:
        high = 89  # หลบหัวไฟ
    box("Heatsink", x, x + 0.9, Y0 + 7 + inset, high, 5.0, 24.5)

# ฝาครอบ: มุมโค้งใหญ่ ขอบหน้ามน
shroud = loft("Shroud", [(body(0), 12.5), (body(0), 37.6), (body(0.9), 39.9), (body(2.8), 41.0)], 40)
for s in (-1, 1):
    cut(shroud, cyl("_", MID + s * GAP, CY, HOLE_R, 8, 60, 56))
cut_prism(shroud, [(MID + (x - MID) * 0.972, CY + (y - CY) * 0.94) for x, y in body(0)], 5, 35.5)
for s in (-1, 1):  # ช่องลมโค้งตามพัดลม 3 ช่องที่ปลายทั้งสองข้าง
    for a0, a1 in ((-31, -12), (-9, 9), (12, 31)):
        slot = arc(GAP, 0, 53.4, a0, a1, 5) + arc(GAP, 0, 50.2, a1, a0, 5)
        cut_prism(shroud, [(MID + s * x, CY + y) for x, y in slot], 20, 60)
    ring("Panel", MID + s * GAP, CY, [(HOLE_R - 0.1, 27.0), (HOLE_R - 0.1, 41.2), (HOLE_R + 0.2, 41.5), (HOLE_R + 0.7, 41.5), (HOLE_R + 0.9, 40.8)], 56)
ribbon("Panel", -1, 40.2, 41.7, 1.7, 0.4)
ribbon("Purple", 1, 40.2, 42.5, 2.0, 0.5)

# พัดลมคู่ ใบกว้าง 7 ใบ
for n, s in (("1", -1), ("2", 1)):
    fan(MID + s * GAP, CY, 41.8, 33.0, blades=7, hub_r=16.5, suffix=n, spin=-s, half_deg=(25, 20), sweep_deg=42, cap_r=11, motor_r=45)
    material_of["FanCap" + n] = "Panel"

power_socket(114, 104.5)

# แผ่นหลังโลหะ: เว้นช่องตรงชิป + ตะแกรงลมวงกลมตรงพัดลมตัวขวา (ลมทะลุการ์ดได้)
back = add(bm_prism(rounded(-18, 216, 3, 101, 4, 32), -3.0, -1.9), "Backplate")
cut_prism(back, [(CHIP[0] - 30, CHIP[1] - 35), (CHIP[0] + 30, CHIP[1] - 35), (CHIP[0] + 30, CHIP[1] + 35), (CHIP[0] - 30, CHIP[1] + 35)], -6, 0)
for i in range(9):
    v = -34 + i * 8.5
    half = math.sqrt(40 ** 2 - v ** 2)
    cut_prism(back, [(max(170 - half, 145), CY + v - 2.3), (170 + half, CY + v - 2.3), (170 + half, CY + v + 2.3), (max(170 - half, 145), CY + v + 2.3)], -6, 0)
wave = [(102 + 34 * i / 16, CY + 40 * math.sin(math.pi * (i / 16 - 0.5))) for i in range(17)]  # เส้นม่วงโค้งบนแผ่นหลัง
add(bm_prism([(x - 1.7, y) for x, y in wave] + [(x + 1.7, y) for x, y in wave[::-1]], -3.3, -2.9), "Purple")
for x, y in ((-10, 12), (-10, 92), (148, 9), (148, 95)):
    cyl("Plastic", x, y, 2.4, -3.5, -2.9, 12)
cooler_brace(*CHIP)

# ขาเหล็ก: ช่องลมกลม 2 แถว + HDMI / DisplayPort / HDMI
bracket(112, [arc(y, z, 4.1, 0, 330, 11) for row, z in enumerate((20.3, 30.3)) for y in (13 + row * 5.5 + i * 11 for i in range(8))])
port(13, 28, 3.2, 9.4)
port(43, 59.5, 3.2, 9.2)
port(75, 90, 3.2, 9.4)

text("RX 9060 XT", 13, 68, Y1, 25.0)
finish("RX_9060_XT", "rx_9060_xt", HERE)
