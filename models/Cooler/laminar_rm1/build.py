"""
laminar_rm1 — พัดลมซีพียูที่แถมกับ Intel Core รุ่น 12-14 (LGA1700) ใช้เป็น model Cooler.LGA1700 (ใช้กับ Blender เท่านั้น)
รัน: blender -b --factory-startup --python build.py -- [top front back|none]
ข้อตกลงของชิ้นและจุดหมุนดู ../cooler_common.py / สเกล 1 stud = 89.74 มม.

แหล่งอ้างอิง
  สูงไม่เกิน 47 มม. (บนพัดลมถึงใต้ฮีตซิงก์) ฐานไม่เกิน 100 x 100 มม.:
    Intel Laminar RM1 Cooler Specifications https://www.intel.com/content/www/us/en/support/articles/000089190/processors/intel-core-processors.html
  ยึดด้วยหมุดกด 4 ตัว ไม่มีแผ่นหลัง: https://www.club386.com/?p=8364
  ระยะรูยึด LGA1700 78 x 78 มม.: https://noctua.at/en//am5 (ตรงกับรูบนบอร์ดใน ../../Mainboard/mb_common.py cut_ring)
  ความสูงฝาโลหะ LGA1700 จากผิวบอร์ด 9.0 มม. ตามโมเดลบอร์ด + CPU ในเกม (CPU_SEAT 4.6 + Snap_Cooler 4.4)
ค่าประมาณ: แกนทองแดง ครีบ กรอบพัดลม ขา และหมุด (ขนาดย่อยจากภาพถ่าย ไม่มีแบบจากผู้ผลิต)
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import cooler_common as k
from cooler_common import g, material

BOARD = -9.0       # ผิวบอร์ดเทียบผิวบนฝาโลหะ
HOLE = 39.0        # ครึ่งหนึ่งของระยะรู 78 มม.
TOP = 47.0
SHROUD_R = 47.5    # กรอบกลม 95 มม. อยู่ในฐาน 100 x 100
FAN_Z = 40.4       # กลางใบพัด (ฝาแกนบนสุด = 46.7)
FRAME_Z = (1.0, 4.0)
PIN_CAP = (FRAME_Z[1], FRAME_Z[1] + 4.0)

material("Core", (184, 115, 74), 0.9, 0.35)          # แกนทองแดง
material("Fins", (176, 180, 186), 0.9, 0.38)
material("Shroud", (28, 29, 32), 0.0, 0.5)
material("Fan", (40, 42, 48), 0.0, 0.4)
material("Accent", (46, 48, 53), 0.0, 0.4)            # ฝาแกนพัดลม ดำด้าน ไม่มีโลโก้
material("Pin", (32, 33, 37), 0.0, 0.5)              # หัวหมุดดำ
material("PinFoot", (226, 228, 232), 0.0, 0.5)       # ขาหมุดขาว

# ===== ฮีตซิงก์ =====
k.core(15.0, 30.0)
k.fins(14.0, 45.0, 0.6, 30.0, 54, thick=0.8, curl=26)

# ===== กรอบพัดลม + ขา 4 ข้างลงมาหาวงล่าง + แขนไปหมุด =====
k.shroud(SHROUD_R, 29.0, TOP)
g.ring("Shroud", 0, 0, [(44.6, FRAME_Z[0]), (47.0, FRAME_Z[0]), (47.0, FRAME_Z[1]), (44.6, FRAME_Z[1]), (44.6, FRAME_Z[0])], 64)
for sx, sy in k.CORNER_SIGNS:
    x, y = sx * HOLE, sy * HOLE
    k.arm(x, y, 45.0, FRAME_Z[0], FRAME_Z[1], 9.0, 5.4)
    # เสาเชื่อมวงล่างกับกรอบพัดลม (อยู่นอกครีบ)
    u, v = sx * 46.0 * 0.7071, sy * 46.0 * 0.7071
    g.box("Shroud", u - 3.2, u + 3.2, v - 3.2, v + 3.2, FRAME_Z[1], 29.5)
g.fan(0, 0, 41.5, FAN_Z, 7, hub_r=17.0, cap_r=12.0, motor_r=44.6, sweep_deg=30)

# ===== หมุดกด: ขาขาวลอดแขนลงรูบอร์ด / หัวดำ (Fastener) อยู่ท่ากดสุด =====
for i, (sx, sy) in enumerate(k.CORNER_SIGNS, 1):
    x, y = sx * HOLE, sy * HOLE
    g.cyl("PinFoot", x, y, 3.0, BOARD - 1.2, FRAME_Z[0], 16, r_top=3.4)
    g.cyl("PinFoot", x, y, 2.4, BOARD - 3.2, BOARD - 1.2, 16, r_top=3.0)  # ปลายบานใต้บอร์ด
    name = f"Fastener{i}"
    g.material_of[name] = "Pin"
    g.cyl(name, x, y, 4.2, PIN_CAP[0], PIN_CAP[1], 24, chamfer=0.7)
    g.cyl(name, x, y, 1.3, BOARD + 1.0, PIN_CAP[0], 10)                     # แกนหมุดในขาขาว
    g.box(name, x - 2.8, x + 2.8, y - 0.35, y + 0.35, PIN_CAP[1] - 0.2, PIN_CAP[1] + 0.25)  # สันหมุนหัวหมุด

k.finish("LGA1700", "laminar_rm1", __file__)
