"""
build.py — ปั้นกล่องซีพียูทีละรุ่น (ใช้กับ Blender เท่านั้น) ขนาดและแหล่งอ้างอิงอยู่ใน cpubox_common.py
รัน: blender -b --factory-startup --python build.py -- <โฟลเดอร์ เช่น i5_14400> [front back side|none]
"""
import os
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cpubox_common import *

BOXES = {  # โฟลเดอร์: (id ในแคตตาล็อก, ชื่อ model, แบบ, กว้าง, สูง, ลึก)
    "intel_300": ("cpu_intel_300", "Box_Intel_300", "intel", 114, 125, 83),
    "i3_12100f": ("cpu_i3_12100f", "Box_i3_12100F", "intel", 114, 125, 83),
    "i5_14400": ("cpu_i5_14400", "Box_i5_14400", "intel", 114, 125, 83),
    "i5_14600kf": ("cpu_i5_14600kf", "Box_i5_14600KF", "intel_k", 106, 119, 43),
    "i7_14700f": ("cpu_i7_14700f", "Box_i7_14700F", "intel", 114, 125, 83),
    "i9_14900f": ("cpu_i9_14900f", "Box_i9_14900F", "intel", 145, 150, 127),
    "r5_5600": ("cpu_r5_5600", "Box_R5_5600", "am4", 135, 139, 83),
    "r7_5800x3d": ("cpu_r7_5800x3d", "Box_R7_5800X3D", "am4", 147, 147, 76),
    "r5_7500f": ("cpu_r5_7500f", "Box_R5_7500F", "am5", 131, 132, 90),
    "r5_7600": ("cpu_r5_7600", "Box_R5_7600", "am5", 131, 132, 90),
    "r7_7800x3d": ("cpu_r7_7800x3d", "Box_R7_7800X3D", "am5", 131, 132, 90),
    "r9_9950x": ("cpu_r9_9950x", "Box_R9_9950X", "am5", 130, 132, 46),
}


def intel(box, cpu, unlocked):
    """กล่องฟ้า: สี่เหลี่ยมใหญ่มุมล่างซ้าย ช่องระดับรุ่นมุมบนขวา / รุ่น K น้ำเงินเข้ม"""
    material("Body", (30, 52, 140) if unlocked else (0, 112, 196), 0.0, 0.4)
    material("Panel", (20, 84, 190) if unlocked else (0, 84, 160), 0.0, 0.4)
    material("Seam", (16, 32, 92) if unlocked else (0, 70, 134), 0.0, 0.6)
    material("Badge", (214, 218, 226) if unlocked else (96, 190, 240), 0.0, 0.4)
    material("BadgeText", (22, 40, 112), 0.0, 0.5)
    w, h, f = box.w, box.h, box.front
    cut_a, cut_b = w * 0.21, h * 0.68
    f.box("Panel", -w / 2 + 1, cut_a, 1, cut_b, -0.05, PRINT)
    f.box("Badge", cut_a, w / 2 - 1, cut_b, h - 1, -0.05, PRINT)
    mid = (cut_a + w / 2) / 2
    write(f, cpu["badge"], w * 0.2, mid, (cut_b + h) / 2, group="BadgeText", align="CENTER", max_w=w * 0.22)
    left = -w / 2 + w * 0.08
    write(f, cpu["family"], w * 0.24, left, h * 0.49, max_w=w * 0.58)
    write(f, cpu["model"], w * 0.15, left, h * 0.3, max_w=w * 0.58)
    write(f, cpu["socket"], w * 0.065, left, h * 0.1, bold=0.01)
    if unlocked:  # กล่องบาง: ชื่อรุ่นตามสันสองข้าง ไม่มีช่องมองเห็นซีพียู
        for s in (box.spine_left, box.spine_right):
            write(s, f'{cpu["family"]} {cpu["model"]}', box.d * 0.3, 0, 0, 0.0, align="CENTER", max_w=h * 0.8)
        write(box.top, f'{cpu["family"]} {cpu["model"]}', box.d * 0.26, 0, 0, 0.0, align="CENTER", max_w=w * 0.8)
    else:
        window(box, box.top, 0, 0, cpu, 54.0)
        for s in (box.left, box.right):
            d = box.d
            s.box("Panel", -d / 2 + 1, d / 2 - 1, 1, cut_b, -0.05, PRINT)
            write(s, cpu["badge"], d * 0.34, 0, h * 0.46, align="CENTER", max_w=d * 0.7)
            write(s, cpu["name"], d * 0.1, 0, h * 0.24, align="CENTER", max_w=d * 0.84, bold=0.01)


def corner(f, w, size, digit=None):
    """สามเหลี่ยมมุมล่างขวา ใส่เลขระดับรุ่นได้"""
    f.poly("Accent", [(w / 2 - size, 1), (w / 2 - 1, 1), (w / 2 - 1, size)], -0.05, PRINT)
    if digit:
        write(f, digit, size * 0.44, w / 2 - size * 0.27, size * 0.29, align="CENTER")


def am4(box, cpu):
    """กล่องเทาเข้ม: วงแหวนส้มกลางหน้ากล่อง ช่องมองเห็นซีพียูอยู่ด้านข้าง"""
    material("Body", (58, 59, 63), 0.0, 0.45)
    material("Panel", (88, 90, 96), 0.0, 0.5)
    material("Seam", (34, 35, 38), 0.0, 0.6)
    material("Accent", (240, 100, 34), 0.0, 0.45)
    w, h, d, f = box.w, box.h, box.d, box.front
    f.ring("Accent", 0, h * 0.6, w * 0.215, w * 0.27, -0.05, PRINT, 72)
    write(f, cpu["badge"], w * 0.3, 0, h * 0.6, 0.0, align="CENTER")
    left = -w / 2 + w * 0.08
    write(f, cpu["family"], w * 0.085, left, h * 0.205, 0.0)
    write(f, cpu["model"], w * 0.125, left, h * 0.1, 0.0, max_w=w * 0.6)
    write(f, cpu["socket"], w * 0.065, w / 2 - w * 0.08, h * 0.925, 0.0, align="RIGHT", bold=0.01)
    corner(f, w, w * 0.25)
    window(box, box.left, 0, h * 0.56, cpu)
    for s in (box.left, box.right):
        write(s, cpu["name"], d * 0.1, 0, h * 0.14, 0.0, align="CENTER", max_w=d * 0.84, bold=0.01)
    box.right.ring("Accent", 0, h * 0.56, d * 0.25, d * 0.31, -0.05, PRINT, 64)
    write(box.right, cpu["badge"], d * 0.34, 0, h * 0.56, 0.0, align="CENTER")
    write(box.top, cpu["name"], d * 0.13, 0, 0, 0.0, align="CENTER", max_w=w * 0.8)


def am5(box, cpu):
    """กล่องเทาดำ: กรอบส้มรอบช่องมองเห็นซีพียูกลางหน้ากล่อง / รุ่น X3D กรอบทึบ"""
    slim, solid = box.d < 60, "X3D" in cpu["model"]
    material("Body", (38, 38, 41) if slim else (66, 65, 65), 0.0, 0.45)
    material("Panel", (92, 92, 97), 0.0, 0.5)
    material("Seam", (20, 20, 22) if slim else (36, 36, 38), 0.0, 0.6)
    material("Accent", (246, 122, 26), 0.0, 0.45)
    w, h, d, f = box.w, box.h, box.d, box.front
    cb, s, t = h * 0.61, 26.0, 10.0 if solid else 3.0
    gap = 0.0 if solid else 6.0
    i, o = s + gap, s + gap + t
    for a0, a1, b0, b1 in ((-o, o, cb + i, cb + o), (-o, o, cb - o, cb - i), (-o, -i, cb - i, cb + i), (i, o, cb - i, cb + i)):
        f.box("Accent", a0, a1, b0, b1, -0.05, PRINT)
    window(box, f, 0, cb, cpu, s * 2)
    left = -w / 2 + w * 0.08
    write(f, cpu["family"], w * 0.085, left, h * 0.205, 0.0)
    write(f, cpu["model"], w * 0.125, left, h * 0.1, 0.0, max_w=w * 0.56)
    write(f, cpu["socket"], w * 0.065, w / 2 - w * 0.06, h * 0.94, 0.0, align="RIGHT", bold=0.01)
    corner(f, w, w * 0.27, cpu["badge"])
    if slim:
        for sp in (box.spine_left, box.spine_right):
            write(sp, f'{cpu["family"]} {cpu["model"]}', d * 0.3, 0, 0, 0.0, align="CENTER", max_w=h * 0.8)
    else:
        for sd in (box.left, box.right):
            write(sd, cpu["badge"], d * 0.5, 0, h * 0.56, 0.0, "Accent", "CENTER")
            write(sd, cpu["name"], d * 0.1, 0, h * 0.14, 0.0, align="CENTER", max_w=d * 0.84, bold=0.01)
    write(box.top, cpu["name"], min(d * 0.26, 11), 0, 0, 0.0, align="CENTER", max_w=w * 0.8)


key = sys.argv[sys.argv.index("--") + 1]
cpu_id, model_name, style, bw, bh, bd = BOXES[key]
cpu = load(cpu_id)
cpu["id_seed"] = zlib.crc32(cpu_id.encode())
box = Box(bw, bh, bd)
{"intel": lambda: intel(box, cpu, False), "intel_k": lambda: intel(box, cpu, True), "am4": lambda: am4(box, cpu), "am5": lambda: am5(box, cpu)}[style]()
box.seams()
spec_back(box, cpu)
out = os.path.join(HERE, key)
os.makedirs(out, exist_ok=True)
finish(model_name, key, out)
