"""
MSI MAG A750GL PCIE5 80+ Gold — psu_750w_gold
140 x 150 x 86 มม. พัดลม 120 มม. โมดูลาร์ทั้งหมด
  https://us.msi.com/Power-Supply/MAG-A750GL-PCIE5/Specification
  https://storage-asset.msi.com/datasheet/power-supply/au/MAG-A750GL-PCIE5.pdf
ดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์: ตัวดำ ตะแกรง 8 ซี่ ป้ายสีทอง (80+ Gold)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from psu_common import *
from modular_common import SOCKETS

DEPTH, FAN = 140.0, 120.0
material("Shell", (28, 29, 33), 0.0, 0.4)
material("Trim", (150, 118, 52), 0.5, 0.35)
material("Hole", (12, 12, 14), 0.0, 0.7)
material("Fan", (22, 22, 25), 0.0, 0.5)
material("Hub", (36, 37, 42), 0.0, 0.4)
material("Grille", (40, 41, 46), 0.3, 0.4)
material("Socket", (24, 24, 27), 0.0, 0.55)
material("Panel", (44, 46, 52), 0.0, 0.45)
material("Pin", (190, 192, 196), 0.6, 0.35)
material("Switch", (16, 16, 18), 0.0, 0.5)
material("Text", (36, 28, 12), 0.0, 0.5)

shell(DEPTH, FAN)
fan(DEPTH, FAN, 9, sweep=40)
grille(DEPTH, FAN, 4, 8)
rear(DEPTH)
side = faces(DEPTH)["side"]
side.box("Trim", -DEPTH / 2 + 4, DEPTH / 2 - 4, -40, -36.5, -0.05, 0.3)   # เส้นทองขอบล่างของด้านข้าง
side_label(DEPTH, (214, 172, 74), "750W", "80+ GOLD", "FULLY MODULAR")
modular(DEPTH, SOCKETS)
finish("MAG_A750GL", "mag_a750gl", os.path.dirname(os.path.abspath(__file__)))
