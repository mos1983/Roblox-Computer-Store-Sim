"""
Corsair 4000D Airflow — ATX Mid Tower 453 x 230 x 466 มม. (ลึก x กว้าง x สูง)
สเปกและภาพทางการ (มุมหน้า/ข้างพร้อมเส้นบอกขนาด): https://www.corsair.com/us/en/p/pc-cases/cc-9011200-ww/4000d-airflow-tempered-glass-mid-tower-atx-case-black-cc-9011200-ww
  การ์ดจอยาวสุด 360 / ช่องสายหลังถาด 25 / พัดลมติดมา 2 ตัว 120 มม. (หน้า 1 หลัง 1) / ไดรฟ์ 2.5" 2, 3.5" 2
ด้านหลังและหลังคาวัดจากภาพรีวิว: https://www.techpowerup.com/review/corsair-4000d-airflow/3.html
ตำแหน่งชิ้นวัดจากภาพ คลาดเคลื่อนได้ไม่กี่มม. / ดีไซน์วาดเอง ไม่มีโลโก้แบรนด์
ไดรฟ์เสียบตั้งในกล่องเหมือนของจริง เพราะช่องล่างสูงแค่ 94 มม. วาง HDD (กว้าง 101 มม.) แบบนอนไม่ได้
ต่างจากของจริงโดยตั้งใจ: ด้านในสีเทาอ่อนกว่าจริงให้เห็นบอร์ดสีดำ / SSD 2.5" ลงกล่องเดียวกับ HDD (ของจริงยึดหลังถาด มองไม่เห็น)
  / ผนังข้างของฝาครอบ PSU (LidShroud) ของจริงติดตายตัว ในเกมซ่อนตอนประกอบ
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from case_common import *

DEPTH, HEIGHT, WIDTH = 453, 466, 230
size(DEPTH, HEIGHT, WIDTH)
material("Body", (58, 61, 67), 0.1, 0.5)
material("Panel", (46, 48, 53), 0.1, 0.45)
material("Tray", (108, 112, 120), 0.0, 0.55)
material("Hole", (12, 13, 15), 0.0, 0.7)
material("Standoff", (40, 42, 47), 0.2, 0.5)
material("FanFrame", (24, 25, 28), 0.0, 0.5)
material("Fan", (74, 78, 86), 0.0, 0.45)
material("Screw", (150, 154, 162), 0.2, 0.5)
material("SlotCover", (74, 78, 85), 0.2, 0.45)
material("Bar", (132, 137, 146), 0.1, 0.45)
material("Accent", (236, 214, 40), 0.0, 0.5)
material("Glass", (92, 100, 110), 0.0, 0.1)
material("Port", (16, 17, 20), 0.0, 0.5)

g.material_of["HoleFront"] = g.material_of["HoleTop"] = "Hole"
BACK = 9.0            # ผิวนอกของผนังหลัง (สกรูยื่นออกไปถึง 0)
WALL = 10.5           # ผิวในของผนังหลัง
FRONT = 405.0         # แผ่นยึดพัดลมหน้า (หักพัดลม 25 แล้วเหลือ 369.5 การ์ดจอ 360 ใส่ได้)
NOSE = 426.0          # กรอบหน้ากากเริ่มตรงนี้
TRAY = 30.0           # ผิวถาดเมนบอร์ด
BOARD_O, BOARD_D, BOARD_Y = 12.75, 34.5, 36.5
SHROUD = 340.5        # ผิวบนฝาครอบ PSU (บอร์ด ATX สุดที่ 339.5)
BASE = 436.1          # แผ่นพื้นเคส
SHELL = 437.6         # ใต้โครง ต่ำกว่านี้คือขาเคส
RIM = 214.0           # ขอบในด้านฝากระจก
TOP = WIDTH - 4.0     # ระนาบที่ฝากระจกปิดทับ

# ===== ฝาข้างขวา (พื้นตอนเคสนอน) =====
box("Panel", BACK, NOSE - 1, 5.5, SHELL, 0, 1.5)

# ===== ผนังหลัง =====
rear = box("Body", BACK, WALL, 5, SHELL, 1.5, TOP)
cut(rear, "o", rounded(29, 188.5, 34, 81, 1, 1), 0, 20)             # ช่องพอร์ตเมนบอร์ด
cut(rear, "o", rounded(191.1, 333.7, 37.5, 140, 1, 1), 0, 20)       # ช่องการ์ดเสริม 7 ช่อง
cut(rear, "o", rounded(349, 431, 43, 187, 5, 2), 0, 20)             # ช่อง PSU
for k in range(7):  # ฝาปิดช่องการ์ดเสริม แยกชิ้นละช่อง (ถอดได้)
    name = f"SlotCover{k + 1}"
    g.material_of[name] = "SlotCover"
    d0 = BOARD_D + 161.3 - 3.4 + 20.32 * k
    box(name, 9.2, 10.4, d0 - 1.8, d0 + 16.8, 37, 141)
    for at, face in ((9.15, -1), (10.45, 1)):
        triangles("Hole", at, face, "o", d0 - 0.5, d0 + 15.5, 46, 134, 9.6, 1.8)
FAN_D, FAN_Y = 95.0, 149.5


def in_grille(d, y):  # ช่องลมพัดลมหลัง: สี่เหลี่ยมต่อหูบนล่าง
    a, b = abs(d - FAN_D), abs(y - FAN_Y)
    return (a < 34 and b < 57) or (a < 66 and b < 42)


for at, face in ((BACK - 0.05, -1), (WALL + 0.05, 1)):
    triangles("Hole", at, face, "o", 26, 164, 90, 209, 10.4, 1.9, in_grille)
    for y0 in (165, 187):                                             # ช่องการ์ดจอแนวตั้ง 2 ช่อง
        triangles("Hole", at, face, "o", 236, 333, y0, y0 + 16, 9.0, 1.7)
    o0, o1 = sorted((at, at + face * 0.02))
    for sd in (-1, 1):                                                # รูยึดพัดลมแบบเลื่อน
        for sy in (-1, 1):
            box("Hole", o0, o1, FAN_D + sd * 53 - 10, FAN_D + sd * 53 + 10, FAN_Y + sy * 52 - 2.2, FAN_Y + sy * 52 + 2.2)
    box("Hole", o0, o1, 177, 196, 182, 185)
box("Body", 7.6, BACK, 210, 232, 160, 207, 0.4)                     # แผ่นล็อกช่องแนวตั้ง
for y in (173, 195):
    rod("Screw", "o", 221, y, 4, 2, 7.7, 16)
for d, y in ((6.8, 42), (6.8, 188), (24, 84), (50, 23), (184, 28), (306, 30), (321, 70), (321, 122), (176, 131), (191, 155), (299, 155), (333, 205), (386, 205)):
    rod("Screw", "o", d, y, 2.4, 8.2, BACK + 0.1, 10)
for d, y in ((354, 66), (354, 182), (426, 48), (426, 160)):         # สกรู PSU
    rod("Screw", "o", d, y, 3, 7.8, BACK + 0.1, 10)
for d in (42, 410):                                                   # สกรูมือหมุนล็อกฝาข้าง แหวนเหลือง
    for y in (10, 219):
        rod("Accent", "o", d, y, 5.2, 6.6, 7.8, 16)
        rod("Screw", "o", d, y, 4.2, 0, 6.6, 12)
        rod("Screw", "o", d, y, 4.4, 7.8, BACK + 0.1, 12)

# ===== หลังคา =====
roof = box("Panel", BACK, DEPTH, 0, 5, 0, WIDTH, 0.8)
box("Hole", NOSE - 0.4, NOSE + 0.4, -0.05, 1, 1, WIDTH - 1)          # รอยต่อหน้ากาก
prism("Body", "d", rounded(22, 386, 15, 215, 9, 4), -0.6, 0)          # กรองฝุ่นแม่เหล็ก
triangles("HoleTop", -0.65, -1, "d", 27, 381, 20, 210, 6.4, 1.3)
for y0, y1, kind in ((140, 154, "Power"), (123, 130, "A"), (110, 113, "C"), (97, 97, "J"), (79, 85, "Reset")):
    if kind == "J":
        rod("Screw", "d", 405, y0, 3.6, -0.3, 1, 18)
        rod("Port", "d", 405, y0, 2.2, -0.4, 1, 12)
    elif kind == "A":
        box("Screw", 397.5, 412.5, -0.3, 1, y0 - 0.5, y1 + 0.5)
        box("Port", 398.5, 411.5, -0.4, 1, y0 + 0.2, y1 - 0.2)
        box("Accent", 399.5, 410.5, -0.5, 1, y0 + 1.2, y0 + 3.2)
    elif kind == "C":
        box("Screw", 400, 410, -0.3, 1, y0 - 0.8, y1 + 0.8)
        box("Port", 401, 409, -0.4, 1, y0, y1)
    else:
        box("Port", 398 if kind == "Power" else 401, 412 if kind == "Power" else 409, -0.2, 1, y0, y1)
        box("Body", 398.8 if kind == "Power" else 401.6, 411.2 if kind == "Power" else 408.4, -0.6, 1, y0 + 0.8, y1 - 0.8)
deck = box("Body", WALL, FRONT, 10, 11.5, 1.5, RIM)                   # แผ่นยึดพัดลมบน 2 ช่อง
for o0 in (40, 190):
    cut(deck, "d", rounded(o0, o0 + 140, 62, 196, 4, 2), 0, 20)

# ===== ถาดเมนบอร์ด =====
tray = box("Tray", WALL, FRONT, 11.5, SHROUD, TRAY - 1.5, TRAY)
cut(tray, "y", rounded(51, 235, 63, 182, 9, 4), 0, 60)              # ช่องหลังซีพียู
for o0, o1 in ((24, 54), (102, 139), (201, 238)):                     # ช่องสายบน
    cut(tray, "y", rounded(o0, o1, 14, 31, 3, 2), 0, 60)
cut(tray, "y", rounded(331, 353, 46, 336, 1, 1), 0, 60)             # ช่องสายแนวตั้งข้างรางคลุม
for d0 in (131, 247):
    cut(tray, "y", rounded(363, 383, d0, d0 + 31, 3, 2), 0, 60)
for o0, o1 in ((56, 140), (186, 272)):                                # ช่องสายล่าง
    box("Hole", o0, o1, 335.5, 339, TRAY, TRAY + 0.12)
ring = prism("Hole", "y", rounded(49, 209, 204, 315, 7, 3), TRAY, TRAY + 0.1)  # รอยถาด SSD หลังถาด
cut(ring, "y", rounded(50.4, 207.6, 205.4, 313.6, 6, 3), 0, 60)
for o, d in ((78, 34), (162, 34), (252, 34), (56, 327), (130, 327), (228, 327)):  # หูรัดสาย
    box("Hole", o, o + 14, d - 3, d - 1.4, TRAY, TRAY + 0.15)
    box("Hole", o, o + 14, d + 1.4, d + 3, TRAY, TRAY + 0.15)
for d in (68, 196, 324):
    box("Hole", 364, 377, d - 4, d + 4, TRAY, TRAY + 0.12)
for o, d in ((253, 137), (266, 151), (266, 264), (266, 331)):
    rod("Body", "y", o, d, 4, TRAY, TRAY + 1.0, 16)
    rod("Hole", "y", o, d, 1.6, TRAY, TRAY + 1.1, 10)
standoffs(BOARD_O, BOARD_D, TRAY, BOARD_Y - 0.05)
BAR_Y = 43.0                                                          # รางคลุมสายแนวตั้ง
prism("Bar", "o", [(42, TRAY), (42, BAR_Y - 1), (43, BAR_Y), (335, BAR_Y), (336, BAR_Y - 1), (336, TRAY)], 300, 330)
box("Accent", 313, 317, 331, 336.2, TRAY, BAR_Y + 0.15)

# ===== ฝาครอบ PSU =====
prism("Body", "d", [(WALL, 1.5), (34, 1.5), (34, TRAY), (FRONT, TRAY), (FRONT, RIM), (WALL, RIM)], SHROUD, SHROUD + 1.5)
for at, face in ((SHROUD - 0.05, -1), (SHROUD + 1.55, 1)):
    triangles("Hole", at, face, "d", 34, 290, 62, 204, 10.4, 2.0)
box("Hole", 352, 352.8, SHROUD - 0.06, SHROUD, 34, 210)               # รอยต่อแผ่นหน้า (ของจริงถอดได้)

# ===== พื้นเคส =====
box("Body", BACK, NOSE, BASE, SHELL, 0, TOP)
for at, face in ((BASE - 0.05, -1), (SHELL + 0.05, 1)):                # ช่องลมใต้ PSU
    triangles("Hole", at, face, "d", 24, 200, 48, 182, 10.4, 2.0)
box("Port", 6, 14, SHELL, SHELL + 4, 92, 128, 0.5)                    # หูดึงกรองฝุ่น PSU
for o in (26, 166):                                                    # ขารอง PSU
    box("Body", o, o + 16, 352, 430, 1.5, 42.8)

# ===== กล่องไดรฟ์ 2 ถาด: ไดรฟ์เสียบตั้ง เห็นปลายไดรฟ์จากด้านฝากระจก =====
BAY_O, HALF = 290.0, 51.2
LOW, HIGH = 430.0, 389.0                                              # ผิวรองของถาดล่าง / บน
for s in (-1, 1):                                                      # ผนังกล่อง เจาะช่องให้เห็นไดรฟ์
    wall = box("Tray", *sorted((BAY_O + s * HALF, BAY_O + s * (HALF + 1.5))), 345, BASE, 1.5, 152)
    for d0 in (353, 396):
        cut(wall, "o", rounded(d0, d0 + 29, 28, 136, 5, 3), 200, 380)
for d in (LOW, HIGH):
    box("Tray", BAY_O - HALF, BAY_O + HALF, d, d + 1.5, 1.5, 152)
    for s in (-1, 1):                                                 # ขอบถาดพลาสติกสีดำ
        box("Port", *sorted((BAY_O + s * HALF, BAY_O + s * (HALF - 5))), d, d + 2.4, 150, 156)
box("Tray", BAY_O - HALF, BAY_O + HALF, 345, 346.5, 1.5, 152)

# ===== โครงหน้า =====
face_plate = box("Body", FRONT, FRONT + 1.5, 5, SHELL, 1.5, TOP)
for d in (115, 235, 355):
    cut(face_plate, "o", circle(d, 113, 57, 36), FRONT - 5, FRONT + 6)
tunnel = box("Body", FRONT + 1.5, NOSE, 5, SHELL, 1.5, TOP)           # กรวยรับลม
cut(tunnel, "o", rounded(20, 424, 26, 204, 4, 2), FRONT - 5, NOSE + 5)

# ===== หน้ากาก: กรอบตัว U + แผ่นตะแกรงสามเหลี่ยม เว้นร่องลมสองข้าง =====
GRILLE = 440.0                                                        # ขอบล่างแผ่นตะแกรง
back_plate = box("Port", NOSE, NOSE + 1.5, 5, 441, 5, WIDTH - 5)
cut(back_plate, "o", rounded(24, 420, 36, 194, 4, 2), NOSE - 5, NOSE + 5)
for y0, y1 in ((0, 5), (WIDTH - 5, WIDTH)):
    box("Panel", NOSE, DEPTH, 5, 452, y0, y1)
box("Panel", NOSE, DEPTH, 441, 452, 5, WIDTH - 5)
box("Panel", 418, NOSE, SHELL, 452, 0, WIDTH)             # ปิดรอยต่อใต้หน้ากาก
for flip in (0, 1):                                                     # ขาหน้า
    pts = [(451.9, 0), (451.9, 46), (HEIGHT, 21), (HEIGHT, 0)]
    prism("Panel", "o", [(d, WIDTH - y) for d, y in pts] if flip else pts, 418, DEPTH)
    pts = [(SHELL, 2), (SHELL, 40), (HEIGHT, 24), (HEIGHT, 2)]          # ขาหลัง
    prism("Panel", "o", [(d, WIDTH - y) for d, y in pts] if flip else pts, BACK, 44)
panel = box("Body", 427.5, 451.5, 6.5, GRILLE, 25, 205, 1.0)
cut(panel, "o", rounded(16, 431, 33, 197, 3, 2), 420, 449.5)           # ด้านในกลวง



triangles("HoleFront", 451.55, 1, "o", 25, 421, 41.9, 188.1, 12.06, 2.2)
triangles("HoleFront", 449.45, -1, "o", 34, 420, 52, 178, 12.06, 2.2)

# ===== ขอบโครงด้านฝากระจก =====
box("Body", WALL, 28, 5, BASE, RIM, TOP)
box("Body", 28, FRONT, 5, 22, RIM, TOP)
box("Body", 28, FRONT, 431, BASE, RIM, TOP)
box("Body", 28, FRONT, SHROUD - 2, SHROUD + 3, RIM, TOP)

# ===== พัดลมที่ติดมากับเคส =====
fan("FanRear", WALL + 0.5, FAN_D, FAN_Y, screw_face=BACK, screw_out=-1)
fan("FanFront", FRONT - 25.5, 235, 113, flip=-1, screw_face=FRONT + 1.5, screw_out=1)

# ===== ฝาปิด (ซ่อนตอนประกอบ) =====
g.material_of["LidFrame"] = "Panel"
g.material_of["LidGlass"] = "Glass"
g.material_of["LidShroud"] = "Body"
frame = box("LidFrame", BACK, NOSE - 1, 5.5, SHELL, TOP + 0.1, WIDTH)
cut(frame, "y", rounded(30, 404, 24, 417, 2, 2), TOP - 5, WIDTH + 5)
box("LidGlass", 30, 404, 24, 417, TOP + 1, WIDTH - 0.2)
box("LidShroud", 28, FRONT, SHROUD + 3, 431, RIM, TOP)

# ===== จุดวางชิ้นส่วน =====
snap("Snap_Mainboard", BOARD_O, BOARD_D, BOARD_Y)
snap("Snap_PSU", WALL + 0.1, 387.3, 43)
snap("Snap_HDD", BAY_O, LOW - 0.1, 100, DRIVE_UPRIGHT)
snap("Snap_SSD", BAY_O, HIGH - 0.1, 123, DRIVE_UPRIGHT)
# หน้ากากแยกชิ้น FrontPanel*: กรอบตัว U + แผ่นตะแกรง (ของจริงดึงออกได้) เลื่อนออกตอนติดพัดลมหน้า
front_panel(NOSE)

finish("4000D_AIRFLOW", "corsair_4000d_airflow", __file__)
