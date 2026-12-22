"""
be quiet! Power Zone 2 850W 80+ Platinum — psu_850w_platinum
160 x 150 x 86 มม. (ลึก 160) พัดลม 140 มม. โมดูลาร์ทั้งหมด
  https://www.bequiet.com/en-de/products/power-zone-2-850w
  https://www.overclockers.co.uk/be-quiet-power-zone-2-850w-atx-3.1-pcie-5.1-80-plus-platinum-modular-power-supply/POW-BEQ-04388.html
ดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์: ตัวดำด้าน แถบเงินขอบบนด้านข้าง ตะแกรงลวด 6 วง ป้ายสีแพลทินัม (80+ Platinum)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from psu_common import *
from modular_common import SOCKETS

DEPTH, FAN = 160.0, 140.0
material("Shell", (24, 25, 28), 0.0, 0.55)
material("Trim", (168, 172, 180), 0.7, 0.3)
material("Hole", (12, 12, 14), 0.0, 0.7)
material("Fan", (20, 20, 23), 0.0, 0.5)
material("Hub", (34, 35, 40), 0.0, 0.4)
material("Grille", (36, 37, 42), 0.3, 0.4)
material("Socket", (24, 24, 27), 0.0, 0.55)
material("Panel", (40, 42, 48), 0.0, 0.45)
material("Pin", (190, 192, 196), 0.6, 0.35)
material("Switch", (16, 16, 18), 0.0, 0.5)
material("Text", (28, 30, 36), 0.0, 0.5)

shell(DEPTH, FAN)
fan(DEPTH, FAN, 7, hub_r=21.0, sweep=48)
grille(DEPTH, FAN, 6, 4, wire=1.1)
rear(DEPTH)
side = faces(DEPTH)["side"]
side.box("Trim", -DEPTH / 2 + 4, DEPTH / 2 - 4, 35, 39, -0.05, 0.3)   # แถบเงินขอบบน
side_label(DEPTH, (198, 202, 210), "850W", "80+ PLATINUM", "FULLY MODULAR")
modular(DEPTH, SOCKETS)
finish("Power_Zone_2_850W", "power_zone_2_850w", os.path.dirname(os.path.abspath(__file__)))
