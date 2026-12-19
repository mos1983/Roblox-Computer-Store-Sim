"""
Kingston FURY Beast DDR4 3200 (ใช้ทั้งชุด 8GB และ 16GB หน้าตาเดียวกัน)
133.35 x 34.1 x 7.2 มม. — https://www.kingston.com/datasheets/KF432C16BB_8TR.pdf (KF432C16BB ตระกูลเดียวกัน)
ดีไซน์และสีเป็นของเราเอง ไม่มีโลโก้แบรนด์: เกราะดำ สันบนขั้นบันได แถบแดงเฉียง
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from ram_common import *

H, T = 34.1, 7.2
material("Spreader", (38, 40, 46), 0.35, 0.42)
material("Trim", (74, 78, 88), 0.6, 0.35)
material("Stripe", (206, 44, 48), 0.1, 0.4)

board("DDR4")
top = [(66, 30.4), (62.5, H), (22, H), (17, 31.2), (-14, 31.2), (-19, H), (-62.5, H), (-66, 30.4)]
vents = [slash(-56 + k * 8, 27.6, H + 1, 3.2, 3.4) for k in range(4)]
shell([(-62, 6), (62, 6), (63.6, 8), (63.6, 19), (66, 21.5)] + top + [(-66, 21.5), (-63.6, 19), (-63.6, 8)], T, vents)
cap("Spreader", [(60, 29.8)] + top[1:6] + [(-20, 29.8)])   # สันฝั่งขวาถึงกลาง
for k in range(5):                                            # ซี่ระหว่างช่องฝั่งซ้าย
    cap("Spreader", [(-59.6 + k * 8 if k else -62, 29.8), (-55 + k * 8 if k < 4 else -20, 29.8), (-52.6 + k * 8 if k < 4 else -19, H), (-57.4 + k * 8 if k else -62.5, H)])
relief("Trim", [(-63, 7), (6, 7), (14, 12), (-63, 12)], T)
relief("Trim", [(30, 7), (61, 7), (62.6, 8.6), (62.6, 12), (38, 12)], T)
relief("Stripe", slash(9.5, 7, 26, 5.0, 30.4), T)
relief("Stripe", slash(17, 7, 26, 2.2, 30.4), T)
label("DDR4", 8.5, -42, 20, T, back_x=-15)
label("3200", 8.5, -15, 20, T, back_x=-42)
finish("FURY_Beast_DDR4", "fury_beast_ddr4", os.path.dirname(os.path.abspath(__file__)))
