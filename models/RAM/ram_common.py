"""
ram_common.py — เครื่องมือปั้นแรมที่ใช้ร่วมกันทุกรุ่น (ใช้กับ Blender เท่านั้น) ต่อยอดจาก gpu_common.py

พิกัดตอนปั้น (มม.)  x = ความยาว (0 = กลางแท่ง)  y = ความสูงจากขอบล่างของขาทอง  z = ความหนา (0 = กลางแผ่นวงจร)
finish() หมุนให้ตรงกับแรมเดิมใน Roblox: ยาว X, สูง +Y, หนา Z, จุดหมุน = ปากสล็อต (แท่งจมลงในสล็อต SEAT มม.)
สเกล 1 stud = 89.74 มม. (1:70 แล้วย่อ 78%) เท่ากับเมนบอร์ดและเคสในเกม

แผ่นวงจรจากแบบของ Kingston: 133.35 x 31.25 มม. รอยข้าง y 8-11 และ 14.6-17.6 ลึก 2.1
  DDR4 https://www.kingston.com/datasheets/KF432C16BB_8TR.pdf  (รอยบากวัดจากรูปในแบบ ราว 72.2 มม. จากขอบฝั่งขา 1)
  DDR5 https://www.kingston.com/datasheets/KF560C30BB-8.pdf    (รอยบาก 68.10 มม. กว้าง 1.5 สูง 3.85 ระบุในแบบ)
"""
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "GPU"))
import bmesh
import bpy
from mathutils import Matrix, Vector

import gpu_common as g
from gpu_common import add, bm_prism, box, cut_prism, groups, material, plate, scene  # noqa: F401 (build.py ใช้ต่อ)

SEAT = 4.5
LENGTH = 133.35
HALF = LENGTH / 2
NOTCH = {"DDR4": 72.2, "DDR5": 68.10}
RELIEF = 0.6  # ความนูนของลายบนแผ่นระบายความร้อน

g.MM_PER_STUD = 70.0 / 0.78
g.TO_GAME = Matrix.Scale(1 / g.MM_PER_STUD, 4) @ Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))) @ Matrix.Translation((0, -SEAT, 0))

material("PCB", (20, 22, 26), 0.0, 0.5)


def mirror(ob, group):
    """สำเนาชิ้นเดิมไปอีกด้านของแท่ง (กลับด้านตามแกน z)"""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bm.transform(Matrix.Diagonal((1, 1, -1, 1)))
    bmesh.ops.reverse_faces(bm, faces=bm.faces)
    return add(bm, group)


def board(kind):
    """แผ่นวงจร + รอยบาก + ขาทอง 288 ขา (144 ต่อด้าน ระยะ 0.85 มม.)"""
    n = NOTCH[kind] - HALF
    right = [(HALF, 8), (HALF - 2.1, 8), (HALF - 2.1, 11), (HALF, 11), (HALF, 14.6), (HALF - 2.1, 14.6), (HALF - 2.1, 17.6), (HALF, 17.6)]
    left = [(-x, y) for x, y in reversed(right)]
    key = [(n - 0.75, 0), (n - 0.75, 3.5), (n - 0.4, 3.85), (n + 0.4, 3.85), (n + 0.75, 3.5), (n + 0.75, 0)]
    outline = [(-HALF, 0.5), (-31, 0.5), (-21, 0)] + key + [(21, 0), (31, 0.5), (HALF, 0.5)] + right
    outline += [(HALF, 30), (HALF - 1.25, 31.25), (-HALF + 1.25, 31.25), (-HALF, 30)] + left
    add(bm_prism(outline, -0.6, 0.6), "PCB")
    for side in (1, -1):  # ขาทองเป็นแผ่นบาง สร้างเองเพื่อให้หันออกถูกด้านทุกแผ่น
        bm = bmesh.new()
        for i in range(151):
            x = -63.75 + i * 0.85
            if abs(x - n) < 2.3:
                continue
            y0 = 0.75 if abs(x) > 31 else 0.45
            vs = [bm.verts.new((px, py, side * 0.66)) for px, py in ((x - 0.3, y0), (x + 0.3, y0), (x + 0.3, 3.1), (x - 0.3, 3.1))]
            bm.faces.new(vs if side > 0 else vs[::-1])
        me = bpy.data.meshes.new("Gold")
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new("Gold", me)
        scene.collection.objects.link(ob)
        groups.setdefault("Gold", []).append(ob)


def shell(outline, thick, slots=(), chamfer=0.5, filler_top=29):
    """แผ่นระบายความร้อนสองด้าน (Spreader) จากเส้นรอบรูป / slots = ช่องที่เจาะทะลุ"""
    z1 = thick / 2 - RELIEF
    front = plate("Spreader", outline, 1.8, z1, chamfer)
    for hole in slots:
        cut_prism(front, hole, 0, 10)
    mirror(front, "Spreader")
    for a, b in ((0.6, 1.9), (-1.9, -0.6)):  # แผ่นนำความร้อนระหว่างชิปกับเกราะ
        box("Plastic", -60, 60, 7.5, filler_top, a, b)


def relief(group, points, thick, chamfer=0.25):
    """ลายนูนบนเกราะทั้งสองด้าน ผิวบนสุดเสมอความหนาจริงของแท่ง"""
    mirror(plate(group, points, thick / 2 - RELIEF - 0.1, thick / 2, chamfer), group)


def cap(group, points):
    """สันบนที่เชื่อมเกราะสองด้าน (อยู่ในช่องระหว่างเกราะเท่านั้น ถ้าหนาเท่าเกราะผิวจะซ้อนกันแล้วกะพริบ)"""
    add(bm_prism(points, -1.8, 1.8), group)


def slash(x, y0, y1, width, lean):
    """สี่เหลี่ยมเอียง ใช้ทำช่องและแถบ"""
    return [(x, y0), (x + width, y0), (x + width + lean, y1), (x + lean, y1)]


def _letters(body, size, depth):
    cu = bpy.data.curves.new("txt", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u = body, size, depth, 4
    cu.align_x = cu.align_y = "CENTER"
    ob = bpy.data.objects.new("txt", cu)
    scene.collection.objects.link(ob)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(ob)
    bm = bmesh.new()
    bm.from_mesh(me)
    return bm


def label(body, size, x, y, thick, back_x=None):
    """ตัวหนังสือบนเกราะทั้งสองด้าน อ่านได้ถูกทิศทั้งคู่ (back_x = ตำแหน่งด้านหลังถ้าไม่ตรงกับด้านหน้า)"""
    for side in (0, 1):
        bm = _letters(body, size, 0.25)
        bm.transform(Matrix.Translation((x, y, thick / 2 - 0.25)))
        if side == 1:
            bm.transform(Matrix.Rotation(math.pi, 4, "Y"))
            bm.transform(Matrix.Translation((x + (x if back_x is None else back_x), 0, 0)))
        add(bm, "Text", 30)


def finish(root_name, file_name, out_dir):
    g._render = _render
    g.finish(root_name, file_name, out_dir)


def _render(file_name, out_dir, length_mm):
    pts = [ob.matrix_world @ v.co for ob in scene.objects if ob.type == "MESH" for v in ob.data.vertices]
    lo = [min(p[i] for p in pts) for i in range(3)]
    hi = [max(p[i] for p in pts) for i in range(3)]
    mm = [(b - a) * g.MM_PER_STUD for a, b in zip(lo, hi)]
    print(f"RAM mm: length {mm[0]:.2f} thick {mm[1]:.2f} height {mm[2]:.2f}")
    print(f"GAME lo [{lo[0]:.4f},{lo[2]:.4f},{-hi[1]:.4f}] hi [{hi[0]:.4f},{hi[2]:.4f},{-lo[1]:.4f}]")
    studio(Vector((0, 0, 0.17)), lo[2])
    views = {"front": (0.55, -3.0, 0.75), "back": (-0.55, 3.0, 0.75), "top": (0.9, -1.7, 2.5)}
    only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(views)
    for name in only:
        if name in views:
            shoot(Vector((0, 0, 0.17)), views[name], os.path.join(out_dir, f"render_{name}.png"))
    aim(Vector((0, 0, 0.17)), views["front"])
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out_dir, file_name + ".blend"))
    print("DONE")


def aim(target, offset):
    scene.camera.location = target + Vector(offset)
    scene.camera.rotation_euler = (-Vector(offset)).to_track_quat("-Z", "Y").to_euler()


def shoot(target, offset, path):
    aim(target, offset)
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def studio(target, floor_z):
    """ไฟ พื้น กล้อง"""
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.6, 0.7, 1)
    for loc, energy, size, color in (((-2, -2.4, 2.6), 110, 1.8, (1, 1, 1)), ((2.4, -1.6, 1.2), 45, 1.4, (1, 0.95, 0.88)),
                                     ((-2, 2.4, 2.0), 75, 1.8, (0.85, 0.9, 1)), ((2, 2.2, 2.2), 60, 1.6, (1, 1, 1))):
        d = bpy.data.lights.new("Area", "AREA")
        d.energy, d.size, d.color = energy, size, color
        o = bpy.data.objects.new("Area", d)
        o.location = target + Vector(loc)
        o.rotation_euler = (-Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(o)
    bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, floor_z - 0.002))
    bpy.context.object.name = "Floor"
    bpy.context.object.data.materials.append(material("Floor", (64, 72, 86), 0, 0.7))
    data = bpy.data.cameras.new("Camera")
    data.lens = 62
    data.clip_start = 0.01
    cam = bpy.data.objects.new("Camera", data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 40
    scene.cycles.use_denoising = True
    scene.render.resolution_x, scene.render.resolution_y = 1280, 640
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
