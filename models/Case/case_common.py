"""
case_common.py — เครื่องมือปั้นเคส ใช้ร่วมกันทุกรุ่น (ต่อยอดจาก ../Mainboard/mb_common.py)

พิกัดตอนปั้น (มม.)  o = จากหลังเครื่องไปหน้าเครื่อง (0 = หลังสุด)  d = จากบนลงล่าง (0 = หลังคา)
                    y = จากฝาข้างขวา (หลังถาดเมนบอร์ด = พื้นตอนเคสนอน) ขึ้นมาหาฝากระจก
ในเกมเคสนอนเปิดฝาข้าง: บนของเคส = +X, ฝากระจก = +Y, หน้าเครื่อง = +Z จุดหมุน = กลางพื้น
ชิ้นที่ขึ้นต้นด้วย Lid = ฝาปิด แยกชิ้นไว้ ในเกมซ่อนตอนประกอบ (โค้ดปิดฝายังไม่มี)
ชิ้นที่ขึ้นต้นด้วย FrontPanel = หน้ากาก (front_panel) ในเกมเลื่อนออกตอนติดพัดลมหน้า เพราะน็อตพัดลมหน้าอยู่หลังหน้ากาก
"""
import json
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Mainboard"))
import mb_common as mb
from mb_common import Matrix, Vector, bmesh, bpy, g, material, scene

SIZE = [0.0, 0.0, 0.0]  # ความลึก (o), ความสูง (d), ความกว้าง (y)
ATX_HOLES = {"A": (10.16, 288.29), "C": (10.16, 163.83), "F": (33.02, 6.35), "G": (165.1, 288.29), "H": (165.1, 163.83),
             "J": (165.1, 6.35), "K": (237.49, 288.29), "L": (237.49, 163.83), "M": (237.49, 6.35)}
EXTRA_HOLES = {"B": (10.16, 209.55), "R": (165.1, 229.87), "S": (165.1, 209.55)}  # mATX


def size(depth, height, width):
    SIZE[:] = depth, height, width


def P(o, d, y):
    """มม. ของเคส -> พิกัดที่ gpu_common ใช้"""
    return Vector((o - SIZE[0] / 2, SIZE[1] / 2 - d, y))


def add(bm, group, angle=30):
    return g.add(bm, group, angle)


def box(group, o0, o1, d0, d1, y0, y1, r=0.0):
    a, b = P(o0, d1, y0), P(o1, d0, y1)
    return g.box(group, a.x, b.x, a.y, b.y, a.z, b.z, r)


def prism(group, axis, points, a0, a1):
    """หลายเหลี่ยมยืดตามแกน axis: 'y' จุด (o, d) / 'o' จุด (d, y) / 'd' จุด (o, y)"""
    at = {"y": lambda u, v, a: P(u, v, a), "o": lambda u, v, a: P(a, u, v), "d": lambda u, v, a: P(u, a, v)}[axis]
    bm = bmesh.new()
    lo = [bm.verts.new(at(u, v, a0)) for u, v in points]
    hi = [bm.verts.new(at(u, v, a1)) for u, v in points]
    bm.faces.new(lo[::-1])
    bm.faces.new(hi)
    for i in range(len(points)):
        j = (i + 1) % len(points)
        bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    return add(bm, group)


def rounded(u0, u1, v0, v1, r, seg=5):
    """สี่เหลี่ยมมุมมน (รายการจุด)"""
    out = []
    for cu, cv, start in ((u1 - r, v1 - r, 0), (u0 + r, v1 - r, 90), (u0 + r, v0 + r, 180), (u1 - r, v0 + r, 270)):
        for k in range(seg + 1):
            a = math.radians(start + 90 * k / seg)
            out.append((cu + r * math.cos(a), cv + r * math.sin(a)))
    return out


def circle(cu, cv, r, seg=32):
    return [(cu + r * math.cos(2 * math.pi * k / seg), cv + r * math.sin(2 * math.pi * k / seg)) for k in range(seg)]


def cut(target, axis, points, a0, a1):
    g.cut(target, prism("_", axis, points, a0, a1))


def rod(group, axis, u, v, r, a0, a1, seg=16):
    return prism(group, axis, circle(u, v, r, seg), a0, a1)


def holes(group, axis, at, face, u0, u1, v0, v1, pitch, r, keep=None, sides=6):
    """รูตะแกรง: แผ่นหกเหลี่ยมสีเข้มแปะบนผิว (ไม่เจาะจริง ประหยัด triangle) at = ตำแหน่งผิว / face = +1, -1 ทิศที่หันออกตามแกน"""
    me = bpy.data.meshes.new(group)
    bm = bmesh.new()
    place = {"y": lambda u, v: P(u, v, at), "o": lambda u, v: P(at, u, v), "d": lambda u, v: P(u, at, v)}[axis]
    want = {"y": Vector((0, 0, 1)), "o": Vector((1, 0, 0)), "d": Vector((0, -1, 0))}[axis] * face
    step = pitch * math.sqrt(3) / 2
    rows = int((v1 - v0 - 2 * r) / step) + 1
    top = v0 + ((v1 - v0) - (rows - 1) * step) / 2
    count = 0
    for i in range(rows):
        v = top + i * step
        cols = int((u1 - u0 - 2 * r) / pitch) + 1
        left = (u0 + u1) / 2 - (cols - 1) * pitch / 2 + (pitch / 2 if i % 2 else 0)
        for k in range(cols - (1 if i % 2 else 0)):
            u = left + k * pitch
            if keep is not None and not keep(u, v):
                continue
            ring = [bm.verts.new(place(u + r * math.cos(math.radians(30 + 360 * s / sides)), v + r * math.sin(math.radians(30 + 360 * s / sides)))) for s in range(sides)]
            f = bm.faces.new(ring)
            f.normal_update()
            if f.normal.dot(want) < 0:
                f.normal_flip()
            count += 1
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(group, me)
    scene.collection.objects.link(ob)
    g.groups.setdefault(group, []).append(ob)
    return count


def triangles(group, at, face, axis, u0, u1, v0, v1, side, web, keep=None):
    """ลายตะแกรงสามเหลี่ยม (แผ่นสีเข้มแปะบนผิวเหมือน holes) ขอบตั้งของสามเหลี่ยมขนานแกน u / web = ความหนาเส้นระหว่างช่อง"""
    me = bpy.data.meshes.new(group)
    bm = bmesh.new()
    place = {"y": lambda u, v: P(u, v, at), "o": lambda u, v: P(at, u, v), "d": lambda u, v: P(u, at, v)}[axis]
    want = {"y": Vector((0, 0, 1)), "o": Vector((1, 0, 0)), "d": Vector((0, -1, 0))}[axis] * face
    w = side * math.sqrt(3) / 2
    k = 1 - web / 2 / (side / (2 * math.sqrt(3)))  # ย่อเข้าหาจุดศูนย์ถ่วง
    cols, rows = int((v1 - v0) / w), int((u1 - u0) / (side / 2)) - 1
    left, top = (v0 + v1 - cols * w) / 2, (u0 + u1 - (rows + 1) * side / 2) / 2
    count = 0
    for i in range(cols):
        for j in range(rows):
            a, b = left + i * w, left + (i + 1) * w
            if (i + j) % 2:
                a, b = b, a
            u = top + j * side / 2
            tri = [(u, a), (u + side, a), (u + side / 2, b)]
            cu, cv = sum(t[0] for t in tri) / 3, sum(t[1] for t in tri) / 3
            if keep is not None and not keep(cu, cv):
                continue
            f = bm.faces.new([bm.verts.new(place(cu + (p - cu) * k, cv + (q - cv) * k)) for p, q in tri])
            f.normal_update()
            if f.normal.dot(want) < 0:
                f.normal_flip()
            count += 1
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(group, me)
    scene.collection.objects.link(ob)
    g.groups.setdefault(group, []).append(ob)
    return count


def slab(group, quad, inward, thick):
    """แผ่นสี่มุมเอียงได้ quad = จุด (o, d, y) 4 จุด / ยืดเข้าด้านในตาม inward (o, d, y)"""
    bm = bmesh.new()
    n = Vector(inward).normalized() * thick
    lo = [bm.verts.new(P(*q)) for q in quad]
    hi = [bm.verts.new(P(q[0] + n[0], q[1] + n[1], q[2] + n[2])) for q in quad]
    bm.faces.new(lo[::-1])
    bm.faces.new(hi)
    for i in range(4):
        j = (i + 1) % 4
        bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    return add(bm, group)


def patches(group, rings, normal):
    """แผ่นแบนแปะบนผิว rings = รายการหลายเหลี่ยม จุดละ (o, d, y) / normal = ทิศที่หันออก (o, d, y)"""
    want = Vector((normal[0], -normal[1], normal[2]))
    me = bpy.data.meshes.new(group)
    bm = bmesh.new()
    for ring in rings:
        f = bm.faces.new([bm.verts.new(P(*q)) for q in ring])
        f.normal_update()
        if f.normal.dot(want) < 0:
            f.normal_flip()
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(group, me)
    scene.collection.objects.link(ob)
    g.groups.setdefault(group, []).append(ob)


# ไดรฟ์เสียบตั้งในกล่อง: ด้านยาวชี้ขึ้นหาฝากระจก ด้านกว้างขนานหน้า-หลัง ด้านบนของไดรฟ์ชี้ไปหลังคา
# = ทิศแกน x, y, z ของชิ้นส่วนในพิกัดเกม ตอนนำเข้าใช้ CFrame.fromMatrix(pos, x, y, z) แทน rotY
DRIVE_UPRIGHT = {"x": [0, 0, 1], "y": [1, 0, 0], "z": [0, 1, 0]}


def snap(name, o, d, y, rot=0):
    """rot = องศารอบแกน Y หรือ dict ทิศแกน (เช่น DRIVE_UPRIGHT)"""
    mb.SNAPS[name] = (o - SIZE[0] / 2, d - SIZE[1] / 2, y, rot)


FAN_SCREW_HEAD = (3.6, 2.2)   # รัศมี / ความหนาหัวน็อตยึดพัดลม (ค่าประมาณจากน็อตพัดลมทั่วไป)
FAN_SCREW_SHAFT = (2.2, 10.0)  # รัศมี / ความยาวก้าน
FRONT_SCREW_TIPS = []  # ผิวนอกสุดของหัวน็อตพัดลมหน้า (o) ใช้แยกหน้ากากใน front_panel


def fan(name, o0, d, y, side=120, thick=25, blades=9, flip=1, screw_face=None, screw_out=-1):
    """พัดลมเคส แกนหมุนตามแนวหน้า-หลัง แยกชิ้นต่อพัดลมหนึ่งตัว (ในเกมผู้เล่นติดตั้งเองทีละตัว):
    name = ใบพัด จุดหมุนกลางแกน (หมุนในเกมได้) / name + "Frame" = กรอบ / name + "Screw1-4" = น็อต 4 มุม
    screw_face = ผิวนอกของแผ่นที่น็อตขันผ่าน (o) / screw_out = ทิศที่หัวน็อตยื่นออก (-1 ไปหลังเครื่อง +1 ไปหน้าเครื่อง)
    น็อตอยู่ด้านนอกเคสตามของจริง: พัดลมหลังขันจากหลังเครื่อง พัดลมหน้าขันจากหน้าเครื่อง (หลังหน้ากาก)"""
    frame = name + "Frame"
    g.material_of[frame] = "FanFrame"
    h, r_out = side / 2, side / 2 - 3.5
    for a0, a1 in ((o0, o0 + 3.5), (o0 + thick - 3.5, o0 + thick)):  # หน้าแปลนสองข้าง
        plate = prism(frame, "o", rounded(d - h, d + h, y - h, y + h, 6, 3), a0, a1)
        cut(plate, "o", circle(d, y, r_out, 40), a0 - 5, a1 + 5)
        for sd in (-1, 1):
            for sy in (-1, 1):
                cut(plate, "o", circle(d + sd * (h - 7.5), y + sy * (h - 7.5), 2.2, 8), a0 - 5, a1 + 5)
    bm = bmesh.new()  # ปลอกวงกลม
    loops = []
    for r, a in ((r_out, o0 + 1), (r_out, o0 + thick - 1), (r_out + 2, o0 + thick - 1), (r_out + 2, o0 + 1)):
        loops.append([bm.verts.new(P(a, u, v)) for u, v in circle(d, y, r, 40)])
    for a, b in zip(loops, loops[1:] + loops[:1]):
        for i in range(40):
            bm.faces.new((a[i], a[(i + 1) % 40], b[(i + 1) % 40], b[i]))
    add(bm, frame, 40)
    for k in range(4):  # ขายึดมอเตอร์
        a = math.radians(45 + 90 * k)
        u, v = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
        pts = [(d + u[0] * r + v[0] * w, y + u[1] * r + v[1] * w) for r, w in ((10, -2), (r_out + 1, -2), (r_out + 1, 2), (10, 2))]
        back = o0 if flip > 0 else o0 + thick - 3
        prism(frame, "o", pts, back, back + 3)
    g.material_of[name] = "Fan"
    mid = o0 + thick / 2
    g.origins[name] = P(mid, d, y)
    g.origins[frame] = P(mid, d, y)
    if screw_face is not None:
        rh, th = FAN_SCREW_HEAD
        rs, ls = FAN_SCREW_SHAFT
        for k, (sd, sy) in enumerate(((1, 1), (1, -1), (-1, -1), (-1, 1))):
            screw = f"{name}Screw{k + 1}"
            g.material_of[screw] = "Screw"
            u, v = d + sd * (h - 7.5), y + sy * (h - 7.5)
            outer = screw_face + screw_out * th
            head = rod(screw, "o", u, v, rh, *sorted((screw_face, outer)), 20)
            for du, dv in ((2.4, 0.45), (0.45, 2.4)):  # ร่องไขควงแฉก
                cut(head, "o", rounded(u - du, u + du, v - dv, v + dv, 0.2, 1), *sorted((outer - screw_out * 0.9, outer + screw_out * 2)))
            rod(screw, "o", u, v, rs, *sorted((screw_face, screw_face - screw_out * ls)), 10)
            g.origins[screw] = P(screw_face, u, v)
            if screw_out > 0:
                FRONT_SCREW_TIPS.append(outer)
    rod(name, "o", d, y, 19, mid - 8, mid + 9, 28)
    nr, nc, r_in = 5, 3, 17.0
    for k in range(blades):
        bm = bmesh.new()
        top, bot = [], []
        for i in range(nr + 1):
            s = i / nr
            r = r_in + (r_out - 2 - r_in) * s
            center = 2 * math.pi * k / blades + math.radians(30) * s ** 1.3
            half = math.radians(17 - 1.5 * s)
            rt, rb = [], []
            for j in range(nc + 1):
                t = j / nc - 0.5
                a = center + 2 * half * t
                lift = t * (14 - 4 * s)
                for row, e in ((rt, 0.7), (rb, -0.7)):
                    row.append(bm.verts.new(P(mid + lift + e, d + r * math.cos(a), y + r * math.sin(a))))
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


def front_panel(panel_from):
    """แยกหน้ากากออกเป็นชิ้น FrontPanel<กลุ่มเดิม> (เรียกหลังปั้นครบ ก่อน finish)
    ชิ้นย่อยที่ทั้งชิ้นอยู่หน้า panel_from และยื่นเลยหัวน็อตพัดลมหน้าออกไป = หน้ากาก
    ส่วนแผ่นยึดพัดลมและโครงที่อยู่หลังหัวน็อตยังเป็นตัวเคส / พัดลมและน็อตไม่ย้าย"""
    tip = max(FRONT_SCREW_TIPS)
    for name in list(g.groups):
        if name == "_" or name.startswith("Fan") or name.startswith("Lid"):
            continue
        keep, move = [], []
        for ob in g.groups[name]:
            o = [v.co.x + SIZE[0] / 2 for v in ob.data.vertices]
            (move if o and min(o) >= panel_from - 0.01 and max(o) > tip + 0.5 else keep).append(ob)
        if move:
            new = "FrontPanel" + name
            g.material_of[new] = g.material_of.get(name, name)
            g.groups.setdefault(new, []).extend(move)
            if keep:
                g.groups[name] = keep
            else:
                del g.groups[name]


def standoffs(o, d, tray_y, board_y):
    """เสารองบอร์ดตามรู ATX 9 จุด + รูเปล่าสำหรับ mATX"""
    for u, v in ATX_HOLES.values():
        rod("Standoff", "y", o + u, d + v, 3.0, tray_y, board_y, 6)
    for u, v in EXTRA_HOLES.values():
        rod("Hole", "y", o + u, d + v, 2.0, tray_y - 0.2, tray_y + 0.15, 8)


def finish(root_name, file_name, build_file):
    out_dir = os.path.dirname(os.path.abspath(build_file))
    k = 1 / g.MM_PER_STUD
    snaps = {name: {"pos": [round(-d * k, 5), round(y * k, 5), round(o * k, 5)], **({"axes": rot} if isinstance(rot, dict) else {"rotY": rot})} for name, (o, d, y, rot) in sorted(mb.SNAPS.items())}
    colors = {name: mb.COLORS[g.material_of.get(name, name)] for name in sorted(g.groups) if name != "_"}
    lids = sorted(name for name in colors if name.startswith("Lid"))
    with open(os.path.join(out_dir, "studio.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write("{" + ",".join(f'\n"{key}": {{\n' + ",\n".join(f'  "{n}": {json.dumps(v)}' for n, v in part.items()) + "\n}" for key, part in (("snaps", snaps), ("colors", colors))))
        f.write(f',\n"lids": {json.dumps(lids)}\n}}\n')
    g._render = _render
    g.finish(root_name, file_name, out_dir)


def _render(file_name, out_dir, length_mm):
    obs = [ob for ob in scene.objects if ob.type == "MESH"]
    p = [ob.matrix_world @ v.co for ob in obs for v in ob.data.vertices]
    lo = [min(q[i] for q in p) for i in range(3)]
    hi = [max(q[i] for q in p) for i in range(3)]
    print(f"GAME lo [{lo[0]:.4f},{lo[2]:.4f},{-hi[1]:.4f}] hi [{hi[0]:.4f},{hi[2]:.4f},{-lo[1]:.4f}]")
    if "Glass" in g.MAT:
        bsdf = g.MAT["Glass"].node_tree.nodes["Principled BSDF"]
        bsdf.inputs["Alpha"].default_value = 0.22
    root = next(ob for ob in scene.objects if ob.type == "EMPTY")
    lids = [ob for ob in root.children if ob.name.startswith("Lid")]
    span = max(hi[0] - lo[0], hi[1] - lo[1])
    mb._studio(Vector((0, 0, 1.2)), span)
    scene.render.resolution_x = scene.render.resolution_y = 1000
    floor = scene.objects["Floor"]
    cam = scene.camera
    cam.data.lens = 70
    # (ทิศกล้อง, ตั้งเคสขึ้นไหม, ปิดฝาไหม) inside = มุมในเกม / open = นอนเปิดฝา / stand, rear = ตั้งปิดฝา
    views = {"inside": ((0.0, 0.0, 1.0), False, False), "open": ((-0.75, -0.6, 1.15), False, False),
             "stand": ((-0.8, -0.75, 0.38), True, True), "rear": ((-0.55, 0.95, 0.3), True, True)}
    only = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(views)
    for name, (v, stand, closed) in views.items():
        if name not in only:
            continue
        for ob in lids:
            ob.hide_render = not closed
        # ตั้งเคส: บนของเคส (+X) ชี้ขึ้น ฝากระจก (+Z) หันไปทาง -X
        root.matrix_world = Matrix(((0, 0, -1, 1.2), (0, 1, 0, 0), (1, 0, 0, hi[0]), (0, 0, 0, 1))) if stand else Matrix.Identity(4)
        mid = Vector((0, 0, hi[0] if stand else 1.0))
        offset = Vector(v).normalized() * span * (2.9 if name == "inside" else 3.5)
        floor.location.z = -0.01 if stand else -0.01
        cam.location = mid + offset
        cam.rotation_euler = (0, 0, math.radians(-90)) if name == "inside" else (-offset).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(out_dir, f"render_{name}.png")
        bpy.ops.render.render(write_still=True)
    root.matrix_world = Matrix.Identity(4)
    for ob in lids:
        ob.hide_render = False
        ob.hide_set(True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out_dir, file_name + ".blend"))
    print("DONE")
