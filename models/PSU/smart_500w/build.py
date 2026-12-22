"""
Thermaltake Smart 500W 80+ (PS-SPD-0500NPCWUS-W) — psu_500w_std
150 x 86 x 140 มม. พัดลม 120 มม. สายต่อตายตัว (non-modular)
  https://thermaltakeusa.com/products/smart-500w-ps-spd-0500npcwus-w
  https://www.staples.ca/products/3087702-en-thermaltake-smart-500-w-power-supply-80
ดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์: ตัวดำเรียบ ตะแกรงลวดวงกลม ป้ายข้างสีขาว (80+ ธรรมดา)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from psu_common import *

DEPTH, FAN = 140.0, 120.0
material("Shell", (30, 31, 34), 0.0, 0.45)
material("Hole", (12, 12, 14), 0.0, 0.7)
material("Fan", (22, 22, 25), 0.0, 0.5)
material("Hub", (40, 41, 46), 0.0, 0.4)
material("Grille", (44, 45, 50), 0.3, 0.4)
material("Socket", (20, 20, 22), 0.0, 0.55)
material("Pin", (190, 192, 196), 0.6, 0.35)
material("Switch", (16, 16, 18), 0.0, 0.5)
material("Text", (28, 30, 34), 0.0, 0.5)
material("Cable", (18, 18, 20), 0.0, 0.6)

shell(DEPTH, FAN)
fan(DEPTH, FAN, 7)
grille(DEPTH, FAN, 5, 4)
rear(DEPTH)
side_label(DEPTH, (214, 216, 220), "500W", "80+")
cables(DEPTH, [(0, 6, 9.0, 34), (-24, 10, 4.2, 26), (-24, -6, 4.2, 26), (24, 10, 4.2, 26), (24, -6, 4.2, 26), (0, -14, 3.4, 22)])
finish("Smart_500W", "smart_500w", os.path.dirname(os.path.abspath(__file__)))
