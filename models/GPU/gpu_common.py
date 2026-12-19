"""
gpu_common.py — เครื่องมือปั้นการ์ดจอที่ใช้ร่วมกันทุกใบ (ใช้กับ Blender เท่านั้น)
การ์ดแต่ละใบอยู่ในโฟลเดอร์ของตัวเอง มี build.py ที่เรียกไฟล์นี้

พิกัดตอนปั้น (มม.)  x = ความยาว (0 = ขอบบอร์ด, ขาเหล็กอยู่ที่ -22)  y = ความสูง (0 = ปากช่อง PCIe)  z = ความหนา (ไปทางพัดลม)
finish() หมุนให้ตรงกับ GPU เดิมใน Roblox: ยาว +Z, สูง +Y, พัดลมหัน -X, จุดหมุน = ปากช่อง PCIe, 1 stud = 89.74 มม.
(1:70 แล้วย่อ 78% เท่ากับเคส บอร์ด และชิ้นอื่นใน Model.Parts)
"""
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

MM_PER_STUD = 70.0 / 0.78
TO_GAME = Matrix(((0, 0, -1, 0), (-1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))) @ Matrix.Scale(1 / MM_PER_STUD, 4)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0  # ไม่เก็บไฟล์สำรอง .blend1
scene = bpy.context.scene

MAT = {}
groups = {}   # ชื่อชิ้น -> รายการ object รอรวม (1 ชิ้น = 1 MeshPart ใน Roblox)
origins = {}  # ชื่อชิ้น -> จุดหมุนของชิ้นนั้น (มม.) ใช้กับใบพัด
material_of = {}  # ชื่อชิ้น -> ชื่อวัสดุ (ไม่ระบุ = ชื่อเดียวกัน)


# ===== วัสดุ =====
def material(name, rgb, metallic=0.0, roughness=0.5):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    lin = [((c / 255 + 0.055) / 1.055) ** 2.4 if c > 10 else c / 255 / 12.92 for c in rgb]
    b.inputs["Base Color"].default_value = (*lin, 1)
    b.inputs["Metallic"].default_value = metallic
    b.inputs["Roughness"].default_value = roughness
    m.diffuse_color = (*lin, 1)
    MAT[name] = m
    return m


# วัสดุพื้นฐาน การ์ดแต่ละใบเรียก material() ชื่อเดิมซ้ำเพื่อเปลี่ยนสีได้
material("Shroud", (48, 50, 57), 0.0, 0.45)
material("Accent", (196, 200, 208), 0.85, 0.3)
material("Fan", (40, 42, 48), 0.0, 0.35)
material("Heatsink", (150, 154, 162), 0.9, 0.38)
material("PCB", (24, 62, 48), 0.0, 0.5)
material("Gold", (214, 172, 62), 1.0, 0.28)
material("Bracket", (188, 191, 197), 1.0, 0.33)
material("Plastic", (12, 12, 14), 0.0, 0.55)
material("Text", (236, 238, 242), 0.0, 0.45)
material("Socket", (70, 72, 80), 0.0, 0.5)


# ===== รูปทรงพื้นฐาน =====
def add(bm, group, smooth_angle=35):
    me = bpy.data.meshes.new(group)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    me.set_sharp_from_angle(angle=math.radians(smooth_angle))
    ob = bpy.data.objects.new(group, me)
    scene.collection.objects.link(ob)
    groups.setdefault(group, []).append(ob)
    return ob


def bm_prism(points, z0, z1):
    bm = bmesh.new()
    lo = [bm.verts.new((x, y, z0)) for x, y in points]
    hi = [bm.verts.new((x, y, z1)) for x, y in points]
    n = len(points)
    bm.faces.new(lo[::-1])
    bm.faces.new(hi)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    return bm


def bevel(bm, width, segments, pick):
    edges = [e for e in bm.edges if pick(e)]
    bmesh.ops.bevel(bm, geom=edges, offset=width, segments=segments, profile=0.6, affect="EDGES", clamp_overlap=True)


def plate(group, points, z0, z1, chamfer=0.0, smooth_angle=25):
    """แผ่นหลายเหลี่ยม ลบมุมเฉพาะขอบบน"""
    bm = bm_prism(points, z0, z1)
    if chamfer > 0:
        bevel(bm, chamfer, 1, lambda e: all(v.co.z > z1 - 0.01 for v in e.verts))
    return add(bm, group, smooth_angle)


def loft(group, layers, smooth_angle=35):
    """ทรงตันจากเส้นรอบรูปหลายชั้น [(จุด, z), ...] ทุกชั้นต้องมีจำนวนจุดเท่ากัน (ใช้ทำขอบมน)"""
    bm = bmesh.new()
    loops = [[bm.verts.new((x, y, z)) for x, y in pts] for pts, z in layers]
    bm.faces.new(loops[0][::-1])
    bm.faces.new(loops[-1])
    for a, b in zip(loops, loops[1:]):
        for i in range(len(a)):
            j = (i + 1) % len(a)
            bm.faces.new((a[i], a[j], b[j], b[i]))
    return add(bm, group, smooth_angle)


def box(group, x0, x1, y0, y1, z0, z1, r=0.0):
    bm = bm_prism([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], z0, z1)
    if r > 0:
        bevel(bm, r, 1, lambda e: True)
    return add(bm, group)


def cyl(group, cx, cy, r, z0, z1, seg=24, r_top=None, chamfer=0.0, matrix=None):
    """ทรงกระบอกตั้งตามแกน z (matrix = หมุน/ย้ายเพิ่ม)"""
    r_top = r if r_top is None else r_top
    rings = [(r, z0), (r_top, z1 - chamfer)]
    if chamfer > 0:
        rings.append((r_top - chamfer, z1))
    bm = bmesh.new()
    loops = []
    for rad, z in rings:
        loops.append([bm.verts.new((rad * math.cos(2 * math.pi * i / seg), rad * math.sin(2 * math.pi * i / seg), z)) for i in range(seg)])
    bm.faces.new(loops[0][::-1])
    bm.faces.new(loops[-1])
    for a, b in zip(loops, loops[1:]):
        for i in range(seg):
            j = (i + 1) % seg
            bm.faces.new((a[i], a[j], b[j], b[i]))
    bm.transform(Matrix.Translation((cx, cy, 0)))
    if matrix is not None:
        bm.transform(matrix)
    return add(bm, group)


def cut(target, cutter):
    """เจาะ target ด้วย cutter แล้วลบ cutter ทิ้ง"""
    for obs in groups.values():
        if cutter in obs:
            obs.remove(cutter)
    mod = target.modifiers.new("cut", "BOOLEAN")
    mod.operation = "DIFFERENCE"
    mod.solver = "EXACT"
    mod.object = cutter
    me = bpy.data.meshes.new_from_object(target.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    target.modifiers.clear()
    target.data = me
    bpy.data.objects.remove(cutter)
    for p in me.polygons:
        p.use_smooth = True
    me.set_sharp_from_angle(angle=math.radians(20))


def cut_prism(target, points, z0, z1):
    cut(target, add(bm_prism(points, z0, z1), "_"))


def text(body, size, x, y, z, depth=0.35):
    """ตัวหนังสือบนขอบบนของการ์ด (ผิวที่ความสูง y) อ่านถูกทิศเมื่อมองจากกล้องในเกม"""
    cu = bpy.data.curves.new("txt", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u = body, size, depth, 2
    cu.align_x = cu.align_y = "CENTER"
    ob = bpy.data.objects.new("txt", cu)
    scene.collection.objects.link(ob)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(ob)
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.transform(Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(-90), 4, "X"))
    return add(bm, "Text", 30)


# ===== ชิ้นที่การ์ดทุกใบมี =====
def pcb(x0, x1, y1):
    """แผ่นวงจร + ขาทอง PCIe x16"""
    box("PCB", x0, x1, 0, y1, -0.8, 0.8)
    box("PCB", 14, 26.5, -8, 0, -0.8, 0.8)   # ลิ้นหน้าเดือย
    box("PCB", 28.5, 100, -8, 0, -0.8, 0.8)  # ลิ้นหลังเดือย
    for z0, z1 in ((0.8, 1.0), (-1.0, -0.8)):
        for i in range(44):  # ขาทองทีละซี่ ระยะ 1.9 มม.
            x = 15.2 + i * 1.9
            if 25.6 < x < 29.2 or x + 1.2 > 99.4:
                continue
            box("Gold", x, x + 1.2, -7.2, -0.8, z0, z1)


def smd(seed, count, x0, x1, y0, y1, *keep_out):
    """ชิ้นส่วนเล็กๆ ด้านหลังบอร์ด (ใช้ seed ผลจึงเหมือนเดิมทุกครั้ง) 
    keep_out = บริเวณที่ห้ามวาง (cx, cy, ครึ่งกว้าง, ครึ่งสูง) ใส่ได้หลายอัน / ชิ้นที่จะซ้อนกันถูกข้าม"""
    rnd = random.Random(seed)
    taken = list(keep_out)
    for _ in range(count):
        x, y = rnd.uniform(x0, x1), rnd.uniform(y0, y1)
        w, h = rnd.choice(((3, 1.6), (1.6, 3), (2.2, 2.2), (5, 3.4)))
        group = rnd.choice(("Plastic", "Plastic", "Accent"))
        mx, my = x + w / 2, y + h / 2
        if any(abs(mx - cx) < hw + w / 2 and abs(my - cy) < hh + h / 2 for cx, cy, hw, hh in taken):
            continue
        taken.append((mx, my, w / 2 + 0.8, h / 2 + 0.8))
        box(group, x, x + w, y, y + h, -1.7, -0.8)


def cooler_brace(cx, cy):
    """แผ่นยึดชิปรูปกากบาทด้านหลังบอร์ด"""
    pts = [(-25, -30), (-19, -30), (0, -8), (19, -30), (25, -30), (25, -24), (7, 0), (25, 24), (25, 30), (19, 30), (0, 8),
           (-19, 30), (-25, 30), (-25, 24), (-7, 0), (-25, -24)]
    bm = bm_prism(pts, -2.2, -0.8)
    bm.transform(Matrix.Translation((cx, cy, 0)))
    add(bm, "Accent")
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl("Plastic", cx + sx * 22, cy + sy * 27, 2.6, -3.4, -2.2, 12)


def ring(group, cx, cy, profile, seg=56):
    """วงแหวนจากหน้าตัด [(รัศมี, z), ...]"""
    bm = bmesh.new()
    loops = [[bm.verts.new((cx + r * math.cos(2 * math.pi * i / seg), cy + r * math.sin(2 * math.pi * i / seg), z)) for i in range(seg)] for r, z in profile]
    for a, b in zip(loops, loops[1:]):
        for i in range(seg):
            j = (i + 1) % seg
            bm.faces.new((a[i], a[j], b[j], b[i]))
    return add(bm, group, 40)


def fan(cx, cy, r_out, z, blades, hub_r=16.2, suffix="", spin=1, half_deg=(17.5, 15.0), sweep_deg=34, cap_r=11.2, motor_r=47.5, strut="Shroud"):
    """พัดลม 1 ตัว: ใบพัดกับฝาแกนแยกเป็นชิ้นของตัวเอง จุดหมุนอยู่กลางแกน (หมุนในเกมได้) / ขายึดรวมกับฝาครอบ
    spin = -1 ใบพัดโค้งกลับด้าน (หมุนสวนทางกัน) / strut = ชิ้นที่ขายึดไปรวมด้วย"""
    name, cap = "Fan" + suffix, "FanCap" + suffix
    material_of[name], material_of[cap] = "Fan", "Accent"
    origins[name] = origins[cap] = Vector((cx, cy, z + 0.4))
    for k in range(4):  # ขายึดมอเตอร์
        bm = bm_prism([(8, -1.6), (motor_r, -1.6), (motor_r, 1.6), (8, 1.6)], z - 7.4, z - 5.6)
        bm.transform(Matrix.Translation((cx, cy, 0)) @ Matrix.Rotation(math.radians(45 + 90 * k), 4, "Z"))
        add(bm, strut)
    cyl(strut, cx, cy, hub_r - 1.2, z - 8, z - 5.2, 28)
    nr, nc, r_in = 6, 4, hub_r - 2.2
    for k in range(blades):
        bm = bmesh.new()
        top, bot = [], []
        for i in range(nr + 1):
            s = i / nr
            r = r_in + (r_out - r_in) * s
            mid = 2 * math.pi * k / blades + spin * math.radians(sweep_deg) * s ** 1.4
            half = math.radians(half_deg[0] + (half_deg[1] - half_deg[0]) * s)
            rt, rb = [], []
            for j in range(nc + 1):
                t = j / nc - 0.5
                a = mid + 2 * half * t
                h = z + spin * t * (8.6 - 2.0 * s) - 1.3 * (1 - (2 * t) ** 2)
                x, y = cx + r * math.cos(a), cy + r * math.sin(a)
                rt.append(bm.verts.new((x, y, h + 0.45)))
                rb.append(bm.verts.new((x, y, h - 0.45)))
            top.append(rt)
            bot.append(rb)
        for i in range(nr):
            for j in range(nc):
                bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1]))
                bm.faces.new((bot[i][j], bot[i][j + 1], bot[i + 1][j + 1], bot[i + 1][j]))
            bm.faces.new((top[i][0], bot[i][0], bot[i + 1][0], top[i + 1][0]))
            bm.faces.new((top[i][nc], top[i + 1][nc], bot[i + 1][nc], bot[i][nc]))
        for j in range(nc):
            bm.faces.new((top[nr][j], bot[nr][j], bot[nr][j + 1], top[nr][j + 1]))
        add(bm, name, 50)
    cyl(name, cx, cy, hub_r, z - 4.8, z + 5.6, 36, r_top=hub_r - 0.8, chamfer=1.4)
    cyl(cap, cx, cy, cap_r, z + 5.4, z + 6.3, 36, chamfer=0.5)


def bracket(top, vents):
    """ขาเหล็กหลังเครื่องแบบ 2 ช่อง / top = ความสูง / vents = รายการรูปหลายเหลี่ยม (y, z) ที่เจาะเป็นช่องลม"""
    x0, x1 = -22.6, -21.4
    sheet = box("Bracket", x0, x1, -6, top, -3.5, 37)
    for hole in vents:
        bm = bmesh.new()
        a = [bm.verts.new((-30, y, z)) for y, z in hole]
        b = [bm.verts.new((-15, y, z)) for y, z in hole]
        bm.faces.new(a)
        bm.faces.new(b[::-1])
        for i in range(len(hole)):
            j = (i + 1) % len(hole)
            bm.faces.new((a[i], b[i], b[j], a[j]))
        cut(sheet, add(bm, "_"))
    # แผ่นพับด้านบนของจริงยื่นออกไปราว 11 มม. ในเกมทำสั้นไว้ ไม่งั้นโผล่ทะลุผนังหลังเคส
    box("Bracket", -23.4, x1, top - 1, top + 0.2, -3.5, 37)
    box("Bracket", x0, x1, -14, -6, 2, 14)  # ลิ้นล่างเสียบเคส


def port(y0, y1, z0, z1, depth=0.5):
    """ช่องต่อจอ 1 ช่อง"""
    box("Accent", -22.6 - depth, -6, y0, y1, z0, z1)
    box("Plastic", -22.8 - depth, -22.4 - depth, y0 + 1, y1 - 1, z0 + 1, z1 - 1)


def power_socket(x0, y1, pins=8):
    """หัวไฟ PCIe ด้านบนบอร์ด x0 = ขอบซ้าย / y1 = ความสูงของปากหัว"""
    n = pins // 2
    box("Socket", x0, x0 + n * 4.2 + 2.7, y1 - 13, y1, 1.0, 11.3, 0.4)
    for i in range(n):
        for j in range(2):
            x, z = x0 + 1.9 + i * 4.2, 2.15 + j * 4.35
            box("Plastic", x, x + 3.1, y1 - 1, y1 + 0.15, z, z + 3.25)


# ===== รวมชิ้น ส่งออก เรนเดอร์ =====
def finish(root_name, file_name, out_dir):
    groups.pop("_", None)
    card = bpy.data.objects.new(root_name, None)
    card.empty_display_size = 0.3
    scene.collection.objects.link(card)
    total = 0
    for name, obs in groups.items():
        bm = bmesh.new()
        for ob in obs:
            bm.from_mesh(ob.data)
            bpy.data.objects.remove(ob)
        # แบ่งหน้าหลายเหลี่ยมก่อนหมุน (ทิศผิวต้องตรงกับรูป ไม่งั้นแบ่งผิดเป็นปื้นดำ)
        bm.normal_update()
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4], ngon_method="EAR_CLIP")
        bm.transform(TO_GAME)
        bm.normal_update()
        origin = TO_GAME @ origins[name] if name in origins else Vector()
        bm.transform(Matrix.Translation(-origin))
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        me.materials.append(MAT[material_of.get(name, name)])
        ob = bpy.data.objects.new(name, me)
        ob.location = origin
        ob.parent = card
        scene.collection.objects.link(ob)
        me.calc_loop_triangles()
        total += len(me.loop_triangles)
        print(f"PART {name:9s} tris {len(me.loop_triangles)}")
    bpy.context.view_layer.update()
    pts = [ob.matrix_world @ v.co for ob in card.children for v in ob.data.vertices]
    size = [(max(p[i] for p in pts) - min(p[i] for p in pts)) * MM_PER_STUD for i in range(3)]
    print(f"TOTAL tris {total} | size mm (รวมขาเหล็ก): thick {size[0]:.1f} length {size[1]:.1f} height {size[2]:.1f}")

    bpy.ops.object.select_all(action="DESELECT")
    card.select_set(True)
    for ob in card.children:
        ob.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(out_dir, file_name + ".fbx"), use_selection=True, axis_forward="-Z", axis_up="Y",
                             object_types={"EMPTY", "MESH"}, mesh_smooth_type="FACE", bake_anim=False)
    _render(file_name, out_dir, length_mm=size[1])


def _render(file_name, out_dir, length_mm):
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.6, 0.7, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 1.0
    k = 70.0 / MM_PER_STUD  # ระยะกล้อง/ไฟด้านล่างตั้งไว้ตอนสเกล 1:70
    zoom = k * length_mm / 188.0  # 188 = การ์ดใบแรก (1050 Ti) ใช้เป็นระยะกล้องมาตรฐาน
    target = Vector((-0.25, -(length_mm / 2 - 33) / 70.0 - 0.08, 0.72)) * k

    def light(loc, energy, size, color=(1, 1, 1)):
        d = bpy.data.lights.new("Area", "AREA")
        d.energy, d.size, d.color = energy * k * k, size * k, color
        o = bpy.data.objects.new("Area", d)
        o.location = target + Vector(loc) * k
        o.rotation_euler = (-Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(o)

    light((-4, -2, 4), 420, 3)
    light((-5, 0.5, 0.5), 160, 2)
    light((-3, 4, 1.5), 120, 2.5, (0.8, 0.88, 1))
    light((4, -1, 3), 320, 3, (1, 0.95, 0.88))
    light((2, 4, 3), 90, 2)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, -0.21 * k))
    bpy.context.object.name = "Floor"
    bpy.context.object.data.materials.append(material("Floor", (64, 72, 86), 0, 0.7))

    data = bpy.data.cameras.new("Camera")
    data.lens = 70
    cam = bpy.data.objects.new("Camera", data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 64
    scene.cycles.use_denoising = True
    scene.render.resolution_x, scene.render.resolution_y = 1280, 900
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    views = {  # ตำแหน่งกล้องเทียบจุดกลางการ์ด / เลือกเรนเดอร์บางภาพ: -- front top / ไม่เรนเดอร์: -- none
        "front": (-5.6, -2.4, 2.2),
        "ports": (-4.0, 5.2, 2.0),
        "back": (5.6, -2.2, 2.4),
        "top": (-2.2, -1.0, 6.2),
    }

    def aim(offset):
        offset = Vector(offset) * zoom
        cam.location = target + offset
        cam.rotation_euler = (-offset).to_track_quat("-Z", "Y").to_euler()

    only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(views)
    for name in only:
        if name in views:
            aim(views[name])
            scene.render.filepath = os.path.join(out_dir, f"render_{name}.png")
            bpy.ops.render.render(write_still=True)
    aim(views["front"])
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out_dir, file_name + ".blend"))
    print("DONE")
