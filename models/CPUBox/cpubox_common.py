"""
cpubox_common.py — เครื่องมือปั้นกล่องซีพียู (ใช้กับ Blender เท่านั้น) ต่อยอดจาก ../PSU/psu_common.py

พิกัดตอนปั้น (มม.) = แกนของ model ในเกม: X กว้าง  Y สูง (0 = ก้นกล่อง)  Z ลึก (หน้ากล่อง = -Z)
จุดหมุน = กลางก้นกล่อง วางบนชั้นได้เลย / สเกล 1 stud = 89.74 มม. เท่าทุกหมวด
ข้อความสเปกอ่านจาก src/shared/Data/Components/CPU.luau ตอนปั้น ถ้าแก้ตัวเลขในไฟล์นั้นต้องปั้นและอัปโหลดใหม่
ดีไซน์ของเราเอง ไม่มีโลโก้ มีแค่ชื่อรุ่นกับสเปก / บาร์โค้ดเป็นลายสุ่ม ไม่ใช่รหัสจริง

หลังนำเข้า Studio ต้องยกตัวหนังสือออกอีก 0.006 stud (ดู docs/PROGRESS.md หัวข้อกล่อง CPU) ชั้นสีห่างแค่ 0.35 มม. ใน Studio ผิวล่างบังเป็นจุดๆ

ขนาดกล่อง กว้าง x สูง x ลึก (ผู้ผลิตไม่ได้ประกาศ ใช้ตัวเลขจากร้านค้า การจับคู่ด้านกับแกนดูจากภาพถ่าย)
  Intel มีพัดลม 114 x 125 x 83: digitec.ch i5-14400 (12.5 x 11.4 x 8.3) / Intel 300 และ i7-14700F ต่างกันไม่เกิน 15 มม. ใช้ขนาดเดียวกัน
  Intel i9-14900F 145 x 150 x 127: bhphotovideo.com (5.9 x 5.7 x 5 นิ้ว) กล่องใหญ่กว่าเพราะของจริงแถมพัดลมตัวใหญ่ (Laminar RH1)
  Intel i5-14600KF 106 x 119 x 43: digitec.ch (11.9 x 10.6 x 4.3)
  AM4 Ryzen 5 5600 135 x 139 x 83: หน้าเทียบรุ่นของ galaxus.at (13.5 x 8.3 x 13.9)
  AM4 Ryzen 7 5800X3D 147 x 147 x 76: bhphotovideo.com (5.8 x 5.8 x 3 นิ้ว รุ่นครบรอบ 10 ปี)
  AM5 กล่องหนา 131 x 132 x 90: digitec.ch Ryzen 5 7600 (13.2 x 13.1 x 9) / 7500F ไม่มีตัวเลขแยก, 7800X3D 13.1 x 13.4 x 9.2 ใช้ขนาดเดียวกัน
  AM5 กล่องบาง 130 x 132 x 46: digitec.ch Ryzen 9 9950X (13.2 x 13 x 4.6)
ตำแหน่งช่องมองเห็นซีพียู: Intel มีพัดลม = ด้านบน, AM5 = ด้านหน้า, AM4 = ด้านข้าง, 14600KF = ไม่มี
  https://www.techpowerup.com/review/intel-core-i5-12400f/3.html  https://www.techpowerup.com/review/amd-ryzen-5-7600-non-x/4.html
  https://www.intel.com/content/www/us/en/support/articles/000097035/processors.html  หน้าสินค้า 7800X3D / 9950X / 5800X3D ของ amd.com
"""
import json
import math
import os
import random
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "PSU"))
import bmesh
import bpy
from mathutils import Matrix, Vector

import psu_common as p
from psu_common import RGB, Face, g, material

CATALOG = os.path.join(HERE, "..", "..", "src", "shared", "Data", "Components", "CPU.luau")
PRINT = 0.35  # ความหนาของสีพิมพ์แต่ละชั้น (มม.) กันผิวซ้อนกันกะพริบในเกม

material("Hole", (10, 10, 12), 0.0, 0.7)
material("PCB", (22, 74, 60), 0.0, 0.5)
material("IHS", (182, 185, 191), 0.9, 0.4)
material("Print", (70, 73, 80), 0.0, 0.6)
material("Text", (240, 242, 246), 0.0, 0.5)
material("White", (232, 234, 238), 0.0, 0.5)
material("Bars", (20, 21, 24), 0.0, 0.6)


def load(cpu_id):
    """อ่านข้อมูลซีพียูรุ่นนี้จากแคตตาล็อกของเกม"""
    src = open(CATALOG, encoding="utf-8").read()
    block = re.search(r'\{\s*id = "%s",(.*?)\n\t\}' % re.escape(cpu_id), src, re.S).group(1)
    data = {k: v.strip('"') for k, v in re.findall(r'(\w+) = ("[^"]*"|[\w.]+),', block)}
    data["cores"], data["threads"], data["watt"] = int(data["cores"]), int(data["threads"]), int(data["watt"])
    short = data["name"].replace("AMD ", "")
    if short.startswith("Intel Core "):
        data["family"], data["model"] = "Core", short[len("Intel Core "):]
        data["badge"] = data["model"].split("-")[0]
    elif short.startswith("Intel "):
        data["family"], data["model"] = short.split(" ")
        data["badge"] = data["model"]
    else:
        family, tier, model = short.split(" ")
        data["family"], data["model"], data["badge"] = f"{family} {tier}", model, tier
    return data


class Box:
    """ตัวกล่อง + ระบบพิกัดของแต่ละด้าน (a = ขวา b = บน ตอนมองตรงเข้าหาด้านนั้น จุดศูนย์ = กลางขอบล่าง)"""

    def __init__(self, w, h, d):
        self.w, self.h, self.d = w, h, d
        bm = g.bm_prism([(-w / 2, 0), (w / 2, 0), (w / 2, h), (-w / 2, h)], -d / 2, d / 2)
        g.bevel(bm, 0.8, 2, lambda e: True)
        self.body = g.add(bm, "Body", 35)
        self.front = Face((-1, 0, 0), (0, 1, 0), (0, 0, -1), (0, 0, -d / 2))
        self.back = Face((1, 0, 0), (0, 1, 0), (0, 0, 1), (0, 0, d / 2))
        self.right = Face((0, 0, 1), (0, 1, 0), (-1, 0, 0), (-w / 2, 0, 0))
        self.left = Face((0, 0, -1), (0, 1, 0), (1, 0, 0), (w / 2, 0, 0))
        self.top = Face((-1, 0, 0), (0, 0, 1), (0, 1, 0), (0, h, 0))
        # สันกล่องแบบอ่านจากบนลงล่าง (กล่องบาง) จุดศูนย์ = กลางด้าน
        self.spine_right = Face((0, -1, 0), (0, 0, 1), (-1, 0, 0), (-w / 2, h / 2, 0))
        self.spine_left = Face((0, -1, 0), (0, 0, -1), (1, 0, 0), (w / 2, h / 2, 0))

    def seams(self):
        """รอยพับฝากล่องด้านบน ที่ขอบบนของด้านข้างสองฝั่ง"""
        for f in (self.left, self.right):
            f.box("Seam", -self.d / 2 + 1.5, self.d / 2 - 1.5, self.h - 3.2, self.h - 2.8, -0.05, 0.12)


def write(f, body, size, a, b, h=PRINT, group="Text", align="LEFT", max_w=None, bold=0.022, turn=0.0):
    """ข้อความหนาบนผิว b = กลางบรรทัด ย่อเองถ้ากว้างเกิน max_w / คืนความกว้างจริง"""
    cu = bpy.data.curves.new("txt", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u, cu.offset = body, size, 0, 2, bold * size
    ob = bpy.data.objects.new("txt", cu)
    g.scene.collection.objects.link(ob)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(ob)
    bm = bmesh.new()
    bm.from_mesh(me)
    xs = [v.co.x for v in bm.verts]
    x0, x1 = min(xs), max(xs)
    k = min(1.0, max_w / (x1 - x0)) if max_w else 1.0
    cap = 0.35 * size * k  # ครึ่งความสูงตัวพิมพ์ใหญ่
    shift = {"LEFT": -x0, "CENTER": -(x0 + x1) / 2, "RIGHT": -x1}[align] * k
    # ปั้นเป็นแผ่นหนา: ยกหน้าขึ้นแล้วใส่ขอบข้าง
    for v in bm.verts:
        v.co = Vector((v.co.x * k + shift, v.co.y * k - cap, 0))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001)
    bm.normal_update()
    if bm.faces and sum(fc.normal.z for fc in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    faces = list(bm.faces)
    ext = bmesh.ops.extrude_face_region(bm, geom=faces)
    bmesh.ops.translate(bm, vec=(0, 0, PRINT), verts=[e for e in ext["geom"] if isinstance(e, bmesh.types.BMVert)])
    bm.transform(Matrix.Translation((a, b, h)) @ Matrix.Rotation(math.radians(turn), 4, "Z"))
    f.add(bm, group, 30)
    return (x1 - x0) * k


def window(box, f, ca, cb, data, size=52.0, depth=9.0):
    """ช่องมองเห็นซีพียู: เจาะตัวกล่อง ใส่ซีพียูไว้ข้างใน (ไม่มีแผ่นพลาสติกใส)"""
    s = size / 2
    g.cut(box.body, f.box("_", ca - s, ca + s, cb - s, cb + s, -depth, 3.0))
    f.box("Hole", ca - s - 0.5, ca + s + 0.5, cb - s - 0.5, cb + s + 0.5, -depth - 0.3, -depth + 0.2)
    pw, ph, iw, ih = (37.5, 45.0, 28.5, 37.0) if data["socket"] == "LGA1700" else (40.0, 40.0, 34.0, 34.0)
    f.box("PCB", ca - pw / 2, ca + pw / 2, cb - ph / 2, cb + ph / 2, -depth + 0.1, -depth + 2.6)
    f.box("IHS", ca - iw / 2, ca + iw / 2, cb - ih / 2, cb + ih / 2, -depth + 2.5, -depth + 5.6, 0.8)
    top = -depth + 5.6
    write(f, data["family"], 5.2, ca, cb + 4.0, top, "Print", "CENTER", iw - 5)
    write(f, data["model"], 5.2, ca, cb - 4.0, top, "Print", "CENTER", iw - 5)


def spec_back(box, data, accent="Panel"):
    """ด้านหลัง: ตารางสเปกแบบเดียวกันทุกกล่อง + บาร์โค้ดสุ่ม"""
    f, w, h = box.back, box.w, box.h
    m = w * 0.09
    left, right = -w / 2 + m, w / 2 - m
    write(f, data["name"], h * 0.085, left, h * 0.885, max_w=right - left, h=0.0)
    f.box(accent, left, right, h * 0.815, h * 0.825, -0.05, PRINT)
    rows = [("SOCKET", data["socket"]), ("CORES", str(data["cores"])), ("THREADS", str(data["threads"])),
            ("BOOST", f'{data["boostClockGHz"]} GHz'), ("GRAPHICS", "BUILT-IN" if data["hasIGPU"] == "true" else "NONE"),
            ("POWER", f'{data["watt"]} W')]
    for i, (label, value) in enumerate(rows):
        b = h * (0.745 - i * 0.082)
        write(f, label, h * 0.05, left, b, 0.0, bold=0.0)
        write(f, value, h * 0.055, right, b, 0.0, align="RIGHT")
        if i < len(rows) - 1:
            f.box(accent, left, right, b - h * 0.0425, b - h * 0.0395, -0.05, PRINT * 0.6)
    bw, bh = w * 0.34, h * 0.13
    f.box("White", right - bw, right, h * 0.07, h * 0.07 + bh, -0.05, PRINT)
    rnd, x = random.Random(data["id_seed"]), right - bw + 3
    while x < right - 4:
        t = rnd.choice((0.5, 0.9, 1.4))
        f.box("Bars", x, x + t, h * 0.07 + 2.5, h * 0.07 + bh - 2.5, PRINT - 0.05, PRINT * 2)
        x += t + rnd.choice((0.6, 1.0, 1.5))


def finish(root_name, file_name, out_dir):
    p.g._render = _render
    g.finish(root_name, file_name, out_dir)
    names = {ob.name for ob in bpy.data.objects}
    colors = {n: {"rgb": rgb} for n, rgb in sorted(RGB.items()) if n in names}
    with open(os.path.join(out_dir, "studio.json"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write('{\n"colors": {\n' + ",\n".join(f'  "{n}": {json.dumps(v)}' for n, v in colors.items()) + "\n}\n}\n")


VIEWS = {"front": (-1.15, 0.9, -2.3), "back": (1.1, 0.75, 2.3), "side": (1.75, 1.75, -1.2)}  # ตำแหน่งกล้อง (แกน Roblox เท่าของขนาดกล่อง)


def _render(file_name, out_dir, length_mm):
    pts = [ob.matrix_world @ v.co for ob in g.scene.objects if ob.type == "MESH" for v in ob.data.vertices]
    lo = [min(q[i] for q in pts) for i in range(3)]
    hi = [max(q[i] for q in pts) for i in range(3)]
    print("BOX mm (X/Y/Z):", [round((hi[i] - lo[i]) * g.MM_PER_STUD, 2) for i in (0, 2, 1)])
    print(f"GAME lo [{lo[0]:.4f},{lo[2]:.4f},{-hi[1]:.4f}] hi [{hi[0]:.4f},{hi[2]:.4f},{-lo[1]:.4f}]")
    span, target = max(hi[i] - lo[i] for i in range(3)), Vector([(a + b) / 2 for a, b in zip(lo, hi)])
    world = bpy.data.worlds.new("World")
    g.scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.6, 0.7, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.9
    data = bpy.data.cameras.new("Camera")
    data.lens, data.clip_start = 60, 0.001
    cam = bpy.data.objects.new("Camera", data)
    sun = bpy.data.lights.new("Sun", "SUN")
    sun.energy = 3.0
    key = bpy.data.objects.new("Sun", sun)
    for ob in (cam, key):
        g.scene.collection.objects.link(ob)
    bpy.ops.mesh.primitive_plane_add(size=30, location=(0, 0, lo[2] - 0.002))
    bpy.context.object.name = "Floor"
    bpy.context.object.data.materials.append(g.material("Floor", (64, 72, 86), 0, 0.7))
    s = g.scene
    s.camera = cam
    s.render.engine = "CYCLES"
    s.cycles.samples, s.cycles.use_denoising = 16, True
    s.render.resolution_x, s.render.resolution_y = 720, 720
    s.view_settings.view_transform, s.view_settings.look = "AgX", "AgX - Medium High Contrast"
    only = sys.argv[sys.argv.index("--") + 2:] or list(VIEWS)
    for name, off in reversed(list(VIEWS.items())):  # front ท้ายสุด ให้ไฟล์ .blend เปิดมาเห็นหน้ากล่อง
        p._look(cam, target, tuple(c * span for c in off), (0, 1, 0))
        # แสงมาจากหลังกล้องเยื้องขึ้นและไปทางซ้ายจอ
        right, up, back = cam.rotation_euler.to_matrix().transposed()
        key.rotation_euler = (back + up * 0.9 - right * 0.35).to_track_quat("Z", "Y").to_euler()
        if name in only:
            s.render.filepath = os.path.join(out_dir, f"render_{name}.png")
            bpy.ops.render.render(write_still=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out_dir, file_name + ".blend"))
    print("DONE")
