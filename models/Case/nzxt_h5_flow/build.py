"""
NZXT H5 Flow (2024) — ATX Mid Tower 430 x 225 x 465 มม. (ลึก x กว้าง x สูง)
สเปก: https://support.nzxt.com/hc/en-us/articles/40225168535451-H5-Flow-2024-Specs
  การ์ดจอยาวสุด 410 / ซิงก์สูงสุด 170 / PSU ยาวสุด 200 / ช่องหลังถาด 28.7 / สล็อต 7
  พัดลมติดมา 2 ตัว 120 มม. (หน้า 1 หลัง 1) / ไดรฟ์ 2.5" 2, 3.5" 1
ตำแหน่งช่องหลังเครื่อง ถาด และช่องไดรฟ์วัดจากภาพทางการ: https://nzxt.com/en-intl/products/h5-flow
ดีไซน์วาดเอง ไม่มีโลโก้แบรนด์ / สีขาวเพราะเห็นบอร์ดกับการ์ดจอสีดำชัดกว่า
ต่างจากของจริงโดยตั้งใจ: ไดรฟ์วางนอน (ของจริงเสียบตั้งจากด้านหลังถาด) ให้ผู้เล่นเห็นทั้งชิ้น
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from case_common import *

DEPTH, HEIGHT, WIDTH = 430, 465, 225
size(DEPTH, HEIGHT, WIDTH)
material("Body", (226, 229, 233), 0.0, 0.5)
material("Panel", (240, 242, 244), 0.0, 0.45)
material("Tray", (186, 192, 200), 0.0, 0.55)
material("Hole", (58, 62, 70), 0.0, 0.7)
material("Standoff", (44, 47, 54), 0.2, 0.5)
material("FanFrame", (214, 218, 223), 0.0, 0.5)
material("Fan", (176, 182, 191), 0.0, 0.45)
material("Screw", (38, 40, 46), 0.2, 0.5)
material("SlotCover", (206, 210, 216), 0.2, 0.45)
material("Glass", (150, 166, 182), 0.0, 0.1)
material("Port", (24, 26, 30), 0.0, 0.5)

g.material_of["HoleFront"] = g.material_of["HoleTop"] = "Hole"
WALL = 3.5            # ผิวในของผนังหลัง
FRONT = 414.0         # แผ่นหน้าของโครง (ห่างผนังหลัง 410 = ความยาวการ์ดจอที่รับได้)
TRAY = 30.0           # ผิวถาดเมนบอร์ด (หลังถาด 28.5)
BOARD_O, BOARD_D, BOARD_Y = 5.75, 38.0, 36.5  # มุมบนหลังของบอร์ด (ผนังหลังห่างขอบบอร์ด 2.35 ตาม ATX 2.2)
SHROUD = 348.0        # ผิวบนฝาครอบ PSU
BASE = 461.0          # แผ่นพื้นเคส
RIM = 212.0           # ขอบในด้านฝากระจก
TOP = WIDTH - 4.0     # ระนาบที่ฝากระจกปิดทับ

# ===== ฝาข้างขวา (พื้นตอนเคสนอน) =====
box("Panel", 2, FRONT + 1.5, 1.5, 463.5, 0, 1.5)

# ===== ผนังหลัง =====
rear = box("Body", 2, WALL, 1.5, HEIGHT, 1.5, RIM)
cut(rear, "o", rounded(32, 192, 34, 79, 1, 1), -5, 9)            # ช่องพอร์ตเมนบอร์ด
cut(rear, "o", rounded(194.6, 337.2, 38, 140, 1, 1), -5, 9)      # ช่องการ์ดเสริม 7 ช่อง
cut(rear, "o", rounded(376, 456, 17, 150, 4, 2), -5, 9)          # ช่อง PSU
for k in range(7):  # ฝาปิดช่องการ์ดเสริม แยกชิ้นละช่อง (ถอดได้)
    name = f"SlotCover{k + 1}"
    g.material_of[name] = "SlotCover"
    d0 = BOARD_D + 161.3 - 3.4 + 20.32 * k
    box(name, 2.2, 3.4, d0 - 1.8, d0 + 16.8, 37, 141)
    holes("Hole", "o", 2.15, -1, d0 - 1, d0 + 16, 42, 136, 6.6, 2.7)
    holes("Hole", "o", 3.45, 1, d0 - 1, d0 + 16, 42, 136, 6.6, 2.7)
for at, face in ((1.95, -1), (WALL + 0.05, 1)):  # ตะแกรงพัดลมหลัง + แถบข้างช่องการ์ด
    holes("Hole", "o", at, face, 28, 180, 90, 204, 7.4, 3.0)
    holes("Hole", "o", at, face, 190, 344, 178, 208, 7.4, 3.0)
box("Body", 0.8, 2, 186, 347, 146, 176, 0.4)                       # แผ่นกันสกรูการ์ดเสริม
for d, y in ((189, 170), (343, 170), (10, 18), (10, 60), (46, 18), (148, 18), (250, 18), (352, 18), (357, 37), (357, 122), (357, 208), (440, 200)):
    rod("Screw", "o", d, y, 2.6, 0.3 if y == 170 else 1.4, 2.1, 10)
for d, y, r in ((52, 6, 5), (418, 6, 5), (9, 148, 5)):            # สกรูมือหมุน
    rod("Screw", "o", d, y, r, 0, 2.1, 16)

# ===== หลังคา =====
roof = box("Panel", 2, DEPTH - 14, 0, 1.5, 0, WIDTH - 1)
holes("HoleTop", "d", -0.05, -1, 12, 404, 64, 216, 7.6, 2.5)
deck = box("Body", WALL, FRONT, 5, 6.5, 1.5, RIM)                     # โครงบน มีช่องพัดลม 3 ช่อง
for o0 in (18, 148, 278):
    cut(deck, "d", rounded(o0, o0 + 122, 92, 204, 4, 2), 0, 12)
for o0, o1, kind in ((384, 396, "Power"), (356, 370, "A"), (334, 343, "C"), (318, 322, "J")):  # พอร์ตด้านหน้าบนหลังคา
    if kind == "Power":
        rod("Port", "d", 390, 30, 7.5, -0.5, 1, 24)
        rod("Panel", "d", 390, 30, 6.4, -1.0, 1, 24)
    elif kind == "J":
        rod("Port", "d", 320, 30, 2.4, -0.3, 1, 14)
    else:
        box("Port", o0, o1, -0.3, 1, 27.5 if kind == "A" else 28.6, 32.5 if kind == "A" else 31.4)

# ===== ถาดเมนบอร์ด =====
tray = box("Tray", WALL, FRONT, 6.5, SHROUD, TRAY - 1.5, TRAY)
cut(tray, "y", rounded(64, 218, 61, 191, 9, 4), 0, 60)           # ช่องหลังซีพียู
cut(tray, "y", rounded(393, 407, 118, 152, 6, 3), 0, 60)         # ช่องสายหน้า
cut(tray, "y", rounded(393, 407, 236, 270, 6, 3), 0, 60)
cut(tray, "y", rounded(286, 336, 40, 332, 4, 2), 0, 60)          # ช่องสายใต้รางคลุม
for o, d in ((78, 49), (156, 49), (232, 49), (94, 341), (206, 341)):  # หูรัดสาย
    box("Hole", o, o + 17, d - 3, d - 1.4, TRAY, TRAY + 0.15)
    box("Hole", o, o + 17, d + 1.4, d + 3, TRAY, TRAY + 0.15)
for d in (84, 200, 320):
    box("Hole", 392, 393.6, d - 8, d + 8, TRAY, TRAY + 0.15)
    box("Hole", 396, 397.6, d - 8, d + 8, TRAY, TRAY + 0.15)
prism("Body", "y", rounded(207, 215, 204, 324, 4, 3), TRAY, TRAY + 0.8)  # สันเสริมถาด
standoffs(BOARD_O, BOARD_D, TRAY, BOARD_Y - 0.05)

# รางคลุมสายข้างบอร์ด: ครึ่งบนสูง ครึ่งล่างเตี้ยให้การ์ดจอยาวผ่านได้
prism("Panel", "o", [(26, TRAY), (26, 54), (30, 58), (160, 58), (180, 44), (SHROUD, 44), (SHROUD, 42), (181, 42), (159, 56), (31, 56), (28, 53), (28, TRAY)], 284.6, 337.4)
for o0, o1 in ((283, 284.6), (337.4, 339)):
    prism("Panel", "o", [(26, TRAY), (26, 54), (30, 58), (160, 58), (180, 44), (SHROUD, 44), (SHROUD, TRAY)], o0, o1)

# ===== ฝาครอบ PSU =====
shroud = prism("Body", "d", [(WALL, 1.5), (30, 1.5), (30, TRAY), (376, TRAY), (376, 96), (406, 204), (FRONT, 204), (FRONT, RIM), (WALL, RIM)], SHROUD, SHROUD + 1.5)
for at, face in ((SHROUD - 0.05, -1), (SHROUD + 1.55, 1)):
    holes("Hole", "d", at, face, 24, 272, 84, 206, 8.4, 3.5)
    for o0 in (44, 150):
        holes("Hole", "d", at, face, o0, o0 + 82, 44, 64, 6, 2.2)
box("Body", 14, 404, SHROUD - 2, SHROUD + 3.5, RIM, TOP)       # คานขวางใต้กระจก

# ===== พื้นเคสและช่องลมเอียง =====
prism("Body", "o", [(BASE, 1.5), (BASE, 163), (BASE - 1.5, 163), (BASE - 1.5, 1.5)], WALL, FRONT)
g.material_of["LidSlope"] = "Body"  # แผ่นเอียงใต้เคส ของจริงติดตายตัว ในเกมซ่อนตอนประกอบให้เห็น PSU กับไดรฟ์ทั้งชิ้น
prism("LidSlope", "o", [(BASE, 163), (BASE, 165), (440, 165), (415, TOP), (413.5, TOP), (438.5, 163.5), (BASE - 1.5, 163.5), (BASE - 1.5, 163)], 14, 404)
for o0 in (34, 160, 286):
    box("Port", o0, o0 + 40, BASE - 0.05, 463.5, 20, 34)           # ยางรองพื้น
    box("Port", o0, o0 + 40, BASE - 0.05, 463.5, 130, 144)
for o in (28, 150):                                                # รางรอง PSU
    box("Body", o, o + 16, 372, BASE - 1.5, 1.5, 10.8)
    box("Port", o + 2, o + 14, 380, 452, 10.8, 10.95)

# ===== ช่องไดรฟ์ (3.5" หรือ 2.5" ลงถาดเดียวกัน) =====
BAY_D, BAY_O, BAY_Y = 407.5, 310.0, 30.0
bay = box("Tray", BAY_O - 77, BAY_O + 77, BAY_D - 52, BAY_D + 52, BAY_Y - 1.5, BAY_Y)
cut(bay, "y", rounded(BAY_O - 26, BAY_O + 26, BAY_D - 20, BAY_D + 20, 4, 2), 0, 60)
for s in (-1, 1):
    d = BAY_D + s * 52
    box("Tray", BAY_O - 77, BAY_O + 77, *sorted((d, d + s * 1.2)), 1.5, BAY_Y + 14)
    for o in (-50, 0, 50):
        rod("Hole", "y", BAY_O + o, BAY_D + s * 40, 2.2, BAY_Y - 0.1, BAY_Y + 0.12, 10)

# ===== โครงหน้าและแผงหน้า =====
face_plate = box("Body", FRONT, FRONT + 1.5, 1.5, HEIGHT, 1.5, RIM)
for d in (99, 221, 343):
    cut(face_plate, "o", circle(d, 115, 57, 36), FRONT - 5, FRONT + 6)
shell = box("Panel", FRONT + 1.5, DEPTH, 0, HEIGHT, 0, WIDTH, 1.2)
cut(shell, "o", rounded(14, 410, 12, 213, 3, 2), FRONT - 2, DEPTH - 2.5)  # ด้านในกลวง
holes("HoleFront", "o", DEPTH + 0.05, 1, 22, 400, 14, 211, 7.4, 2.65)
holes("HoleFront", "o", DEPTH - 2.55, -1, 42, 400, 58, 172, 9, 3.4)

# ===== ขอบโครงด้านฝากระจก + ขาเคส =====
box("Body", 2, 14, 1.5, HEIGHT, RIM, TOP)
box("Body", 404, FRONT + 1.5, 1.5, HEIGHT, RIM, TOP)
box("Body", 14, 404, 1.5, 12, RIM, TOP)
for o0, o1 in ((WALL, 14), (404, FRONT)):                           # ขาหน้า/หลังลงถึงพื้น
    box("Body", o0, o1, 415, HEIGHT, 163, RIM)

# ===== พัดลมที่ติดมากับเคส =====
fan("FanRear", WALL + 0.5, 104, 147, screw_face=2, screw_out=-1)
fan("FanFront", FRONT - 25.5, 221, 115, flip=-1, screw_face=FRONT + 1.5, screw_out=1)

# ===== ฝาปิด (ซ่อนตอนประกอบ) =====
g.material_of["LidFrame"] = "Panel"
g.material_of["LidGlass"] = "Glass"
g.material_of["LidMesh"] = "Body"
g.material_of["LidMeshHole"] = "Hole"
frame = box("LidFrame", 2, FRONT + 1.5, 1.5, 347, TOP + 0.1, WIDTH)
cut(frame, "y", rounded(19, 400, 18, 345, 2, 2), TOP - 5, WIDTH + 5)
box("LidGlass", 19, 400, 18, 345, TOP + 1, WIDTH - 0.4)
box("LidFrame", 0, 8, 16, 50, TOP - 10, WIDTH)                      # หูดึงฝา
box("LidMesh", 14.5, 403.5, 352, 414.5, TOP - 1.6, TOP)
holes("LidMeshHole", "y", TOP + 0.05, 1, 16, 402, 353, 414, 7.0, 2.5)
for o0, o1 in ((2, 14), (404, FRONT + 1.5)):
    box("LidFrame", o0, o1, 348, HEIGHT, TOP + 0.1, WIDTH)

# ===== จุดวางชิ้นส่วน =====
snap("Snap_Mainboard", BOARD_O, BOARD_D, BOARD_Y)
snap("Snap_PSU", WALL + 0.1, 412.5, 11)
snap("Snap_HDD", BAY_O, BAY_D, BAY_Y)
snap("Snap_SSD", BAY_O, BAY_D, BAY_Y)
# หน้ากากแยกชิ้น FrontPanel*: แผงหน้าทั้งชิ้น เลื่อนออกตอนติดพัดลมหน้า
front_panel(FRONT + 1.5)

finish("NZXT_H5_Flow", "nzxt_h5_flow", __file__)
