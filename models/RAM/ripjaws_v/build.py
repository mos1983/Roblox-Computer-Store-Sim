"""
G.SKILL Ripjaws V DDR4 3600 (F4-3600C18D-32GVK)
สูง 42 มม. — https://www.newegg.ca/p/N82E16820232928 / ยาว 133.35 ตามมาตรฐาน / หนา 8 มม. เป็นค่าประมาณ ไม่มีแหล่งระบุ
ดีไซน์และสีเป็นของเราเอง ไม่มีโลโก้แบรนด์: เกราะแดง สันบนเป็นฟันเลื่อยเอน ร่องตั้งสีดำ
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from ram_common import *

H, T = 42.0, 8.0
material("Spreader", (176, 30, 38), 0.35, 0.38)
material("Trim", (30, 31, 36), 0.2, 0.5)

board("DDR4")
teeth, step = [], 130 / 7
for k in range(7):  # ฟันเลื่อยจากขวาไปซ้าย: ชันด้านขวา ลาดด้านซ้าย
    x = 65 - k * step
    teeth += [(x - 1.6, H), (x - 6.5, H), (x - step + 1.2, 36.6), (x - step, 36.6)]
shell([(-62, 6), (62, 6), (63.6, 8), (63.6, 19), (66, 21.5), (66, 36.6), (65, 36.6)] + teeth + [(-66, 36.6), (-66, 21.5), (-63.6, 19), (-63.6, 8)], T, filler_top=30.5)
cap("Spreader", [(-65, 33.6), (65, 33.6), (65, 36.6)] + teeth)
for k in range(7):  # ร่องตั้งใต้ฟันแต่ละซี่
    x = 65 - k * step - 9
    if k in (2, 3, 4):
        continue
    relief("Trim", [(x - 2.4, 9), (x + 2.4, 9), (x + 2.4, 33), (x, 36), (x - 2.4, 33)], T)
relief("Trim", [(-27, 9), (27, 9), (31, 13), (31, 29), (27, 33), (-27, 33), (-31, 29), (-31, 13)], T - 0.4)
label("DDR4", 10, 0, 25.6, T)
label("3600", 10, 0, 15.6, T)
finish("Ripjaws_V", "ripjaws_v", os.path.dirname(os.path.abspath(__file__)))
