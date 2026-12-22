"""
wraith_stealth — พัดลมซีพียูที่แถมกับ AMD Ryzen (AM4 / AM5 ใช้ตัวเดียวกัน) ใช้เป็น model Cooler.AM5 และ Cooler.AM4 (ใช้กับ Blender เท่านั้น)
รัน: blender -b --factory-startup --python build.py -- [top front back|none]
ข้อตกลงของชิ้นและจุดหมุนดู ../cooler_common.py / สเกล 1 stud = 89.74 มม.

แหล่งอ้างอิง
  ยึดด้วยน็อตแทนตัวเกี่ยว ใช้ได้กับ AM4 / AM5: https://en.wikipedia.org/wiki/AMD_Wraith
  ระยะรูยึด AM4 / AM5 54 x 90 มม. (ใช้แผ่นหลังเดิมของบอร์ด): https://noctua.at/en//am5
  สูงราว 54 มม.: ตารางขนาดใน https://lanoc.org/review/cooling/7630-ryzen-itx-cooler-roundup?start=1
    (ร้านค้าบางเจ้าลงขนาดไม่ตรงกัน ถือเป็นค่าประมาณ)
  ต้องถอดขายึดพลาสติก 2 อันของบอร์ดออกก่อนขัน (ในเกมขายึดหายเองตอนวางพัดลม ตัดสินใจ 2026-12-22)
  ความสูงฝาโลหะ AM4 / AM5 จากผิวบอร์ด 10.0 มม. ตามโมเดลบอร์ด + CPU ในเกม (CPU_SEAT 4.6 + Snap_Cooler 5.4)
ค่าประมาณ: ครีบ กรอบพัดลม หูยึด น็อต สปริง (ขนาดย่อยจากภาพถ่าย ไม่มีแบบจากผู้ผลิต)
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import cooler_common as k
from cooler_common import g, material

BOARD = -10.0
HOLE = (45.0, 27.0)  # ครึ่งหนึ่งของระยะรู 90 x 54 มม. (ด้านยาวตามแกน x)
TOP = 54.0
SHROUD_R = 47.0
SKIRT = 26.0          # ขอบล่างของกรอบพัดลม
EAR = (SKIRT, SKIRT + 3.2)
HEAD = (EAR[1] + 5.0, EAR[1] + 8.2)  # หัวน็อตท่าขันสุด สปริงอยู่ระหว่างหูกับหัว
FAN_Z = 47.4

material("Core", (176, 180, 186), 0.9, 0.38)          # ฐานอะลูมิเนียม
material("Fins", (176, 180, 186), 0.9, 0.38)
material("Shroud", (24, 25, 28), 0.0, 0.5)
material("Fan", (36, 38, 43), 0.0, 0.4)
material("Accent", (46, 48, 53), 0.0, 0.4)
material("Screw", (150, 154, 160), 0.9, 0.35)
material("Spring", (150, 154, 160), 0.9, 0.35)

# ===== ฮีตซิงก์อะลูมิเนียม ครีบเตี้ยใต้พัดลม =====
k.core(17.0, 28.0)
k.fins(16.0, 44.5, 0.6, SKIRT + 1.0, 60, thick=0.9, curl=18)

# ===== กรอบพัดลม + หูยึดน็อต 4 มุม =====
k.shroud(SHROUD_R, SKIRT, TOP)
for sx, sy in k.CORNER_SIGNS:
    k.arm(sx * HOLE[0], sy * HOLE[1], SHROUD_R - 2.0, EAR[0], EAR[1], 10.0, 5.6)
g.fan(0, 0, 42.0, FAN_Z, 9, hub_r=17.5, cap_r=12.5, motor_r=44.8, sweep_deg=28)

# ===== น็อตสปริง: หัวแฉก + ก้านยาวลงแผ่นหลังบอร์ด (Fastener) / สปริงอยู่กับหู =====
for i, (sx, sy) in enumerate(k.CORNER_SIGNS, 1):
    x, y = sx * HOLE[0], sy * HOLE[1]
    name = f"Fastener{i}"
    g.material_of[name] = "Screw"
    k.screw_head(name, x, y, 3.8, HEAD[0], HEAD[1])
    g.cyl(name, x, y, 1.6, BOARD + 0.2, HEAD[0], 12)
    k.spring("Spring", x, y, 2.6, EAR[1], HEAD[0], turns=4, wire=0.7)

k.finish("AM5", "wraith_stealth", __file__)
