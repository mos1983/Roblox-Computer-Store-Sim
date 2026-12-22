"""
Fractal Design North สีดำหน้าไม้วอลนัท ฝากระจก (Charcoal Black TG) — ATX Mid Tower 447 x 215 x 469 มม. (ลึก x กว้าง x สูง)
สเปกและภาพทางการ: https://www.fractal-design.com/products/cases/north-series/north/north-charcoal-black/
  การ์ดจอยาวสุด 355 / ซิงก์สูงสุด 170 (รุ่นฝากระจก) / PSU ยาวสุด 255 / สล็อต 7 / พัดลมติดมา 2 ตัว 140 มม. ด้านหน้า (ด้านหลังไม่มี)
ด้านในและใต้เครื่องดูเพิ่มจากภาพรีวิว (ตัวสีขาว): https://www.techpowerup.com/review/fractal-design-north/3.html และหน้า 4
ตำแหน่งชิ้นวัดจากภาพ คลาดเคลื่อนได้ไม่กี่มม. / ดีไซน์วาดเอง ไม่มีโลโก้แบรนด์
ซี่ไม้แยกเป็น 2 เฉดสลับกัน (Wood, WoodDark) ตอนเข้า Studio ตั้ง Material = Wood ได้
ต่างจากของจริงโดยตั้งใจ: ด้านในสีเทาอ่อนกว่าจริงให้เห็นบอร์ดสีดำ
  / ไดรฟ์ซ้อนกัน 2 ชั้นในกล่องเดียว (ของจริงเป็นถาดวางเรียงกันบนพื้นเคส) ใช้แบบเดียวกับเคสอื่นในเกม
  / ผนังข้างของฝาครอบ PSU (LidShroud) ของจริงติดตายตัว ในเกมซ่อนตอนประกอบ
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from case_common import *

DEPTH, HEIGHT, WIDTH = 447, 469, 215
size(DEPTH, HEIGHT, WIDTH)
material("Body", (56, 58, 63), 0.1, 0.5)
material("Panel", (46, 48, 52), 0.1, 0.45)
material("Tray", (104, 108, 115), 0.0, 0.55)
material("Hole", (12, 13, 15), 0.0, 0.7)
material("Standoff", (40, 42, 47), 0.2, 0.5)
material("FanFrame", (26, 27, 30), 0.0, 0.5)
material("Fan", (72, 75, 82), 0.0, 0.45)
material("Screw", (150, 154, 162), 0.2, 0.5)
material("SlotCover", (74, 77, 83), 0.2, 0.45)
material("Rubber", (22, 23, 26), 0.0, 0.8)
material("Wood", (120, 82, 60), 0.0, 0.55)
material("WoodDark", (94, 63, 46), 0.0, 0.55)
material("Brass", (214, 172, 92), 0.6, 0.35)
material("Leather", (188, 116, 66), 0.0, 0.7)
material("Glass", (84, 88, 95), 0.0, 0.1)
material("Port", (16, 17, 20), 0.0, 0.5)

g.material_of["HoleTop"] = "Hole"
BACK = 10.0           # ผิวนอกของผนังหลัง (สกรูมือหมุนยื่นออกไปถึง 0)
WALL = 11.5           # ผิวในของผนังหลัง
SEAM = 345.0          # รอยต่อระหว่างตัวเคสกับกล่องหน้า (ของจริงถอดได้ทั้งชิ้น)
FRONT = 392.5         # แผ่นยึดพัดลมหน้า (หักพัดลม 25 แล้วเหลือ 355 = ความยาวการ์ดจอที่รับได้)
TRAY = 30.0           # ผิวถาดเมนบอร์ด
BOARD_O, BOARD_D, BOARD_Y = 13.75, 48.0, 36.5
SHROUD = 354.5        # ผิวบนฝาครอบ PSU (บอร์ด ATX สุดที่ 352.8)
BASE = 447.0          # แผ่นพื้นเคส
SHELL = 448.5
BODY = 452.0          # ใต้ตัวเคส ต่ำกว่านี้คือขา
RIM = 203.0           # ขอบในด้านฝากระจก
TOP = WIDTH - 4.0     # ระนาบที่ฝากระจกปิดทับ


def pill(at, u, v, along, wide, axis="o"):
    """ช่องยาวหัวมน (หกเหลี่ยมยืด) ยาวตามแกน u: axis 'o' = ผนังหลัง (u = d, v = y) / 'd' = แผ่นนอน (u = o, v = y)"""
    a, b, c = along / 2, wide / 2, wide * 0.36
    pts = [(u - a, v), (u - a + c, v - b), (u + a - c, v - b), (u + a, v), (u + a - c, v + b), (u - a + c, v + b)]
    return [(at, p, q) if axis == "o" else (p, at, q) for p, q in pts]


def pill_field(at, u0, u1, v0, v1, axis="o", along=23.5, pitch=26.4, step=7.05, wide=4.6):
    """ลายช่องยาวสลับฟันปลาเต็มพื้นที่ ตัดปลายให้พอดีขอบ"""
    rings = []
    cols = round((v1 - v0) / step) + 1
    for k in range(cols):
        v = (v0 + v1) / 2 + (k - (cols - 1) / 2) * step
        u = u0 - (pitch / 2 if k % 2 else 0)
        while u < u1:
            a, b = max(u, u0), min(u + along, u1)
            if b - a > 6:
                rings.append(pill(at, (a + b) / 2, v, b - a, wide, axis))
            u += pitch
    return rings


# ===== ฝาข้างขวา (พื้นตอนเคสนอน) =====
box("Panel", BACK, SEAM, 12.5, SHELL, 0, 1.5)
box("Panel", 4, BACK, 175, 274, 3, 5)                                   # มือจับฝาข้าง
box("Panel", 4, 5.5, 177, 272, 5, 14)

# ===== ผนังหลัง =====
rear = box("Body", BACK, WALL, 12, SHELL, 1.5, TOP)
cut(rear, "o", rounded(42, 203, 32, 79, 2, 2), 0, 20)                 # ช่องพอร์ตเมนบอร์ด
cut(rear, "o", rounded(204.6, 347.2, 37.5, 140, 1, 1), 0, 20)         # ช่องการ์ดเสริม 7 ช่อง
cut(rear, "o", rounded(359.5, 443, 43, 187, 4, 2), 0, 20)             # ช่อง PSU
for k in range(7):  # ฝาปิดช่องการ์ดเสริม แยกชิ้นละช่อง (ถอดได้)
    name = f"SlotCover{k + 1}"
    g.material_of[name] = "SlotCover"
    d0 = BOARD_D + 161.3 - 3.4 + 20.32 * k
    box(name, WALL - 1.3, WALL - 0.1, d0 - 1.8, d0 + 16.8, 37, 141)
    for at, face in ((WALL - 1.35, -1), (WALL - 0.05, 1)):
        patches("Hole", [pill(at, d0 + 7.5, 47 + i * 6.2, 13, 3.8) for i in range(14)], (face, 0, 0))
for at, face in ((BACK - 0.05, -1), (WALL + 0.05, 1)):                  # ช่องลมลายซี่ยาวรูปตัว L
    rings = pill_field(at, 41, 184, 87, 143) + pill_field(at, 41, 343, 150, 192.5)
    for d in (84, 165, 180, 245, 260, 341):
        rings.append([(at, d + 1.8 * math.cos(math.radians(60 * q)), 203 + 1.8 * math.sin(math.radians(60 * q))) for q in range(6)])
    patches("Hole", rings, (face, 0, 0))
plate = prism("Body", "o", rounded(356.5, 445.5, 30, 192, 5, 3), 9.2, BACK)  # กรอบช่อง PSU
cut(plate, "o", rounded(359.5, 443, 43, 187, 4, 2), 0, 15)
box("Hole", BACK - 0.05, BACK, 23, 71, 203, 209)                          # หูเปิดฝากระจก
for d, y in ((17, 26), (17, 107), (17, 188), (34, 64), (62, 16), (193, 16), (324, 16), (194, 90), (201, 145.5), (350.5, 145.5), (351, 183)):
    rod("Screw", "o", d, y, 2.4, 9.2, BACK + 0.1, 10)
for d, y in ((404, 25), (404, 197)):
    rod("Screw", "o", d, y, 3, 8.4, BACK + 0.1, 10)
for d in (24, 424):                                                        # สกรูมือหมุนล็อกฝาข้าง
    for y in (9, 206):
        rod("Port", "o", d, y, 4.6, 0, 6.5, 14)
        rod("Screw", "o", d, y, 2.6, 6.5, BACK + 0.1, 10)

# ===== หลังคาตะแกรงขอบมน + หูหนังดึงเปิด =====
R = 8.0
arc = [(R - R * math.cos(math.radians(a)), R - R * math.sin(math.radians(a))) for a in (0, 22.5, 45, 67.5, 90)]  # (d, y) จากบนไปข้าง
profile = arc + [(12, 0), (12, WIDTH)] + [(d, WIDTH - y) for d, y in arc[::-1]]
prism("Panel", "o", profile, 7, SEAM - 0.4)
holes("HoleTop", "d", -0.05, -1, 11, 341, 10, WIDTH - 10, 7.0, 2.35)
for at, face in ((-0.05, -1), (WIDTH + 0.05, 1)):
    holes("HoleTop", "y", at, face, 11, 341, 7.4, 12, 7.0, 1.9)
holes("HoleTop", "d", 12.05, 1, 40, 320, 78, 190, 14, 5.6)
box("Leather", 2.5, 7.2, 3.5, 9, 94, 121, 0.8)
deck = box("Body", WALL, SEAM, 21, 22.5, 1.5, RIM)                       # แผ่นยึดหม้อน้ำ
for o0, o1 in ((36, 106), (112, 198), (204, 290), (296, 332)):
    cut(deck, "d", rounded(o0, o1, 76, 188, 5, 3), 0, 30)
for at, face in ((20.95, -1), (22.55, 1)):
    patches("Hole", [pill(at, 52 + k * 32, y, 26, 5, "d") for k in range(9) for y in (46, 56, 66)], (0, face, 0))

# ===== ถาดเมนบอร์ด =====
tray = box("Tray", WALL, FRONT, 22.5, SHROUD, TRAY - 1.5, TRAY)
cut(tray, "y", rounded(58, 216, 63, 202.5, 8, 4), 0, 60)                # ช่องหลังซีพียู
cut(tray, "y", rounded(71, 102, 14, 34, 4, 3), 0, 60)                   # ช่องสายบน
ring = prism("Port", "y", rounded(44, 221, 219, 328, 4, 3), TRAY, TRAY + 0.1)  # ขอบแผ่นถอดได้ครึ่งล่าง
cut(ring, "y", rounded(45, 220, 220, 327, 3.4, 3), 0, 60)
ring = prism("Port", "y", rounded(74, 122, 266, 295, 5, 3), TRAY, TRAY + 0.1)
cut(ring, "y", rounded(75, 121, 267, 294, 4.4, 3), 0, 60)
ring = prism("Port", "y", rounded(185.7, 201.5, 247.6, 283.9, 7.8, 4), TRAY, TRAY + 0.1)
cut(ring, "y", rounded(186.8, 200.4, 248.7, 282.8, 6.7, 4), 0, 60)
for d in (243, 300):
    box("Hole", 206, 216, d - 6, d + 6, TRAY, TRAY + 0.12)
for o, d in ((136, 53), (245, 53), (136, 211), (57, 346), (136, 346), (275, 346)):  # หูรัดสายแนวนอน
    box("Hole", o - 11.5, o + 11.5, d - 3.4, d + 3.4, TRAY, TRAY + 0.1)
    box("Tray", o - 8, o + 8, d - 1.4, d + 1.4, TRAY, TRAY + 1.2)
for o, d in ((229, 99), (274, 99), (229, 186), (274, 186), (229, 298), (274, 298)):  # แนวตั้ง
    box("Hole", o - 4, o + 4, d - 11.5, d + 11.5, TRAY, TRAY + 0.1)
    box("Tray", o - 1.6, o + 1.6, d - 8, d + 8, TRAY, TRAY + 1.2)
for o, d in ((124, 34), (172, 34), (229, 34), (312, 344)):
    rod("Screw", "y", o, d, 2.4, TRAY, TRAY + 1.2, 10)
for o in (303, 314):                                                       # รอยพับแผ่น
    box("Port", o - 0.3, o + 0.3, 24, 353, TRAY, TRAY + 0.08)
for d0, d1 in ((71, 196), (211.4, 337.4)):                                # ยางช่องสายขอบมน 2 ช่อง
    prism("Rubber", "y", rounded(290.7, 327.4, d0, d1, 9, 4), TRAY, TRAY + 3.2)
    ring = prism("Port", "y", rounded(299, 319, d0 + 9, d1 - 9, 4, 3), TRAY, TRAY + 3.3)
    prism("Rubber", "y", rounded(300, 318, d0 + 10, d1 - 10, 3, 3), TRAY, TRAY + 3.4)
    zig = [(309 + (4 if i % 2 else -4), d0 + 14 + i * (d1 - d0 - 28) / 8) for i in range(9)]
    for (a, b), (c, e) in zip(zig, zig[1:]):                                # รอยผ่ายางซิกแซก
        slab("Screw", [(a - 0.5, b, TRAY + 3.4), (a + 0.5, b, TRAY + 3.4), (c + 0.5, e, TRAY + 3.4), (c - 0.5, e, TRAY + 3.4)], (0, 0, 1), 0.1)
standoffs(BOARD_O, BOARD_D, TRAY, BOARD_Y - 0.05)

# ===== ฝาครอบ PSU: ช่องลมท้ายเครื่อง เว้นช่องหน้าฝั่งถาดให้สาย =====
FAN_IN = FRONT - 25.5
prism("Body", "d", [(WALL, 1.5), (36, 1.5), (36, TRAY), (308, TRAY), (308, 72), (FAN_IN - 4, 72), (FAN_IN - 4, RIM), (WALL, RIM)], SHROUD, SHROUD + 1.5)
for at, face in ((SHROUD - 0.05, -1), (SHROUD + 1.55, 1)):
    rings = pill_field(at, 30, 150, 62, 186, "d", along=17, pitch=20, step=6.9, wide=4)
    rings += [pill(at, 92, 42, 34, 9, "d"), pill(at, 200, 42, 56, 9, "d")]
    for o in (190, 262):
        rings.append([(o, at, 178), (o + 12, at, 178), (o + 12, at, 184), (o, at, 184)])
    patches("Hole", rings, (0, face, 0))

# ===== พื้นเคส =====
box("Body", BACK, FRONT, BASE, SHELL, 3, TOP - 0.5)
pan = [(444, 0), (BODY - R, 0)] + [(BODY - d, y) for d, y in arc[::-1]] + [(BODY - d, WIDTH - y) for d, y in arc] + [(444, WIDTH)]
skirt = prism("Panel", "o", pan, 7, SEAM - 0.4)                             # ถาดล่างขอบมน
cut(skirt, "o", [(440, 1.6), (440, TOP), (SHELL + 0.1, TOP), (SHELL + 0.1, 1.6)], 0, SEAM + 5)
patches("Hole", pill_field(BASE - 0.05, 34, 186, 50, 180, "d", along=17, pitch=20, step=6.9, wide=4), (0, -1, 0))
for y0, y1 in ((38, 43), (187, 192)):                                       # กรอบกรองฝุ่นใต้เครื่อง
    box("Rubber", 12, 196, BODY, BODY + 2.5, y0, y1)
for o0, o1 in ((12, 17), (191, 196)):
    box("Rubber", o0, o1, BODY, BODY + 2.5, 43, 187)
holes("Hole", "d", BODY + 0.05, 1, 18, 190, 44, 186, 7.4, 2.9)
for o in (75, 133):
    box("Rubber", o - 1, o + 1, BODY, BODY + 2, 43, 187)
box("Rubber", 4, 12, BODY, BODY + 4, 88, 129, 0.5)                           # หูดึงกรองฝุ่น
for o in (30, 168):                                                          # ขารอง PSU
    box("Body", o, o + 16, 366, 440, 1.5, 42.8)
for o in (38, 408):                                                          # ขาทรงกระบอกวงแหวนทองเหลือง
    for y in (26, WIDTH - 26):
        rod("Rubber", "d", o, y, 13.2, BODY - 0.4, HEIGHT, 24)
        rod("Brass", "d", o, y, 13.6, HEIGHT - 6.5, HEIGHT - 1.5, 24)

# ===== กล่องไดรฟ์ 2 ชั้น =====
BAY_O, HALF = 268.0, 51.2
LOW, HIGH = 443.5, 403.0                                                     # ผิวรองของชั้นล่าง / บน
for s in (-1, 1):
    wall = box("Tray", *sorted((BAY_O + s * HALF, BAY_O + s * (HALF + 1.5))), 360, BASE, 1.5, 152)
    for d0 in (366, 409):
        cut(wall, "o", rounded(d0, d0 + 28, 28, 136, 5, 3), 180, 360)
for d in (LOW, HIGH):
    box("Tray", BAY_O - HALF, BAY_O + HALF, d, d + 1.5, 1.5, 152)
    for s in (-1, 1):
        box("Port", *sorted((BAY_O + s * HALF, BAY_O + s * (HALF - 5))), d, d + 2.4, 150, 156)
box("Tray", BAY_O - HALF, BAY_O + HALF, 360, 361.5, 1.5, 152)

# ===== แผ่นยึดพัดลมหน้า =====
FANS, FAN_Y = (130.0, 270.0), 107.5
face_plate = box("Body", FRONT, FRONT + 1.5, 4, SHELL, 3, TOP + 1)
for d in FANS:
    cut(face_plate, "o", circle(d, FAN_Y, 66, 36), FRONT - 5, FRONT + 6)

# ===== กล่องหน้า: เปลือกขอบมนครอบหน้าเครื่อง + ซี่ไม้ 10 ซี่ =====
shell = prism("Panel", "o", rounded(0, BODY, 0, WIDTH, R, 4), SEAM, DEPTH)
cut(shell, "o", rounded(3, 449, 2.5, WIDTH - 2.5, 6, 3), SEAM - 5, 436)
cut(shell, "o", rounded(9, 443, 9, WIDTH - 9, 5, 3), 430, DEPTH + 5)
liner = prism("Port", "o", rounded(9, 443, 9, WIDTH - 9, 5, 3), 420, 446)    # ผนังในสีดำ
cut(liner, "o", rounded(12, 440, 12, WIDTH - 12, 4, 3), 410, 455)
back = prism("Port", "o", rounded(4, 448, 4, WIDTH - 4, 5, 3), 420, 422)
cut(back, "o", rounded(32, 420, 36, WIDTH - 36, 8, 4), 410, 430)
for d in (54, 122.7, 191.4, 260, 328.6, 397.4):                              # คานขวางหลังซี่ไม้
    box("Body", 426, 429.5, d - 2.2, d + 2.2, 12, WIDTH - 12)
for k in range(10):
    y = WIDTH / 2 + (k - 4.5) * 18.75
    box("Wood" if k % 2 else "WoodDark", 429.5, 444.5, 17, 432, y - 4.5, y + 4.5, 0.7)
box("Hole", SEAM - 0.4, SEAM, 4, 448, -0.02, 1)                              # รอยต่อ
box("Hole", SEAM - 0.4, SEAM, 12, 448, WIDTH - 1, WIDTH)

# แผงปุ่มบนหลังคาหน้า: ปุ่มทองเหลือง + พอร์ตเรียงบนเส้นเดียว
IO = 407.0
box("Port", IO - 0.5, IO + 0.5, -0.1, 1, 76, 175)
box("Brass", IO - 0.5, IO + 0.5, -0.15, 1, 32, 72)
rod("Port", "d", IO, 175, 9.6, -0.12, 1, 28)
rod("Brass", "d", IO, 175, 8.8, -0.7, 1, 28)
for y in (152.4, 137.5):
    rod("Brass", "d", IO, y, 3.8, -0.3, 1, 18)
    rod("Port", "d", IO, y, 2.3, -0.4, 1, 12)
for y in (118.5, 96.5):
    box("Brass", IO - 3.8, IO + 3.8, -0.3, 1, y - 7.4, y + 7.4)
    box("Port", IO - 2.9, IO + 2.9, -0.4, 1, y - 6.5, y + 6.5)
box("Brass", IO - 2.4, IO + 2.4, -0.3, 1, 71.4, 81.6)
box("Port", IO - 1.5, IO + 1.5, -0.4, 1, 72.3, 80.7)

# ===== โครงด้านฝากระจก =====
box("Body", WALL, 20, 12, BASE, RIM, TOP)
box("Body", 338, SEAM, 12, BASE, RIM, TOP)
box("Body", 20, 338, 12, 26, RIM, TOP)
box("Body", 20, 338, 440, BASE, RIM, TOP)
box("Body", 20, 338, SHROUD - 2, SHROUD + 3, RIM, TOP)
for o in (49, 171, 292):                                                      # ช่องเกี่ยวฝา
    box("Port", o - 12, o + 12, 15.5, 18.5, TOP, TOP + 0.1)
    box("Port", o - 12, o + 2, 18.5, 22, TOP, TOP + 0.1)
for o, d in ((15.5, 19), (15.5, 443), (341, 443)):
    rod("Screw", "y", o, d, 2.6, TOP, TOP + 0.5, 12)

# ===== พัดลมที่ติดมากับเคส =====
for name, d in zip(("FanFrontTop", "FanFrontBottom"), FANS):
    fan(name, FAN_IN, d, FAN_Y, side=140, flip=-1, screw_face=FRONT + 1.5, screw_out=1)

# ===== ฝาปิด (ซ่อนตอนประกอบ) =====
g.material_of["LidFrame"] = "Panel"
g.material_of["LidGlass"] = "Glass"
g.material_of["LidShroud"] = "Body"
frame = box("LidFrame", BACK, SEAM - 0.6, 12.2, 443.8, TOP + 0.6, WIDTH - 0.4)  # กระจกเต็มบาน ขอบพิมพ์ทึบ
cut(frame, "y", rounded(24, 334, 30, 420, 3, 3), TOP - 5, WIDTH + 5)
box("LidGlass", 24, 334, 30, 420, TOP + 1, WIDTH - 0.4)
box("LidShroud", 20, 338, SHROUD + 3, 440, RIM, TOP)

# ===== จุดวางชิ้นส่วน =====
snap("Snap_Mainboard", BOARD_O, BOARD_D, BOARD_Y)
snap("Snap_PSU", WALL + 0.1, 399.9, 43)
snap("Snap_HDD", BAY_O, LOW - 0.1, 100, DRIVE_UPRIGHT)
snap("Snap_SSD", BAY_O, HIGH - 0.1, 123, DRIVE_UPRIGHT)
# หน้ากากแยกชิ้น FrontPanel*: กล่องหน้าทั้งกล่องรวมซี่ไม้และแผงปุ่ม (ของจริงถอดได้ทั้งชิ้น) เลื่อนออกตอนติดพัดลมหน้า
front_panel(SEAM - 0.5)

finish("NORTH", "fractal_north", __file__)
