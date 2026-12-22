"""
storage_common.py — เครื่องมือปั้นที่เก็บข้อมูล HDD 3.5" / SATA SSD 2.5" / NVMe M.2 2280 (ใช้กับ Blender เท่านั้น)
ต่อยอดจาก ../PSU/psu_common.py (Face, material, กล้อง) ซึ่งต่อจาก ../GPU/gpu_common.py

พิกัดตอนปั้น (มม.) ตรงกับแกนของ model ในเกมเลย (เหมือนแบบรวม HDD / SATA_SSD / NVMe เดิมใน Studio):
  HDD / SATA SSD: X = กว้าง (กลาง 0)  Y = หนา (0 = ก้นไดรฟ์ ถึงฝาบน)  Z = ยาว (กลาง 0, หัวเสียบ SATA อยู่ฝั่ง -Z)
    จุดหมุน = กลางก้นไดรฟ์ / ช่องในเคสแบบนอน (H5 Flow, AIR 903): ป้ายหันหาฝากระจก หัวเสียบหันไปหลังเครื่อง
    ช่องแบบตั้ง (4000D, LANCOOL 216, North): ป้ายหันขึ้นหลังคา หัวเสียบหันเข้าหลังถาดเมนบอร์ด (ฝั่งเดินสาย)
  NVMe: X = กว้าง 22 (กลาง 0)  Y = หนา (0 = ใต้แผ่นวงจร)  Z = ยาว 0 (ขอบขาทอง = จุดหมุน) ถึง 80 (รอยเว้าน็อต)
    Snap_M2 ของบอร์ดหมุน 180 องศา ตัวการ์ดยื่นไปทางพอร์ตหลัง
ตัวหนังสือบนป้ายอ่านได้ตอนเคสนอนในหน้า Assemble (หลังเคสอยู่ซ้ายจอ หลังคาอยู่บนจอ):
  HDD / SATA อ่านตาม +Z หัวตัวอักษรชี้ +X / NVMe อ่านตาม -Z หัวตัวอักษรชี้ -X (ป้าย "NVMe" เดิมกลับหัวเพราะไม่ได้คิดตรงนี้)
ไม่มียี่ห้อหรือโลโก้ ป้ายบอกความจุ + ชนิด / ตำแหน่งชิป รูน็อต และหัวเสียบ เป็นค่าประมาณจากภาพและมาตรฐาน SFF
"""
import json
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "PSU"))
import psu_common as p
from psu_common import Face, Matrix, Vector, bpy, g, material

RGB = p.RGB


def top(y, z=0.0, flip=False):
    """ผิวบน (+Y) a = ทิศอ่าน b = หัวตัวอักษร / flip = แบบ NVMe"""
    return Face((0, 0, -1), (-1, 0, 0), (0, 1, 0), (0, y, z)) if flip else Face((0, 0, 1), (1, 0, 0), (0, 1, 0), (0, y, z))


def bottom(z=0.0):
    return Face((0, 0, 1), (-1, 0, 0), (0, -1, 0), (0, 0, z))


def end(z):
    """ผิวฝั่ง -Z (หัวเสียบ) มองจากนอกไดรฟ์ b = ขึ้น (+Y)"""
    return Face((-1, 0, 0), (0, 1, 0), (0, 0, -1), (0, 0, z))


def side(x, sign):
    """ผิวด้านข้าง sign = +1 (ฝั่ง +X) / -1 a = ไปทาง +Z"""
    return Face((0, 0, -1), (0, 1, 0), (1, 0, 0), (x, 0, 0)) if sign > 0 else Face((0, 0, 1), (0, 1, 0), (-1, 0, 0), (x, 0, 0))


def screw_holes(faces_at, r=1.6):
    """faces_at = [(Face, a, b), ...] รูเกลียวสีเข้มจมลงเล็กน้อย"""
    for f, a, b in faces_at:
        f.cyl("Hole", a, b, r, -0.4, 0.04, 16)


def sata_port(face_z, a0, b0, b1, data=True, power=True, gap=1.8):
    """หัวเสียบ SATA บนผิว -Z: ไฟ 15 ขา (กว้าง 21.3) + ข้อมูล 7 ขา (กว้าง 8.6) จาก a0 ไปทาง +a
    ทำเป็นกรอบพลาสติกจมในผิว + ลิ้นขาทอง (เต้ารับตัวเมียของไดรฟ์)"""
    f = end(face_z)
    a = a0
    for on, w in ((power, 21.3), (data, 8.6)):
        if on:
            f.box("Plastic", a, a + w, b0, b1, -0.02, 0.25, 0.3)
            f.box("Hole", a + 0.8, a + w - 0.8, b0 + 0.8, b1 - 0.8, 0.2, 0.3)
            f.box("Plastic", a + 1.6, a + w - 1.6, (b0 + b1) / 2 - 0.7, (b0 + b1) / 2 + 0.7, -1.5, 0.34)
            for k in range(int((w - 3.2) / 1.27)):
                pa = a + 2.2 + k * 1.27
                f.box("Gold", pa - 0.3, pa + 0.3, (b0 + b1) / 2 + 0.7, (b0 + b1) / 2 + 0.9, -1.4, 0.36)
            a += w + gap


def label_text(f, lines, color="Text"):
    """lines = [(ข้อความ, ขนาด, a, b), ...] บน Face ที่ h = 0 คือผิวป้าย"""
    for body, size, a, b in lines:
        f.text(body, size, a, b, 0.0, 0.18, color)


# ===== HDD 3.5" =====
def hdd(w, h, l, label_rgb, accent_rgb, lines):
    """ตัวถังอะลูมิเนียม (Base) + ฝาบน (Cover) น็อตยึดฝา ป้ายสติกเกอร์ / ก้น: แผ่นวงจรจมในร่อง / หัวเสียบ SATA ฝั่ง -Z"""
    material("Base", (128, 132, 138), 0.7, 0.45)
    material("Cover", (186, 190, 196), 0.8, 0.3)
    material("Label", label_rgb, 0.0, 0.5)
    material("Accent", accent_rgb, 0.0, 0.45)
    material("Text", (238, 240, 244), 0.0, 0.45)
    material("Board", (28, 70, 46), 0.0, 0.5)
    material("Chip", (30, 31, 34), 0.0, 0.5)
    material("Plastic", (18, 18, 20), 0.0, 0.6)
    material("Hole", (8, 8, 9), 0.0, 0.8)
    material("Gold", (214, 172, 62), 0.9, 0.3)
    material("Screw", (70, 72, 78), 0.8, 0.35)
    lid = 0.9
    base = g.box("Base", -w / 2, w / 2, 0, h - lid, -l / 2, l / 2, 1.2)
    # ร่องก้นรับแผ่นวงจร (ฝั่งหัวเสียบ) + แผ่นวงจรจมลงในร่อง
    pcb = (-w / 2 + 6, w / 2 - 6, -l / 2 + 2.5, -l / 2 + 96)
    cutter = g.box("_", pcb[0] - 0.6, pcb[1] + 0.6, -1, 1.6, pcb[2] - 0.6, pcb[3] + 0.6)
    g.cut(base, cutter)
    g.box("Board", pcb[0], pcb[1], 0.4, 1.6, pcb[2], pcb[3])
    b = bottom()
    for ca, cb, sa, sb in ((-20, -l / 2 + 40, 15, 15), (14, -l / 2 + 30, 10, 12), (20, -l / 2 + 66, 8, 8), (-24, -l / 2 + 74, 6, 9)):
        b.box("Chip", cb - sb / 2, cb + sb / 2, -ca - sa / 2, -ca + sa / 2, -0.4, -0.1)  # h ลบ = จมในร่องก้น ชิปติดใต้แผ่นวงจร
    for k in range(10):
        b.box("Gold", -l / 2 + 84, -l / 2 + 86.5, -30 + k * 6.5, -29 + k * 6.5, -0.4, -0.3)
    # ฝาบน + ร่องรอบฝา + น็อตยึดฝา
    g.box("Cover", -w / 2 + 2.2, w / 2 - 2.2, h - lid - 0.05, h, -l / 2 + 2.2, l / 2 - 2.2, 0.8)
    t = top(h)
    for sa, sb in ((-l / 2 + 7, -w / 2 + 7), (-l / 2 + 7, w / 2 - 7), (l / 2 - 7, -w / 2 + 7), (l / 2 - 7, w / 2 - 7), (-l / 2 + 34, w / 2 - 7), (l / 2 - 52, -w / 2 + 7)):
        t.cyl("Screw", sa, sb, 2.6, -0.05, 0.45, 16, chamfer=0.25)
        t.box("Hole", sa - 1.1, sa + 1.1, sb - 0.35, sb + 0.35, 0.4, 0.5)
    # ป้าย (เว้นฝั่งหัวเสียบให้เห็นฝาโลหะ) + แถบสี
    la0, la1, lb0, lb1 = -l / 2 + 16, l / 2 - 14, -w / 2 + 12, w / 2 - 12
    t.box("Label", la0, la1, lb0, lb1, -0.05, 0.12, 2.0)
    t.box("Accent", la0, la1, lb1 - 9, lb1 - 5, 0.1, 0.16)
    label_text(Face((0, 0, 1), (1, 0, 0), (0, 1, 0), (0, h + 0.12, 0)), lines)
    # รูน็อตด้านข้าง 3 รู (SFF-8301 นับจากปลายที่ไม่มีหัวเสียบ 28.5 / +41.28 / +101.6) สูง 6.35 + ก้น 4 รู
    holes = []
    for s in (1, -1):
        f = side(s * w / 2, s)
        for dz in (28.5, 28.5 + 41.28, 28.5 + 101.6):
            holes.append((f, -s * (l / 2 - dz), 6.35))
    for dz in (41.28, 41.28 + 44.45):
        for s in (1, -1):
            holes.append((b, l / 2 - dz, s * 47.6))
    screw_holes(holes, 1.7)
    sata_port(-l / 2, -w / 2 + 14, 1.2, 7.2)
    end(-l / 2).box("Plastic", 18, 26, 1.2, 4.2, -0.02, 0.2)  # จัมเปอร์
    g.groups.pop("_", None)


# ===== SATA SSD 2.5" =====
def sata_ssd(w, h, l, shell_rgb, top_rgb, label_rgb, accent_rgb, text_rgb, lines, metal=False):
    """กล่องสองฝา (Shell ล่าง / Top บน มีร่องรอยต่อ) ป้ายบนฝาบน / หัวเสียบ SATA รวมไฟ + ข้อมูลฝั่ง -Z"""
    material("Shell", shell_rgb, 0.7 if metal else 0.0, 0.4 if metal else 0.65)
    material("Top", top_rgb, 0.7 if metal else 0.0, 0.4 if metal else 0.6)
    material("Label", label_rgb, 0.0, 0.5)
    material("Accent", accent_rgb, 0.0, 0.45)
    material("Text", text_rgb, 0.0, 0.45)
    material("Plastic", (18, 18, 20), 0.0, 0.6)
    material("Hole", (8, 8, 9), 0.0, 0.8)
    material("Gold", (214, 172, 62), 0.9, 0.3)
    seam = h * 0.45
    g.box("Shell", -w / 2, w / 2, 0, seam - 0.15, -l / 2, l / 2, 0.8)
    g.box("Hole", -w / 2 + 0.3, w / 2 - 0.3, seam - 0.2, seam + 0.2, -l / 2 + 0.3, l / 2 - 0.3)
    g.box("Top", -w / 2, w / 2, seam + 0.15, h - 0.05, -l / 2, l / 2, 0.8)
    t = top(h - 0.05)
    t.box("Label", -l / 2 + 6, l / 2 - 6, -w / 2 + 5, w / 2 - 5, -0.02, 0.1, 1.5)
    t.box("Accent", -l / 2 + 6, l / 2 - 6, -w / 2 + 5, -w / 2 + 10, 0.08, 0.14)
    label_text(Face((0, 0, 1), (1, 0, 0), (0, 1, 0), (0, h + 0.05, 0)), lines)
    holes = []
    for s in (1, -1):
        f = side(s * w / 2, s)
        for dz in (14.0, 90.6):
            holes.append((f, -s * (l / 2 - dz), 3.0))
    b = bottom()
    for dz in (14.0, 90.6):
        for s in (1, -1):
            holes.append((b, l / 2 - dz, s * 30.9))
    screw_holes(holes, 1.4)
    b.box("Label", -l / 2 + 20, l / 2 - 20, -w / 2 + 12, w / 2 - 12, -0.02, 0.08, 1.0)
    sata_port(-l / 2, -w / 2 + 8, 1.0, 5.6, gap=1.6)


# ===== NVMe M.2 2280 =====
def m2(pcb_rgb, label_rgb, accent_rgb, lines, chips, label_span=(7.0, 73.0), label_h=1.25, accent="strip"):
    """แผ่นวงจรหนา 0.8 ขาทองฝั่ง Z = 0 (รอยบาก M key) รอยเว้าน็อตที่ Z = 80
    chips = [(ชื่อวัสดุ, x กลาง, z กลาง, กว้าง, ยาว, สูง)] / ป้ายสติกเกอร์ทับชิปตั้งแต่ label_span (z)"""
    w, l, t = 22.0, 80.0, 0.8
    material("PCB", pcb_rgb, 0.0, 0.5)
    material("Label", label_rgb, 0.3 if sum(label_rgb) > 200 else 0.0, 0.45)
    material("Accent", accent_rgb, 0.5, 0.35)
    material("Text", (238, 240, 244), 0.0, 0.45)
    material("Chip", (34, 35, 39), 0.0, 0.5)
    material("Gold", (214, 172, 62), 0.9, 0.3)
    material("Cap", (150, 120, 80), 0.2, 0.5)
    # รูปแผ่น: สี่เหลี่ยม + รอยบาก M key (กว้าง 1.2 ห่างขอบ +X 5.6) + เว้าครึ่งวงกลม r 1.75 ที่ปลาย
    key_x, key_w, key_d = w / 2 - 5.6, 1.2, 4.2
    notch = [(1.75 * math.cos(math.pi - math.pi * i / 10), l - 1.75 * math.sin(math.pi * i / 10)) for i in range(11)]
    pts = [(-w / 2, 0), (key_x - key_w / 2, 0), (key_x - key_w / 2, key_d), (key_x + key_w / 2, key_d), (key_x + key_w / 2, 0), (w / 2, 0), (w / 2, l)]
    pts += [(x, z) for x, z in reversed(notch)] + [(-w / 2, l)]
    bm = g.bm_prism(pts, 0, t)
    bm.transform(Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1))))  # (x, z, y) -> (x, y, z)
    bmesh_fix = __import__("bmesh")
    bmesh_fix.ops.reverse_faces(bm, faces=bm.faces)
    g.add(bm, "PCB")
    # ขาทองบนและล่าง แยกสองข้างรอยบาก
    for y0, y1 in ((t, t + 0.03), (-0.03, 0)):
        for k in range(int((w - 1.2) / 0.5)):
            x = -w / 2 + 0.9 + k * 0.5
            if abs(x - key_x) < key_w / 2 + 0.35:
                continue
            g.box("Gold", x - 0.16, x + 0.16, y0, y1, 0.5, 3.8)
    for name, cx, cz, sx, sz, sh in chips:
        g.box(name, cx - sx / 2, cx + sx / 2, t, t + sh, cz - sz / 2, cz + sz / 2, 0.15)
    # ตัวเก็บประจุเล็กๆ นอกป้าย
    for cx, cz in ((-7, 5.2), (-4.5, 5.2), (4, 5.4), (-6, 75.5), (2, 76.0), (6.5, 75.5)):
        g.box("Cap", cx - 0.6, cx + 0.6, t, t + 0.5, cz - 0.3, cz + 0.3)
    z0, z1 = label_span
    g.box("Label", -w / 2 + 0.2, w / 2 - 0.2, t, t + label_h + 0.13, z0, z1, 0.3)  # สติกเกอร์คลุมชิปทั้งแถบ ทำเป็นแท่งทึบ
    tf = top(t + label_h + 0.13, (z0 + z1) / 2, flip=True)
    if accent == "strip":
        g.box("Accent", -w / 2 + 0.2, w / 2 - 0.2, t + label_h + 0.12, t + label_h + 0.17, z1 - 9, z1 - 6)
    else:  # แผ่นกระจายความร้อนครึ่งป้ายฝั่งปลายการ์ด
        g.box("Accent", -w / 2 + 0.2, w / 2 - 0.2, t + label_h + 0.12, t + label_h + 0.17, (z0 + z1) / 2 + 8, z1)
    label_text(tf, lines)


def finish(root_name, file_name, out_dir, views):
    g._render = lambda fn, od, length_mm: _render(fn, od, views)
    g.finish(root_name, file_name, out_dir)
    names = {ob.name for ob in bpy.data.objects}
    colors = {n: {"rgb": rgb} for n, rgb in sorted(RGB.items()) if n in names}
    with open(os.path.join(out_dir, "studio.json"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write('{\n"colors": {\n' + ",\n".join(f'  "{n}": {json.dumps(v)}' for n, v in colors.items()) + "\n}\n}\n")


def _render(file_name, out_dir, views):
    """views = {ชื่อ: (offset Roblox หน่วยเท่าของขนาดชิ้น, ทิศขึ้นจอ)}"""
    pts = [ob.matrix_world @ v.co for ob in g.scene.objects if ob.type == "MESH" for v in ob.data.vertices]
    lo = [min(q[i] for q in pts) for i in range(3)]
    hi = [max(q[i] for q in pts) for i in range(3)]
    mm = [(b - a) * g.MM_PER_STUD for a, b in zip(lo, hi)]
    print(f"DRIVE mm (Roblox X/Y/Z): width {mm[0]:.2f} thick {mm[2]:.2f} length {mm[1]:.2f}")
    print(f"GAME lo [{lo[0]:.4f},{lo[2]:.4f},{-hi[1]:.4f}] hi [{hi[0]:.4f},{hi[2]:.4f},{-lo[1]:.4f}]")
    span = max(hi[i] - lo[i] for i in range(3))
    target = Vector([(a + b) / 2 for a, b in zip(lo, hi)])
    world = bpy.data.worlds.new("World")
    g.scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.6, 0.7, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.9
    for rot, energy in (((0.6, 0.2, 0.9), 3.2), ((-1.1, 0.4, -2.2), 1.6), ((2.4, -0.3, 0.4), 1.2)):
        d = bpy.data.lights.new("Sun", "SUN")
        d.energy = energy
        o = bpy.data.objects.new("Sun", d)
        o.rotation_euler = rot
        g.scene.collection.objects.link(o)
    data = bpy.data.cameras.new("Camera")
    data.lens = 50
    data.clip_start = 0.001
    cam = bpy.data.objects.new("Camera", data)
    g.scene.collection.objects.link(cam)
    g.scene.camera = cam
    g.scene.render.engine = "CYCLES"
    g.scene.cycles.samples = 40
    g.scene.cycles.use_denoising = True
    g.scene.render.resolution_x, g.scene.render.resolution_y = 1280, 800
    g.scene.view_settings.view_transform = "AgX"
    g.scene.view_settings.look = "AgX - Medium High Contrast"
    only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(views)
    first = None
    for name, (off, up) in views.items():
        first = first or (off, up)
        if name in only:
            p._look(cam, target, tuple(c * span for c in off), up)
            g.scene.render.filepath = os.path.join(out_dir, f"render_{name}.png")
            bpy.ops.render.render(write_still=True)
    p._look(cam, target, tuple(c * span for c in first[0]), first[1])
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out_dir, file_name + ".blend"))
    print("DONE")


VIEWS_DRIVE = {  # มองจากด้านบนแบบในเกม (หลังเคสซ้าย หลังคาบน) / มุมเฉียง / ฝั่งหัวเสียบ / ก้น
    "top": ((0.0, 1.9, 0.001), (1, 0, 0)),
    "iso": ((0.9, 1.0, -1.3), (0, 1, 0)),
    "end": ((0.35, 0.45, -1.8), (0, 1, 0)),
    "bottom": ((0.4, -1.6, 0.6), (0, -1, 0)),
}
VIEWS_M2 = {  # NVMe ในเกม: ขาทองอยู่ขวาจอ ตัวการ์ดยื่นไปซ้าย (-Z ซ้าย... ดู flip)
    "top": ((0.0, 1.9, 0.001), (-1, 0, 0)),
    "iso": ((0.9, 0.9, 1.2), (0, 1, 0)),
    "edge": ((0.25, 0.5, -1.6), (0, 1, 0)),
}
