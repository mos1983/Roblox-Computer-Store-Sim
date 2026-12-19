"""
Corsair Vengeance DDR5 5600 (CMK64GX5M4B5600C36)
สูง 35 หนา 7 มม. — https://www.corsair.com/us/en/explorer/diy-builder/memory/ddr5-memory-module-dimensions/
(ตารางนั้นเขียนความยาว 135 เป็นตัวเลขปัด ใช้ 133.35 ตามแผ่นวงจรมาตรฐาน)
ดีไซน์และสีเป็นของเราเอง ไม่มีโลโก้แบรนด์: เกราะน้ำเงินเข้ม เกล็ดแนวนอน ปลายเหลือง
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from ram_common import *

H, T = 35.0, 7.0
material("Spreader", (34, 48, 78), 0.4, 0.4)
material("Trim", (96, 108, 134), 0.65, 0.35)
material("Stripe", (246, 190, 46), 0.1, 0.4)

board("DDR5")
top = [(66, 32), (63, H), (44, H), (41, 33), (-41, 33), (-44, H), (-63, H), (-66, 32)]
shell([(-62, 6), (62, 6), (63.6, 8), (63.6, 19), (66, 21.5)] + top + [(-66, 21.5), (-63.6, 19), (-63.6, 8)], T)
cap("Spreader", [(-64, 30), (64, 30)] + top[1:7])
for k in range(4):  # เกล็ดแนวนอน ยิ่งต่ำยิ่งสั้น
    y, w = 27 - k * 5, 38 - k * 5
    relief("Trim", [(-w, y), (w, y), (w + 2.6, y + 2.6), (-w - 2.6, y + 2.6)], T)
for s in (1, -1):
    tri = [(s * 62, 9), (s * 62, 18.4), (s * 64.4, 21), (s * 64.4, 31), (s * 47, 31)]
    relief("Stripe", tri if s > 0 else tri[::-1], T)
label("DDR5", 6.2, -42, 10.2, T, back_x=42)
label("5600", 6.2, 42, 10.2, T, back_x=-42)
finish("Vengeance_DDR5", "vengeance_ddr5", os.path.dirname(os.path.abspath(__file__)))
