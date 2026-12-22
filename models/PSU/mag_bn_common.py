"""
แบบร่วมของ MSI MAG A550BN / A650BN (ตัวถังเดียวกัน ต่างแค่ป้ายวัตต์)
150 x 140 x 86 มม. พัดลม 120 มม. สายต่อตายตัว
  https://storage-asset.msi.com/datasheet/power-supply/vn/MAG-A550BN.pdf
  https://storage-asset.msi.com/datasheet/power-supply/vn/MAG-A650BN.pdf
ดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์: ตัวดำ แถบเทาเข้มเฉียงข้างตัว ตะแกรง 6 ซี่ ป้ายสีบรอนซ์ (80+ Bronze)
"""
from psu_common import *

DEPTH, FAN = 140.0, 120.0


def build(watt, root, file_name, out_dir):
    material("Shell", (26, 27, 30), 0.0, 0.42)
    material("Trim", (64, 66, 72), 0.2, 0.4)
    material("Hole", (12, 12, 14), 0.0, 0.7)
    material("Fan", (22, 22, 25), 0.0, 0.5)
    material("Hub", (36, 37, 42), 0.0, 0.4)
    material("Grille", (40, 41, 46), 0.3, 0.4)
    material("Socket", (20, 20, 22), 0.0, 0.55)
    material("Pin", (190, 192, 196), 0.6, 0.35)
    material("Switch", (16, 16, 18), 0.0, 0.5)
    material("Text", (34, 24, 18), 0.0, 0.5)
    material("Cable", (18, 18, 20), 0.0, 0.6)
    shell(DEPTH, FAN)
    fan(DEPTH, FAN, 7, sweep=44)
    grille(DEPTH, FAN, 3, 6)
    rear(DEPTH)
    side = faces(DEPTH)["side"]
    for a in (DEPTH / 2 - 12, -DEPTH / 2 + 5):  # แถบเฉียงหน้าและหลังป้าย
        side.poly("Trim", [(a, -38), (a + 5, -38), (a + 9, 38), (a + 4, 38)], -0.05, 0.3)
    side_label(DEPTH, (178, 122, 78), watt, "80+ BRONZE")
    cables(DEPTH, [(0, 6, 9.5, 34), (-26, 12, 4.4, 26), (-26, -6, 4.4, 26), (26, 12, 4.4, 26), (26, -6, 4.4, 26), (0, -15, 3.4, 22), (13, -15, 3.4, 22)])
    finish(root, file_name, out_dir)
