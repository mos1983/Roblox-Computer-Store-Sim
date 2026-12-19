"""
cpu_common.py — เครื่องมือปั้นซีพียูและฝาพลาสติกซ็อกเก็ต (ใช้กับ Blender เท่านั้น) ต่อยอดจาก gpu_common.py

พิกัดตอนปั้น (มม.)  u = ขวา  v = บน  (มองจากด้านบนตอนตัวหนังสือตั้งตรง)  z = สูงจากใต้แผ่นฐานซีพียู
finish(facing) หมุนให้ตรงกับ Snap_CPU ของบอร์ด จุดหมุน = กลางใต้แผ่นฐาน สูง = +Y ใส่แล้วตัวหนังสือตั้งตรงตามบอร์ด
  "intel" บน = +Z ขวา = -X (Snap_CPU ของ LGA1700 หมุน 90 องศา)   "amd" บน = +X ขวา = +Z
ฝาพลาสติกใช้จุดหมุนเดียวกับซีพียู: วางที่ Snap_CPU = ครอบอยู่บนแผ่นล็อก (SocketPlate) ที่ปิดอยู่พอดี
สเกล 1 stud = 89.74 มม. เท่าทุกหมวด / studio.json = สีของแต่ละชิ้น บริเวณตัวหนังสือชื่อรุ่น และจุดวางพัดลม (หน่วย stud)

แหล่งอ้างอิง
  LGA1700 แผ่นฐาน 45.0 x 37.5 หนา 1.1 ระยะจุดสัมผัส 0.8: Intel 12th Gen Datasheet Vol.1, Package Mechanical Attributes
    https://edc.intel.com/content/www/us/en/design/ipla/software-development-platforms/client/platforms/alder-lake-desktop/12th-generation-intel-core-processors-datasheet-volume-1-of-2/package-mechanical-attributes/
  LGA1700 รูปฝาโลหะมีปีกสองข้าง รอยบาก 4 จุด สามเหลี่ยมมุม: https://www.intel.com/content/www/us/en/support/articles/000088168.html
  LGA1700 ความสูง 4.4: ฝาโลหะสูงจากบอร์ด 6.53-7.53 หักระดับซ็อกเก็ต 2.7 = 3.83-4.83
    https://www.tomshardware.com/news/intel-lga-1700-socket-pictured
  AM4 40 x 40, 1331 ขา: https://en.wikipedia.org/wiki/Socket_AM4  ระยะขา 1 มม.: https://en.wikichip.org/wiki/amd/packages/socket_am4
  AM5 40 x 40, 1718 จุด ความสูงเท่า AM4: https://en.wikipedia.org/wiki/Socket_AM5  ระยะจุด 0.81 x 0.94: https://en.wikichip.org/wiki/amd/packages/socket_am5
  ขนาดและรูปฝาโลหะ รอยบาก ผังขาและจุดสัมผัส วัดจากภาพถ่ายใน TechPowerUp CPU Database (i5-14400, i9-12900K, Ryzen 5 5600, Ryzen 5 7600)
  ทิศสามเหลี่ยมตอนติดตั้ง (Intel มุมล่างซ้าย, AM5 มุมบนซ้าย) และฝาพลาสติก: https://www.asus.com/support/faq/1047659/  https://www.asus.com/support/faq/1057116/
ค่าประมาณที่ไม่มีแหล่งระบุ: ความสูงรวมของ AM4/AM5 (5.4) และความยาวขา AM4 (2.0)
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
from gpu_common import add, bm_prism, box, cut_prism, groups, plate, scene  # noqa: F401 (build.py ใช้ต่อ)

FACING = {
    "intel": Matrix(((-1, 0, 0, 0), (0, -1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1))),
    "amd": Matrix(((0, 1, 0, 0), (-1, 0, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1))),
}
COLORS = {}
PREVIEW = []  # ตัวหนังสือตัวอย่างในภาพเรนเดอร์ ไม่อยู่ใน .fbx (ในเกมใช้ SurfaceGui)
LABEL = {}
PLATE_TOP = 3.45  # ผิวบนของ SocketPlate ตอนปิด วัดจากใต้แผ่นฐานซีพียู (ดู mb_common.py)


def material(name, rgb, metallic=0.0, roughness=0.5, studio=None):
    COLORS[name] = {"rgb": list(studio or rgb)}
    return g.material(name, rgb, metallic, roughness)


material("IHS", (196, 199, 204), 0.9, 0.42, (178, 181, 187))
material("Gold", (214, 172, 62), 1.0, 0.35)
material("Cap", (176, 160, 134), 0.2, 0.5)
material("Print", (92, 95, 102), 0.0, 0.6)


# ===== รูปทรง =====
def rounded(points, radii, seg=4):
    """มนมุมรูปหลายเหลี่ยม ใช้ได้ทั้งมุมนูนและมุมเว้า radii = ค่าเดียว หรือรายการเท่าจำนวนจุด"""
    n = len(points)
    radii = radii if isinstance(radii, (list, tuple)) else [radii] * n
    out = []
    for i, r in enumerate(radii):
        p, a, b = Vector(points[i]), Vector(points[i - 1]), Vector(points[(i + 1) % n])
        if r <= 0:
            out.append(tuple(p))
            continue
        da, db = (a - p).normalized(), (b - p).normalized()
        half = da.angle(db) / 2
        reach = r / math.tan(half)
        center = p + (da + db).normalized() * (r / math.sin(half))
        s, e = p + da * reach - center, p + db * reach - center
        turn = s.angle_signed(e)
        for k in range(seg + 1):
            w = -turn * k / seg
            out.append((center.x + s.x * math.cos(w) - s.y * math.sin(w), center.y + s.x * math.sin(w) + s.y * math.cos(w)))
    return out


def rect(hu, hv, r=0.0, u=0.0, v=0.0, seg=4):
    pts = [(u - hu, v - hv), (u + hu, v - hv), (u + hu, v + hv), (u - hu, v + hv)]
    return rounded(pts, r, seg) if r > 0 else pts


def slab(group, points, radii, z0, z1, c, seg=4):
    """แท่งตันมุมมน ลบขอบบน c มม. โดยหดเส้นรอบรูปจริง (bevel ของ Blender แหว่งที่มุมมนแคบๆ)
    points ต้องเรียงทวนเข็มนาฬิกา"""
    n = len(points)
    radii = list(radii) if isinstance(radii, (list, tuple)) else [radii] * n
    inner, small = [], []
    for i in range(n):
        a, p, b = Vector(points[i - 1]), Vector(points[i]), Vector(points[(i + 1) % n])
        d0, d1 = (p - a).normalized(), (b - p).normalized()
        n0, n1 = Vector((-d0.y, d0.x)), Vector((-d1.y, d1.x))
        inner.append(tuple(p + (n0 + n1) * (c / (1 + n0.dot(n1)))))
        convex = d0.x * d1.y - d0.y * d1.x > 0
        small.append(max(0.05, radii[i] - c) if convex else radii[i] + c)
    edge = rounded(points, radii, seg)
    return g.loft(group, [(edge, z0), (edge, z1 - c), (rounded(inner, small, seg), z1)], 30)


def substrate(hu, hv, thick, notches, r=1.25):
    """แผ่นฐาน notches = ตำแหน่ง u ของรอยบากครึ่งวงกลม อยู่ทั้งขอบบนและขอบล่าง"""
    low, high = [(-hu, -hv)], [(hu, hv)]
    for u in sorted(notches):
        low += [(u - r * math.cos(math.pi * k / 8), -hv + r * math.sin(math.pi * k / 8)) for k in range(9)]
    for u in sorted(notches, reverse=True):
        high += [(u + r * math.cos(math.pi * k / 8), hv - r * math.sin(math.pi * k / 8)) for k in range(9)]
    add(bm_prism(low + [(hu, -hv)] + high + [(-hu, hv)], 0, thick), "PCB")


def contacts(spots, su, sv, z=-0.06, group="Gold"):
    """จุดสัมผัสด้านล่าง แผ่นแบนหันลง จุดละ 2 สามเหลี่ยม"""
    me = bpy.data.meshes.new(group)
    verts, faces = [], []
    for u, v in spots:
        i = len(verts)
        verts += [(u - su, v - sv, z), (u - su, v + sv, z), (u + su, v + sv, z), (u + su, v - sv, z)]
        faces.append((i, i + 1, i + 2, i + 3))
    me.from_pydata(verts, [], faces)
    ob = bpy.data.objects.new(group, me)
    scene.collection.objects.link(ob)
    groups.setdefault(group, []).append(ob)


def pins(spots, r, length):
    """ขาของ AM4 (สามเหลี่ยมขาละ 7 หน้า) ไม่มีหน้าบนเพราะติดกับแผ่นฐาน"""
    me = bpy.data.meshes.new("Pins")
    verts, faces = [], []
    ring = [(r * math.cos(2 * math.pi * k / 3), r * math.sin(2 * math.pi * k / 3)) for k in range(3)]
    for u, v in spots:
        i = len(verts)
        verts += [(u + x, v + y, 0) for x, y in ring] + [(u + x * 0.75, v + y * 0.75, -length) for x, y in ring]
        faces += [(i + k, i + 3 + k, i + 3 + (k + 1) % 3, i + (k + 1) % 3) for k in range(3)] + [(i + 5, i + 4, i + 3)]
    me.from_pydata(verts, [], faces)
    ob = bpy.data.objects.new("Pins", me)
    scene.collection.objects.link(ob)
    groups.setdefault("Pins", []).append(ob)


def triangle(group, u, v, size, z0, z1):
    """เครื่องหมายมุมบอกทิศ มุมฉากอยู่ที่ (u, v) size = (กว้าง, สูง) มีเครื่องหมายบอกทิศ"""
    pts = [(u, v), (u + size[0], v), (u, v + size[1])]
    if size[0] * size[1] < 0:
        pts.reverse()
    add(bm_prism(pts, z0, z1), group)


def caps(u0, v0, nu, nv, du, dv, z, size=(0.65, 0.9, 0.45), group="Cap"):
    """ตัวเก็บประจุจิ๋วเรียงเป็นตาราง (z = ผิวที่วาง ติดลบ size[2] = อยู่ด้านล่าง)"""
    for i in range(nu):
        for j in range(nv):
            u, v = u0 + i * du, v0 + j * dv
            box(group, u - size[0] / 2, u + size[0] / 2, v - size[1] / 2, v + size[1] / 2, *sorted((z, z + size[2])))


def matrix_code(u, v, size, z, cells=12, seed=7):
    """รหัสจุดบนฝาโลหะ ลายสุ่มจาก seed ไม่ใช่รหัสจริง"""
    import random
    rnd, step = random.Random(seed), size / cells
    for j in range(cells):
        run = None
        for i in range(cells + 1):
            on = i < cells and (i == 0 or j == 0 or (i + j) % 2 == 0 and (i == cells - 1 or j == cells - 1) or rnd.random() < 0.45)
            if on and run is None:
                run = i
            elif not on and run is not None:
                box("Print", u + run * step, u + i * step, v + j * step, v + (j + 1) * step, z - 0.05, z + 0.04)
                run = None


def letters(body, size, u, v, z, depth=0.2, align="CENTER"):
    cu = bpy.data.curves.new("txt", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u = body, size, depth, 2
    cu.align_x, cu.align_y = align, "CENTER"
    ob = bpy.data.objects.new("txt", cu)
    scene.collection.objects.link(ob)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(ob)
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.transform(Matrix.Translation((u, v, z)))
    return bm


def preview(body, size, u, v, z):
    PREVIEW.append(letters(body, size, u, v, z, 0.04, "LEFT"))


def label_area(part, hu, hv, z):
    """บริเวณบนฝาโลหะที่ชื่อรุ่นอยู่ (ครึ่งกว้าง, ครึ่งสูง) และความสูงของผิว"""
    LABEL.update(part=part, size=(hu * 2, hv * 2), top=z)


# ===== ฝาพลาสติกซ็อกเก็ต =====
def cover_materials():
    material("Cover", (30, 31, 35), 0.0, 0.55)
    material("Tab", (58, 60, 67), 0.0, 0.55)
    material("Mark", (214, 217, 222), 0.0, 0.5)


def lip(hu, hv):
    """ขอบใต้ฝาที่สอดลงในช่องของแผ่นล็อก (ลอยเหนือจุดสัมผัสของซ็อกเก็ต)"""
    ob = slab("Cover", rect(hu, hv), 1.5, PLATE_TOP - 1.6, PLATE_TOP + 0.1, 0.01)
    cut_prism(ob, rect(hu - 1.6, hv - 1.6, 1.0), PLATE_TOP - 3, PLATE_TOP - 0.4)


def tab(u, v, half, reach):
    """ลิ้นดึงฝา ยื่นจาก v ไปทาง reach มีสันกันลื่น 2 เส้นที่ปลาย"""
    z = PLATE_TOP
    v0, v1 = sorted((v, v + reach))
    slab("Tab", [(u - half, v0), (u + half, v0), (u + half, v1), (u - half, v1)], 1.2, z + 0.6, z + 3.0, 0.4)
    out = 1 if reach > 0 else -1
    add(letters("REMOVE", 2.5, u, (v0 + v1) / 2 - out * 0.8, z + 3.0, 0.12), "Mark", 30)
    for k in range(2):
        w = v + reach - out * (0.9 + k * 0.8)
        box("Tab", u - half + 1.5, u + half - 1.5, w - 0.18, w + 0.18, z + 2.9, z + 3.25)


def warning(u, v, size):
    """คำเตือนบนแผงนูน ลำดับเดียวกับที่พิมพ์บนฝาจริง: ใส่ซีพียูก่อนแล้วค่อยถอดฝา และเก็บฝาไว้"""
    z = PLATE_TOP + 2.2
    for k, (body, scale) in enumerate((("INSTALL CPU FIRST", 1.0), ("THEN REMOVE", 1.0), ("KEEP THIS COVER", 0.82))):
        add(letters(body, size * scale, u, v - 1.0 - k * size * 1.75, z, 0.12), "Mark", 30)
    w, t = v + size * 3.3, size * 1.5  # สามเหลี่ยมเตือน
    sign = add(bm_prism([(u - t, w - t * 0.8), (u + t, w - t * 0.8), (u, w + t)], z - 0.05, z + 0.12), "Mark")
    cut_prism(sign, [(u - t * 0.62, w - t * 0.56), (u + t * 0.62, w - t * 0.56), (u, w + t * 0.56)], z - 1, z + 1)
    box("Mark", u - 0.28, u + 0.28, w - t * 0.1, w + t * 0.28, z - 0.05, z + 0.12)
    box("Mark", u - 0.28, u + 0.28, w - t * 0.38, w - t * 0.22, z - 0.05, z + 0.12)


# ===== ส่งออกและเรนเดอร์ =====
def finish(root_name, file_name, build_file, facing):
    out_dir = os.path.dirname(os.path.abspath(build_file))
    k = 1 / g.MM_PER_STUD
    g.TO_GAME = Matrix.Scale(k, 4) @ FACING[facing]
    data = {"colors": {n: COLORS[g.material_of.get(n, n)] for n in sorted(groups) if n != "_"}}
    if LABEL:
        data["label"] = {"part": LABEL["part"], "width": round(LABEL["size"][0] * k, 5), "height": round(LABEL["size"][1] * k, 5),
                         "up": [0, 0, 1] if facing == "intel" else [1, 0, 0]}
        data["snaps"] = {"Snap_Cooler": {"pos": [0, round(LABEL["top"] * k, 5), 0], "rotY": 0}}
    with open(os.path.join(out_dir, "studio.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write("{" + ",".join(f'\n"{key}": {{\n' + ",\n".join(f'  "{n}": {json.dumps(v)}' for n, v in part.items()) + "\n}" for key, part in data.items()) + "\n}\n")
    g._render = _render
    g.finish(root_name, file_name, out_dir)


def _render(file_name, out_dir, length_mm):
    root = next(ob for ob in scene.objects if ob.type == "EMPTY")
    pts = [ob.matrix_world @ v.co for ob in root.children for v in ob.data.vertices]
    lo = [min(p[i] for p in pts) for i in range(3)]
    hi = [max(p[i] for p in pts) for i in range(3)]
    print(f"GAME lo [{lo[0]:.4f},{lo[2]:.4f},{-hi[1]:.4f}] hi [{hi[0]:.4f},{hi[2]:.4f},{-lo[1]:.4f}]")
    print("MM  ", [round((b - a) * g.MM_PER_STUD, 2) for a, b in zip(lo, hi)])
    for bm in PREVIEW:
        me = bpy.data.meshes.new("Preview")
        bm.transform(g.TO_GAME)
        bm.to_mesh(me)
        me.materials.append(g.MAT["Print"])
        ob = bpy.data.objects.new("Preview", me)
        ob.parent = root
        scene.collection.objects.link(ob)
    zoom = max(1.0, max(hi[0] - lo[0], hi[1] - lo[1]) / 0.5)
    up = (g.TO_GAME.to_3x3() @ Vector((0, 1, 0))).normalized()
    right = (g.TO_GAME.to_3x3() @ Vector((1, 0, 0))).normalized()
    _studio(lo[2])
    cam, mid = scene.camera, Vector((0, 0, (lo[2] + hi[2]) / 2))
    only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["top", "front", "back"]

    def shoot(name, offset, roll=None):
        cam.location = mid + offset * zoom
        cam.rotation_euler = (Matrix((right, up, (0, 0, 1))).transposed() if roll else (-offset).to_track_quat("-Z", "Y").to_matrix()).to_euler()
        if name in only:
            scene.render.filepath = os.path.join(out_dir, f"render_{name}.png")
            bpy.ops.render.render(write_still=True)

    shoot("top", Vector((0, 0, 1.75)), True)
    tilt = -up * 0.95 - right * 0.5 + Vector((0, 0, 1.15))
    # ด้านล่าง: คว่ำโมเดลรอบแกนซ้าย-ขวา แล้วถ่ายจากมุมเดิม
    root.matrix_world = Matrix.Translation((0, 0, lo[2] + hi[2])) @ Matrix.Rotation(math.pi, 4, right)
    shoot("back", tilt)
    root.matrix_world = Matrix()
    shoot("front", tilt)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out_dir, file_name + ".blend"))
    print("DONE")


def _studio(floor_z):
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.6, 0.7, 1)
    for loc, energy, color in (((-0.8, -0.9, 1.1), 11, (1, 1, 1)), ((1.0, 0.2, 0.9), 7, (1, 0.95, 0.88)), ((0.2, 1.1, 0.8), 8, (0.85, 0.9, 1))):
        d = bpy.data.lights.new("Area", "AREA")
        d.energy, d.size, d.color = energy, 0.7, color
        o = bpy.data.objects.new("Area", d)
        o.location = Vector(loc)
        o.rotation_euler = (-Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(o)
    bpy.ops.mesh.primitive_plane_add(size=20, location=(0, 0, floor_z - 0.001))
    bpy.context.object.name = "Floor"
    bpy.context.object.data.materials.append(g.material("Floor", (64, 72, 86), 0, 0.7))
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
