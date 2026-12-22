"""
Crucial DDR4 3200 4GB (CT4G4DFS632A ชุดละ 2 แท่ง = CT2K4G4DFS632A) แรมเปลือย ไม่มีแผ่นระบายความร้อน
แบบแผ่นวงจรตรงกับ Micron MTA4ATF51264AZ (4GB 1Rx16 UDIMM ชิป x16 4 ตัว ด้านเดียว)
  สูง 31.25 มม. (MO-309) https://www.xonelec.com/mpn/micron/mta4atf51264az2g6j1
  ยาว 133.35 หนาไม่เกิน 2.7 มม. https://www.arrow.com/en/products/mta4atf51264az-3g2e1/micron-technology
  1Rx16 single rank https://texas.gs.shi.com/product/37372916/Crucial-DDR4-module
ค่าประมาณ (ดูจากภาพสินค้า ไม่มีแบบ): ตำแหน่งชิป, ชิป FBGA 7.5 x 13.3 สูง 1.2 มม., ชิ้นเล็กแถวล่าง, สติกเกอร์ด้านหลัง
ดีไซน์ของเราเอง ไม่มีโลโก้แบรนด์: แผ่นวงจรเขียว ชิปดำ สติกเกอร์ขาวเขียนแค่ความจุและความเร็ว
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from ram_common import *
from ram_common import _letters

PCB_HALF = 0.6  # แผ่นวงจรหนา 1.2 มม. (board() ใช้ -0.6 ถึง 0.6)
material("PCB", (22, 104, 62), 0.0, 0.5)
material("Chip", (24, 24, 27), 0.0, 0.42)
material("Smd", (150, 128, 96), 0.2, 0.5)
material("Label", (236, 238, 240), 0.0, 0.6)
material("Text", (36, 38, 44), 0.0, 0.5)

board("DDR4")

# ชิป x16 สี่ตัวด้านหน้า สองตัวต่อฝั่งของรอยบาก (รอยบากอยู่ที่ x 5.5)
for cx in (-46.0, -24.0, 26.0, 48.0):
    box("Chip", cx - 3.75, cx + 3.75, 11.0, 24.3, PCB_HALF, PCB_HALF + 1.2, 0.15)

# ชิป SPD เล็กๆ ใต้ชิปตัวที่สาม + ตัวเก็บประจุแถวล่าง (เหนือขาทอง)
box("Chip", 13.0, 16.0, 7.0, 10.0, PCB_HALF, PCB_HALF + 0.8, 0.1)
for k in range(14):
    x = -58.0 + k * 8.6
    if abs(x - 5.5) < 4:
        continue
    box("Smd", x, x + 1.6, 5.2, 6.0, PCB_HALF, PCB_HALF + 0.5)

# สติกเกอร์ด้านหลัง + ตัวหนังสืออ่านได้เมื่อมองจากด้านหลัง
box("Label", -38.0, 10.0, 11.0, 26.0, -PCB_HALF - 0.12, -PCB_HALF)
for body, y in (("4GB DDR4", 21.5), ("3200", 15.5)):
    bm = _letters(body, 4.2, 0.08)
    bm.transform(Matrix.Rotation(math.pi, 4, "Y"))
    bm.transform(Matrix.Translation((-14.0, y, -PCB_HALF - 0.12)))
    add(bm, "Text", 30)

finish("Crucial_DDR4", "crucial_ddr4", os.path.dirname(os.path.abspath(__file__)))
