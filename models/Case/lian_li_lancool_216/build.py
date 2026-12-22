"""
Lian Li LANCOOL 216 สีขาว (รุ่น 216RW) — ATX Mid Tower 480.9 x 235 x 491.7 มม. (ลึก x กว้าง x สูง)
สเปกและภาพทางการ: https://lian-li.com/product/lancool-216/
  การ์ดจอยาวสุด 392 / ซิงก์สูงสุด 180.5 / PSU ยาวสุด 220 / สล็อต 7 / มีสีดำกับขาว
  พัดลมติดมา 3 ตัว (หน้า 160 มม. ARGB 2 ตัว หลัง 140 มม. 1 ตัว) / กล่องไดรฟ์ 3.5" 2 + 2.5" 2
ด้านหลัง หลังคา ใต้เครื่อง วัดจากภาพรีวิว (ตัวสีดำ): https://www.techpowerup.com/review/lian-li-lancool-216-rgb/3.html และหน้า 4
ตำแหน่งชิ้นวัดจากภาพ คลาดเคลื่อนได้ไม่กี่มม. / ดีไซน์วาดเอง ไม่มีโลโก้แบรนด์
บอร์ดอยู่ตำแหน่งล่าง (ของจริงเลื่อนขึ้นลงได้ 2 ตำแหน่ง ห่างกันหนึ่งช่องสล็อต)
ไดรฟ์เสียบตั้งในกล่อง 2 ถาดเหมือนของจริง เพราะช่องล่างสูงแค่ราว 96 มม.
ต่างจากของจริงโดยตั้งใจ: กล่องไดรฟ์ขยับมาทางหลังราว 35 มม. ให้เห็นไดรฟ์เต็มชิ้นในช่องข้าง
  / แสงพัดลมหลังตะแกรงหน้าใช้สีของรูตะแกรงแทน (ตะแกรงไม่ได้เจาะทะลุจริง)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from case_common import *

DEPTH, HEIGHT, WIDTH = 480.9, 491.7, 235
size(DEPTH, HEIGHT, WIDTH)
material("Body", (222, 225, 230), 0.1, 0.5)
material("Panel", (236, 238, 242), 0.1, 0.45)
material("Tray", (190, 196, 205), 0.0, 0.55)
material("Hole", (72, 77, 86), 0.0, 0.7)
material("Standoff", (186, 158, 92), 0.2, 0.5)
material("FanFrame", (226, 229, 234), 0.0, 0.5)
material("Fan", (196, 204, 216), 0.0, 0.45)
material("Screw", (150, 154, 162), 0.2, 0.5)
material("SlotCover", (204, 208, 215), 0.2, 0.45)
material("Rubber", (58, 61, 67), 0.0, 0.8)
material("Glass", (92, 100, 110), 0.0, 0.1)
material("Port", (24, 26, 30), 0.0, 0.5)
material("Glow", (20, 178, 240), 0.0, 0.4)
material("GlowFan", (92, 84, 204), 0.0, 0.5)

for name in ("HoleTop", "HoleFront", "LidHole"):
    g.material_of[name] = "Hole"
BACK = 8.0            # ผิวนอกของผนังหลัง (สกรูมือหมุนยื่นออกไปถึง 0)
WALL = 9.5            # ผิวในของผนังหลัง
SLOT = 14.5           # ผิวในของแผ่นช่องการ์ดเสริม (ฝังลึกกว่าผนังหลัง)
FRONT = 437.0         # แผ่นยึดพัดลมหน้า (หักพัดลม 30 แล้วเหลือ 392 = ความยาวการ์ดจอที่รับได้)
NOSE = 438.5          # หน้ากากเริ่มตรงนี้
TRAY = 30.0           # ผิวถาดเมนบอร์ด
BOARD_O, BOARD_D, BOARD_Y = 16.75, 65.0, 36.5
SHROUD = 378.0        # ผิวบนฝาครอบ PSU
BASE = 476.0          # แผ่นพื้นเคส
SHELL = 477.5         # ใต้โครง ต่ำกว่านี้คือขาเคส
RIM = 222.0           # ขอบในด้านฝากระจก
TOP = WIDTH - 4.0     # ระนาบที่ฝากระจกปิดทับ
MESH0, MESH1 = 32.0, 203.0  # แถบตะแกรงต่อเนื่องจากหน้าขึ้นหลังคา

# ===== ฝาข้างขวา (พื้นตอนเคสนอน) =====
box("Panel", BACK, NOSE, 3, SHELL, 0, 1.5)

# ===== ผนังหลัง =====
rear = box("Body", BACK, WALL, 3, SHELL, 1.5, TOP)
cut(rear, "o", rounded(60, 219, 34, 82, 3, 2), 0, 20)               # ช่องพอร์ตเมนบอร์ด
cut(rear, "o", rounded(220.5, 365.5, 34, 146, 3, 2), 0, 20)         # ช่องแผ่นการ์ดเสริม
cut(rear, "o", rounded(384, 470, 43, 187, 4, 2), 0, 20)             # ช่อง PSU
slots = box("Body", WALL, SLOT, 217, 369, 30, 152)                    # แผ่นการ์ดเสริมฝังลึก (ของจริงหมุนได้)
cut(slots, "o", rounded(221.6, 364.2, 37.5, 140, 1, 1), 0, 20)
for k in range(7):  # ฝาปิดช่องการ์ดเสริม แยกชิ้นละช่อง (ถอดได้)
    name = f"SlotCover{k + 1}"
    g.material_of[name] = "SlotCover"
    d0 = BOARD_D + 161.3 - 3.4 + 20.32 * k
    box(name, SLOT - 1.3, SLOT - 0.1, d0 - 1.8, d0 + 16.8, 37, 141)
    for at, face in ((SLOT - 1.35, -1), (SLOT - 0.05, 1)):
        holes("Hole", "o", at, face, d0 - 1, d0 + 16, 43, 135, 8.2, 3.2)
FAN_D, FAN_Y = 131.0, 151.0


def in_grille(d, y):  # ช่องลมพัดลมหลัง: แถบกลางเต็มความสูง ผายออกตรงกลาง
    return abs(y - FAN_Y) < 45 or abs(d - 121) < 27


for at, face in ((BACK - 0.05, -1), (WALL + 0.05, 1)):
    holes("Hole", "o", at, face, 33, 206, 86, 216, 9.0, 3.9, in_grille)
    holes("Hole", "o", at, face, 224, 363, 174, 216, 9.0, 3.9)
    o0, o1 = sorted((at, at + face * 0.02))
    for y in (90, 99, 203, 212):                                       # ช่องยึดพัดลมแบบเลื่อน
        for d0, d1 in ((36, 88), (155, 203)):
            box("Hole", o0, o1, d0, d1, y - 2, y + 2)
plate = prism("Body", "o", rounded(219, 367, 168, 221, 4, 3), 7.2, BACK)  # กรอบแผ่นช่องลมข้างสล็อต
cut(plate, "o", rounded(222, 364, 171.5, 217.5, 3, 3), 0, 7.95)
plate = prism("Body", "o", rounded(379, 474, 38, 192, 4, 3), 7.2, BACK)   # กรอบช่อง PSU
cut(plate, "o", rounded(384, 470, 43, 187, 4, 2), 0, 12)
for d, y in ((230, 155.5), (360, 155.5), (227, 28), (360, 28), (272, 18), (318, 18), (374, 78), (374, 170), (34, 25), (196, 27)):  # สกรูพัดลมหลังแยกเป็นชิ้น FanRearScrew1-4 แล้ว
    rod("Screw", "o", d, y, 2.4, 7.2, BACK + 0.1, 10)
for d, y in ((389, 68), (393, 181), (465, 49), (465, 181)):          # สกรู PSU
    rod("Screw", "o", d, y, 3, 6.4, BACK + 0.1, 10)
for d, y in ((374, 132), (374, 196), (13, 19), (13, 216), (28, 225)):  # สกรูมือหมุน
    rod("Screw", "o", d, y, 4.6, 0, 5.4, 14)
    rod("Screw", "o", d, y, 2.6, 5.4, BACK + 0.1, 10)
for d in (94, 215, 440):                                               # หูยึดฝาข้าง
    box("Port", BACK - 0.05, BACK, d - 9, d + 9, 18, 22)

# ===== หลังคา: แถบตะแกรงกลางพับลงด้านหลัง =====
KINK = 451.0                                                           # จากตรงนี้ไปลาดลงหาหน้าเครื่อง
box("Panel", BACK, NOSE, 0, 3, 0, WIDTH)
holes("HoleTop", "d", -0.05, -1, 11, 449, MESH0, MESH1, 8.8, 3.3)
holes("HoleTop", "d", 3.05, 1, 30, 400, 80, 200, 15, 6)
box("Panel", 7, BACK, 0, 19, MESH0 - 1, MESH1 + 1)
holes("HoleTop", "o", 6.95, -1, 1, 18, MESH0, MESH1, 8.8, 3.3)
deck = box("Body", WALL, FRONT, 12, 13.5, 1.5, RIM)                    # แผ่นยึดหม้อน้ำ (ของจริงถอดได้)
for o0 in (30, 154, 278):
    cut(deck, "d", rounded(o0, o0 + 118, 80, 200, 4, 2), 0, 25)
for k in range(8):                                                      # ช่องยึดหม้อน้ำแบบเลื่อน
    for y in (54, 62, 70):
        box("Hole", 32 + k * 46, 68 + k * 46, 11.95, 13.55, y - 1.8, y + 1.8)

# ===== ถาดเมนบอร์ด =====
tray = box("Tray", WALL, FRONT, 13.5, SHROUD, TRAY - 1.5, TRAY)
cut(tray, "y", rounded(92, 247, 82, 201, 8, 4), 0, 60)               # ช่องหลังซีพียู
box("Tray", 84, 255, 92, 190, TRAY - 5, TRAY - 4)                      # แผ่นยึด SSD ปิดหลังช่อง
for o0, o1 in ((62, 119), (214, 269)):                                  # ช่องสายบน
    cut(tray, "y", rounded(o0, o1, 16, 37, 4, 3), 0, 60)
cut(tray, "y", rounded(402, 434, 16, 58, 4, 3), 0, 60)
cut(tray, "y", rounded(409, 428, 225, 255, 3, 2), 0, 60)
for o in (81, 258):                                                     # สันสองข้างช่องซีพียู
    prism("Tray", "y", rounded(o - 4.5, o + 4.5, 89, 190, 4, 3), TRAY, TRAY + 0.8)
    for d in (110, 172):
        rod("Screw", "y", o, d, 2, TRAY, TRAY + 1.0, 10)
for o, d in ((130, 26), (185, 26), (268, 79), (268, 138), (268, 198), (92, 186), (236, 186)):  # หูรัดสาย
    for s in (-1, 1):
        box("Port", o, o + 15, d + s * 2.4 - 0.9, d + s * 2.4 + 0.9, TRAY - 4 if d == 186 else TRAY, TRAY + 0.15)
for d in (114, 173):
    for s in (-1, 1):
        box("Port", 418 + s * 2.4 - 0.9, 418 + s * 2.4 + 0.9, d - 8, d + 8, TRAY, TRAY + 0.15)
for o in (172, 252):
    box("Port", o, o + 20, 341, 348, TRAY, TRAY + 0.15)
prism("Tray", "y", rounded(289.6, 389.6, 26, 370, 5, 3), TRAY, TRAY + 1.4)  # แผ่นยึดยางช่องสาย
for o, d in ((299, 34), (297, 222), (300, 362), (160, 198), (232, 198)):
    rod("Screw", "y", o, d, 3.2, TRAY, TRAY + 2.2, 12)
for d0, d1, rows in ((63.7, 210.7, 7), (235, 331, 4)):                 # ยางช่องสายผ่ากากบาท
    prism("Rubber", "y", rounded(296, 344, d0, d1, 8, 4), TRAY, TRAY + 3.4)
    ring = prism("Port", "y", rounded(304, 336, d0 + 8, d1 - 8, 4, 3), TRAY, TRAY + 3.5)
    prism("Rubber", "y", rounded(305, 335, d0 + 9, d1 - 9, 3, 3), TRAY, TRAY + 3.6)
    box("Port", 319.5, 320.5, d0 + 11, d1 - 11, TRAY, TRAY + 3.7)
    for k in range(rows):
        d = (d0 + d1) / 2 + (k - (rows - 1) / 2) * 17
        box("Port", 308, 332, d - 0.5, d + 0.5, TRAY, TRAY + 3.7)
        for o in (308.5, 331.5):
            rod("Port", "y", o, d, 1.6, TRAY, TRAY + 3.7, 8)
standoffs(BOARD_O, BOARD_D, TRAY, BOARD_Y - 0.05)

# ===== ฝาครอบ PSU: แผ่นระบายลมเจาะร่อง 2 แผ่น เว้นช่องหน้าให้พัดลม =====
FAN_IN = FRONT - 30.5
prism("Body", "d", [(WALL, 1.5), (34, 1.5), (34, TRAY), (FAN_IN - 3, TRAY), (FAN_IN - 3, RIM), (WALL, RIM)], SHROUD, SHROUD + 1.5)
for at, face in ((SHROUD - 0.05, -1), (SHROUD + 1.55, 1)):
    rings = []
    for o0 in (24, 196):
        for row in range(21):
            y = 66 + row * 6.6
            for k in range(8):
                o = o0 + 4 + k * 19.6 + (7 if row % 2 else 0)
                rings.append([(o, at, y - 1.3), (o + 15, at, y - 1.3), (o + 15, at, y + 1.3), (o, at, y + 1.3)])
    for o0, o1 in ((60, 130), (184, 318)):                              # ช่องสายริมถาด
        rings.append([(o0, at, 38), (o1, at, 38), (o1, at, 52), (o0, at, 52)])
    for o in (193,):                                                    # รอยต่อสองแผ่น
        rings.append([(o - 0.4, at, 58), (o + 0.4, at, 58), (o + 0.4, at, 206), (o - 0.4, at, 206)])
    patches("Hole", rings, (0, face, 0))

# ===== พื้นเคส + กรองฝุ่น PSU =====
box("Body", BACK, NOSE, BASE, SHELL, 0, TOP)
for at, face in ((BASE - 0.05, -1), (SHELL + 0.05, 1)):
    holes("Hole", "d", at, face, 30, 190, 46, 186, 9.0, 3.8)
for y0, y1 in ((40, 45), (187, 192)):                                   # กรอบกรองฝุ่นใต้เครื่อง
    box("Rubber", 12, 198, SHELL, SHELL + 2.5, y0, y1)
for o0, o1 in ((12, 17), (193, 198)):
    box("Rubber", o0, o1, SHELL, SHELL + 2.5, 45, 187)
for k in range(1, 8):
    box("Rubber", 17 + k * 22 - 1, 17 + k * 22 + 1, SHELL, SHELL + 2, 45, 187)
for y in (92, 140):
    box("Rubber", 17, 193, SHELL, SHELL + 2, y - 1, y + 1)
box("Rubber", 4, 12, SHELL, SHELL + 4, 90, 142, 0.5)                     # หูดึงกรองฝุ่น
for o in (26, 172):                                                      # ขารอง PSU
    box("Body", o, o + 16, 392, 468, 1.5, 42.8)

# ===== กล่องไดรฟ์ 2 ถาด =====
BAY_O, HALF = 285.0, 51.2
LOW, HIGH = 469.5, 428.5                                                 # ผิวรองของถาดล่าง / บน
for s in (-1, 1):
    wall = box("Rubber", *sorted((BAY_O + s * HALF, BAY_O + s * (HALF + 1.5))), 384, BASE, 1.5, 152)
    for d0 in (392, 435):
        cut(wall, "o", rounded(d0, d0 + 28, 28, 136, 5, 3), 200, 380)
for d in (LOW, HIGH):
    box("Rubber", BAY_O - HALF, BAY_O + HALF, d, d + 1.5, 1.5, 152)
    for s in (-1, 1):
        box("Port", *sorted((BAY_O + s * HALF, BAY_O + s * (HALF - 5))), d, d + 2.4, 150, 156)
box("Rubber", BAY_O - HALF, BAY_O + HALF, 384, 385.5, 1.5, 152)

# ===== โครงหน้า =====
FANS = (133.0, 327.0)
face_plate = box("Body", FRONT, NOSE, 3, SHELL, 1.5, TOP)
for d in FANS:
    cut(face_plate, "o", circle(d, 117.5, 79, 40), FRONT - 5, NOSE + 5)

# ===== หน้ากาก: เสาสองข้างลบเหลี่ยม บนล่างลาดเข้า ตะแกรงหลบเข้าไป 2.9 มม. =====
FACE = 478.0
nose = prism("Panel", "d", [(NOSE, 0), (458, 0), (DEPTH, 21), (DEPTH, MESH0 - 2), (FACE, MESH0), (FACE, MESH1), (DEPTH, MESH1 + 2), (DEPTH, WIDTH - 21), (458, WIDTH), (NOSE, WIDTH)], 0, 479)
DROP = 14 / 35                                                           # ความลาดด้านบน
cut(nose, "y", [(KINK, 0), (486, 14), (486, -10), (KINK, -10)], -5, WIDTH + 5)
cut(nose, "y", [(455, 479), (486, 459), (486, 490), (455, 490)], -5, WIDTH + 5)
cut(nose, "o", rounded(24, 452, 34, 201, 4, 2), NOSE - 5, 474)          # ด้านในกลวง
box("Hole", NOSE - 0.5, NOSE + 0.5, 2, 478, -0.04, 0.5)                    # รอยต่อหน้ากาก
box("Hole", NOSE - 0.5, NOSE + 0.5, 2, 478, WIDTH - 0.5, WIDTH + 0.04)


def glow(d, y):  # ระยะจากแกนพัดลมที่ใกล้ที่สุด
    return min(math.hypot(d - c, y - 117.5) for c in FANS)


AREA = ("o", FACE + 0.05, 1, 13, 462, MESH0 + 1, MESH1 - 1, 7.8, 3.2)      # ตะแกรงหน้าชุดเดียว แยกสีตามระยะจากพัดลม
BADGE = lambda d, y: d > 441 and abs(y - 117.5) < 43
holes("Glow", *AREA, lambda d, y: 73 <= glow(d, y) < 80.5 and not BADGE(d, y))
holes("GlowFan", *AREA, lambda d, y: 19 <= glow(d, y) < 73)
holes("HoleFront", *AREA, lambda d, y: (glow(d, y) < 19 or glow(d, y) >= 80.5) and not BADGE(d, y))
holes("Glow", "o", 473.95, -1, 60, 400, 40, 195, 16, 6.5)
prism("Panel", "o", [(444, 86), (444, 149), (463, 158), (463, 77)], FACE, FACE + 1.6)  # แผ่นป้ายหน้า (เว้นโลโก้)
ring = prism("Hole", "y", [(441.5, 322), (455, 322), (457.4, 328), (457.4, 440), (455, 446), (441.5, 446)], WIDTH - 0.5, WIDTH + 0.05)
cut(ring, "y", [(442.1, 322.6), (454.6, 322.6), (456.8, 328.2), (456.8, 439.8), (454.6, 445.4), (442.1, 445.4)], 200, 260)  # ช่องย้ายพอร์ตลงล่าง

# พอร์ตด้านหน้าบนผิวลาด: s = ระยะตามแนวลาดจากรอยพับ
LEAN = math.atan(DROP)
T, N = (math.cos(LEAN), math.sin(LEAN)), (math.sin(LEAN), -math.cos(LEAN))


def tilt(group, pts, h0, h1):
    """แผ่นบนผิวลาด pts = จุด (s, y) 4 จุด หนาจาก h0 ถึง h1"""
    slab(group, [(KINK + T[0] * s + N[0] * h0, T[1] * s + N[1] * h0, y) for s, y in pts], (N[0], N[1], 0), h1 - h0)


def rect(s0, s1, y0, y1):
    return [(s0, y0), (s1, y0), (s1, y1), (s0, y1)]


rings = []
for i in range(4):                                                        # ตะแกรงข้างแผงพอร์ตให้ต่อกับหน้าและหลังคา
    for k in range(20):
        s, y = 4.8 + i * 7.6, MESH0 + 3.8 + k * 8.8 + (4.4 if i % 2 else 0)
        if y < MESH1 - 2 and not 44 < y < 191:
            c = (KINK + T[0] * s + N[0] * 0.05, T[1] * s + N[1] * 0.05)
            rings.append([(c[0] + T[0] * 3.3 * math.cos(math.radians(60 * q)), c[1] + T[1] * 3.3 * math.cos(math.radians(60 * q)), y + 3.3 * math.sin(math.radians(60 * q))) for q in range(6)])
patches("HoleTop", rings, (N[0], N[1], 0))
tilt("Hole", [(1.5, 47.5), (1.5, 187.5), (26.5, 179.5), (26.5, 55.5)], -0.5, 0.1)
tilt("Panel", [(2, 48.5), (2, 186.5), (26, 179), (26, 56)], -0.5, 1.4)
tilt("Screw", rect(9.5, 18.5, 66, 80), 1.3, 1.45)                         # ปุ่มเปิดเครื่อง
tilt("Body", rect(10.2, 17.8, 66.7, 79.3), 1.3, 1.8)
tilt("Screw", rect(11, 17, 90, 96), 1.3, 1.6)                              # ปุ่มรีเซ็ต
tilt("Screw", rect(11, 17, 105, 111), 1.3, 1.5)                            # ช่องหูฟัง
tilt("Port", rect(12.2, 15.8, 106.2, 109.8), 1.3, 1.6)
for y in (119, 139):                                                       # USB-A
    tilt("Screw", rect(10.5, 17.5, y, y + 14), 1.3, 1.5)
    tilt("Port", rect(11.2, 16.8, y + 0.7, y + 13.3), 1.3, 1.6)
tilt("Port", rect(12, 16, 160, 169), 1.3, 1.6)                              # USB-C

# ===== โครงด้านฝากระจก + ขาเคส =====
box("Body", WALL, 22, 3, BASE, RIM, TOP)
box("Body", 423, FRONT, 3, BASE, RIM, TOP)
box("Body", 22, 423, 3, 22, RIM, TOP)
for o in (49, 395):                                                         # ตัวล็อกฝาข้าง
    box("Port", o - 8, o + 8, 10, 16, TOP, TOP + 0.1)
    box("Screw", o - 2.5, o + 2.5, 9, 17, TOP, TOP + 0.2)
frame = box("Body", 22, 423, SHROUD - 2, BASE, 227, TOP)                    # แผงข้างล่าง มีช่องเห็น PSU กับไดรฟ์
cut(frame, "y", rounded(28, 340, 385, 470, 4, 3), 200, 260)
for o in (70, 205, 360):
    box("Port", o, o + 18, 380, 382, TOP, TOP + 0.1)
for flip in (0, 1):
    y0, y1 = (WIDTH - 36, WIDTH - 2) if flip else (2, 36)
    for pts in ([(BACK, SHELL), (84, SHELL), (72, HEIGHT - 1), (BACK + 2, HEIGHT - 1)], [(352, SHELL), (455, SHELL), (438, HEIGHT - 1), (364, HEIGHT - 1)]):
        prism("Panel", "y", pts, y0, y1)
    for o0, o1 in ((14, 68), (368, 434)):
        box("Rubber", o0, o1, HEIGHT - 1, HEIGHT, y0 + 4, y1 - 4)

# ===== พัดลมที่ติดมากับเคส =====
fan("FanRear", WALL + 0.5, FAN_D, FAN_Y, side=140, screw_face=BACK, screw_out=-1)
for name, d in zip(("FanFrontTop", "FanFrontBottom"), FANS):
    fan(name, FAN_IN, d, 117.5, side=168, thick=30, flip=-1, screw_face=NOSE, screw_out=1)
    g.material_of[name + "Glow"] = "Glow"  # วงไฟ ARGB เป็นของพัดลมตัวนั้น ติดตั้งไปพร้อมกัน
    ring = prism(name + "Glow", "o", circle(d, 117.5, 83.2, 40), FAN_IN - 0.3, FAN_IN + 0.2)
    cut(ring, "o", circle(d, 117.5, 80.2, 40), FAN_IN - 5, FAN_IN + 5)

# ===== ฝาปิด (ซ่อนตอนประกอบ) =====
g.material_of["LidFrame"] = g.material_of["LidMesh"] = "Panel"
g.material_of["LidGlass"] = "Glass"
frame = box("LidFrame", BACK, NOSE - 0.6, 3.1, SHROUD, TOP + 0.3, WIDTH)
cut(frame, "y", rounded(26, 418, 22, 356, 2, 2), TOP - 5, WIDTH + 5)
box("LidGlass", 26, 418, 22, 356, TOP + 1, WIDTH - 0.2)
box("LidMesh", BACK, NOSE - 0.6, SHROUD + 1, SHELL, TOP + 0.3, WIDTH)       # แผงตะแกรงข้างช่อง PSU ถอดได้จริง
box("LidMesh", 7, BACK, SHROUD + 1, SHELL, 216, WIDTH)                      # พับเข้าด้านหลัง
holes("LidHole", "y", WIDTH + 0.05, 1, 12, 435, SHROUD + 4, SHELL - 3, 8.4, 3.2)
holes("LidHole", "o", 6.95, -1, SHROUD + 4, SHELL - 3, 217.5, WIDTH - 1, 8.4, 3.2)

# ===== จุดวางชิ้นส่วน =====
snap("Snap_Mainboard", BOARD_O, BOARD_D, BOARD_Y)
snap("Snap_PSU", WALL + 0.1, 427.2, 43)
snap("Snap_HDD", BAY_O, LOW - 0.1, 100, DRIVE_UPRIGHT)
snap("Snap_SSD", BAY_O, HIGH - 0.1, 123, DRIVE_UPRIGHT)
# หน้ากากแยกชิ้น FrontPanel*: หน้ากากรวมรอยต่อ แผงพอร์ต และลายไฟ เลื่อนออกตอนติดพัดลมหน้า
front_panel(NOSE - 0.6)

finish("LANCOOL_216", "lian_li_lancool_216", __file__)
