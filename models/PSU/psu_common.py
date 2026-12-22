"""
psu_common.py — เครื่องมือปั้นพาวเวอร์ซัพพลาย ATX (ใช้กับ Blender เท่านั้น) ต่อยอดจาก ../GPU/gpu_common.py

พิกัดตอนปั้น (มม.) ตรงกับแกนของ model ในเกมเลย:
  u = สูง (-43 ถึง 43, ด้านพัดลม = -u)  v = กว้าง (0 ถึง 150, ด้านป้ายสเปก = +v)  w = ลึก (0 = หน้าหลังที่มีปลั๊ก ถึง depth = หน้าที่สายออก)
ในเกม (Snap_PSU ของเคส): บนของเคส = +X, ฝากระจก = +Y, หน้าเครื่อง = +Z
  จุดหมุน = กลางความสูงของหน้าหลัง ที่ขอบฝั่ง -v (เหมือนแบบรวม Standard / Modular เดิม)
  พัดลมคว่ำลงพื้นเคส ป้ายสเปกหันหาฝากระจก หน้าหลังชิดผนังหลังเคส สาย / ช่องเสียบโมดูลาร์หันไปหน้าเครื่อง
ขนาด ATX: กว้าง 150 สูง 86 ลึกตามรุ่น (ลิงก์อยู่ใน build.py แต่ละรุ่น)
ไม่มียี่ห้อหรือโลโก้ / สีป้ายข้างตามระดับประสิทธิภาพ (80+ ขาว, Bronze, Gold, Platinum) ให้ผู้เล่นแยกออก
ค่าประมาณจากภาพถ่าย: ลายตะแกรง ตำแหน่งปลั๊ก/สวิตช์ ช่องเสียบโมดูลาร์ ความยาวสายที่โผล่ออกมา
ตรวจแล้ว (2026-12-22): ลึก 160 + สายยาว 40 ใส่ได้ทั้ง 5 เคส ไม่ชนตัวเคส (ช่องว่างหน้า PSU น้อยสุด 203.7 มม. ใน Fractal North)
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

g.MM_PER_STUD = 70.0 / 0.78
# (u, v, w) มม. -> แกนของ Blender ที่ export ด้วย forward -Z up Y แล้วได้ Roblox (X, Y, Z) = (u, v, w)
g.TO_GAME = Matrix.Scale(1 / g.MM_PER_STUD, 4) @ Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))

H, W = 86.0, 150.0
RGB = {}


def material(name, rgb, metallic=0.0, roughness=0.5):
    RGB[name] = list(rgb)
    return g.material(name, rgb, metallic, roughness)


class Face:
    """ระบบพิกัดบนผิวหนึ่งด้าน: a = ขวา, b = บน (ตอนมองตรงเข้าหาผิว) h = ออกนอกผิว (0 = ระนาบผิว)"""

    def __init__(self, a, b, n, origin):
        a, b, n, o = Vector(a), Vector(b), Vector(n), Vector(origin)
        self.m = Matrix(((a.x, b.x, n.x, o.x), (a.y, b.y, n.y, o.y), (a.z, b.z, n.z, o.z), (0, 0, 0, 1)))

    def add(self, bm, group, angle=35):
        bm.transform(self.m)
        return g.add(bm, group, angle)

    def box(self, group, a0, a1, b0, b1, h0, h1, r=0.0):
        bm = g.bm_prism([(a0, b0), (a1, b0), (a1, b1), (a0, b1)], h0, h1)
        if r > 0:
            g.bevel(bm, r, 1, lambda e: all(v.co.z > h1 - 0.01 for v in e.verts))
        return self.add(bm, group)

    def poly(self, group, points, h0, h1):
        return self.add(g.bm_prism(points, h0, h1), group)

    def cyl(self, group, ca, cb, r, h0, h1, seg=24, chamfer=0.0):
        return g.cyl(group, ca, cb, r, h0, h1, seg, chamfer=chamfer, matrix=self.m)

    def ring(self, group, ca, cb, r_in, r_out, h0, h1, seg=64):
        return self.add(ring_bm(ca, cb, r_in, r_out, h0, h1, seg), group, 40)

    def text(self, body, size, ca, cb, h, depth=0.3, group="Text"):
        cu = bpy.data.curves.new("txt", "FONT")
        cu.body, cu.size, cu.extrude, cu.resolution_u = body, size, depth / 2, 4
        cu.align_x = cu.align_y = "CENTER"
        ob = bpy.data.objects.new("txt", cu)
        g.scene.collection.objects.link(ob)
        bpy.context.view_layer.update()
        me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        bpy.data.objects.remove(ob)
        bm = bmesh.new()
        bm.from_mesh(me)
        bm.transform(Matrix.Translation((ca, cb, h + depth / 2)))
        return self.add(bm, group, 30)


def ring_bm(ca, cb, r_in, r_out, h0, h1, seg):
    bm = bmesh.new()
    ang = [2 * math.pi * i / seg for i in range(seg)]
    loops = [[bm.verts.new((ca + r * math.cos(t), cb + r * math.sin(t), h)) for t in ang] for r, h in ((r_out, h0), (r_out, h1), (r_in, h1), (r_in, h0))]
    for k in range(4):
        a, b = loops[k], loops[(k + 1) % 4]
        for i in range(seg):
            j = (i + 1) % seg
            bm.faces.new((a[i], a[j], b[j], b[i]))
    return bm


def faces(depth):
    """ผิวทั้ง 4 ด้านที่ใช้ (มองจากนอกตัว PSU ตอนติดตั้งในเคสที่ตั้งอยู่)"""
    return {
        "bottom": Face((0, 0, 1), (0, 1, 0), (-1, 0, 0), (-H / 2, W / 2, depth / 2)),   # ด้านพัดลม a = ไปหน้าเครื่อง
        "side": Face((0, 0, 1), (1, 0, 0), (0, 1, 0), (0, W, depth / 2)),               # ด้านป้าย a = ไปหน้าเครื่อง b = บน
        "rear": Face((0, 1, 0), (1, 0, 0), (0, 0, -1), (0, W / 2, 0)),                  # หน้าหลัง
        "front": Face((0, -1, 0), (1, 0, 0), (0, 0, 1), (0, W / 2, depth)),             # หน้าที่สายออก
        "top": Face((0, 0, 1), (0, -1, 0), (1, 0, 0), (H / 2, W / 2, depth / 2)),
    }


def shell(depth, fan_d, pocket=4.0, r=2.5):
    """ตัวถัง + หลุมพัดลมด้านล่าง (ตะแกรงอยู่เสมอผิว ใบพัดอยู่ในหลุม)"""
    body = g.box("Shell", -H / 2, H / 2, 0, W, 0, depth, r)
    f = faces(depth)["bottom"]
    cutter = f.cyl("_", 0, 0, fan_d / 2 - 1.0, -pocket, 2.0, 64)
    g.cut(body, cutter)
    return body


def fan(depth, fan_d, blades, pocket=4.0, hub_r=19.0, sweep=38.0):
    """ใบพัดในหลุม + พื้นหลุมสีเข้ม + ฝาแกนกลาง"""
    f = faces(depth)["bottom"]
    r_out = fan_d / 2 - 3.0
    f.cyl("Hole", 0, 0, fan_d / 2 - 1.0, -pocket - 0.2, -pocket + 0.3, 64)
    for k in range(blades):
        base = 2 * math.pi * k / blades
        pts = []
        for i in range(7):
            s = i / 6
            r = hub_r - 1 + (r_out - hub_r + 1) * s
            t = base + math.radians(sweep) * s ** 1.2
            half = math.radians(13 + 4 * s)
            pts.append((r, t - half, t + half))
        poly = [(r * math.cos(t0), r * math.sin(t0)) for r, t0, _ in pts] + [(r * math.cos(t1), r * math.sin(t1)) for r, _, t1 in reversed(pts)]
        f.poly("Fan", poly, -pocket + 0.8, -pocket + 1.6)
    f.cyl("Hub", 0, 0, hub_r, -pocket + 0.3, -1.6, 40, chamfer=0.6)


def grille(depth, fan_d, rings, spokes, wire=1.3, group="Grille"):
    """ตะแกรงลวดวงกลมซ้อน + ซี่ตรง ผิวนอกเสมอผิวตัวถัง"""
    f = faces(depth)["bottom"]
    r_max = fan_d / 2 - 1.0
    f.ring(group, 0, 0, r_max - 2.2, r_max + 0.6, -1.2, 0, 72)
    for k in range(1, rings + 1):
        r = 8 + (r_max - 10) * k / (rings + 1)
        f.ring(group, 0, 0, r - wire / 2, r + wire / 2, -1.0, -0.1, 64)
    for k in range(spokes):
        t = math.pi * k / spokes
        c, s = math.cos(t), math.sin(t)
        bm = g.bm_prism([(-r_max, -wire / 2), (r_max, -wire / 2), (r_max, wire / 2), (-r_max, wire / 2)], -1.0, -0.1)
        bm.transform(Matrix.Rotation(t, 4, "Z"))
        f.add(bm, group)
    f.cyl(group, 0, 0, 8.5, -1.0, -0.1, 32)


def rear(depth, inlet_at=-38.0, switch_at=-12.0, hex_r=3.2, vent=(5, 70, -30, 30)):
    """หน้าหลัง: ช่องระบายลมลายรังผึ้ง (แผ่นสีเข้มบนผิว) ปลั๊ก AC และสวิตช์ (ยื่นไม่เกิน 1 มม. ลงช่อง PSU ของผนังเคส)"""
    f = faces(depth)["rear"]
    a0, a1, b0, b1 = vent
    dx, dy = hex_r * 1.8, hex_r * 1.56
    row = 0
    y = b0 + hex_r
    while y < b1 - hex_r + 0.01:
        x = a0 + hex_r + (dx / 2 if row % 2 else 0)
        while x < a1 - hex_r + 0.01:
            pts = [(x + hex_r * 0.92 * math.cos(math.radians(30 + 60 * i)), y + hex_r * 0.92 * math.sin(math.radians(30 + 60 * i))) for i in range(6)]
            f.poly("Hole", pts, -0.05, 0.12)
            x += dx
        y += dy
        row += 1
    # ปลั๊ก IEC C14: กรอบ + หลุม + ขา 3 ขา
    f.box("Socket", inlet_at - 15, inlet_at + 15, -12, 12, -0.05, 0.6, 1.0)
    f.poly("Hole", [(inlet_at - 11, -8), (inlet_at + 11, -8), (inlet_at + 11, 4), (inlet_at + 7, 8), (inlet_at - 7, 8), (inlet_at - 11, 4)], 0.55, 0.7)
    for pa, pb in ((inlet_at - 5.5, -1.5), (inlet_at + 5.5, -1.5), (inlet_at, 3.5)):
        f.box("Pin", pa - 1.0, pa + 1.0, pb - 2.0, pb + 2.0, 0.6, 0.95)
    # สวิตช์กระดก
    f.box("Socket", switch_at - 7, switch_at + 7, -10, 10, -0.05, 0.6, 0.8)
    f.poly("Switch", [(switch_at - 5, -8), (switch_at + 5, -8), (switch_at + 5, 0), (switch_at - 5, 9)], 0.55, 1.0)


def side_label(depth, plate_rgb, watt, rating, extra=None):
    """ป้ายสเปกด้าน +v (หันหาฝากระจก) สีตามระดับประสิทธิภาพ"""
    f = faces(depth)["side"]
    material("Label", plate_rgb, 0.35 if plate_rgb[0] > 150 else 0.0, 0.4)
    f.box("Label", -depth / 2 + 14, depth / 2 - 14, -30, 30, -0.05, 0.25, 0.5)
    f.text(watt, 22, 0, 6, 0.25, 0.35)
    f.text(rating, 8, 0, -17, 0.25, 0.3)
    if extra:
        f.text(extra, 5, 0, 23, 0.25, 0.25)


def cables(depth, bundle):
    """สายที่ต่อตายตัว (non-modular): ยางกันบาดรอบรู + สายหลายเส้นโผล่ออกมาแล้วตัดจบ (ในเกมยังไม่มีขั้นเสียบสาย)
    bundle = [(a, b, r, ยาว), ...] บนหน้าหน้าเครื่อง"""
    f = faces(depth)["front"]
    f.box("Socket", -40, 40, -26, 26, -0.05, 1.2, 3.0)
    for a, b, r, length in bundle:
        f.cyl("Cable", a, b, r, 1.0, length, 20, chamfer=min(1.0, r / 3))


def modular(depth, sockets):
    """แผงช่องเสียบสายโมดูลาร์บนหน้าหน้าเครื่อง sockets = [(a, b, กว้าง, สูง), ...]"""
    f = faces(depth)["front"]
    f.box("Panel", -68, 68, -36, 36, -0.05, 0.6, 1.5)
    for a, b, wdt, hgt in sockets:
        f.box("Socket", a - wdt / 2, a + wdt / 2, b - hgt / 2, b + hgt / 2, 0.55, 1.2, 0.4)
        cols, rows = max(1, round(wdt / 4.2)), max(1, round(hgt / 4.2))
        for i in range(cols):
            for j in range(rows):
                pa = a - wdt / 2 + (i + 0.5) * wdt / cols
                pb = b - hgt / 2 + (j + 0.5) * hgt / rows
                f.box("Hole", pa - 1.3, pa + 1.3, pb - 1.3, pb + 1.3, 1.15, 1.3)


def finish(root_name, file_name, out_dir):
    g._render = _render
    g.finish(root_name, file_name, out_dir)
    colors = {name: {"rgb": rgb} for name, rgb in sorted(RGB.items()) if name in {ob.name for ob in bpy.data.objects}}
    with open(os.path.join(out_dir, "studio.json"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write('{\n"colors": {\n' + ",\n".join(f'  "{n}": {json.dumps(v)}' for n, v in colors.items()) + "\n}\n}\n")


def _look(cam, target, offset, up):
    """กล้องจาก Roblox offset (X, Y, Z) หันหา target ให้ up ชี้ขึ้นจอ (แกน Blender = (X, -Z, Y))"""
    to_b = lambda v: Vector((v[0], -v[2], v[1]))
    pos = target + to_b(offset)
    f = (target - pos).normalized()
    r = f.cross(to_b(up)).normalized()
    u = r.cross(f)
    cam.matrix_world = Matrix(((r.x, u.x, -f.x, pos.x), (r.y, u.y, -f.y, pos.y), (r.z, u.z, -f.z, pos.z), (0, 0, 0, 1)))


def _render(file_name, out_dir, length_mm):
    pts = [ob.matrix_world @ v.co for ob in g.scene.objects if ob.type == "MESH" for v in ob.data.vertices]
    lo = [min(p[i] for p in pts) for i in range(3)]
    hi = [max(p[i] for p in pts) for i in range(3)]
    mm = [(b - a) * g.MM_PER_STUD for a, b in zip(lo, hi)]
    print(f"PSU mm (Roblox X/Y/Z): height {mm[0]:.2f} width {mm[2]:.2f} depth+cables {mm[1]:.2f}")
    print(f"GAME lo [{lo[0]:.4f},{lo[2]:.4f},{-hi[1]:.4f}] hi [{hi[0]:.4f},{hi[2]:.4f},{-lo[1]:.4f}]")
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
    data.clip_start = 0.01
    cam = bpy.data.objects.new("Camera", data)
    g.scene.collection.objects.link(cam)
    g.scene.camera = cam
    g.scene.render.engine = "CYCLES"
    g.scene.cycles.samples = 40
    g.scene.cycles.use_denoising = True
    g.scene.render.resolution_x, g.scene.render.resolution_y = 1280, 800
    g.scene.view_settings.view_transform = "AgX"
    g.scene.view_settings.look = "AgX - Medium High Contrast"
    views = {  # Roblox offset (X บน, Y ฝากระจก, Z หน้าเครื่อง) / ทิศขึ้นจอ
        "side": ((1.4, 3.6, 1.6), (1, 0, 0)),
        "rear": ((1.2, 2.0, -3.6), (1, 0, 0)),
        "front": ((1.2, 2.0, 3.8), (1, 0, 0)),
        "fan": ((-3.8, 1.4, 1.2), (0, 0, 1)),
    }
    only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(views)
    for name in only:
        if name in views:
            _look(cam, target, *views[name])
            g.scene.render.filepath = os.path.join(out_dir, f"render_{name}.png")
            bpy.ops.render.render(write_still=True)
    _look(cam, target, *views["side"])
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out_dir, file_name + ".blend"))
    print("DONE")
