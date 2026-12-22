"""
Montech AIR 903 BASE — ATX Mid Tower 478 x 230 x 493 มม. (ลึก x กว้าง x สูง)
สเปกและภาพทางการ: https://www.montechpc.com/air-903-base
  การ์ดจอยาวสุด 400 / ซิงก์สูงสุด 180 / PSU ยาวสุด 240 / ทางเดินสายหลังถาด 27 / สล็อต 7
  พัดลมติดมา 3 ตัว 140 มม. (หน้า 2 หลัง 1) / ไดรฟ์ 3.5" สูงสุด 2, 2.5" สูงสุด 5 / มีสีดำกับขาว
ตำแหน่งช่องหลังเครื่อง ถาด พัดลม และลายหน้ากากวัดจากภาพทางการ คลาดเคลื่อนได้ไม่กี่มม.
ดีไซน์วาดเอง ไม่มีโลโก้แบรนด์
ต่างจากของจริงโดยตั้งใจ: ด้านในสีเทาอ่อนกว่าจริงให้เห็นบอร์ดสีดำ / ไดรฟ์วางนอนให้เห็นทั้งชิ้น (ของจริงเสียบในกล่องไดรฟ์)
  / ผนังข้างของฝาครอบ PSU (LidShroud) ของจริงติดตายตัว ในเกมซ่อนตอนประกอบให้เห็น PSU กับไดรฟ์
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from case_common import *

DEPTH, HEIGHT, WIDTH = 478, 493, 230
size(DEPTH, HEIGHT, WIDTH)
material("Body", (54, 57, 64), 0.1, 0.5)
material("Panel", (44, 47, 53), 0.1, 0.45)
material("Tray", (104, 109, 118), 0.0, 0.55)
material("Hole", (12, 13, 15), 0.0, 0.7)
material("Standoff", (186, 158, 92), 0.2, 0.5)
material("FanFrame", (24, 25, 28), 0.0, 0.5)
material("Fan", (70, 74, 82), 0.0, 0.45)
material("Screw", (150, 154, 162), 0.2, 0.5)
material("SlotCover", (70, 74, 82), 0.2, 0.45)
material("Trim", (104, 109, 120), 0.2, 0.4)
material("Rubber", (20, 21, 24), 0.0, 0.8)
material("Glass", (92, 100, 110), 0.0, 0.1)
material("Port", (16, 17, 20), 0.0, 0.5)
material("PortBlue", (40, 110, 220), 0.0, 0.5)

g.material_of["HoleFront"] = g.material_of["HoleTop"] = "Hole"
BACK = 14.0           # ผิวนอกของผนังหลัง (สกรูและมือจับยื่นออกไปถึง 0)
WALL = 15.5           # ผิวในของผนังหลัง
FRONT = 445.5         # แผ่นหน้าของโครง (หักพัดลม 25 แล้วเหลือ 405 การ์ดจอ 400 ใส่ได้)
COVER = 447.0         # หน้ากากเริ่มตรงนี้
TRAY = 30.0           # ผิวถาดเมนบอร์ด
BOARD_O, BOARD_D, BOARD_Y = 17.75, 61.0, 36.5
SHROUD = 367.5        # ผิวบนฝาครอบ PSU (บอร์ด ATX สุดที่ 366)
BASE = 474.5          # แผ่นพื้นเคส
SHELL = 476.0         # ใต้โครง ต่ำกว่านี้คือขาเคส
RIM = 223.0           # ขอบในด้านฝากระจก
TOP = WIDTH - 4.0     # ระนาบที่ฝากระจกปิดทับ


def bar(group, a, b, normal, w, t):
    """คานแบนจาก a ไป b กว้าง w หนา t นูนออกตาม normal"""
    a, b, n = Vector(a), Vector(b), Vector(normal).normalized()
    s = (b - a).normalized().cross(n) * w / 2
    return slab(group, [a + s, b + s, b - s, a - s], n, t)


# ===== ฝาข้างขวา (พื้นตอนเคสนอน) =====
box("Panel", BACK, COVER, 0, BASE, 0, 1.5)
box("Panel", 8, BACK, 186, 290, 2, 4)                               # มือจับฝา
box("Panel", 8, 9.5, 188, 288, 4, 10)

# ===== ผนังหลัง =====
rear = box("Body", BACK, WALL, 1.5, SHELL, 1.5, TOP)
cut(rear, "o", rounded(57, 215, 33, 79, 1, 1), 5, 25)              # ช่องพอร์ตเมนบอร์ด
cut(rear, "o", rounded(217.6, 360.2, 37.5, 140, 1, 1), 5, 25)      # ช่องการ์ดเสริม 7 ช่อง
cut(rear, "o", rounded(384, 470, 43, 187, 4, 2), 5, 25)            # ช่อง PSU
for k in range(7):  # ฝาปิดช่องการ์ดเสริม แยกชิ้นละช่อง (ถอดได้)
    name = f"SlotCover{k + 1}"
    g.material_of[name] = "SlotCover"
    d0 = BOARD_D + 161.3 - 3.4 + 20.32 * k
    box(name, 14.2, 15.4, d0 - 1.8, d0 + 16.8, 37, 141)
    holes("Hole", "o", 14.15, -1, d0 - 1, d0 + 16, 42, 136, 6.6, 2.7)
    holes("Hole", "o", 15.45, 1, d0 - 1, d0 + 16, 42, 136, 6.6, 2.7)
FAN_D, FAN_Y = 133.0, 151.0


def in_cross(d, y):  # ตะแกรงพัดลมหลังทรงกากบาท
    a, b = abs(d - FAN_D), abs(y - FAN_Y)
    return (a < 42 and b < 61) or (a < 75 and b < 45)


for at, face in ((BACK - 0.05, -1), (WALL + 0.05, 1)):
    holes("Hole", "o", at, face, 58, 208, 90, 212, 7.4, 3.1, in_cross)
    holes("Hole", "o", at, face, 220, 361, 180, 210, 7.4, 3.1)
    for sd in (-1, 1):                                                # ช่องยึดพัดลมแบบเลื่อน
        for sy in (-1, 1):
            for off in (52, 61):
                o0, o1 = sorted((at, at + face * 0.02))
                d0 = FAN_D + sd * 62
                box("Hole", o0, o1, d0 - 11, d0 + 11, FAN_Y + sy * off - 2, FAN_Y + sy * off + 2)
box("Body", 11.8, BACK, 214, 362, 142, 168, 0.4)                    # แผ่นปิดสกรูการ์ดเสริม
for d, y in ((224, 155), (352, 155), (5, 46), (5, 115), (5, 184), (30, 22), (56, 26), (192, 26), (208, 26), (361, 26), (376, 40), (376, 179), (390, 206), (456, 206)):
    rod("Screw", "o", d, y, 2.4, 11.2 if y == 155 else 13.3, BACK + 0.1, 10)
for d, y in ((389, 72), (391, 183), (467, 47), (467, 183)):        # สกรู PSU
    rod("Screw", "o", d, y, 3, 12.8, BACK + 0.1, 10)
for d in (45.5, 431):                                                # สกรูมือหมุนล็อกฝาข้าง
    for y in (9, 219):
        rod("Port", "o", d, y, 5, 4, BACK + 0.1, 16)
        rod("Screw", "o", d, y, 3.4, 0.5, 4, 12)

# ===== หลังคา =====
roof = box("Panel", BACK, COVER + 1, 0, 1.5, 0, WIDTH)
box("Body", 31, 430, -0.5, 0, 44.5, 202)                             # กรองฝุ่นแม่เหล็ก
holes("HoleTop", "d", -0.55, -1, 34, 427, 47, 199, 6.8, 2.3)
deck = box("Body", WALL, FRONT, 5, 6.5, 1.5, RIM)
for o0 in (34, 164, 294):
    cut(deck, "d", rounded(o0, o0 + 122, 70, 192, 4, 2), 0, 12)
for o, kind in ((282, "B"), (298, "B"), (317, "J"), (331, "J"), (348, "C"), (367, "A"), (395, "A"), (420, "Power")):
    if kind == "B":
        rod("Port", "d", o, 17, 5.2, -0.4, 1, 20)
        rod("Trim", "d", o, 17, 4.2, -0.8, 1, 20)
    elif kind == "J":
        rod("Trim", "d", o, 17, 3.4, -0.3, 1, 16)
        rod("Port", "d", o, 17, 2.0, -0.4, 1, 12)
    elif kind == "C":
        box("Port", o - 4.5, o + 4.5, -0.4, 1, 15.4, 18.6)
    elif kind == "A":
        box("Port", o - 7, o + 7, -0.4, 1, 14, 20)
        box("PortBlue", o - 5.5, o + 5.5, -0.5, 1, 15, 17.2)
    else:
        box("Port", o - 8.5, o + 8.5, -0.3, 1, 8.5, 25.5)
        box("Trim", o - 7.6, o + 7.6, -0.8, 1, 9.4, 24.6)

# ===== ถาดเมนบอร์ด =====
tray = box("Tray", WALL, FRONT, 6.5, SHROUD, TRAY - 1.5, TRAY)
cut(tray, "y", rounded(57, 258, 77, 216, 8, 4), 0, 60)             # ช่องหลังซีพียู
for o0, o1 in ((45, 115), (184, 254), (334, 404)):                   # ช่องสายบน
    cut(tray, "y", rounded(o0, o1, 26, 56, 6, 3), 0, 60)
cut(tray, "y", rounded(45, 252, 327, 341, 5, 3), 0, 60)            # ช่องสายล่าง
for d0, d1 in ((108, 186), (232, 310)):                              # ยางรองช่องสายข้างบอร์ด
    cut(tray, "y", rounded(272, 307, d0 + 3, d1 - 3, 8, 4), 0, 60)
    ring = prism("Rubber", "y", rounded(268, 311, d0 - 1, d1 + 1, 11, 4), TRAY - 2, TRAY + 1.6)
    cut(ring, "y", rounded(275, 304, d0 + 6, d1 - 6, 6, 4), 0, 60)
    prism("Rubber", "y", rounded(274, 305, d0 + 5, d1 - 5, 6, 4), TRAY - 1.2, TRAY)
    mid = (d0 + d1) / 2
    box("Trim", 289, 290, d0 + 16, d1 - 16, TRAY, TRAY + 0.1)           # รอยผ่ายาง
    for d in (-24, -12, 0, 12, 24):
        box("Trim", 276, 303, mid + d - 0.5, mid + d + 0.5, TRAY, TRAY + 0.1)
for o, d in ((148, 42), (296, 42), (128, 350), (232, 350)):          # หูรัดสาย
    box("Hole", o, o + 14, d - 3, d - 1.4, TRAY, TRAY + 0.15)
    box("Hole", o, o + 14, d + 1.4, d + 3, TRAY, TRAY + 0.15)
prism("Tray", "y", rounded(314, 440, 74, 352, 4, 3), TRAY, TRAY + 1.6)  # แผ่นนูนด้านหน้า (ยึดไดรฟ์จากด้านหลังได้)
for o, d in ((342, 95), (342, 157), (363, 226), (363, 272), (342, 267), (342, 329), (418, 95), (418, 267), (418, 329)):
    rod("Port", "y", o, d, 5.6, TRAY + 1.6, TRAY + 2.0, 18)
    rod("Screw", "y", o, d, 3.0, TRAY + 1.6, TRAY + 2.6, 12)
standoffs(BOARD_O, BOARD_D, TRAY, BOARD_Y - 0.05)

# ===== ฝาครอบ PSU (เว้นช่องหน้าให้พัดลม/หม้อน้ำ) =====
prism("Body", "d", [(WALL, 1.5), (36, 1.5), (36, TRAY), (362, TRAY), (386, 200), (FRONT, 200), (FRONT, RIM), (WALL, RIM)], SHROUD, SHROUD + 1.5)
for at, face in ((SHROUD - 0.05, -1), (SHROUD + 1.55, 1)):
    holes("Hole", "d", at, face, 30, 352, 72, 196, 7.6, 2.9)
for o0 in (60, 165, 270):                                             # ช่องสายริมถาด
    box("Hole", o0, o0 + 56, SHROUD - 0.06, SHROUD + 1.56, 46, 52)
box("Body", WALL, FRONT, SHROUD - 2, SHROUD + 3, RIM, TOP)

# ===== พื้นเคส =====
box("Body", BACK, COVER, BASE, SHELL, 0, TOP)
for at, face in ((BASE - 0.05, -1), (SHELL + 0.05, 1)):               # ช่องลมใต้ PSU
    for o0 in (30, 80, 130, 180):
        for y0 in (54, 118):
            holes("Hole", "d", at, face, o0, o0 + 44, y0, y0 + 56, 7.2, 2.8)
for o in (30, 172):                                                    # ขารอง PSU
    box("Body", o, o + 16, 390, 466, 1.5, 42.8)
    box("Rubber", o + 2, o + 14, 396, 460, 42.8, 42.95)

# ===== ช่องไดรฟ์ (3.5" หรือ 2.5" ลงถาดเดียวกัน) =====
BAY_D, BAY_O, BAY_Y = 421.8, 330.0, 44.0
bay = box("Tray", BAY_O - 77, BAY_O + 77, BAY_D - 51.5, BAY_D + 51.5, BAY_Y - 1.5, BAY_Y)
cut(bay, "y", rounded(BAY_O - 26, BAY_O + 26, BAY_D - 20, BAY_D + 20, 4, 2), 0, 60)
for s in (-1, 1):
    for o in (-50, 0, 50):
        rod("Hole", "y", BAY_O + o, BAY_D + s * 42, 2.2, BAY_Y - 0.1, BAY_Y + 0.12, 10)
    box("Body", BAY_O + s * 70 - 7, BAY_O + s * 70 + 7, BAY_D - 46, BAY_D + 46, 1.5, BAY_Y - 1.5)

# ===== โครงหน้า =====
face_plate = box("Body", FRONT, COVER, 1.5, SHELL, 1.5, TOP)
for d in (152, 326):
    cut(face_plate, "o", circle(d, 114, 66, 40), FRONT - 5, COVER + 5)

# ===== หน้ากาก: ฐานเต็มเคส สอบเข้าหาแผ่นตะแกรงด้านหน้า ข้างเป็นลายสามเหลี่ยม =====
O0, O1 = 450.0, 476.0
base_ring = box("Panel", COVER, O0, 0, SHELL, 0, WIDTH)
cut(base_ring, "o", rounded(8, 468, 8, 222, 4, 2), COVER - 5, O0 + 5)
D0, D1, IN = 18.0, 460.0, 8.0                                        # ขอบแผ่นหน้า
slab("Panel", [(O0, 0, 0), (O0, 0, WIDTH), (O1, D0, WIDTH - IN), (O1, D0, IN)], (0, 1, 0), 2)
slab("Panel", [(O0, SHELL, 0), (O0, SHELL, WIDTH), (O1, D1, WIDTH - IN), (O1, D1, IN)], (0, -1, 0), 2)
prism("Panel", "o", rounded(D0, D1, IN, WIDTH - IN, 14, 6), O1, DEPTH - 0.6)
rim = prism("Trim", "o", rounded(D0, D1, IN, WIDTH - IN, 14, 6), DEPTH - 0.6, DEPTH)
cut(rim, "o", rounded(D0 + 3, D1 - 3, IN + 3, WIDTH - IN - 3, 11, 6), DEPTH - 5, DEPTH + 5)


def in_face(d, y):  # เว้นมุมมนของแผ่นหน้า
    a = max(0, abs(d - (D0 + D1) / 2) - ((D1 - D0) / 2 - 18))
    b = max(0, abs(y - WIDTH / 2) - (WIDTH / 2 - IN - 18))
    return math.hypot(a, b) < 13


holes("HoleFront", "o", DEPTH - 0.55, 1, D0 + 4, D1 - 4, IN + 4, WIDTH - IN - 4, 6.9, 2.45, in_face)
holes("HoleFront", "o", O1 - 0.05, -1, 80, 400, 44, 186, 9, 3.4)
for s, y0, y1 in ((-1, 0.0, IN), (1, WIDTH, WIDTH - IN)):
    n = Vector((IN, 0, s * (O1 - O0))).normalized()                    # ทิศออกของหน้าข้าง
    sink = n * -2.5
    corner = [(O0, 4, y0), (O0, 472, y0), (O1, D1, y1), (O1, D0, y1)]
    slab("SidePlate", [Vector(c) + sink for c in corner], -n, 1.5)
    bm = bmesh.new()                                                  # รูตะแกรงบนหน้าเอียง
    for i in range(72):
        for k in range(4):
            t = (k + 0.5 + (0.5 if i % 2 else 0)) / 4.5
            o = O0 + (O1 - O0) * t
            d = 8 + i * 6.45
            if not (D0 * t + 5 < d < 472 - (472 - D1) * t - 4):
                continue
            c = Vector((o, d, y0 + (y1 - y0) * t)) + sink + n * 0.05
            u = Vector((O1 - O0, 0, y1 - y0)).normalized()
            ring = [c + u * 2.1 * math.cos(math.radians(60 * q)) + Vector((0, 1, 0)) * 2.1 * math.sin(math.radians(60 * q)) for q in range(6)]
            f = bm.faces.new([bm.verts.new(P(*r)) for r in ring])
            f.normal_update()
            if f.normal.dot(Vector((n[0], 0, n[2]))) < 0:
                f.normal_flip()
    me = bpy.data.meshes.new("SideHole")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new("SideHole", me)
    scene.collection.objects.link(ob)
    g.groups.setdefault("SideHole", []).append(ob)
    inner, outer = [], []                                             # คานซิกแซก
    for i in range(9):
        inner.append(Vector((O0 + 1, 9 + i * 57.2, y0)))
        outer.append(Vector((O1 - 1, 37.6 + i * 53.2, y1)))
    for i in range(8):
        for a, b in ((inner[i], outer[i]), (outer[i], inner[i + 1])):
            bar("Trim", a + sink, b + sink, n, 3.2, 2.9)
    for a, b in (((O0 + 1, 3, y0), (O0 + 1, 473, y0)), ((O1 - 1, D0, y1), (O1 - 1, D1, y1))):
        bar("Trim", Vector(a) + sink, Vector(b) + sink, n, 3.0, 2.9)
g.material_of["SideHole"] = "Hole"
g.material_of["SidePlate"] = "SlotCover"

# ===== ขอบโครงด้านฝากระจก + ขาเคส =====
box("Body", WALL, FRONT, 1.5, 11, RIM, TOP)
box("Body", WALL, FRONT, 466, BASE, RIM, TOP)
for o0, o1, lean in ((BACK, 129, 1), (332, COVER, -1)):
    for y0, y1 in ((2, 35), (195, 228)):
        pts = [(o0, SHELL), (o1, SHELL), (o1 - 34, HEIGHT), (o0 + 8, HEIGHT)] if lean > 0 else [(o0, SHELL), (o1, SHELL), (o1 - 8, HEIGHT), (o0 + 34, HEIGHT)]
        prism("Port", "y", pts, y0, y1)

# ===== พัดลมที่ติดมากับเคส =====
fan("FanRear", WALL + 0.5, FAN_D, FAN_Y, side=140, screw_face=BACK, screw_out=-1)
fan("FanFrontTop", FRONT - 25.5, 152, 114, side=140, flip=-1, screw_face=COVER, screw_out=1)
fan("FanFrontBottom", FRONT - 25.5, 326, 114, side=140, flip=-1, screw_face=COVER, screw_out=1)

# ===== ฝาปิด (ซ่อนตอนประกอบ) =====
g.material_of["LidFrame"] = "Panel"
g.material_of["LidGlass"] = "Glass"
g.material_of["LidShroud"] = "Body"
frame = box("LidFrame", BACK, COVER, 1.6, BASE, TOP + 0.1, WIDTH)
cut(frame, "y", rounded(39, 425, 24, 449, 2, 2), TOP - 5, WIDTH + 5)
box("LidGlass", 39, 425, 24, 449, TOP + 1, WIDTH - 0.3)
box("LidFrame", 8, BACK, 186, 290, TOP, TOP + 2)                     # มือจับฝา
box("LidFrame", 8, 9.5, 188, 288, 220, TOP)
box("LidShroud", WALL, FRONT, SHROUD + 3, 466, RIM, TOP)

# ===== จุดวางชิ้นส่วน =====
snap("Snap_Mainboard", BOARD_O, BOARD_D, BOARD_Y)
snap("Snap_PSU", WALL + 0.1, 425.6, 43)
snap("Snap_HDD", BAY_O, BAY_D, BAY_Y)
snap("Snap_SSD", BAY_O, BAY_D, BAY_Y)
# หน้ากากแยกชิ้น FrontPanel*: ฐานหน้ากาก แผ่นตะแกรง และหน้าเอียงสองข้าง เลื่อนออกตอนติดพัดลมหน้า
front_panel(COVER)

finish("AIR_903_BASE", "montech_air_903_base", __file__)
