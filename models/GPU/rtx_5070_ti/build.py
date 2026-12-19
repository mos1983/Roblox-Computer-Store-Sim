"""
RTX 5070 Ti 16GB พัดลม 3 ตัว สีขาวล้วน แถบไฟฟ้าอมน้ำแข็งวนรอบพัดลม
วิธีรัน:  blender --background --python build.py            (เพิ่ม "-- none" ต่อท้าย = ไม่เรนเดอร์ภาพ)
ได้ไฟล์:  rtx_5070_ti.blend / rtx_5070_ti.fbx / render_*.png ในโฟลเดอร์เดียวกัน

ขนาดจริงอ้างอิง MSI GeForce RTX 5070 Ti 16G VENTUS 3X OC: 303 x 121 x 49 มม.
DisplayPort 3 + HDMI 1 / ไฟเลี้ยง 16 พิน 1 ช่อง / พัดลม 3 ตัว / แผ่นหลังโลหะมีช่องลม
https://www.msi.com/Graphics-Card/GeForce-RTX-5070-Ti-16G-VENTUS-3X-OC/Specification
(สีและหน้าตาเป็นดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์ / ส่วน "Glow" ใน Roblox ใช้วัสดุ Neon)
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from gpu_common import *  # noqa: E402,F403

material("Shroud", (232, 236, 241), 0.0, 0.35)   # ขาว
material("Panel", (38, 42, 50), 0.2, 0.4)        # แผ่นเข้มรอบพัดลม
material("Glow", (86, 198, 255), 0.0, 0.3)       # ฟ้าน้ำแข็ง
m = MAT["Glow"].node_tree.nodes["Principled BSDF"]
m.inputs["Emission Color"].default_value = (0.09, 0.56, 1.0, 1)
m.inputs["Emission Strength"].default_value = 3.0
material("Backplate", (206, 211, 218), 0.8, 0.32)
material("Copper", (190, 112, 72), 1.0, 0.3)
material("PCB", (24, 26, 31), 0.0, 0.5)
material("Text", (54, 60, 70), 0.0, 0.45)
material("Fan", (214, 219, 226), 0.0, 0.4)       # ใบพัดสีขาวเทา

X0, X1, Y0, Y1 = -13.0, 281.0, 1.0, 113.0   # ขอบฝาครอบ
MID, CY = (X0 + X1) / 2, (Y0 + Y1) / 2
PITCH, HOLE_R = 92.0, 43.0
FACE = 45.0                                 # ผิวหน้าฝาครอบ (49 - แผ่นหลัง 3.5 - แถบไฟที่ยื่นออกมา 0.5)
ROUND = 20.0                                # รัศมีมุมฝาครอบ
CHIP = (70.0, 55.0)
FANS = [MID - PITCH, MID, MID + PITCH]


def arc(cx, cy, r, a0, a1, n):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


def rounded(x0, x1, y0, y1, r, n=8):
    return arc(x1 - r, y1 - r, r, 0, 90, n) + arc(x0 + r, y1 - r, r, 90, 180, n) + arc(x0 + r, y0 + r, r, 180, 270, n) + arc(x1 - r, y0 + r, r, 270, 360, n)


def body(inset):
    return rounded(X0 + inset, X1 - inset, Y0 + inset, Y1 - inset, ROUND - inset)


def stadium(r, n=20):
    """ทรงแคปซูลครอบพัดลมทั้ง 3 ตัว"""
    return arc(FANS[2], CY, r, -90, 90, n) + arc(FANS[0], CY, r, 90, 270, n)


def corner_inset(x):
    d = max(X0 + ROUND - x, x - (X1 - ROUND), 0)
    return ROUND - math.sqrt(max(ROUND ** 2 - d ** 2, 0))


def socket_16pin(x0, y1):
    """หัวไฟ 16 พิน (12V-2x6): ขาใหญ่ 2 แถว แถวละ 6 + ขาสัญญาณเล็ก 4 ขา"""
    box("Socket", x0, x0 + 21.5, y1 - 12, y1, 1.4, 9.6, 0.4)
    for i in range(6):
        for j in range(2):
            x, z = x0 + 1.6 + i * 3.1, 2.4 + j * 3.4
            box("Plastic", x, x + 2.4, y1 - 1, y1 + 0.15, z, z + 2.6)
    for i in range(4):
        x = x0 + 4 + i * 3.6
        box("Plastic", x, x + 1.6, y1 - 1, y1 + 0.15, 8.4, 9.2)


pcb(-19, 190, 106)

# ฮีตซิงก์: ฐาน + ฮีตไปป์ 5 เส้น + ครีบตั้งขวางความยาว
box("Heatsink", 22, 160, 14, 96, 2.4, 5.0)
box("Plastic", CHIP[0] - 18, CHIP[0] + 18, CHIP[1] - 18, CHIP[1] + 18, 0.8, 2.6)  # ตัวชิป
for y in (27, 41, CY, 69, 83):
    cyl("Copper", 0, 0, 3.0, -4, 273, 12, matrix=Matrix.Translation((0, y, 8.6)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
for i in range(71):
    x = -6 + i * 4.0
    inset = corner_inset(x if x < MID else x + 0.9)
    high = Y1 - 6 - inset
    if 152 < x < 178:
        high = 99  # หลบหัวไฟ
    box("Heatsink", x, x + 0.9, Y0 + 6 + inset, high, 5.0, 29.0)

# ฝาครอบขาว มุมโค้ง + แผ่นเข้มทรงแคปซูลจมลงไปรอบพัดลม
shroud = loft("Shroud", [(body(0), 12.5), (body(0), FACE - 2.2), (body(0.8), FACE - 0.6), (body(2.4), FACE)], 30)
cut_prism(shroud, stadium(46.0), FACE - 1.2, 80)
for cx in FANS:
    cut(shroud, cyl("_", cx, CY, HOLE_R, 8, 80, 60))
cut_prism(shroud, body(2.6), 5, FACE - 2.6)
panel = plate("Panel", stadium(46.4), FACE - 1.8, FACE - 1.0)
for cx in FANS:
    cut(panel, cyl("_", cx, CY, HOLE_R, 8, 80, 60))

# แถบไฟ: วงแคปซูลรอบพัดลม + เส้นตรงบนสันการ์ด
outer, inner = stadium(48.6, 24), stadium(47.2, 24)
bm = bmesh.new()
loops = [[bm.verts.new((x, y, z)) for x, y in pts] for pts, z in ((outer, FACE - 0.2), (outer, FACE + 0.5), (inner, FACE + 0.5), (inner, FACE - 0.2))]
for a, b in zip(loops, loops[1:] + loops[:1]):
    for i in range(len(a)):
        j = (i + 1) % len(a)
        bm.faces.new((a[i], a[j], b[j], b[i]))
add(bm, "Glow", 40)
box("Glow", 104, 262, Y1 - 0.3, Y1 + 0.45, 21.5, 24.0)

# พัดลม 3 ตัว ใบพัดสีขาวเทา + วงขอบเข้ม
for n, cx in enumerate(FANS, 1):
    ring("Panel", cx, CY, [(HOLE_R - 0.1, 33.0), (HOLE_R - 0.1, FACE - 1.0), (HOLE_R + 0.6, FACE - 1.0)], 60)
    fan(cx, CY, 41.4, 37.4, blades=9, hub_r=15.0, suffix=str(n), spin=-1 if n == 2 else 1, half_deg=(18, 15), sweep_deg=34, cap_r=10.5, motor_r=44, strut="Panel")
    material_of["FanCap" + str(n)] = "Shroud"
    ring("Glow", cx, CY, [(10.6, 37.4 + 6.0), (10.6, 37.4 + 6.5), (12.0, 37.4 + 6.5), (12.0, 37.4 + 5.6)], 36)

socket_16pin(156, 106.0)

# แผ่นหลังเงิน: ช่องตรงชิป + แคปซูลช่องลมที่ปลายการ์ด + เส้นไฟฟ้า
back = add(bm_prism(rounded(-18, 278, 3, 111, 6)[:18] + [(-18, 111), (-18, 3)] + rounded(-18, 278, 3, 111, 6)[27:], -3.0, -1.9), "Backplate")
cut_prism(back, [(CHIP[0] - 30, CHIP[1] - 36), (CHIP[0] + 30, CHIP[1] - 36), (CHIP[0] + 30, CHIP[1] + 36), (CHIP[0] - 30, CHIP[1] + 36)], -6, 0)
for i in range(7):
    x = 204 + i * 9.2
    cut_prism(back, arc(x, CY + 34, 2.6, 0, 180, 6) + arc(x, CY - 34, 2.6, 180, 360, 6), -6, 0)
box("Glow", 112, 196, CY - 0.8, CY + 0.8, -3.3, -2.9)
for x, y in ((-11, 10), (-11, 104), (184, 10), (184, 104)):
    cyl("Plastic", x, y, 2.4, -3.5, -2.9, 12)
cooler_brace(*CHIP)

# ขาเหล็ก: ช่องลมรูปแคปซูล + DisplayPort x3 + HDMI
vents = [arc(y, 30.5, 1.9, 0, 180, 5) + arc(y, 16.5, 1.9, 180, 360, 5) for y in (8 + i * 6.2 for i in range(15))]
bracket(114, vents)
for y0, y1 in ((10, 26), (32, 48), (54, 70), (77, 91)):
    port(y0, y1, 3.2, 9.2)

text("RTX 5070 Ti", 13, 60, Y1, 30.0)
finish("RTX_5070_Ti", "rtx_5070_ti", HERE)
