"""
Kingston FURY Beast DDR5 5600
133.35 x 34.9 x 6.62 มม. — https://www.kingston.com/datasheets/KF560C30BB-8.pdf (ตระกูลเดียวกัน ขนาดเท่ากับหน้าสินค้า Beast DDR5)
ดีไซน์และสีเป็นของเราเอง ไม่มีโลโก้แบรนด์: เกราะกราไฟต์ ครีบเปิดกลางสัน เส้นฟ้าอมเขียว
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from ram_common import *

H, T = 34.9, 6.62
material("Spreader", (66, 72, 84), 0.45, 0.4)
material("Trim", (34, 37, 44), 0.3, 0.45)
material("Stripe", (38, 198, 182), 0.1, 0.4)

board("DDR5")
top = [(66, 29.5), (60.5, H), (-60.5, H), (-66, 29.5)]
fins = [[(-30.5 + k * 8, 29), (-25.5 + k * 8, 29), (-25.5 + k * 8, H + 1), (-30.5 + k * 8, H + 1)] for k in range(8)]
shell([(-62, 6), (62, 6), (63.6, 8), (63.6, 19), (66, 21.5)] + top + [(-66, 21.5), (-63.6, 19), (-63.6, 8)], T, fins)
cap("Spreader", [(33.5, 30.5), (62, 30.5), (60.5, H), (33.5, H)])
cap("Spreader", [(-62, 30.5), (-30.5, 30.5), (-30.5, H), (-60.5, H)])
for k in range(7):
    cap("Spreader", [(-25.5 + k * 8, 30.5), (-22.5 + k * 8, 30.5), (-22.5 + k * 8, H), (-25.5 + k * 8, H)])
hexa = lambda x0, x1, y0, y1, c: [(x0 + c, y0), (x1 - c, y0), (x1, (y0 + y1) / 2), (x1 - c, y1), (x0 + c, y1), (x0, (y0 + y1) / 2)]
relief("Trim", hexa(-26, 26, 10, 26, 7), T)
relief("Stripe", [(-61.5, 8), (-22, 8), (-30, 17.2), (-61.5, 17.2), (-61.5, 15.8), (-30.7, 15.8), (-25, 9.4), (-61.5, 9.4)], T)
relief("Stripe", [(61.5, 8), (61.5, 9.4), (25, 9.4), (30.7, 15.8), (61.5, 15.8), (61.5, 17.2), (30, 17.2), (22, 8)], T)
label("DDR5", 7.5, -46, 23.5, T, back_x=46)
label("5600", 7.5, 46, 23.5, T, back_x=-46)
finish("FURY_Beast_DDR5", "fury_beast_ddr5", os.path.dirname(os.path.abspath(__file__)))
