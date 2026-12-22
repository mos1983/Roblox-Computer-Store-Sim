"""
mb_common.py — เครื่องมือปั้นเมนบอร์ดที่ใช้ร่วมกันทุกรุ่น (ใช้กับ Blender เท่านั้น) ต่อยอดจาก gpu_common.py

พิกัดตอนปั้น (มม.)  out = ห่างจากขอบหลัง (ฝั่งพอร์ต)  down = ห่างจากขอบบน  z = สูงจากใต้แผ่นวงจร
finish() หมุนให้ตรงกับบอร์ดเดิมใน Roblox: out = +Z, ขอบบน = +X, สูง = +Y, จุดหมุน = มุมบนฝั่งพอร์ต ใต้แผ่นวงจร
สเกล 1 stud = 89.74 มม. เท่ากับทุกหมวด / ข้อมูลสำหรับนำเข้า Studio เขียนลง studio.json (หน่วย stud)
  snaps  = จุดเสียบ ไว้สร้าง Attachment (pos, rotY)
  moving = ชิ้นที่ขยับได้ (pos = จุดหมุน, axis = แกนหมุน, open = องศาตอนเปิด) ในไฟล์อยู่ในท่าปิดล็อก
           SocketLever / SocketPlate (AM4 ไม่มี Plate) / RamLatch<สล็อต>A (บน) B (ล่าง) / PcieLatch
  colors = สีของแต่ละชิ้นใน Studio (ผิว SmoothPlastic ทุกชิ้น)

รูยึดและระยะสล็อตจากเอกสาร ATX 2.2 รูป 2-3: https://xdevs.com/doc/_PC_HW/Form_factors/atx2_2.pdf
  สล็อตแรกห่างขอบบน 161.3 มม. (12 - 0.65 - 5.0 นิ้ว) สล็อตถัดไปห่างกัน 0.8 นิ้ว
ทิศคานและฝาซ็อกเก็ต: https://www.asus.com/support/faq/1047659/
  LGA1700 คานหมุนที่ด้านบน ฝาเปิดลงด้านล่าง / AM5 กลับกัน / AM4 มีแค่คาน
ผังของแต่ละรุ่น (ลำดับสล็อต ตำแหน่งซ็อกเก็ต ฮีตซิงก์) ดูจากภาพสินค้าและคู่มือ คลาดเคลื่อนได้ไม่กี่มม.

ต่างจากของจริงโดยตั้งใจ
  - สล็อต PCIe เริ่มที่ out 33.75 (ของจริงราว 41) = BRACKET + 12.4 ให้ขาเหล็กการ์ดจออยู่ตรงผนังหลังเคส
  - M.2 ช่องแรกไม่ใส่เกราะ ไม่งั้นผู้เล่นมองไม่เห็น SSD ที่เพิ่งใส่
"""
import json
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "GPU"))
import bmesh
import bpy
from mathutils import Matrix, Vector

import gpu_common as g
from gpu_common import add, bm_prism, cut, groups, scene

g.TO_GAME = Matrix.Scale(1 / g.MM_PER_STUD, 4) @ Matrix(((0, 1, 0, 0), (-1, 0, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1)))

T = 1.6              # ความหนาแผ่นวงจร
RAM_MOUTH = T + 8.4  # ปากสล็อตแรม (แท่งจมลงไป 4.5)
PCIE_MOUTH = T + 11.2
BRACKET = 21.35      # เลื่อนสล็อตการ์ดจอเข้าหาด้านหน้า ให้ขาเหล็ก (หลังจุดเสียบ 23.4) ชิดผนังหลังเคส ซึ่งห่างขอบบอร์ด 2.1 +-0.25 ตาม ATX 2.2
PCIE_X = BRACKET + 12.4
CPU_SEAT = T + 4.6
NOTCH = {"DDR4": 5.5, "DDR5": 1.4}  # ตำแหน่งรอยบากจากกลางแท่ง (ดู ram_common.py)
SNAPS = {}
MOVING = {}
COLORS = {}


def material(name, rgb, metallic=0.0, roughness=0.5):
    # ใน Studio ใช้ SmoothPlastic ทุกชิ้น (Material Metal สะท้อนไฟโต๊ะจนขาวจ้า อ่านชื่อบอร์ดไม่ออก)
    COLORS[name] = {"rgb": [140, 144, 150] if name == "Metal" else list(rgb)}
    return g.material(name, rgb, metallic, roughness)


def moving(name, o, d, z, axis, degrees, like):
    """ประกาศชิ้นที่ขยับได้ axis = "out" หรือ "down" (แกนที่หมุนรอบ) / like = วัสดุ"""
    g.material_of[name] = like
    g.origins[name] = Vector((o, -d, z))
    MOVING[name] = (o, d, z, axis, degrees)


material("PCB", (26, 28, 33), 0.0, 0.55)
material("Line", (150, 154, 162), 0.0, 0.5)
material("Plastic", (14, 14, 16), 0.0, 0.5)
material("Chip", (38, 40, 45), 0.0, 0.45)
material("Hole", (6, 6, 7), 0.0, 0.8)
material("Metal", (190, 194, 200), 1.0, 0.32)
material("Gold", (214, 172, 62), 1.0, 0.3)
material("Choke", (74, 77, 84), 0.3, 0.5)
material("Heatsink", (58, 61, 68), 0.6, 0.4)
material("Chipset", (58, 61, 68), 0.6, 0.4)
material("Latch", (225, 227, 232), 0.0, 0.5)
material("Slot", (20, 20, 23), 0.0, 0.45)
material("PortBlue", (40, 110, 220), 0.0, 0.4)
material("PortRed", (205, 45, 45), 0.0, 0.4)
material("JackGreen", (90, 200, 110), 0.0, 0.4)
material("JackPink", (235, 130, 160), 0.0, 0.4)


def row(slot):
    """ระยะจากขอบบนถึงกลางสล็อตขยายช่องที่ slot (1 = ใกล้ซีพียูที่สุด)"""
    return 161.3 + (slot - 1) * 20.32


# ===== รูปทรงพื้นฐานในพิกัด out / down =====
def pts(points):
    return [(o, -d) for o, d in points]


def box(group, o0, o1, d0, d1, z0, z1, r=0.0):
    return g.box(group, o0, o1, -d1, -d0, z0, z1, r)


def cyl(group, o, d, r, z0, z1, seg=16, **kw):
    return g.cyl(group, o, -d, r, z0, z1, seg, **kw)


def plate(group, points, z0, z1, chamfer=0.0):
    return g.plate(group, pts(points), z0, z1, chamfer)


def rect(o0, o1, d0, d1, c=0.0):
    """สี่เหลี่ยมลบมุม"""
    if c <= 0:
        return [(o0, d0), (o1, d0), (o1, d1), (o0, d1)]
    return [(o0 + c, d0), (o1 - c, d0), (o1, d0 + c), (o1, d1 - c), (o1 - c, d1), (o0 + c, d1), (o0, d1 - c), (o0, d0 + c)]


def frame(group, o, d, outer, inner, z0, z1):
    """กรอบสี่เหลี่ยม outer / inner = (กว้างตาม out, กว้างตาม down)"""
    (ow, oh), (iw, ih) = outer, inner
    box(group, o - ow / 2, o + ow / 2, d - oh / 2, d - ih / 2, z0, z1)
    box(group, o - ow / 2, o + ow / 2, d + ih / 2, d + oh / 2, z0, z1)
    box(group, o - ow / 2, o - iw / 2, d - ih / 2, d + ih / 2, z0, z1)
    box(group, o + iw / 2, o + ow / 2, d - ih / 2, d + ih / 2, z0, z1)


def cover(group, o, d, outer, inner, z0, z1, c=5.0):
    """ฝาโลหะซ็อกเก็ต ลบมุม มีช่องตรงกลาง"""
    (ow, oh), (iw, ih) = outer, inner
    top = plate(group, rect(o - ow / 2, o + ow / 2, d - oh / 2, d + oh / 2, c), z0, z1, 0.5)
    cut(top, add(bm_prism(pts(rect(o - iw / 2, o + iw / 2, d - ih / 2, d + ih / 2, 1.5)), z0 - 1, z1 + 1), "_"))


def line(points, width=0.8, group="Line", z=T, h=0.25):
    """เส้นบนผิวบอร์ดหรือบนเกราะ"""
    for (o0, d0), (o1, d1) in zip(points, points[1:]):
        n = math.hypot(o1 - o0, d1 - d0)
        no, nd = -(d1 - d0) / n * width / 2, (o1 - o0) / n * width / 2
        plate(group, [(o0 + no, d0 + nd), (o1 + no, d1 + nd), (o1 - no, d1 - nd), (o0 - no, d0 - nd)], z - 0.1, z + h)


def label(body, size, o, d, z, rot=0, group="Text", depth=0.25):
    """ตัวหนังสืออ่านได้เมื่อมองจากด้านบน (rot = องศาทวนเข็ม)"""
    cu = bpy.data.curves.new("txt", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u = body, size, depth, 3
    cu.align_x = cu.align_y = "CENTER"
    ob = bpy.data.objects.new("txt", cu)
    scene.collection.objects.link(ob)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(ob)
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.transform(Matrix.Translation((o, -d, z)) @ Matrix.Rotation(math.radians(rot), 4, "Z"))
    add(bm, group, 30)


# ===== แผ่นวงจร =====
def board(height, depth, holes):
    """แผ่นวงจร + รูยึดตาม ATX 2.2 / holes = ชื่อรู"""
    spots = {"A": (10.16, 288.29), "B": (10.16, 209.55), "C": (10.16, 163.83), "F": (33.02, 6.35), "G": (165.1, 288.29),
             "H": (165.1, 163.83), "J": (165.1, 6.35), "K": (237.49, 288.29), "L": (237.49, 163.83), "M": (237.49, 6.35),
             "R": (165.1, 229.87), "S": (165.1, 209.55)}
    pcb = plate("PCB", rect(0, depth, 0, height, 1.5), 0, T)
    for name in holes:
        o, d = spots[name]
        cut(pcb, cyl("_", o, d, 2.0, -5, 5, 12))
        bm = bmesh.new()  # วงแหวนโลหะรอบรู
        loops = [[bm.verts.new((o + r * math.cos(k * math.pi / 8), -d + r * math.sin(k * math.pi / 8), T + 0.12)) for k in range(16)] for r in (2.0, 3.4)]
        for k in range(16):
            j = (k + 1) % 16
            bm.faces.new((loops[0][k], loops[1][k], loops[1][j], loops[0][j]))
        me = bpy.data.meshes.new("Metal")
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new("Metal", me)
        scene.collection.objects.link(ob)
        groups.setdefault("Metal", []).append(ob)


# ===== ซ็อกเก็ตซีพียู =====
def _lever(o, pivot, end, z, degrees, shaft=0.0):
    """คานล็อก หมุนที่ pivot ปลายด้ามอยู่ที่ end / shaft = ความยาวแกนที่พาดเข้าหาซ็อกเก็ต"""
    name = "SocketLever"
    s = 1 if end > pivot else -1
    d0, d1 = sorted((pivot - s * 0.9, end))
    box(name, o - 0.9, o + 0.9, d0, d1, z, z + 1.8)
    d0, d1 = sorted((end - s * 1.8, end))
    box(name, o + 0.9, o + 5, d0, d1, z, z + 1.8)
    if shaft:
        box(name, o - shaft, o - 0.9, pivot - 0.9, pivot + 0.9, z, z + 1.8)
    moving(name, o, pivot, z + 0.9, "out", degrees, "Metal")


def _bracket(o, d, width):
    """ฐานยึดฮีตซิงก์ AMD สีดำ บนและล่างของซ็อกเก็ต
    แยกเป็นชิ้น Bracket / BracketScrew เพราะต้องถอดออกก่อนขันพัดลมที่แถมมา (ในเกมซ่อนตอนวางพัดลม)"""
    g.material_of["Bracket"], g.material_of["BracketScrew"] = "Plastic", "Metal"
    w = width / 2
    plate("Bracket", [(o - w, d - 4), (o - w + 8, d - 5.5), (o + w - 8, d - 5.5), (o + w, d - 4), (o + w, d + 4), (o + w - 8, d + 5.5), (o - w + 8, d + 5.5), (o - w, d + 4)], T, T + 5, 0.8)
    box("Bracket", o - 9, o + 9, d - 4, d + 4, T + 5, T + 10, 1.0)
    for s in (-1, 1):
        cyl("BracketScrew", o + s * (w - 5), d, 2.8, T + 5, T + 6.6, 12)


def lga1700(o, d):
    """CPU วางแนวตั้ง (ด้านยาว 45 มม. ตามแนวบน-ล่าง) จึงหมุนจุดเสียบ 90 องศา"""
    frame("Plastic", o, d, (46, 54), (38.6, 45.6), T, CPU_SEAT + 2.1)
    box("Gold", o - 19.3, o + 19.3, d - 22.8, d + 22.8, T, CPU_SEAT - 0.1)
    box("Plastic", o - 5, o + 5, d - 8, d + 8, T, CPU_SEAT - 0.05)
    z = CPU_SEAT + 2.15
    cover("SocketPlate", o, d, (51, 62), (32.6, 38.4), z, z + 1.3)
    box("SocketPlate", o - 9, o + 9, d - 33.5, d - 30.5, z, z + 1.3)
    moving("SocketPlate", o, d + 31, z + 0.65, "out", 110, "Metal")
    for s in (-1, 1):
        box("Metal", o + s * 24.4 - 1.1, o + s * 24.4 + 1.1, d - 31.4, d + 31.4, T, z - 0.1)  # โครงข้างใต้ฝา
        box("Metal", o - 24, o + 24, d + s * 35.2 - 3.8, d + s * 35.2 + 3.8, T, z - 0.1)
        for t in (-1, 1):
            cyl("Metal", o + t * 20.5, d + s * 35.2, 3.2, T, z + 1.2, 14, chamfer=0.6)
            cut_ring(o + t * 39, d + s * 39)
    _lever(o + 28, d - 40.4, d + 37, z - 1, -105, shaft=38)
    SNAPS["Snap_CPU"] = (o, d, CPU_SEAT, 90)


def cut_ring(o, d):
    """รูยึดชุดระบายความร้อนของ Intel (ระยะ 78 มม.)"""
    cyl("Metal", o, d, 3.2, T - 0.1, T + 0.15, 14)
    cyl("Hole", o, d, 2.1, T, T + 0.3, 12)


def am5(o, d):
    frame("Plastic", o, d, (48, 48), (40.6, 40.6), T, CPU_SEAT + 2.1)
    box("Gold", o - 20.3, o + 20.3, d - 20.3, d + 20.3, T, CPU_SEAT - 0.1)
    box("Plastic", o - 6, o + 6, d - 6, d + 6, T, CPU_SEAT - 0.05)
    z = CPU_SEAT + 2.15
    cover("SocketPlate", o, d, (54, 57), (34.4, 34.4), z, z + 1.3)
    box("SocketPlate", o - 9, o + 9, d + 28, d + 31, z, z + 1.3)
    moving("SocketPlate", o, d - 28.5, z + 0.65, "out", -110, "Metal")
    for s in (-1, 1):
        box("Metal", o + s * 25.6 - 1.1, o + s * 25.6 + 1.1, d - 29, d + 29, T, z - 0.1)
        box("Metal", o - 24, o + 24, d + s * 31.9 - 2.9, d + s * 31.9 + 2.9, T, z - 0.1)
        for t in (-1, 1):
            cyl("Metal", o + t * 20, d + s * 31.9, 2.8, T, z + 1.2, 14, chamfer=0.5)
        _bracket(o, d + s * 43.5, 66)
    _lever(o + 29.6, d + 36.2, d - 29, z - 1, 125, shaft=40)
    SNAPS["Snap_CPU"] = (o, d, CPU_SEAT, 0)


def am4(o, d):
    """ซ็อกเก็ตแบบขาเสียบ ซีพียูวางบนผิวซ็อกเก็ต"""
    plate("Chip", rect(o - 25, o + 25, d - 22, d + 25, 2), T, CPU_SEAT - 0.1, 0.5)
    box("Hole", o - 19.6, o + 19.6, d - 19.6, d + 19.6, T, CPU_SEAT - 0.05)
    for k in range(13):  # แถวรูขาเสียบ
        c = -18 + k * 3
        box("Choke", o - 19, o + 19, d + c - 0.5, d + c + 0.5, T, CPU_SEAT - 0.02)
    box("Hole", o - 5, o + 5, d - 5, d + 5, T, CPU_SEAT - 0.01)
    _lever(o + 27.5, d - 20, d + 30, T + 2, -90)
    for s in (-1, 1):
        _bracket(o, d + s * 42, 64)
    SNAPS["Snap_CPU"] = (o, d, CPU_SEAT, 0)


# ===== สล็อต =====
def ram(outs, d, kind, pair=None):
    """สล็อตแรม เรียงจากฝั่งซีพียู
    บอร์ด 4 สล็อต: RamSlot1-2 คือช่องที่ 2 กับ 4 ตามที่คู่มือบอร์ดแนะนำให้ใส่แรม 2 แท่ง (คนละ channel)"""
    order = [3, 1, 4, 2] if len(outs) == 4 else [1, 2]
    for o, index in zip(outs, order):
        name = f"RamSlot{index}"
        g.material_of[name] = "Slot" if pair is None or index > 2 else pair
        box(name, o - 3.4, o - 0.95, d - 68, d + 68, T, RAM_MOUTH)
        box(name, o + 0.95, o + 3.4, d - 68, d + 68, T, RAM_MOUTH)
        box(name, o - 0.95, o + 0.95, d - 68, d + 68, T, RAM_MOUTH - 4.65)
        box(name, o - 0.95, o + 0.95, d - NOTCH[kind] - 0.6, d - NOTCH[kind] + 0.6, T, RAM_MOUTH - 1.2)
        for s in (-1, 1):
            e0, e1 = sorted((d + s * 68, d + s * 71.5))
            box(name, o - 3.4, o + 3.4, e0, e1, T, RAM_MOUTH + 2)
            e0, e1 = sorted((d + s * 67.8, d + s * 72.6))
            latch = f"RamLatch{index}{'A' if s < 0 else 'B'}"
            box(latch, o - 2.2, o + 2.2, e0, e1, RAM_MOUTH + 2, RAM_MOUTH + 9, 0.8)
            moving(latch, o, d + s * 72.6, RAM_MOUTH + 2, "out", s * 30, "Latch")  # ง้างออกจากสล็อต
        SNAPS[f"Snap_RAM{index}"] = (o, d, RAM_MOUTH, 0)


def pcie(slot, kind="x16", steel=False, snap=False):
    d, x0 = row(slot), PCIE_X
    x1 = x0 + (89 if kind == "x16" else 25)
    for s in (-1, 1):
        d0, d1 = sorted((d + s * 1.15, d + s * 3.6))
        box("Slot", x0, x1, d0, d1, T, PCIE_MOUTH)
    box("Slot", x0, x1, d - 1.15, d + 1.15, T, PCIE_MOUTH - 8.3)
    box("Slot", BRACKET + 26.8, BRACKET + 28.2, d - 1.15, d + 1.15, T, PCIE_MOUTH - 0.5)
    for e0, e1 in ((x0 - 1.6, x0), (x1, x1 + 1.6)):
        box("Slot", e0, e1, d - 3.6, d + 3.6, T, PCIE_MOUTH)
    if steel:  # เกราะเหล็กครอบสล็อตการ์ดจอ
        for s in (-1, 1):
            d0, d1 = sorted((d + s * 3.6, d + s * 4.5))
            box("Metal", x0 - 2.5, x1 + 2.5, d0, d1, T, PCIE_MOUTH + 0.2)
            for k in range(6):
                d0, d1 = sorted((d + s * 2.6, d + s * 4.5))
                box("Metal", x0 + 3 + k * 15, x0 + 9 + k * 15, d0, d1, PCIE_MOUTH, PCIE_MOUTH + 0.2)
    if kind == "x16":
        box("Plastic", x1 + 1.6, x1 + 4.8, d - 3, d + 3, T, PCIE_MOUTH - 4)
        box("Plastic", x1 + 4.8, x1 + 9, d - 3, d + 3, T, PCIE_MOUTH - 6.2)
        name = "PcieLatch" if snap else "Latch"
        box(name, x1 + 5, x1 + 9, d - 4.5, d + 4.5, PCIE_MOUTH - 6, PCIE_MOUTH - 0.6, 0.8)
    if snap:
        moving("PcieLatch", x1 + 9, d, PCIE_MOUTH - 6, "down", 25, "Latch")
        SNAPS["Snap_GPU"] = (BRACKET, d, PCIE_MOUTH, 0)


def m2(o, d, snap=False, length=80):
    """ช่อง M.2 หัวเสียบอยู่ฝั่งหน้า (out = ขอบที่ SSD เสียบ) ตัว SSD ยื่นไปทางขอบหลัง"""
    box("Plastic", o - 5.4, o + 2.4, d - 11, d + 11, T, T + 4.6)
    box("Gold", o - 5.6, o - 5.4, d - 9, d + 9, T + 1.6, T + 2.6)
    for at in (length + 3, 60, 42):
        tall = at > length
        cyl("Metal", o - at, d, 2.8, T, T + (4.4 if tall else 0.5), 14)
    cyl("Hole", o - length - 3, d, 1.2, T + 4.3, T + 4.5, 6)
    if snap:
        SNAPS["Snap_M2"] = (o, d, T + 1.4, 180)


# ===== หัวต่อไฟและสาย =====
def _grid(o0, d0, no, nd, pitch, z, group="Hole", margin=0.6, h=0.12):
    for i in range(no):
        for j in range(nd):
            box(group, o0 + i * pitch + margin, o0 + (i + 1) * pitch - margin, d0 + j * pitch + margin, d0 + (j + 1) * pitch - margin, z - 0.05, z + h)


def atx24(o, d):
    """หัวไฟหลัก 24 พิน กลางหัวอยู่ที่ (o, d)"""
    box("Plastic", o - 4.8, o + 4.8, d - 26, d + 26, T, T + 12.6)
    _grid(o - 4.2, d - 25.2, 2, 12, 4.2, T + 12.6)
    box("Plastic", o + 4.8, o + 6.6, d - 4, d + 4, T, T + 9)


def eps8(o, d):
    """หัวไฟซีพียู 8 พิน"""
    box("Plastic", o - 9, o + 9, d - 4.8, d + 4.8, T, T + 12.6)
    _grid(o - 8.4, d - 4.2, 4, 2, 4.2, T + 12.6)


def sata_edge(depth, d0, pairs):
    """SATA แบบนอน ซ้อน 2 ช่อง หันออกขอบหน้า"""
    for k in range(pairs):
        d = d0 + k * 19
        box("Plastic", depth - 13, depth + 0.4, d, d + 17.5, T, T + 10.8)
        for z in (T + 1.4, T + 6.6):
            box("Hole", depth + 0.3, depth + 0.6, d + 2, d + 15.5, z, z + 2.8)


def sata_up(o, d, count, along="out"):
    """SATA แบบตั้ง เรียงตามแนว out หรือ down"""
    for k in range(count):
        a, b = (o + k * 18.5, d) if along == "out" else (o, d + k * 18.5)
        w, h = (16.5, 6.5) if along == "out" else (6.5, 16.5)
        box("Plastic", a, a + w, b, b + h, T, T + 8.6)
        box("Hole", a + 1.6, a + w - 1.6, b + 1.6, b + h - 1.6, T + 8.5, T + 8.75)


def header(o, d, n, rows=2, shroud=False):
    """แถวขาเสียบสายหน้าเคส"""
    w, h = n * 2.54, rows * 2.54
    if shroud:
        box("Plastic", o - 2.5, o + w + 2.5, d - 1.8, d + h + 1.8, T, T + 8.5)
        box("Hole", o - 1, o + w + 1, d - 0.6, d + h + 0.6, T + 8.4, T + 8.65)
        return
    box("Plastic", o, o + w, d, d + h, T, T + 2.5)
    for i in range(n):
        for j in range(rows):
            x, y = o + 1.27 + i * 2.54, d + 1.27 + j * 2.54
            box("Gold", x - 0.35, x + 0.35, y - 0.35, y + 0.35, T + 2.5, T + 8)


# ===== ชิ้นส่วนบนบอร์ด =====
def vrm(o, d, count, along="down", pitch=11, caps=True, flip=1):
    """แถวขดลวดภาคจ่ายไฟ + ตัวเก็บประจุข้างๆ"""
    for k in range(count):
        a, b = (o, d + k * pitch) if along == "down" else (o + k * pitch, d)
        box("Choke", a - 4, a + 4, b - 4, b + 4, T, T + 5.5, 0.6)
        if caps:
            co, cd = (a + flip * 8.5, b) if along == "down" else (a, b + flip * 8.5)
            cap(co, cd)


def cap(o, d, r=2.9, h=7.5, group="Metal"):
    cyl("Plastic", o, d, r, T, T + 1.2, 12)
    cyl(group, o, d, r - 0.2, T + 1.2, T + h, 12, chamfer=0.4)


def chip(o, d, w, h=None, z=1.2):
    h = w if h is None else h
    box("Chip", o - w / 2, o + w / 2, d - h / 2, d + h / 2, T, T + z)
    cyl("Line", o - w / 2 + 1.4, d - h / 2 + 1.4, 0.5, T + z, T + z + 0.1, 8)


def battery(o, d):
    cyl("Plastic", o, d, 11, T, T + 2.2, 28)
    cyl("Metal", o, d, 10, T + 2.2, T + 4.6, 28, chamfer=0.5)


def audio(o, d, count=5):
    """ตัวเก็บประจุเสียงสีทอง"""
    for k in range(count):
        cap(o + (k % 2) * 7.5, d + k * 5.2, 2.6, 6.5, "Gold")


def smd(seed, count, depth, height, *keep_out):
    """ชิ้นส่วนเล็กๆ กระจายบนที่ว่าง (seed คงที่ ผลเหมือนเดิมทุกครั้ง)  keep_out = (o0, o1, d0, d1)"""
    import random
    rnd = random.Random(seed)
    taken = list(keep_out)
    for name, obs in groups.items():  # กันทับชิ้นที่วางไปแล้ว
        for ob in obs:
            xs = [v.co.x for v in ob.data.vertices]
            ys = [-v.co.y for v in ob.data.vertices]
            zs = [v.co.z for v in ob.data.vertices]
            if (name == "Text" or max(zs) > T + 0.4) and (max(xs) - min(xs)) * (max(ys) - min(ys)) < 24000:
                taken.append((min(xs), max(xs), min(ys), max(ys)))
    for _ in range(count):
        w, h = rnd.choice(((3, 1.6), (1.6, 3), (2.2, 2.2), (4.4, 3.2), (1.6, 1.0)))
        o, d = rnd.uniform(3, depth - 6), rnd.uniform(3, height - 6)
        if any(o < b + 0.8 and o + w > a - 0.8 and d < e + 0.8 and d + h > c - 0.8 for a, b, c, e in taken):
            continue
        taken.append((o, o + w, d, d + h))
        box(rnd.choice(("Chip", "Chip", "Line", "Choke")), o, o + w, d, d + h, T, T + 0.9)


# ===== ระบายความร้อน =====
def fins(group, o0, o1, d0, d1, z1, count, along="down", base=3.0, z0=T + 5.6):
    """ฮีตซิงก์ครีบ: ฐาน + ครีบตั้ง (along = แนวความยาวของครีบ)"""
    box(group, o0, o1, d0, d1, z0, z0 + base)
    span = (o1 - o0) if along == "down" else (d1 - d0)
    step = span / count
    for k in range(count):
        a = k * step + step * 0.18
        b = a + step * 0.64
        if along == "down":
            box(group, o0 + a, o0 + b, d0, d1, z0 + base, z1)
        else:
            box(group, o0, o1, d0 + a, d0 + b, z0 + base, z1)


def armor(group, points, z1, z0=T + 5.0, chamfer=1.2):
    return plate(group, points, z0, z1, chamfer)


# ===== พอร์ตด้านหลัง =====
def _disc(group, d, z, r, o0, o1, seg=16):
    m = Matrix.Translation((0, -d, z)) @ Matrix.Rotation(math.radians(90), 4, "Y")
    g.cyl(group, 0, 0, r, o0, o1, seg, matrix=m)


def _usb(d, z, tongue):
    box("Hole", -1.7, -1.4, d - 6.2, d + 6.2, z - 2.5, z + 2.5)
    box(tongue, -1.9, -1.6, d - 5.4, d + 5.4, z - 0.2, z + 1.6)


def io(start, items, gap=1.6):
    """พอร์ตเรียงจากบนลงล่าง items = ชื่อชนิด"""
    d = start
    for kind in items:
        w = {"vga": 31, "hdmi": 15.4, "dp": 16.4, "video": 16.4, "lan": 16.6, "lan2": 16.6, "lan3": 16.6, "audio": 13.5, "audio6": 25, "wifi": 12, "ps2": 14.4, "button": 8}.get(kind, 14.8)
        c = d + w / 2
        top = {"vga": 12.5, "hdmi": 6.4, "dp": 6.4, "video": 17, "lan": 30, "lan2": 30, "lan3": 30, "audio": 33, "audio6": 33, "wifi": 22, "ps2": 14.5, "button": 8}.get(kind, 16)
        if kind not in ("audio", "audio6", "button"):
            box("Metal", -1.5, 21 if kind.startswith("lan") else 13.5, d, d + w, T, T + top)
        if kind in ("usb2", "usb3", "usb32"):
            for z in (4.2, 12):
                _usb(c, T + z, {"usb2": "Plastic", "usb3": "PortBlue", "usb32": "PortRed"}[kind])
        elif kind == "ps2usb":
            _usb(c, T + 4.2, "Plastic")
            _usb(c, T + 12, "Plastic")
        elif kind.startswith("lan"):
            tongue = {"lan": "PortBlue", "lan2": "Plastic", "lan3": "PortRed"}[kind]
            _usb(c, T + 4.2, tongue)
            _usb(c, T + 10.8, tongue)
            box("Hole", -1.7, -1.4, c - 6, c + 6, T + 16.5, T + 27.5)
            box("Gold", -1.8, -1.6, c - 4, c + 4, T + 24.5, T + 26)
        elif kind == "ps2":
            _disc("Hole", c, T + 7.2, 5.2, -1.75, -1.4)
            _disc("JackPink", c, T + 7.2, 1.6, -1.9, -1.5)
        elif kind == "vga":
            box("PortBlue", -2.6, -1.4, c - 8.5, c + 8.5, T + 2, T + 10.2)
            for s in (-1, 1):
                _disc("Metal", c + s * 12.4, T + 6.2, 2.2, -3.4, -1.4, 6)
        elif kind in ("hdmi", "dp", "video"):
            for z in ((4.2, 12.6) if kind == "video" else (3.2,)):
                box("Hole", -1.75, -1.4, c - 6.6, c + 6.6, T + z - 2, T + z + 2)
        elif kind == "typec":
            box("Hole", -1.7, -1.4, c - 4.2, c + 4.2, T + 2.4, T + 5)
            _usb(c, T + 12, "PortRed")
        elif kind == "wifi":
            for z in (5.5, 16.5):
                _disc("Gold", c, T + z, 3.1, -7.5, -1.4, 12)
                _disc("Metal", c, T + z, 1.1, -7.7, -7.4, 8)
        elif kind == "button":
            box("Plastic", -0.8, 9, d, d + w, T, T + top)
            _disc("Metal", c, T + 4, 2.2, -1.6, -0.6, 12)
        else:
            box("Plastic", -1.0, 13, d, d + w, T, T + top)
            for col in range(2 if kind == "audio6" else 1):
                cc = d + 6.75 + col * 11.5
                names = ("JackPink", "JackGreen", "PortBlue") if col == 0 else ("Metal", "Metal", "PortRed")
                for z, name in zip((5.5, 16.5, 27.5), names):
                    _disc(name, cc, T + z, 4.2, -2.4, -0.8)
                    _disc("Hole", cc, T + z, 2.0, -2.6, -2.3, 12)
        d += w + gap
    return d


# ===== ส่งออกและเรนเดอร์ =====
def finish(root_name, file_name, build_file):
    out_dir = os.path.dirname(os.path.abspath(build_file))
    k = 1 / g.MM_PER_STUD
    snaps = {name: {"pos": [round(-d * k, 5), round(z * k, 5), round(o * k, 5)], "rotY": rot} for name, (o, d, z, rot) in sorted(SNAPS.items())}
    move = {name: {"pos": [round(-d * k, 5), round(z * k, 5), round(o * k, 5)], "axis": [0, 0, 1] if axis == "out" else [1, 0, 0], "open": deg}
            for name, (o, d, z, axis, deg) in sorted(MOVING.items())}
    colors = {name: COLORS[g.material_of.get(name, name)] for name in sorted(groups) if name != "_"}
    with open(os.path.join(out_dir, "studio.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write("{" + ",".join(f'\n"{key}": {{\n' + ",\n".join(f'  "{n}": {json.dumps(v)}' for n, v in part.items()) + "\n}" for key, part in (("snaps", snaps), ("moving", move), ("colors", colors))) + "\n}\n")
    g._render = _render
    g.finish(root_name, file_name, out_dir)


def _render(file_name, out_dir, length_mm):
    p = [ob.matrix_world @ v.co for ob in scene.objects if ob.type == "MESH" for v in ob.data.vertices]
    lo = [min(q[i] for q in p) for i in range(3)]
    hi = [max(q[i] for q in p) for i in range(3)]
    print(f"GAME lo [{lo[0]:.4f},{lo[2]:.4f},{-hi[1]:.4f}] hi [{hi[0]:.4f},{hi[2]:.4f},{-lo[1]:.4f}]")
    mid = Vector(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, 0.08))
    size = max(hi[0] - lo[0], hi[1] - lo[1])
    _studio(mid, size)
    # (ทิศกล้อง, ทิศบนของภาพ) top = มองตรงจากด้านบนเหมือนในเกม (ขอบบนของบอร์ดอยู่บนภาพ)
    views = {"top": (0.0, 0.0, 1.0), "front": (-0.75, -0.75, 0.85), "back": (0.45, 1.0, 0.55)}
    only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(views)
    cam = scene.camera
    for name, v in views.items():
        offset = Vector(v).normalized() * size * (2.75 if name == "top" else 3.5)
        cam.location = mid + offset
        if name == "top":
            cam.rotation_euler = (0, 0, math.radians(-90))
        else:
            cam.rotation_euler = (-offset).to_track_quat("-Z", "Y").to_euler()
        if name in only:
            scene.render.filepath = os.path.join(out_dir, f"render_{name}.png")
            bpy.ops.render.render(write_still=True)
    if "open" in only or "--" not in sys.argv:  # ท่าปลดล็อกทุกจุด
        set_open(1)
        o, d, z, _ = SNAPS["Snap_CPU"]
        spot = g.TO_GAME @ Vector((o + 14, -d - 12, z))
        offset = Vector((-0.5, -0.62, 0.95)).normalized() * 6.2
        cam.location = spot + offset
        cam.rotation_euler = (-offset).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(out_dir, "render_open.png")
        bpy.ops.render.render(write_still=True)
        set_open(0)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out_dir, file_name + ".blend"))
    print("DONE")


def set_open(amount):
    """หมุนชิ้นที่ขยับได้ 0 = ปิดล็อก 1 = เปิดสุด"""
    for name, (_, _, _, axis, deg) in MOVING.items():
        a = math.radians(deg * amount)
        bpy.data.objects[name].rotation_euler = (0, -a, 0) if axis == "out" else (a, 0, 0)


def _studio(mid, size):
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.65, 0.75, 1)
    for loc, energy, color in (((-1.3, -1.6, 2.2), 260, (1, 1, 1)), ((1.8, 0.6, 1.8), 130, (1, 0.95, 0.88)), ((0.4, 2.2, 1.4), 150, (0.85, 0.9, 1))):
        data = bpy.data.lights.new("Area", "AREA")
        data.energy, data.size, data.color = energy * (size / 2.7) ** 2, 2.0 * size / 2.7, color
        ob = bpy.data.objects.new("Area", data)
        ob.location = mid + Vector(loc) * size * 0.8
        ob.rotation_euler = (mid - ob.location).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(ob)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -0.01))
    bpy.context.object.name = "Floor"
    bpy.context.object.data.materials.append(material("Floor", (92, 100, 114), 0, 0.7))
    data = bpy.data.cameras.new("Camera")
    data.lens, data.clip_start = 85, 0.01
    cam = bpy.data.objects.new("Camera", data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 40
    scene.cycles.use_denoising = True
    scene.render.resolution_x = scene.render.resolution_y = 900
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
