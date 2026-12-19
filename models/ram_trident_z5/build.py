"""
G.SKILL Trident Z5 DDR5 6000 (F5-6000J3636F16GX2-TZ5K รุ่นไม่มีไฟ)
สูง 42 มม. ทุกรุ่นในตระกูลใช้แม่พิมพ์เดียวกัน รุ่นไม่มีไฟใช้แถบพลาสติกแทนแถบไฟ
  — https://www.tomshardware.com/reviews/gskill-trident-z5-neo-rgb-ddr5-6000-c30-review-perfect-together-with-ryzen-7000
ยาว 133.35 ตามมาตรฐาน / หนา 8 มม. เป็นค่าประมาณ ไม่มีแหล่งระบุ
ดีไซน์และสีเป็นของเราเอง ไม่มีโลโก้แบรนด์: เกราะเงิน แถบเฉียงดำ สันพลาสติกม่วง (ไม่เรืองแสง)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from ram_common import *

H, T = 42.0, 8.0
material("Spreader", (202, 206, 214), 0.8, 0.3)
material("Trim", (32, 33, 40), 0.3, 0.42)
material("Bar", (126, 84, 214), 0.0, 0.35)
material("Text", (48, 50, 60), 0.0, 0.45)

board("DDR5")
body = [(-62, 6), (62, 6), (63.6, 8), (63.6, 19), (66, 21.5), (66, 33), (40, 36.5), (-24, 36.5), (-34, 33), (-66, 33), (-66, 21.5), (-63.6, 19), (-63.6, 8)]
shell(body, T, filler_top=30.5)
bar = [(-64.5, 30), (64.5, 30), (64.5, 35), (40, 38.6), (36, H), (-20, H), (-25, 38.6), (-37, 35), (-64.5, 35)]
add(bm_prism(bar, -T / 2 + 1.4, T / 2 - 1.4), "Bar")
relief("Trim", [(0, 7), (18, 7), (46, 34.8), (40, 35.6), (28.6, 35.6)], T)
relief("Trim", [(23, 7), (26.5, 7), (52.6, 33.4), (48.4, 34.2)], T)
relief("Trim", [(-62.8, 7), (-30, 7), (-25, 11), (-62.8, 11)], T)
label("DDR5", 10, -43, 21.5, T, back_x=-11)
label("6000", 10, -11, 21.5, T, back_x=-43)
finish("Trident_Z5", "trident_z5", os.path.dirname(os.path.abspath(__file__)))
