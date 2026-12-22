"""
cooler_common.py — เครื่องมือปั้นพัดลมซีพียูที่แถมมากับ CPU (ใช้กับ Blender เท่านั้น) ต่อยอดจาก ../CPU/cpu_common.py

พิกัดตอนปั้น (มม.)  x, y = แนวราบ  z = สูงจากผิวบนฝาโลหะของ CPU (หน้าสัมผัสด้านล่างของพัดลม = z 0)
ในเกม: จุดหมุนของ model = กลางหน้าสัมผัสด้านล่าง (วางที่ Snap_Cooler ของ CPU) ด้านบน = +Y
  ด้านยาวของระยะน็อต AMD (90 มม.) อยู่ตามแกน X ของ Blender = แกน X ของ model ใน Studio (เหมือนตัวชั่วคราว)
ชิ้นใน .fbx (1 ชื่อ = 1 MeshPart)
  Core      แกนกลางที่แตะฝาโลหะ (ทรงกระบอกกลางพอดี ใช้หาจุดหมุนตอนนำเข้า: กลางฐาน = กลาง Core ลงไปครึ่งความสูง)
  Fins      ครีบระบายความร้อน
  Shroud    กรอบพัดลม + ขา / หูยึด (รวมขายึดมอเตอร์)
  Fan / FanCap  ใบพัด + ฝาแกน จุดหมุนกลางแกน (หมุนในเกมได้)
  Fastener1-4   หมุดกด (Intel) หรือน็อต (AMD) แยกมุมละชิ้น วางในท่าที่กดหรือขันสุดแล้ว
                1 ทแยงกับ 3 / 2 ทแยงกับ 4 (1 = +x +y, 2 = +x -y, 3 = -x -y, 4 = -x +y ใน Blender)
  ชิ้นอื่นตามรุ่น (PinFoot = ขาหมุดสีขาว, Spring = สปริงใต้หัวน็อต)
ไม่มียี่ห้อหรือโลโก้ / สีและขนาดย่อยที่ไม่มีแหล่งระบุเป็นค่าประมาณจากภาพถ่าย
"""
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "CPU"))
import bmesh
from mathutils import Matrix, Vector

import cpu_common as c
from cpu_common import g, material  # noqa: F401 (build.py ใช้ต่อ)

CORNER_SIGNS = ((1, 1), (1, -1), (-1, -1), (-1, 1))  # ลำดับ Fastener1-4 (1-3 และ 2-4 ทแยงกัน)


def fins(r_in, r_out, z0, z1, count, thick=0.8, curl=28.0, group="Fins"):
    """ครีบแผ่รอบแกนกลาง โค้งเหมือนกังหัน curl = องศาที่ปลายครีบเอียงไปจากโคน"""
    steps = 6
    for k in range(count):
        base = 2 * math.pi * k / count
        line = []
        for i in range(steps + 1):
            s = i / steps
            r = r_in + (r_out - r_in) * s
            a = base + math.radians(curl) * s ** 1.3
            line.append(Vector((r * math.cos(a), r * math.sin(a))))
        left, right = [], []
        for i, p in enumerate(line):
            d = (line[min(i + 1, steps)] - line[max(i - 1, 0)]).normalized()
            n = Vector((-d.y, d.x)) * (thick / 2)
            left.append(tuple(p + n))
            right.append(tuple(p - n))
        g.add(g.bm_prism(right + left[::-1], z0, z1), group, 30)


def core(r, z1, group="Core"):
    """แกนกลางทรงกระบอก ฐานอยู่ที่ z 0 พอดี (ใช้หาจุดหมุนตอนนำเข้า)"""
    g.cyl(group, 0, 0, r, 0, z1, 36)


def shroud(r_out, z0, z1, wall=2.2, lip=3.0):
    """กรอบพัดลมทรงกลม ขอบบนพับเข้าเล็กน้อย"""
    g.ring("Shroud", 0, 0, [(r_out - wall, z0), (r_out, z0), (r_out, z1 - 1.0), (r_out - 1.0, z1), (r_out - lip, z1),
                            (r_out - lip, z1 - 1.2), (r_out - wall, z1 - 2.0), (r_out - wall, z0)], 64)


def arm(x, y, r_from, z0, z1, width, collar, group="Shroud"):
    """แขนจากรัศมี r_from ออกไปถึงจุดยึด (x, y) พร้อมวงรองรับรอบจุดยึด"""
    a = math.atan2(y, x)
    reach = math.hypot(x, y)
    bm = g.bm_prism([(r_from, -width / 2), (reach, -width / 2), (reach, width / 2), (r_from, width / 2)], z0, z1)
    bm.transform(Matrix.Rotation(a, 4, "Z"))
    g.add(bm, group)
    g.cyl(group, x, y, collar, z0, z1, 24, chamfer=0.5)


def screw_head(group, x, y, r, z0, z1):
    """หัวน็อตแฉก: ทรงกระบอกขอบบนลบมุม แล้วเซาะร่องกากบาท"""
    head = g.cyl(group, x, y, r, z0, z1, 24, chamfer=0.6)
    for ang in (0, 90):
        bm = g.bm_prism([(-r * 0.62, -0.45), (r * 0.62, -0.45), (r * 0.62, 0.45), (-r * 0.62, 0.45)], z1 - 1.0, z1 + 1.0)
        bm.transform(Matrix.Translation((x, y, 0)) @ Matrix.Rotation(math.radians(ang + 45), 4, "Z"))
        cutter = g.add(bm, "_")
        g.cut(head, cutter)


def spring(group, x, y, r, z0, z1, turns=5, wire=0.6):
    """สปริงขด (วงแหวนเอียงซ้อนกัน)"""
    pitch = (z1 - z0) / turns
    for k in range(turns):
        zc = z0 + pitch * (k + 0.5)
        bm = bmesh.new()
        seg, side = 14, 5
        loops = []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            center = Vector((r * math.cos(a), r * math.sin(a), pitch * (i / seg - 0.5)))
            out = Vector((math.cos(a), math.sin(a), 0))
            loops.append([bm.verts.new(center + (out * math.cos(2 * math.pi * j / side) + Vector((0, 0, 1)) * math.sin(2 * math.pi * j / side)) * wire / 2)
                          for j in range(side)])
        for i in range(seg):
            a, b = loops[i], loops[(i + 1) % seg]
            for j in range(side):
                bm.faces.new((a[j], b[j], b[(j + 1) % side], a[(j + 1) % side]))
        bm.transform(Matrix.Translation((x, y, zc)))
        g.add(bm, group, 60)


def finish(root_name, file_name, build_file):
    g.groups.pop("_", None)
    c.FACING["up"] = Matrix.Identity(4)
    c.finish(root_name, file_name, build_file, "up")
