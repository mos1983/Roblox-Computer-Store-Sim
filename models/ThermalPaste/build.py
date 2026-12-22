"""
ThermalPaste — หลอดซิลิโคน (thermal paste) + หยดบนฝาโลหะ CPU + คราบที่ถูกพัดลมกดแผ่ (ใช้กับ Blender เท่านั้น)
รัน: blender -b --factory-startup --python build.py -- [top front back]
ใช้ฟังก์ชันจาก ../CPU/cpu_common.py (ต่อยอดจาก ../GPU/gpu_common.py) สเกล 1 stud = 89.74 มม.

ชิ้นใน .fbx (นำเข้า Studio แล้วแยกเป็น 3 model)
  Syringe = Nozzle + Barrel + Label + Flange + Plunger  จุดหมุน = ปลายหัวฉีด ด้านบน = +Y (หัวฉีดชี้ลง)
  Dot     = PasteDot     จุดหมุน = กลางฐานหยด วางที่ Snap_Cooler ของ CPU (ผิวบนฝาโลหะ)
  Spread  = PasteSpread  จุดหมุน = กลางฐาน วางที่ Snap_Cooler แทน Dot ตอนพัดลมกดลง (ถ้าเหลือหยดไว้ พัดลมจะจมลงไปในหยด)
ใช้แบบเดียวกันทั้ง LGA1700 / AM5 / AM4 ไม่มียี่ห้อหรือโลโก้

แหล่งอ้างอิง
  วิธีทา: หยดขนาดเม็ดถั่ว (pea-sized) ตรงกลางฝาโลหะ — คู่มือ AMD Ryzen 3 1200 https://manuals.plus/asin/B0741DN383
ค่าประมาณที่ไม่มีแหล่งระบุ (หาขนาดตัวหลอดจริงไม่เจอ ร้านค้าบอกแค่ขนาดกล่อง)
  หลอดยาวรวม 84 หนา 10 / หยดกว้าง 5 สูง 2.8 (ตีความ "เม็ดถั่ว") / คราบรัศมีราว 9-10 หนา 0.1 (ปริมาตรใกล้เคียงหยด)
"""
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "CPU"))
from mathutils import Matrix

import cpu_common as c
from cpu_common import g, material

SX = 0.0      # หลอดตั้งอยู่ที่จุดกำเนิด หัวฉีดแตะ z = 0
DOT_X = 30.0  # หยดกับคราบวางห่างออกไปในไฟล์ (ใน Studio ตั้งจุดหมุนของแต่ละ model เอง)
SPREAD_X = 60.0

material("Nozzle", (222, 224, 228), 0.0, 0.35)
material("Barrel", (118, 121, 128), 0.1, 0.4)
material("Label", (236, 238, 242), 0.0, 0.5)
material("Flange", (214, 217, 222), 0.0, 0.4)
material("Plunger", (196, 200, 206), 0.0, 0.45)
material("Paste", (118, 121, 128), 0.15, 0.32)  # สีเดียวกับเนื้อในหลอด เข้มกว่าฝาโลหะให้มองเห็น
g.material_of["PasteDot"] = g.material_of["PasteSpread"] = "Paste"


def turned(group, profile, cx, cy, seg=32):
    """ทรงกลึง: profile = [(รัศมี, z), ...] ไล่จากล่างขึ้นบน"""
    layers = [([(cx + r * math.cos(2 * math.pi * i / seg), cy + r * math.sin(2 * math.pi * i / seg)) for i in range(seg)], z)
              for r, z in profile]
    return g.loft(group, layers, smooth_angle=40)


# ===== หลอด =====
turned("Nozzle", [(0.9, 0.0), (1.1, 0.4), (2.2, 9.0), (3.0, 9.0), (3.0, 13.0)], SX, 0)
turned("Barrel", [(4.6, 12.6), (5.0, 13.2), (5.0, 67.6), (4.6, 68.2)], SX, 0)
turned("Label", [(5.06, 30.0), (5.06, 56.0)], SX, 0)
# ปีกจับนิ้ว: วงรี 22 x 13 หนา 2
flange = c.rounded([(-11, -6.5), (11, -6.5), (11, 6.5), (-11, 6.5)], 6.0, 6)
c.slab("Flange", [(SX + u, v) for u, v in flange], 0, 68.0, 70.0, 0.5)
turned("Plunger", [(3.4, 70.0), (3.4, 81.6), (6.0, 81.8), (6.0, 83.6), (5.6, 84.0)], SX, 0)

# ===== หยดเท่าเม็ดถั่ว ปลายแหลมนิดๆ ตรงที่ดึงหัวฉีดออก =====
turned("PasteDot", [(2.5, 0.0), (2.45, 0.6), (2.2, 1.3), (1.6, 1.95), (0.9, 2.45), (0.35, 2.7), (0.1, 2.8)], DOT_X, 0, 28)
g.origins["PasteDot"] = g.Vector((DOT_X, 0, 0))

# ===== คราบที่ถูกกดแผ่ ขอบไม่กลมเป๊ะ =====
seg = 40
edge = [9.4 + 0.55 * math.sin(3 * a) + 0.35 * math.sin(5 * a + 1.1) + 0.25 * math.sin(8 * a + 0.4)
        for a in (2 * math.pi * i / seg for i in range(seg))]
g.loft("PasteSpread", [([(SPREAD_X + r * k * math.cos(2 * math.pi * i / seg), r * k * math.sin(2 * math.pi * i / seg))
                         for i, r in enumerate(edge)], z) for k, z in ((1.0, 0.0), (0.985, 0.07), (0.94, 0.1))], smooth_angle=60)
g.origins["PasteSpread"] = g.Vector((SPREAD_X, 0, 0))

c.FACING["up"] = Matrix.Identity(4)
c.finish("ThermalPaste", "thermal_paste", __file__, "up")
